-- Penandaan 12 baris TMAK_DISTANCE no-echo sebagai readings tanpa nilai.
--
-- LATAR
--   Sensor ultrasonik (JSN-SR04T pada AWLC-PKB-001/002) melaporkan jarak maksimum saat
--   tidak menerima gema: angka 284,05 / 351,3 / 416,6 cm masuk sebagai pengukuran normal
--   dengan StatusData 'OK'/'UNKNOWN'. Kalibrasi TMAK (SCALE -1, OFFSET 36,04) membaliknya
--   menjadi -248,01 / -315,26 / -380,56 cm, dan karena vw_WadLoggerDaily serta
--   vw_WadLoggerKalibrasi menghitung Min/Rata/Max langsung dari RawValue tanpa menyaring
--   StatusData, satu baris no-echo menyeret MinKalibrasi harian sejauh 325 cm.
--
-- BUKTI (diukur 2026-12-15 ~11:25 WIB, SELECT saja)
--   Tepat 12 baris di luar rentang fisik -20..250 cm untuk parameter TMAK_DISTANCE:
--     RawDtlID 486768-486834  AWLC-PKB-001  2026-03-25 01:00-10:30  10 baris, semua 284,05 cm
--                             (StatusData 'UNKNOWN', nilai konstan = floor jangkauan sensor)
--     RawDtlID 772964/772987  AWLC-PKB-002  2026-12-14 14:40/14:45  351,3 dan 416,6 cm
--                             (StatusData 'OK', menyusul jeda perangkat 14:00-14:35)
--   Baseline logger yang sama di sekitarnya 21,7-106,5 cm, jadi nilai-nilai ini bukan
--   pasang surut nyata. Rentang -20..250 cm dipakai sebagai aturan plausibilitas baru di
--   LegacyLoggerDataStore.ViolationOfPlausibleRange, sehingga skrip ini hanya merapikan
--   histori yang sudah terlanjur masuk.
--
-- CARA KOREKSI
--   RawValue dijadikan NULL, bukan barisnya dihapus: JumlahBaca = count("RawDtlID") tetap
--   124/288 sehingga celah perangkat tidak menyamar sebagai data hilang, sementara min/rata/
--   max melewati NULL dan tidak lagi tercemar. Nilai asli dan status lama tersimpan di
--   RawText dengan format 'NO-ECHO:<raw>|<status lama>' supaya rollback bisa dibaca SQL.
--
-- BATAS
--   Hanya TMAK_DISTANCE. Sentinel LPA_RSSI (-999, -828,5 dBm) ikut ditahan ke depan oleh
--   guard yang sama, tapi ribuannya di histori sengaja tidak disentuh di sini karena RSSI
--   tidak dipakai dalam angka WAD dan butuh keputusan terpisah.

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

-- ----------------------------------------------------------------------------
-- 1. Target. Predikat sama dengan aturan guard, jadi tidak ada baris lain yang ikut.
-- ----------------------------------------------------------------------------
CREATE TEMP TABLE _noecho ON COMMIT DROP AS
SELECT d."RawDtlID", d."RawID", d."SensorParameterID", d."RawValue", d."StatusData",
       l."LoggerCode", h."TanggalSensor"
FROM "TrnLoggerRawDtl" d
JOIN "TrnLoggerRawHdr" h ON h."RawID" = d."RawID"
JOIN "MstLogger" l ON l."LoggerID" = h."LoggerID"
JOIN "MstSensorParameter" p ON p."SensorParameterID" = d."SensorParameterID"
WHERE p."ParameterCode" = 'TMAK_DISTANCE'
  AND d."RawValue" IS NOT NULL
  AND (d."RawValue" > 250 OR d."RawValue" < -20)
  -- RawText default NULL, jadi predikat NOT LIKE harus membolehkan NULL.
  AND (d."RawText" IS NULL OR d."RawText" NOT LIKE 'NO-ECHO:%');

SELECT 'jumlah_target' AS langkah, "LoggerCode", count(*)::int AS jumlah,
       min("RawValue") AS raw_terkecil, max("RawValue") AS raw_terbesar
FROM _noecho GROUP BY "LoggerCode" ORDER BY "LoggerCode";

-- ----------------------------------------------------------------------------
-- 2. Angka harian sebelum koreksi (pembanding verifikasi).
-- ----------------------------------------------------------------------------
SELECT 'sebelum' AS fase, "LoggerCode", to_char("TanggalData",'YYYY-MM-DD') AS tgl, "JumlahBaca",
       "MinKalibrasi", "RataKalibrasi", "MaxKalibrasi"
FROM "vw_WadLoggerDaily"
WHERE "ParameterCode" = 'TMAK_DISTANCE'
  AND "LoggerCode" IN ('AWLC-PKB-001','AWLC-PKB-002')
  AND "TanggalData" IN ('2026-03-25','2026-12-14')
ORDER BY "LoggerCode", tgl;

-- ----------------------------------------------------------------------------
-- 3. Tandai: nilai dilepas, asal-usul disimpan di RawText.
-- ----------------------------------------------------------------------------
WITH u AS (
    UPDATE "TrnLoggerRawDtl" d
    SET "RawValue"   = NULL,
        "RawText"    = 'NO-ECHO:' || n."RawValue" || '|' || n."StatusData",
        "StatusData" = 'OUT_OF_RANGE'
    FROM _noecho n
    WHERE d."RawDtlID" = n."RawDtlID"
      AND d."RawValue" IS NOT NULL
    RETURNING d."RawDtlID"
)
SELECT count(*)::int AS detail_ditandai FROM u;

-- ----------------------------------------------------------------------------
-- 4. Sesudah + bukti tidak ada yang tersisa di luar rentang.
-- ----------------------------------------------------------------------------
SELECT 'sesudah' AS fase, "LoggerCode", to_char("TanggalData",'YYYY-MM-DD') AS tgl, "JumlahBaca",
       "MinKalibrasi", "RataKalibrasi", "MaxKalibrasi"
FROM "vw_WadLoggerDaily"
WHERE "ParameterCode" = 'TMAK_DISTANCE'
  AND "LoggerCode" IN ('AWLC-PKB-001','AWLC-PKB-002')
  AND "TanggalData" IN ('2026-03-25','2026-12-14')
ORDER BY "LoggerCode", tgl;

SELECT 'sisa_luar_rentang' AS langkah, count(*)::int AS jumlah
FROM "TrnLoggerRawDtl" d
JOIN "MstSensorParameter" p ON p."SensorParameterID" = d."SensorParameterID"
WHERE p."ParameterCode" = 'TMAK_DISTANCE'
  AND d."RawValue" IS NOT NULL
  AND (d."RawValue" > 250 OR d."RawValue" < -20);

SELECT 'detail_bertanda' AS langkah, count(*)::int AS jumlah
FROM "TrnLoggerRawDtl" WHERE "RawText" LIKE 'NO-ECHO:%';

COMMIT;

-- Set di dalam transaksi ikut dibatalkan saat dry-run ROLLBACK, jadi zona dipasang lagi.
SET TIME ZONE 'Asia/Jakarta';

-- Rantai nilai yang kini dilepas, untuk pemeriksaan manual.
SELECT d."RawDtlID", d."RawID", to_char(h."TanggalSensor",'YYYY-MM-DD HH24:MI') AS sensor,
       d."RawText", d."StatusData"
FROM "TrnLoggerRawDtl" d
JOIN "TrnLoggerRawHdr" h ON h."RawID" = d."RawID"
WHERE d."RawText" LIKE 'NO-ECHO:%'
ORDER BY h."TanggalSensor";

-- ============================================================================
-- ROLLBACK — memulihkan RawValue dan StatusData dari RawText. Hanya bila perlu.
-- ============================================================================
-- BEGIN;
-- WITH r AS (
--     UPDATE "TrnLoggerRawDtl"
--     SET "RawValue"   = split_part(replace("RawText", 'NO-ECHO:', ''), '|', 1)::numeric,
--         "StatusData" = split_part(replace("RawText", 'NO-ECHO:', ''), '|', 2),
--         "RawText"    = NULL
--     WHERE "RawText" LIKE 'NO-ECHO:%'
--     RETURNING "RawDtlID"
-- )
-- SELECT count(*)::int AS dipulihkan FROM r;
-- COMMIT;

-- ============================================================================
-- CATATAN EKSEKUSI
--   Dijalankan di helpdeskasd (produksi, PostgreSQL 14.20) 2026-12-15 ~13:41 WIB,
--   ON_ERROR_STOP=1, setelah pg_dump -Fc .tmp-uji/backups/pre-noecho_2026-12-15.dmp
--   (7.402.909 byte, TABLE DATA TrnLoggerRawHdr + TrnLoggerRawDtl terverifikasi lewat
--   pg_restore -l). Kering dijalankan lebih dulu (COMMIT diganti ROLLBACK) dan angkanya
--   sama dengan hitungan manual. Hasil: UPDATE 12, COMMIT, EXIT=0.
--     AWLC-PKB-001 2026-03-25 : 10 baris 284,05 cm (RawDtlID 486768-486834)
--     AWLC-PKB-002 2026-12-14 : 2 baris 351,3 dan 416,6 cm (RawDtlID 772964, 772987)
--   vw_WadLoggerDaily sesudah:
--     AWLC-PKB-002 12-14  Min -380,56 -> -55,56 | Rata -41,36 -> -36,34 | Max 14,34 tetap
--     AWLC-PKB-001 03-25  Min -248,01 -> -93,81 | Rata -127,86 -> -86,43 | Max -73,35 tetap
--   JumlahBaca tidak berubah (124 dan 39) karena view menghitung "RawDtlID", bukan nilai.
--   Sisa baris TMAK di luar -20..250 cm: 0. Sentinel LPA_RSSI masih ada di histori dan
--   baru ditahan ke depan oleh guard ingest, bukan dibersihkan di sini.
