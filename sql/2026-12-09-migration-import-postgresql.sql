/* ============================================================================
   MIGRATION: Import Data ke PostgreSQL (helpdeskasd)
   
   Script ini untuk import data yang sudah di-extract dari SQL Server.
   
   CARA PAKAI:
   1. Jalankan extraction script di SQL Server (2026-12-09-migration-extract-sqlserver.sql)
   2. Copy semua output INSERT statements
   3. Paste di DBeaver (koneksi PostgreSQL helpdeskasd)
   4. Jalankan script ini
   
   ATAU:
   - Save output extraction ke file .sql
   - Execute file tersebut di DBeaver
   
   URUTAN IMPORT:
   1. MstParameterCategory
   2. MstLogger
   3. MstSensor
   4. MstSensorParameter
   5. MstKalibrasi
   6. MstKalibrasiParameter
   7. TrnLoggerRawHdr
   8. TrnLoggerRawDtl
   9. TrnLoggerHasil
   10. TrnLoggerStatus
   
   SETELAH IMPORT:
   - Jalankan verification script (2026-12-09-migration-verify.sql)
   - Reset sequences agar ID berikutnya tidak conflict
   
   ============================================================================ */

BEGIN;

-- ============================================================================
-- DISABLE TRIGGERS (untuk performance import besar)
-- ============================================================================
-- ALTER TABLE "TrnLoggerRawDtl" DISABLE TRIGGER ALL;
-- ALTER TABLE "TrnLoggerHasil" DISABLE TRIGGER ALL;
-- ALTER TABLE "TrnLoggerStatus" DISABLE TRIGGER ALL;

-- ============================================================================
-- PASTE INSERT STATEMENTS DI SINI
-- ============================================================================

-- Contoh format:
-- INSERT INTO "MstParameterCategory" ("ParameterCategoryID", "NamaCategory", "Keterangan", "Aktif", "CreatedBy", "CreatedDate") VALUES (1, 'TEMPERATURE', 'Parameter suhu/temperature', TRUE, 'SYSTEM', '2026-12-01 00:00:00+07');
-- INSERT INTO "MstLogger" ("LoggerID", "LoggerCode", "NamaLogger", ...) VALUES (1, 'AWLC-PKB-001', ...);
-- ... dst

-- ============================================================================
-- RESET SEQUENCES (setelah import selesai)
-- ============================================================================

-- Reset sequence untuk semua tabel dengan BIGSERIAL/SERIAL
SELECT setval('"MstParameterCategory_ParameterCategoryID_seq"', COALESCE(MAX("ParameterCategoryID"), 1)) FROM "MstParameterCategory";
SELECT setval('"MstLogger_LoggerID_seq"', COALESCE(MAX("LoggerID"), 1)) FROM "MstLogger";
SELECT setval('"MstSensor_SensorID_seq"', COALESCE(MAX("SensorID"), 1)) FROM "MstSensor";
SELECT setval('"MstSensorParameter_SensorParameterID_seq"', COALESCE(MAX("SensorParameterID"), 1)) FROM "MstSensorParameter";
SELECT setval('"MstKalibrasi_KalibrasiID_seq"', COALESCE(MAX("KalibrasiID"), 1)) FROM "MstKalibrasi";
SELECT setval('"MstKalibrasiParameter_KalibrasiParameterID_seq"', COALESCE(MAX("KalibrasiParameterID"), 1)) FROM "MstKalibrasiParameter";
SELECT setval('"TrnLoggerRawHdr_RawID_seq"', COALESCE(MAX("RawID"), 1)) FROM "TrnLoggerRawHdr";
SELECT setval('"TrnLoggerRawDtl_RawDtlID_seq"', COALESCE(MAX("RawDtlID"), 1)) FROM "TrnLoggerRawDtl";
SELECT setval('"TrnLoggerHasil_HasilID_seq"', COALESCE(MAX("HasilID"), 1)) FROM "TrnLoggerHasil";
SELECT setval('"TrnLoggerStatus_StatusID_seq"', COALESCE(MAX("StatusID"), 1)) FROM "TrnLoggerStatus";

-- ============================================================================
-- ENABLE TRIGGERS KEMBALI
-- ============================================================================
-- ALTER TABLE "TrnLoggerRawDtl" ENABLE TRIGGER ALL;
-- ALTER TABLE "TrnLoggerHasil" ENABLE TRIGGER ALL;
-- ALTER TABLE "TrnLoggerStatus" ENABLE TRIGGER ALL;

-- ============================================================================
-- ANALYZE TABLES (untuk update statistics optimizer)
-- ============================================================================
ANALYZE "MstParameterCategory";
ANALYZE "MstLogger";
ANALYZE "MstSensor";
ANALYZE "MstSensorParameter";
ANALYZE "MstKalibrasi";
ANALYZE "MstKalibrasiParameter";
ANALYZE "TrnLoggerRawHdr";
ANALYZE "TrnLoggerRawDtl";
ANALYZE "TrnLoggerHasil";
ANALYZE "TrnLoggerStatus";

COMMIT;

-- ============================================================================
-- VERIFICATION: Row counts
-- ============================================================================
SELECT 
    'MstParameterCategory' AS table_name, 
    COUNT(*) AS row_count 
FROM "MstParameterCategory"
UNION ALL
SELECT 'MstLogger', COUNT(*) FROM "MstLogger"
UNION ALL
SELECT 'MstSensor', COUNT(*) FROM "MstSensor"
UNION ALL
SELECT 'MstSensorParameter', COUNT(*) FROM "MstSensorParameter"
UNION ALL
SELECT 'MstKalibrasi', COUNT(*) FROM "MstKalibrasi"
UNION ALL
SELECT 'MstKalibrasiParameter', COUNT(*) FROM "MstKalibrasiParameter"
UNION ALL
SELECT 'TrnLoggerRawHdr', COUNT(*) FROM "TrnLoggerRawHdr"
UNION ALL
SELECT 'TrnLoggerRawDtl', COUNT(*) FROM "TrnLoggerRawDtl"
UNION ALL
SELECT 'TrnLoggerHasil', COUNT(*) FROM "TrnLoggerHasil"
UNION ALL
SELECT 'TrnLoggerStatus', COUNT(*) FROM "TrnLoggerStatus"
ORDER BY table_name;

-- ============================================================================
-- VERIFICATION: Sample data
-- ============================================================================

-- Cek logger
SELECT "LoggerID", "LoggerCode", "NamaLogger", "Aktif" 
FROM "MstLogger" 
ORDER BY "LoggerID" 
LIMIT 10;

-- Cek sensors untuk AWLC-PKB-001
SELECT S."SensorID", S."SensorCode", S."NamaSensor", SP."ParameterCode", SP."NamaParameter"
FROM "MstSensor" S
INNER JOIN "MstSensorParameter" SP ON SP."SensorID" = S."SensorID"
INNER JOIN "MstLogger" L ON L."LoggerID" = S."LoggerID"
WHERE L."LoggerCode" = 'AWLC-PKB-001'
ORDER BY S."SensorID", SP."ParameterCode";

-- Cek raw data terbaru
SELECT "RawID", "LoggerID", "TanggalSensor", "ReceivedAt", "Ket"
FROM "TrnLoggerRawHdr"
ORDER BY "TanggalSensor" DESC
LIMIT 10;

-- Cek calibration view
SELECT "LoggerCode", "ParameterCode", "TanggalSensor", "RawValue", "NilaiKalibrasi", "StatusKalibrasi"
FROM "vw_WadLoggerKalibrasi"
WHERE "TanggalSensor" >= now() - INTERVAL '7 days'
ORDER BY "TanggalSensor" DESC
LIMIT 20;

PRINT '============================================';
PRINT 'IMPORT SELESAI';
PRINT '============================================';
PRINT 'Jalankan verification script:';
PRINT 'sql/2026-12-09-migration-verify.sql';
PRINT '============================================';
