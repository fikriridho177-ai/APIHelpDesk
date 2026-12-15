-- Pemulihan slot 2026-12-14 22:00-23:00 WIB yang tertimpa oleh pembacaan 2026-12-15.
--
-- LATAR
--   Branch "updated" pada LegacyLoggerDataStore.UpsertRawHeader hanya menimpa
--   Ket + PayloadRaw, sedangkan TanggalSensor dan ReceivedAt dibiarkan. Baris lama
--   yang masih membawa +12 jam (tertulis 12-15 10:05 padahal pembacaan nyatanya
--   12-14 22:05) karena itu menangkap pembacaan asli 12-15 pagi: nilainya masuk ke
--   baris 12-14 itu, dan angka 12-14 22:05-22:35 hilang dari TrnLoggerRawHdr/Dtl.
--   Perbaikan kode (ReceivedAt + CreatedDate ikut maju) sudah menyusul; skrip ini hanya
--   untuk menambal histori yang masih bisa diambil.
--
-- BUKTI (diukur 2026-12-15 ~11:07 WIB, SELECT saja)
--   RawID 114000 logger 1 : TanggalSensor 12-15 10:05 WIB, ReceivedAt 12-14 22:04 WIB,
--                           PayloadRaw."ts" "2026-12-15 10:05:00", SOLAR ~495 W/m2.
--   Waktu terima tidak ikut maju karena branch "updated" tidak menyentuhnya, sedangkan
--   PayloadRaw ditimpa pembacaan pagi 12-15. Karena itu isinya siang padahal barisnya
--   lahir tengah malam: baris lahir 12-14 22:04 untuk slot 22:05, lalu slot itu ditafsirkan
--   sebagai 12-15 10:05 oleh pembacaan asli pagi (karena +12 jam masih tertinggal pada
--   TanggalSensor) -> content lama hilang, tanpa baris baru.
--   Dari 31 baris pada RawID 114000-114030, 27 memenuhi tanda itu: logger 1/2/3 tujuh-tujuh,
--   logger 4/6/7/9 satu-satu, logger 13 dua. Hanya 9 (logger 1 + 13) yang punya padanan di
--   TrnIotDeviceReport, jadi selebihnya tidak bisa dibangun ulang.
--
-- SUMBER
--   TrnIotDeviceReport (jalur control plane MQTT bridge) menyimpan payload telemetri apa
--   adanya dan belum dipangkas, termasuk jejak 12-14 malam:
--     AWLCR-MEGA2560-001 -> LoggerID 1 , key tc/ds/tp/hm  (parameter 1,2,3,4)
--     AWLCR-ESP32-001     -> LoggerID 13, key tc/ds       (parameter 117,118)
--   "ts" report sudah berpenanda zona (+07:00) sehingga instannya pasti; tidak ada
--   konversi zona yang perlu ditebak.
--
-- BATAS
--   Logger 2/3/4/6/7/9 masuk lewat HTTP dan tidak punya salinan di basis data ini, jadi
--   slot mereka pada 12-14 22:05-22:35 (untuk 2/3) dan 12-14 22:30 (4/6/7/9) TIDAK bisa
--   dipulihkan dari sini. TrnLoggerStatus sengaja tidak disentuh: slot terbarunya tetap
--   milik 2026-12-15, menurunkan "Tanggal" ke 12-14 justru membuat tampilan jadi bohong.
--
-- IDEMPOTENT
--   Semua INSERT dijaga NOT EXISTS pada (LoggerID, TanggalSensor) dan
--   (RawID, SensorParameterID), jadi dijalankan ulang tidak menduplikasi apa pun.
--   Kering: jalankan dengan COMMIT diganti ROLLBACK untuk melihat pratinjau.

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

-- ----------------------------------------------------------------------------
-- 1. Slot yang akan ditambal.
-- ----------------------------------------------------------------------------
CREATE TEMP TABLE _pulih ON COMMIT DROP AS
SELECT DISTINCT ON (l."LoggerID", inst)
       l."LoggerID",
       inst                                        AS "TanggalSensor",
       r."PayloadJson"                             AS pj,
       r."ReceivedAt",
       CASE l."LoggerID" WHEN 1 THEN 'AWLC-PKB-001' ELSE 'AWLC-PKB-002' END AS logger_code,
       'PULIH SQL 2026-12-15 (sumber TrnIotDeviceReport)' AS ket
FROM "TrnIotDeviceReport" r
JOIN "MstIotDeviceAgent" a ON a."Id" = r."DeviceAgentId"
JOIN "MstLogger"         l ON l."LoggerCode" = CASE a."DeviceId"
                                                   WHEN 'AWLCR-MEGA2560-001' THEN 'AWLC-PKB-001'
                                                   WHEN 'AWLCR-ESP32-001'    THEN 'AWLC-PKB-002'
                                               END
                         AND l."Aktif" = TRUE
CROSS JOIN LATERAL (
    SELECT CASE WHEN (r."PayloadJson" ->> 'ts') ~ '^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2}([+-]\d{2}:?\d{2}|Z)?$'
                THEN (r."PayloadJson" ->> 'ts')::timestamptz END AS inst
) z
WHERE r."Kind" = 'mqtt-telemetry'
  AND a."DeviceId" IN ('AWLCR-MEGA2560-001', 'AWLCR-ESP32-001')
  AND jsonb_typeof(r."PayloadJson" -> 'ts') = 'string'
  AND z.inst IS NOT NULL
  AND z.inst >= '2026-12-14 22:00:00+07'
  AND z.inst <  '2026-12-14 23:00:00+07'
ORDER BY l."LoggerID", inst, r."ReceivedAt" DESC;

-- Buang slot yang sudah ada header-nya (termasuk 27 baris yang kini duduk di 12-15 pagi).
DELETE FROM _pulih p
WHERE EXISTS (
    SELECT 1 FROM "TrnLoggerRawHdr" h
    WHERE h."LoggerID" = p."LoggerID" AND h."TanggalSensor" = p."TanggalSensor"
);

SELECT 'jumlah_slot_target' AS langkah, "LoggerID", count(*)::int AS jumlah
FROM _pulih GROUP BY "LoggerID" ORDER BY "LoggerID";

SELECT "LoggerID", to_char("TanggalSensor", 'YYYY-MM-DD HH24:MI:SS') AS sensor,
       to_char("ReceivedAt", 'HH24:MI:SS') AS terima_asli,
       pj ->> 'tc' AS tc, pj ->> 'ds' AS ds, pj ->> 'tp' AS tp, pj ->> 'hm' AS hm
FROM _pulih ORDER BY "LoggerID", "TanggalSensor";

-- ----------------------------------------------------------------------------
-- 2. Header baru, bentuk payload disamakan dengan tulisan bridge.
-- ----------------------------------------------------------------------------
WITH ins AS (
    INSERT INTO "TrnLoggerRawHdr"
        ("LoggerID", "TanggalSensor", "ReceivedAt", "Ket", "PayloadRaw")
    SELECT "LoggerID", "TanggalSensor", "ReceivedAt", ket,
           jsonb_build_object(
               'logger', jsonb_build_object('code', logger_code),
               'ts', to_char("TanggalSensor" AT TIME ZONE 'Asia/Jakarta', 'YYYY-MM-DD HH24:MI:SS'),
               'data', jsonb_strip_nulls(CASE "LoggerID"
                           WHEN 1 THEN jsonb_build_object(
                                        'RAIN_TIP',       NULLIF(pj ->> 'tc','')::numeric,
                                        'TMAK_DISTANCE',  NULLIF(pj ->> 'ds','')::numeric,
                                        'TEMPERATURE',    NULLIF(pj ->> 'tp','')::numeric,
                                        'HUMIDITY',       NULLIF(pj ->> 'hm','')::numeric)
                           ELSE jsonb_build_object(
                                        'RAIN_TIP',       NULLIF(pj ->> 'tc','')::numeric,
                                        'TMAK_DISTANCE',  NULLIF(pj ->> 'ds','')::numeric)
                       END),
               'status', CASE "LoggerID"
                            WHEN 1 THEN jsonb_build_object('RAIN_TIP','OK','TMAK_DISTANCE','OK',
                                                            'TEMPERATURE','OK','HUMIDITY','OK')
                            ELSE jsonb_build_object('RAIN_TIP','OK','TMAK_DISTANCE','OK')
                         END,
               'ket', ket
           )::text
    FROM _pulih
    RETURNING "RawID", "LoggerID", "TanggalSensor"
)
SELECT count(*)::int AS header_dibuat FROM ins;

-- ----------------------------------------------------------------------------
-- 3. Detail untuk header yang baru saja dibuat.
-- ----------------------------------------------------------------------------
WITH tgt AS (
    SELECT h."RawID", p."SensorParameterID",
           (s.pj ->> k.key)::numeric AS raw_value
    FROM _pulih s
    JOIN "TrnLoggerRawHdr" h
      ON h."LoggerID" = s."LoggerID"
     AND h."TanggalSensor" = s."TanggalSensor"
     AND h."Ket" = s.ket
    JOIN "MstSensor"          s2 ON s2."LoggerID" = h."LoggerID" AND s2."Aktif" = TRUE
    JOIN "MstSensorParameter" p  ON p."SensorID" = s2."SensorID" AND p."Aktif" = TRUE
    JOIN LATERAL (
        SELECT CASE p."ParameterCode"
                   WHEN 'RAIN_TIP'       THEN 'tc'
                   WHEN 'TMAK_DISTANCE'  THEN 'ds'
                   WHEN 'TEMPERATURE'    THEN 'tp'
                   WHEN 'HUMIDITY'       THEN 'hm'
               END AS key
    ) k ON k.key IS NOT NULL
    WHERE jsonb_typeof(s.pj -> k.key) = 'number'
      -- logger 1 punya dua pasang TEMPERATURE/HUMIDITY; pakai yang dipakai bridge (TH01)
      AND (h."LoggerID" <> 1
           OR p."ParameterCode" IN ('RAIN_TIP','TMAK_DISTANCE')
           OR p."SensorID" = 3)
      -- jangan menimpa baris yang mungkin sudah ada dari jalur lain
      AND NOT EXISTS (
          SELECT 1 FROM "TrnLoggerRawDtl" d
          WHERE d."RawID" = h."RawID" AND d."SensorParameterID" = p."SensorParameterID"
      )
)
INSERT INTO "TrnLoggerRawDtl"
    ("RawID", "SensorParameterID", "RawValue", "RawText", "StatusData", "CreatedDate")
SELECT t."RawID", t."SensorParameterID", t.raw_value, NULL, 'OK', now()
FROM tgt t;

COMMIT;

-- =========================================================
-- 4. Verifikasi
-- =========================================================
-- SET di dalam transaksi ikut dibatalkan saat dry-run ROLLBACK, jadi zona dipasang lagi.
SET TIME ZONE 'Asia/Jakarta';

SELECT '== header tambalan per logger ==' AS info;
SELECT "LoggerID", count(*)::int AS jumlah,
       min(to_char("TanggalSensor",'HH24:MI')) AS awal,
       max(to_char("TanggalSensor",'HH24:MI')) AS akhir
FROM "TrnLoggerRawHdr"
WHERE "Ket" = 'PULIH SQL 2026-12-15 (sumber TrnIotDeviceReport)'
GROUP BY "LoggerID" ORDER BY "LoggerID";

SELECT '== jumlah detail per header tambalan ==' AS info;
SELECT h."RawID", to_char(h."TanggalSensor",'MM-DD HH24:MI') AS sensor, count(d."RawDtlID")::int AS dtl
FROM "TrnLoggerRawHdr" h
LEFT JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
WHERE h."Ket" = 'PULIH SQL 2026-12-15 (sumber TrnIotDeviceReport)'
GROUP BY 1,2 ORDER BY 2,1;

SELECT '== cek duplikat (LoggerID, TanggalSensor) ==' AS info;
SELECT "LoggerID", "TanggalSensor", count(*)::int AS jumlah
FROM "TrnLoggerRawHdr"
WHERE "TanggalSensor" >= '2026-12-14 22:00:00+07' AND "TanggalSensor" < '2026-12-14 23:00:00+07'
GROUP BY 1,2 HAVING count(*) > 1 ORDER BY 1,2;

SELECT '== jendela 12-14 22.00-22.59 sekarang ==' AS info;
SELECT "LoggerID", count(*)::int AS baris,
       min(to_char("TanggalSensor",'HH24:MI')) AS awal, max(to_char("TanggalSensor",'HH24:MI')) AS akhir
FROM "TrnLoggerRawHdr"
WHERE "TanggalSensor" >= '2026-12-14 22:00:00+07' AND "TanggalSensor" < '2026-12-14 23:00:00+07'
GROUP BY "LoggerID" ORDER BY "LoggerID";

-- ============================================================================
-- ROLLBACK — hanya kalau perlu dibatalkan. Menarget penanda Ket, jadi tidak akan
-- pernah menyentuh baris tulisan bridge. Detail lebih dulu karena FK ke header.
-- ============================================================================
-- BEGIN;
-- DELETE FROM "TrnLoggerRawDtl" d
--   USING "TrnLoggerRawHdr" h
--   WHERE d."RawID" = h."RawID"
--     AND h."Ket" = 'PULIH SQL 2026-12-15 (sumber TrnIotDeviceReport)';
-- DELETE FROM "TrnLoggerRawHdr"
--   WHERE "Ket" = 'PULIH SQL 2026-12-15 (sumber TrnIotDeviceReport)';
-- COMMIT;

-- ============================================================================
-- CATATAN EKSEKUSI
--   Dijalankan di helpdeskasd (produksi, PostgreSQL 14.20) 2026-12-15 ~11:15 WIB,
--   ON_ERROR_STOP=1, setelah pg_dump -Fc .tmp-uji/backups/
--   pre-pulih-12-14-malam_2026-12-15_1114.dump (7,39 MB, TABLE DATA untuk
--   TrnLoggerRawHdr dan TrnLoggerRawDtl keduanya ada di dalam arsip).
--   Hasil: INSERT 9 header (RawID 114684-114692) dan INSERT 32 detail, COMMIT, EXIT=0.
--     logger 1  AWLC-PKB-001 -> 22:05, 22:10, 22:15, 22:20, 22:25, 22:30, 22:35 (4 detail)
--     logger 13 AWLC-PKB-002 -> 22:05:09, 22:35:06 (2 detail)
--   Jendela 12-14 22:00-22:59 setelahnya: logger 1 jadi 12 baris penuh tiap 5 menit,
--   logger 13 jadi 9 baris mengikuti publish perangkat, duplikat (LoggerID, TanggalSensor)
--   nol. vw_WadLoggerKalibrasi memberi StatusKalibrasi 'OK' dengan NilaiKalibrasi
--   bukan NULL untuk semua slot tambalan, dan rumusnya sama dengan baris tetangga
--   (SCALE -1, OFFSET 36.04), jadi tidak ada pola baru yang masuk.
--   Yang tetap hilang dan tidak bisa dipulihkan: logger 2 dan 3 masing-masing 22:05-22:35
--   (7 slot) serta logger 4/6/7/9 pada 22:30 - mereka masuk lewat HTTP, tidak ada salinan.
-- ============================================================================

