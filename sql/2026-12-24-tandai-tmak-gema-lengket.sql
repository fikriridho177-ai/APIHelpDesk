-- Penandaan 187 baris TMAK_DISTANCE "gema lengket" 80,00 cm sebagai readings tanpa nilai.
--
-- LATAR
--   Sejak 23 Des 2026 pukul 07:45 WIB, sensor ultrasonik AWLCR-ESP32-001 (logger 13,
--   AWLC-PKB-002) berulang kali mengunci tepat di 80,00 cm tanpa variasi selama blok
--   panjang, di antara jarak nyata yang tetap berubah 0,1-0,5 cm. Blok terpanjang
--   24 Des 05:10-06:10 WIB: 13 slot 5-menit semuanya 80,00. Air tidak pernah bergerak
--   seperti itu, dan nilai 80,00 ada DI DALAM rentang fisik -20..250 cm sehingga guard
--   plausibilitas lama tidak menyaringnya.
--
-- BUKTI (diukur 2026-12-24 ~11:40 WIB, SELECT saja)
--   187 baris "RawValue" = 80,00 pada TMAK_DISTANCE, seluruhnya logger 13:
--     14 Des 41 | 22 Des 8 | 23 Des 82 | 24 Des (s/d 10:55) 56 baris
--     15-21 Des 0 baris (periode perangkat masih memakai firmware lama)
--   Nilai TMAK_DISTANCE logger 13 sesudah kalibrasi (SCALE -1, OFFSET 0) semuanya
--   -80,00 cm dengan StatusKalibrasi 'OK', jadi 187 baris ini ikut dihitung Min/Rata/Max
--   harian dan mencemari laporan 5 menit, jam, dan hari.
--   Jarak nyata logger 13 pada 2026-12-24 04:40-11:35 WIB: 38,6-63,6 cm. Nilai 80,00
--   muncul selang-seling dengan nilai nyata tersebut dalam jam yang sama.
--   Logger Mega (1) tidak pernah mengirim 80,00, dan 80,00 pada parameter lain
--   (HUMIDITY 80 %, WIND_DIRECTION 80 derajat) adalah angka sah, jadi aturan ini sempit.
--
-- ATURAN BARU DI INGEST
--   LegacyLoggerDataStore.StuckEchoOf menolak 80,00 cm untuk TMAK_DISTANCE sejak guard ini
--   dipasang, jadi baris baru sudah bertanda 'OUT_OF_RANGE:80' di RawText. Skrip ini hanya
--   merapikan histori yang masuk sebelum guard hidup.
--
-- CARA KOREKSI
--   RawValue dijadikan NULL, barisnya tetap ada: "JumlahBaca" tidak berubah sehingga
--   celah perangkat tidak menyamar sebagai data hilang, sementara min/rata/max melewati
--   NULL. Asal-usul disimpan di RawText sebagai 'STUCK-ECHO:<raw>|<status lama>' supaya
--   rollback cukup SQL dan penanda ini tetap bisa dibedakan dari guard ingest.

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

-- ----------------------------------------------------------------------------
-- 1. Target. Predikat sama dengan aturan guard, jadi tidak ada baris lain yang ikut.
-- ----------------------------------------------------------------------------
CREATE TEMP TABLE _lengket ON COMMIT DROP AS
SELECT d."RawDtlID", d."RawID", d."SensorParameterID", d."RawValue", d."StatusData",
       l."LoggerCode", h."TanggalSensor"
FROM "TrnLoggerRawDtl" d
JOIN "TrnLoggerRawHdr" h ON h."RawID" = d."RawID"
JOIN "MstLogger" l ON l."LoggerID" = h."LoggerID"
JOIN "MstSensorParameter" p ON p."SensorParameterID" = d."SensorParameterID"
WHERE p."ParameterCode" = 'TMAK_DISTANCE'
  AND d."RawValue" = 80.00
  AND (d."RawText" IS NULL OR d."RawText" NOT LIKE 'STUCK-ECHO:%');

SELECT 'jumlah_target' AS langkah, "LoggerCode", count(*)::int AS jumlah,
       min("TanggalSensor") AS paling_awal, max("TanggalSensor") AS paling_akhir
FROM _lengket GROUP BY "LoggerCode" ORDER BY "LoggerCode";

-- ----------------------------------------------------------------------------
-- 2. Angka harian sebelum koreksi (pembanding verifikasi).
-- ----------------------------------------------------------------------------
SELECT 'sebelum' AS fase, to_char("TanggalData",'YYYY-MM-DD') AS tgl, "JumlahBaca",
       "MinKalibrasi", "RataKalibrasi", "MaxKalibrasi"
FROM "vw_WadLoggerDaily"
WHERE "LoggerCode" = 'AWLC-PKB-002' AND "ParameterCode" = 'TMAK_DISTANCE'
  AND "TanggalData" IN ('2026-12-14','2026-12-22','2026-12-23','2026-12-24')
ORDER BY tgl;

-- ----------------------------------------------------------------------------
-- 3. Tandai: nilai dilepas, asal-usul disimpan di RawText.
-- ----------------------------------------------------------------------------
WITH u AS (
    UPDATE "TrnLoggerRawDtl" d
    SET "RawValue"   = NULL,
        "RawText"    = 'STUCK-ECHO:' || n."RawValue" || '|' || n."StatusData",
        "StatusData" = 'OUT_OF_RANGE'
    FROM _lengket n
    WHERE d."RawDtlID" = n."RawDtlID"
      AND d."RawValue" = 80.00
    RETURNING d."RawDtlID"
)
SELECT count(*)::int AS detail_ditandai FROM u;

-- ----------------------------------------------------------------------------
-- 4. Sesudah + bukti tidak ada gema lengket yang tersisa.
-- ----------------------------------------------------------------------------
SELECT 'sesudah' AS fase, to_char("TanggalData",'YYYY-MM-DD') AS tgl, "JumlahBaca",
       "MinKalibrasi", "RataKalibrasi", "MaxKalibrasi"
FROM "vw_WadLoggerDaily"
WHERE "LoggerCode" = 'AWLC-PKB-002' AND "ParameterCode" = 'TMAK_DISTANCE'
  AND "TanggalData" IN ('2026-12-14','2026-12-22','2026-12-23','2026-12-24')
ORDER BY tgl;

SELECT 'sisa_gema_lengket' AS langkah, count(*)::int AS jumlah
FROM "TrnLoggerRawDtl" d
JOIN "MstSensorParameter" p ON p."SensorParameterID" = d."SensorParameterID"
WHERE p."ParameterCode" = 'TMAK_DISTANCE' AND d."RawValue" = 80.00;

SELECT 'detail_bertanda' AS langkah, count(*)::int AS jumlah
FROM "TrnLoggerRawDtl" WHERE "RawText" LIKE 'STUCK-ECHO:%';

COMMIT;

-- Set di dalam transaksi ikut dibatalkan saat kering jalan, jadi zona dipasang lagi.
SET TIME ZONE 'Asia/Jakarta';

-- Rantai nilai yang kini dilepas, untuk pemeriksaan manual.
SELECT d."RawDtlID", d."RawID", to_char(h."TanggalSensor",'YYYY-MM-DD HH24:MI') AS sensor,
       d."RawText", d."StatusData"
FROM "TrnLoggerRawDtl" d
JOIN "TrnLoggerRawHdr" h ON h."RawID" = d."RawID"
WHERE d."RawText" LIKE 'STUCK-ECHO:%'
ORDER BY h."TanggalSensor";

-- ============================================================================
-- ROLLBACK — memulihkan RawValue dan StatusData dari RawText. Hanya bila perlu.
-- ============================================================================
-- BEGIN;
-- WITH r AS (
--     UPDATE "TrnLoggerRawDtl"
--     SET "RawValue"   = split_part(replace("RawText", 'STUCK-ECHO:', ''), '|', 1)::numeric,
--         "StatusData" = split_part(replace("RawText", 'STUCK-ECHO:', ''), '|', 2),
--         "RawText"    = NULL
--     WHERE "RawText" LIKE 'STUCK-ECHO:%'
--     RETURNING "RawDtlID"
-- )
-- SELECT count(*)::int AS dipulihkan FROM r;
-- COMMIT;
