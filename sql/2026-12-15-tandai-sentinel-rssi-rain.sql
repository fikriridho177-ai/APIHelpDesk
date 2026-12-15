-- Penandaan baris sentinel LPA_RSSI dan RAIN_TIP sebagai readings tanpa nilai.
--
-- LATAR
--   Penjaga rentang di LegacyLoggerDataStore (commit 56a6d2d, hidup 2026-12-15 ~13:27 WIB)
--   menahan nilai di luar rentang fisik SEBELUM masuk, tapi histori yang sudah terlanjur
--   tersimpan tetap mencemari vw_WadLoggerDaily karena view menghitung Min/Rata/Max
--   langsung dari RawValue tanpa menyaring StatusData.
--
-- BUKTI (diukur 2026-12-15 ~13:50 WIB, SELECT saja)
--   LPA_RSSI < -200 dBm : 1.228 baris, September-Desember 2026, hanya pada 4 logger vendor
--     GHS-LPA-01   n=659  min -999,0  (hari terparah 2026-11-16: 26 sentinel)
--     RSUP-LPA-01  n=246  min -999,0
--     RSUP-LPA-02  n=202  min -999,0
--     RSTM-LPA-01  n=121  min -828,5
--   Median RSSI per logger -59,7..-91,1 dBm dan maksimum -51,0 dBm, jadi nilai -680..-999
--   bukan sinyal lemah melainkan sentinel perangkat (-999) dan rata-rata tercemarnya
--   (pecahan seperti -816,2 = rata-rata beberapa sampel gagal). Di bawah -200 dBm tidak ada
--   daya terima yang fisiknya nyata (lantai termal -174 dBm/Hz, perangkat LoRa berhenti di
--   sekitar -150 dBm). Tidak ada RSSI > 0.
--   RAIN_TIP > 300 tip  : 6 baris
--     RawDtlID 489659-489671  AWLC-PKB-001 2026-04-27 16:00-18:00  335,335,335,336,337
--       (StatusData 'UNKNOWN'; lima slot beruntun nyaris konstan = counter kumulatif,
--        bukan selisih antar-slot)
--     RawDtlID 720763         AWLC-PKB-001 2026-12-05 17:55        1.748 (StatusData 'OK')
--   300 tip/interval = 83,8 mm dengan 0,2794 mm/tip; satu-satunya lompatan di atasnya
--   sesudah 04-27 adalah 1.748 = 488 mm, mustahil. p99 RAIN_TIP harian 1,4 tip.
--
-- CARA KOREKSI
--   Sama seperti 2026-12-15-tandai-tmak-no-echo.sql: RawValue dijadikan NULL, barisnya tetap
--   ada, asal-usul disimpan di RawText ('NO-SIGNAL:<raw>|<status lama>' / 'COUNTER-JUMP:...')
--   supaya rollback bisa dibaca SQL dan JumlahBaca = count("RawDtlID") tidak berubah.
--
-- BATAS
--   Hanya dua parameter ini. TMAK_DISTANCE sudah dibereskan skrip no-echo (12 baris, 0 sisa).
--   Tidak ada perubahan view, tabel, atau struktur di sini.

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

-- ----------------------------------------------------------------------------
-- 1. Target. Predikat identik dengan ViolationOfPlausibleRange di sisi ingest.
-- ----------------------------------------------------------------------------
CREATE TEMP TABLE _sentinel ON COMMIT DROP AS
SELECT d."RawDtlID", d."RawID", d."SensorParameterID", d."RawValue", d."StatusData",
       p."ParameterCode", l."LoggerCode", h."TanggalSensor"
FROM "TrnLoggerRawDtl" d
JOIN "TrnLoggerRawHdr" h ON h."RawID" = d."RawID"
JOIN "MstLogger" l ON l."LoggerID" = h."LoggerID"
JOIN "MstSensorParameter" p ON p."SensorParameterID" = d."SensorParameterID"
WHERE d."RawValue" IS NOT NULL
  AND (
        (p."ParameterCode" = 'LPA_RSSI'   AND (d."RawValue" < -200 OR d."RawValue" > 0))
     OR (p."ParameterCode" = 'RAIN_TIP'   AND (d."RawValue" > 300  OR d."RawValue" < 0))
      )
  -- RawText default NULL, jadi predikat NOT LIKE harus membolehkan NULL.
  AND (d."RawText" IS NULL
       OR (d."RawText" NOT LIKE 'NO-SIGNAL:%' AND d."RawText" NOT LIKE 'COUNTER-JUMP:%'));

SELECT 'jumlah_target' AS langkah, "ParameterCode", "LoggerCode", count(*)::int AS jumlah,
       min("RawValue") AS raw_terkecil, max("RawValue") AS raw_terbesar
FROM _sentinel GROUP BY "ParameterCode", "LoggerCode"
ORDER BY "ParameterCode", "LoggerCode";

-- ----------------------------------------------------------------------------
-- 2. Angka harian sebelum koreksi (pembanding verifikasi).
-- ----------------------------------------------------------------------------
SELECT 'sebelum' AS fase, "LoggerCode", to_char("TanggalData", 'YYYY-MM-DD') AS tgl,
       "ParameterCode", "JumlahBaca", "MinMentah", "RataMentah", "MaxMentah"
FROM "vw_WadLoggerDaily"
WHERE ("ParameterCode" = 'LPA_RSSI' AND "LoggerCode" = 'GHS-LPA-01'
       AND "TanggalData" IN ('2026-11-16', '2026-11-07'))
   OR ("ParameterCode" = 'RAIN_TIP' AND "LoggerCode" = 'AWLC-PKB-001'
       AND "TanggalData" IN ('2026-04-27', '2026-12-05'))
ORDER BY "LoggerCode", tgl, "ParameterCode";

-- ----------------------------------------------------------------------------
-- 3a. Tandai RSSI: penanda NO-SIGNAL.
-- ----------------------------------------------------------------------------
WITH u AS (
    UPDATE "TrnLoggerRawDtl" d
    SET "RawValue"   = NULL,
        "RawText"    = 'NO-SIGNAL:' || s."RawValue" || '|' || s."StatusData",
        "StatusData" = 'OUT_OF_RANGE'
    FROM _sentinel s
    WHERE d."RawDtlID" = s."RawDtlID"
      AND s."ParameterCode" = 'LPA_RSSI'
      AND d."RawValue" IS NOT NULL
    RETURNING d."RawDtlID"
)
SELECT count(*)::int AS rssi_ditandai FROM u;

-- ----------------------------------------------------------------------------
-- 3b. Tandai lompatan counter hujan: penanda COUNTER-JUMP.
-- ----------------------------------------------------------------------------
WITH u AS (
    UPDATE "TrnLoggerRawDtl" d
    SET "RawValue"   = NULL,
        "RawText"    = 'COUNTER-JUMP:' || s."RawValue" || '|' || s."StatusData",
        "StatusData" = 'OUT_OF_RANGE'
    FROM _sentinel s
    WHERE d."RawDtlID" = s."RawDtlID"
      AND s."ParameterCode" = 'RAIN_TIP'
      AND d."RawValue" IS NOT NULL
    RETURNING d."RawDtlID"
)
SELECT count(*)::int AS rain_tip_ditandai FROM u;

-- ----------------------------------------------------------------------------
-- 4. Sesudah + bukti tidak ada yang tersisa di luar rentang.
-- ----------------------------------------------------------------------------
SELECT 'sesudah' AS fase, "LoggerCode", to_char("TanggalData", 'YYYY-MM-DD') AS tgl,
       "ParameterCode", "JumlahBaca", "MinMentah", "RataMentah", "MaxMentah"
FROM "vw_WadLoggerDaily"
WHERE ("ParameterCode" = 'LPA_RSSI' AND "LoggerCode" = 'GHS-LPA-01'
       AND "TanggalData" IN ('2026-11-16', '2026-11-07'))
   OR ("ParameterCode" = 'RAIN_TIP' AND "LoggerCode" = 'AWLC-PKB-001'
       AND "TanggalData" IN ('2026-04-27', '2026-12-05'))
ORDER BY "LoggerCode", tgl, "ParameterCode";

SELECT 'sisa_luar_rentang' AS langkah, count(*)::int AS jumlah
FROM "TrnLoggerRawDtl" d
JOIN "MstSensorParameter" p ON p."SensorParameterID" = d."SensorParameterID"
WHERE d."RawValue" IS NOT NULL
  AND ((p."ParameterCode" = 'LPA_RSSI' AND (d."RawValue" < -200 OR d."RawValue" > 0))
    OR (p."ParameterCode" = 'RAIN_TIP' AND (d."RawValue" > 300  OR d."RawValue" < 0))
    OR (p."ParameterCode" = 'TMAK_DISTANCE' AND (d."RawValue" > 250 OR d."RawValue" < -20)));

SELECT 'detail_bertanda' AS langkah,
       count(*) FILTER (WHERE "RawText" LIKE 'NO-ECHO:%')::int AS no_echo,
       count(*) FILTER (WHERE "RawText" LIKE 'NO-SIGNAL:%')::int AS no_signal,
       count(*) FILTER (WHERE "RawText" LIKE 'COUNTER-JUMP:%')::int AS counter_jump
FROM "TrnLoggerRawDtl"
WHERE "RawText" LIKE 'NO-ECHO:%' OR "RawText" LIKE 'NO-SIGNAL:%'
   OR "RawText" LIKE 'COUNTER-JUMP:%';

COMMIT;

-- Set di dalam transaksi ikut dibatalkan saat dry-run ROLLBACK, jadi zona dipasang lagi.
SET TIME ZONE 'Asia/Jakarta';

-- Rentang nilai yang kini dilepas, untuk pemeriksaan manual.
SELECT "ParameterCode", count(*)::int AS jumlah,
       min(split_part(regexp_replace("RawText", '^[A-Z-]+:', ''), '|', 1)::numeric) AS min_raw,
       max(split_part(regexp_replace("RawText", '^[A-Z-]+:', ''), '|', 1)::numeric) AS max_raw
FROM (
    SELECT 'LPA_RSSI' AS "ParameterCode", "RawText" FROM "TrnLoggerRawDtl"
    WHERE "RawText" LIKE 'NO-SIGNAL:%'
    UNION ALL
    SELECT 'RAIN_TIP', "RawText" FROM "TrnLoggerRawDtl" WHERE "RawText" LIKE 'COUNTER-JUMP:%'
) t
GROUP BY "ParameterCode";

-- ============================================================================
-- ROLLBACK — memulihkan RawValue dan StatusData dari RawText. Hanya bila perlu.
-- ============================================================================
-- BEGIN;
-- WITH r AS (
--     UPDATE "TrnLoggerRawDtl"
--     SET "RawValue"   = split_part(regexp_replace("RawText", '^[A-Z-]+:', ''), '|', 1)::numeric,
--         "StatusData" = split_part(regexp_replace("RawText", '^[A-Z-]+:', ''), '|', 2),
--         "RawText"    = NULL
--     WHERE "RawText" LIKE 'NO-SIGNAL:%' OR "RawText" LIKE 'COUNTER-JUMP:%'
--     RETURNING "RawDtlID"
-- )
-- SELECT count(*)::int AS dipulihkan FROM r;
-- COMMIT;

-- ============================================================================
-- CATATAN EKSEKUSI
--   Dijalankan di helpdeskasd (produksi) 2026-12-15 ~13:53 WIB, ON_ERROR_STOP=1,
--   setelah pg_dump -Fc .tmp-uji/backups/pre-sentinel_2026-12-15.dmp (7.404.009 byte;
--   pg_restore -l memuat TABLE DATA TrnLoggerRawHdr + TrnLoggerRawDtl). Kering dijalankan
--   lebih dulu (COMMIT->ROLLBACK) dengan angka target identik.
--   Target 1.234 baris = 1.228 LPA_RSSI (< -200 dBm, GHS 659 / RSUP-01 246 / RSUP-02 202 /
--   RSTM 121) + 6 RAIN_TIP (AWLC-PKB-001). Transaksi COMMIT; verifikasi baca ulang:
--   NO-SIGNAL 1.228 (raw -999..-200,143), COUNTER-JUMP 6 (raw 335..1748), NO-ECHO 12
--   (skrip no-echo), dan baris bernilai di luar rentang fisik: 0.
--   vw_WadLoggerDaily sesudah:
--     GHS-LPA-01 11-07  Min -999,0 -> -194,69 | Rata -260,82 -> -97,45 | Max -82,72 tetap
--     GHS-LPA-01 11-16  Min -816,2 -> -153,35 | Rata -276,79 -> -97,42 | Max -82,11 tetap
--     AWLC-PKB-001 12-05  RAIN_TIP Max 1748 -> 19 | Rata 43,49 -> 0,88
--     AWLC-PKB-001 04-27  RAIN_TIP Max 337 -> 41 | Rata 40,09 -> 2,21
--   JumlahBaca tetap 48/48/41/44 karena view menghitung "RawDtlID", bukan nilai.
--   Kueri laporan di bawah skrip semula memakai replace() dua arah dan gagal pada awalan
--   COUNTER-JUMP (::numeric "COUNTER-JUMP:1748.000000") SETELAH COMMIT, jadi hanya laporan
--   akhir yang error; perubahan data sudah tersimpan dan diverifikasi ulang lewat
--   split_part(regexp_replace(...)). Blok rollback ikut diperbaiki dengan pola yang sama.
