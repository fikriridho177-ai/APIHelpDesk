/* ============================================================================
   MIGRATION: Verification Script
   
   Script ini untuk memverifikasi bahwa migrasi data dari SQL Server ke 
   PostgreSQL berhasil dengan benar.
   
   Jalankan di PostgreSQL (helpdeskasd) SETELAH import selesai.
   
   CHECKLIST VERIFIKASI:
   1. Row counts match dengan SQL Server
   2. Sample data correct
   3. Foreign keys intact
   4. Views working
   5. Calibration computation correct
   6. Indexes working
   
   ============================================================================ */

-- ============================================================================
-- 1. ROW COUNTS COMPARISON
-- ============================================================================
PRINT '============================================';
PRINT '1. ROW COUNTS';
PRINT '============================================';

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

-- Bandingkan dengan row counts dari SQL Server (dari extraction script)

-- ============================================================================
-- 2. MASTER DATA VERIFICATION
-- ============================================================================
PRINT '============================================';
PRINT '2. MASTER DATA VERIFICATION';
PRINT '============================================';

-- Cek loggers
SELECT "LoggerID", "LoggerCode", "NamaLogger", "SourceType", "Aktif"
FROM "MstLogger"
ORDER BY "LoggerID";

-- Cek sensors per logger
SELECT 
    L."LoggerCode",
    S."SensorCode",
    S."NamaSensor",
    COUNT(SP."SensorParameterID") AS jumlah_parameter
FROM "MstLogger" L
LEFT JOIN "MstSensor" S ON S."LoggerID" = L."LoggerID"
LEFT JOIN "MstSensorParameter" SP ON SP."SensorID" = S."SensorID"
GROUP BY L."LoggerCode", S."SensorCode", S."NamaSensor"
ORDER BY L."LoggerCode", S."SensorCode";

-- Cek parameter categories
SELECT "ParameterCategoryID", "NamaCategory", "Aktif"
FROM "MstParameterCategory"
ORDER BY "ParameterCategoryID";

-- ============================================================================
-- 3. CALIBRATION DATA VERIFICATION
-- ============================================================================
PRINT '============================================';
PRINT '3. CALIBRATION DATA VERIFICATION';
PRINT '============================================';

-- Cek kalibrasi untuk TEMPERATURE dan HUMIDITY
SELECT 
    L."LoggerCode",
    SP."ParameterCode",
    K."KalibrasiID",
    K."Versi",
    K."BerlakuMulai",
    K."BerlakuSampai",
    KP."NamaParameter",
    KP."NilaiParameter"
FROM "MstKalibrasi" K
INNER JOIN "MstSensorParameter" SP ON SP."SensorParameterID" = K."SensorParameterID"
INNER JOIN "MstSensor" S ON S."SensorID" = SP."SensorID"
INNER JOIN "MstLogger" L ON L."LoggerID" = S."LoggerID"
LEFT JOIN "MstKalibrasiParameter" KP ON KP."KalibrasiID" = K."KalibrasiID"
WHERE UPPER(SP."ParameterCode") IN ('TEMPERATURE', 'HUMIDITY')
  AND L."LoggerCode" = 'AWLC-PKB-001'
ORDER BY L."LoggerCode", SP."ParameterCode", K."KalibrasiID", KP."NamaParameter";

-- ============================================================================
-- 4. TRANSACTION DATA VERIFICATION
-- ============================================================================
PRINT '============================================';
PRINT '4. TRANSACTION DATA VERIFICATION';
PRINT '============================================';

-- Cek raw data terbaru per logger
SELECT 
    L."LoggerCode",
    COUNT(DISTINCT H."RawID") AS jumlah_header,
    COUNT(D."RawDtlID") AS jumlah_detail,
    MIN(H."TanggalSensor") AS tanggal_terlama,
    MAX(H."TanggalSensor") AS tanggal_terbaru
FROM "MstLogger" L
LEFT JOIN "TrnLoggerRawHdr" H ON H."LoggerID" = L."LoggerID"
LEFT JOIN "TrnLoggerRawDtl" D ON D."RawID" = H."RawID"
GROUP BY L."LoggerCode"
ORDER BY L."LoggerCode";

-- Cek sample raw data dengan detail
SELECT 
    H."RawID",
    L."LoggerCode",
    H."TanggalSensor",
    SP."ParameterCode",
    D."RawValue",
    D."StatusData"
FROM "TrnLoggerRawHdr" H
INNER JOIN "MstLogger" L ON L."LoggerID" = H."LoggerID"
INNER JOIN "TrnLoggerRawDtl" D ON D."RawID" = H."RawID"
INNER JOIN "MstSensorParameter" SP ON SP."SensorParameterID" = D."SensorParameterID"
WHERE L."LoggerCode" = 'AWLC-PKB-001'
  AND H."TanggalSensor" >= now() - INTERVAL '7 days'
ORDER BY H."TanggalSensor" DESC, SP."ParameterCode"
LIMIT 50;

-- ============================================================================
-- 5. VIEW VERIFICATION
-- ============================================================================
PRINT '============================================';
PRINT '5. VIEW VERIFICATION';
PRINT '============================================';

-- Cek vw_WadLoggerKalibrasi
SELECT 
    "LoggerCode",
    "ParameterCode",
    "TanggalSensor",
    "RawValue",
    "ScaleValue",
    "OffsetValue",
    "NilaiKalibrasi",
    "StatusKalibrasi"
FROM "vw_WadLoggerKalibrasi"
WHERE "LoggerCode" = 'AWLC-PKB-001'
  AND "TanggalSensor" >= now() - INTERVAL '7 days'
  AND UPPER("ParameterCode") IN ('TEMPERATURE', 'HUMIDITY')
ORDER BY "TanggalSensor" DESC, "ParameterCode"
LIMIT 50;

-- Cek calibrated values untuk RSUP-AWS-01
SELECT 
    "LoggerCode",
    "ParameterCode",
    COUNT(*) AS jumlah_data,
    AVG("NilaiKalibrasi") AS rata_rata,
    MIN("NilaiKalibrasi") AS minimum,
    MAX("NilaiKalibrasi") AS maximum
FROM "vw_WadLoggerKalibrasi"
WHERE "LoggerCode" = 'RSUP-AWS-01'
  AND "TanggalSensor" >= now() - INTERVAL '7 days'
GROUP BY "LoggerCode", "ParameterCode"
ORDER BY "LoggerCode", "ParameterCode";

-- ============================================================================
-- 6. FOREIGN KEY INTEGRITY
-- ============================================================================
PRINT '============================================';
PRINT '6. FOREIGN KEY INTEGRITY';
PRINT '============================================';

-- Cek orphaned records (seharusnya 0 semua)
SELECT 'TrnLoggerRawHdr -> MstLogger' AS relationship,
       COUNT(*) AS orphaned_count
FROM "TrnLoggerRawHdr" H
LEFT JOIN "MstLogger" L ON L."LoggerID" = H."LoggerID"
WHERE L."LoggerID" IS NULL

UNION ALL

SELECT 'TrnLoggerRawDtl -> TrnLoggerRawHdr',
       COUNT(*)
FROM "TrnLoggerRawDtl" D
LEFT JOIN "TrnLoggerRawHdr" H ON H."RawID" = D."RawID"
WHERE H."RawID" IS NULL

UNION ALL

SELECT 'TrnLoggerRawDtl -> MstSensorParameter',
       COUNT(*)
FROM "TrnLoggerRawDtl" D
LEFT JOIN "MstSensorParameter" SP ON SP."SensorParameterID" = D."SensorParameterID"
WHERE SP."SensorParameterID" IS NULL

UNION ALL

SELECT 'MstSensor -> MstLogger',
       COUNT(*)
FROM "MstSensor" S
LEFT JOIN "MstLogger" L ON L."LoggerID" = S."LoggerID"
WHERE L."LoggerID" IS NULL

UNION ALL

SELECT 'MstSensorParameter -> MstSensor',
       COUNT(*)
FROM "MstSensorParameter" SP
LEFT JOIN "MstSensor" S ON S."SensorID" = SP."SensorID"
WHERE S."SensorID" IS NULL;

-- ============================================================================
-- 7. SEQUENCE VERIFICATION
-- ============================================================================
PRINT '============================================';
PRINT '7. SEQUENCE VERIFICATION';
PRINT '============================================';

-- Cek apakah sequences sudah di-reset dengan benar
SELECT 
    'MstLogger' AS table_name,
    last_value AS current_sequence_value,
    (SELECT MAX("LoggerID") FROM "MstLogger") AS max_id_in_table,
    CASE 
        WHEN last_value >= (SELECT MAX("LoggerID") FROM "MstLogger") 
        THEN 'OK' 
        ELSE 'NEEDS RESET' 
    END AS status
FROM "MstLogger_LoggerID_seq"

UNION ALL

SELECT 
    'TrnLoggerRawHdr',
    last_value,
    (SELECT MAX("RawID") FROM "TrnLoggerRawHdr"),
    CASE 
        WHEN last_value >= (SELECT MAX("RawID") FROM "TrnLoggerRawHdr") 
        THEN 'OK' 
        ELSE 'NEEDS RESET' 
    END
FROM "TrnLoggerRawHdr_RawID_seq"

UNION ALL

SELECT 
    'TrnLoggerRawDtl',
    last_value,
    (SELECT MAX("RawDtlID") FROM "TrnLoggerRawDtl"),
    CASE 
        WHEN last_value >= (SELECT MAX("RawDtlID") FROM "TrnLoggerRawDtl") 
        THEN 'OK' 
        ELSE 'NEEDS RESET' 
    END
FROM "TrnLoggerRawDtl_RawDtlID_seq";

-- ============================================================================
-- 8. PERFORMANCE CHECK
-- ============================================================================
PRINT '============================================';
PRINT '8. PERFORMANCE CHECK';
PRINT '============================================';

-- Cek index usage
SELECT 
    schemaname,
    tablename,
    indexname,
    idx_scan AS index_scans,
    idx_tup_read AS tuples_read,
    idx_tup_fetch AS tuples_fetched
FROM pg_stat_user_indexes
WHERE tablename IN (
    'MstLogger',
    'MstSensor',
    'MstSensorParameter',
    'TrnLoggerRawHdr',
    'TrnLoggerRawDtl'
)
ORDER BY tablename, indexname;

-- Test query performance
EXPLAIN ANALYZE
SELECT 
    "LoggerCode",
    "ParameterCode",
    "TanggalSensor",
    "NilaiKalibrasi"
FROM "vw_WadLoggerKalibrasi"
WHERE "LoggerCode" = 'AWLC-PKB-001'
  AND "TanggalSensor" >= now() - INTERVAL '7 days'
ORDER BY "TanggalSensor" DESC
LIMIT 100;

-- ============================================================================
-- 9. DATA CONSISTENCY CHECK
-- ============================================================================
PRINT '============================================';
PRINT '9. DATA CONSISTENCY CHECK';
PRINT '============================================';

-- Cek apakah ada raw data tanpa detail
SELECT 
    H."RawID",
    L."LoggerCode",
    H."TanggalSensor",
    COUNT(D."RawDtlID") AS jumlah_detail
FROM "TrnLoggerRawHdr" H
INNER JOIN "MstLogger" L ON L."LoggerID" = H."LoggerID"
LEFT JOIN "TrnLoggerRawDtl" D ON D."RawID" = H."RawID"
GROUP BY H."RawID", L."LoggerCode", H."TanggalSensor"
HAVING COUNT(D."RawDtlID") = 0
ORDER BY H."TanggalSensor" DESC
LIMIT 10;

-- Cek apakah ada detail tanpa hasil kalibrasi
SELECT 
    D."RawDtlID",
    SP."ParameterCode",
    D."RawValue",
    COUNT(H."HasilID") AS jumlah_hasil
FROM "TrnLoggerRawDtl" D
INNER JOIN "MstSensorParameter" SP ON SP."SensorParameterID" = D."SensorParameterID"
LEFT JOIN "TrnLoggerHasil" H ON H."RawDtlID" = D."RawDtlID"
WHERE D."RawValue" IS NOT NULL
GROUP BY D."RawDtlID", SP."ParameterCode", D."RawValue"
HAVING COUNT(H."HasilID") = 0
ORDER BY D."RawDtlID" DESC
LIMIT 10;

-- ============================================================================
-- SUMMARY
-- ============================================================================
PRINT '============================================';
PRINT 'VERIFICATION SELESAI';
PRINT '============================================';
PRINT '';
PRINT 'CHECKLIST:';
PRINT '[ ] Row counts match dengan SQL Server';
PRINT '[ ] Sample data correct';
PRINT '[ ] Foreign keys intact (orphaned = 0)';
PRINT '[ ] Views working';
PRINT '[ ] Calibration computation correct';
PRINT '[ ] Sequences reset correctly';
PRINT '[ ] Performance acceptable';
PRINT '[ ] Data consistency OK';
PRINT '';
PRINT 'Jika semua checklist terpenuhi,';
PRINT 'migrasi data BERHASIL!';
PRINT '============================================';
