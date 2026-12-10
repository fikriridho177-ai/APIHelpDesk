/* ============================================================================
   MIGRATION: Extract Data dari SQL Server (MyKTTATest)
   
   Script ini menghasilkan INSERT statements untuk semua data di MyKTTATest.
   Jalankan di SQL Server Management Studio (SSMS) atau DBeaver (koneksi MyKTTATest).
   
   HASIL: Copy semua output INSERT statements, lalu jalankan di PostgreSQL.
   
   URUTAN EKSEKUSI:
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
   
   CATATAN:
   - Script ini menggunakan FOR XML PATH untuk generate INSERT statements
   - Untuk data besar (TrnLoggerRaw*), mungkin perlu di-batch per tanggal
   - Identity columns akan di-preserve (ID sama dengan SQL Server)
   
   ============================================================================ */

SET NOCOUNT ON;

-- ============================================================================
-- 1. MstParameterCategory
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- 1. MstParameterCategory';
PRINT '-- ============================================';

SELECT 
    'INSERT INTO "MstParameterCategory" ("ParameterCategoryID", "NamaCategory", "Keterangan", "Aktif", "CreatedBy", "CreatedDate") VALUES (' +
    CAST(ParameterCategoryID AS VARCHAR) + ', ' +
    '''' + REPLACE(NamaCategory, '''', '''''') + ''', ' +
    CASE WHEN Keterangan IS NULL THEN 'NULL' ELSE '''' + REPLACE(Keterangan, '''', '''''') + '''' END + ', ' +
    CASE WHEN Aktif = 1 THEN 'TRUE' ELSE 'FALSE' END + ', ' +
    CASE WHEN CreatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(CreatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), CreatedDate, 126) + '''' END +
    ');' AS insert_statement
FROM dbo.MstParameterCategory
ORDER BY ParameterCategoryID;

-- ============================================================================
-- 2. MstLogger
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- 2. MstLogger';
PRINT '-- ============================================';

SELECT 
    'INSERT INTO "MstLogger" ("LoggerID", "LoggerCode", "NamaLogger", "SourceType", "Lokasi", "Latitude", "Longitude", "Controller", "Communication", "MQTTTopic", "IntervalMenit", "Aktif", "CreatedBy", "CreatedDate", "UpdatedBy", "UpdatedDate") VALUES (' +
    CAST(LoggerID AS VARCHAR) + ', ' +
    '''' + REPLACE(LoggerCode, '''', '''''') + ''', ' +
    CASE WHEN NamaLogger IS NULL THEN 'NULL' ELSE '''' + REPLACE(NamaLogger, '''', '''''') + '''' END + ', ' +
    CASE WHEN SourceType IS NULL THEN 'NULL' ELSE '''' + REPLACE(SourceType, '''', '''''') + '''' END + ', ' +
    CASE WHEN Lokasi IS NULL THEN 'NULL' ELSE '''' + REPLACE(Lokasi, '''', '''''') + '''' END + ', ' +
    CASE WHEN Latitude IS NULL THEN 'NULL' ELSE CAST(Latitude AS VARCHAR) END + ', ' +
    CASE WHEN Longitude IS NULL THEN 'NULL' ELSE CAST(Longitude AS VARCHAR) END + ', ' +
    CASE WHEN Controller IS NULL THEN 'NULL' ELSE '''' + REPLACE(Controller, '''', '''''') + '''' END + ', ' +
    CASE WHEN Communication IS NULL THEN 'NULL' ELSE '''' + REPLACE(Communication, '''', '''''') + '''' END + ', ' +
    CASE WHEN MQTTTopic IS NULL THEN 'NULL' ELSE '''' + REPLACE(MQTTTopic, '''', '''''') + '''' END + ', ' +
    CASE WHEN IntervalMenit IS NULL THEN 'NULL' ELSE CAST(IntervalMenit AS VARCHAR) END + ', ' +
    CASE WHEN Aktif = 1 THEN 'TRUE' ELSE 'FALSE' END + ', ' +
    CASE WHEN CreatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(CreatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), CreatedDate, 126) + '''' END + ', ' +
    CASE WHEN UpdatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(UpdatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN UpdatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), UpdatedDate, 126) + '''' END +
    ');' AS insert_statement
FROM dbo.MstLogger
ORDER BY LoggerID;

-- ============================================================================
-- 3. MstSensor
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- 3. MstSensor';
PRINT '-- ============================================';

SELECT 
    'INSERT INTO "MstSensor" ("SensorID", "LoggerID", "SensorCode", "NamaSensor", "Merk", "Model", "Interface", "Aktif", "TanggalPasang", "Keterangan", "CreatedBy", "CreatedDate", "UpdatedBy", "UpdatedDate") VALUES (' +
    CAST(SensorID AS VARCHAR) + ', ' +
    CAST(LoggerID AS VARCHAR) + ', ' +
    '''' + REPLACE(SensorCode, '''', '''''') + ''', ' +
    CASE WHEN NamaSensor IS NULL THEN 'NULL' ELSE '''' + REPLACE(NamaSensor, '''', '''''') + '''' END + ', ' +
    CASE WHEN Merk IS NULL THEN 'NULL' ELSE '''' + REPLACE(Merk, '''', '''''') + '''' END + ', ' +
    CASE WHEN Model IS NULL THEN 'NULL' ELSE '''' + REPLACE(Model, '''', '''''') + '''' END + ', ' +
    CASE WHEN Interface IS NULL THEN 'NULL' ELSE '''' + REPLACE(Interface, '''', '''''') + '''' END + ', ' +
    CASE WHEN Aktif = 1 THEN 'TRUE' ELSE 'FALSE' END + ', ' +
    CASE WHEN TanggalPasang IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(10), TanggalPasang, 126) + '''' END + ', ' +
    CASE WHEN Keterangan IS NULL THEN 'NULL' ELSE '''' + REPLACE(Keterangan, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(CreatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), CreatedDate, 126) + '''' END + ', ' +
    CASE WHEN UpdatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(UpdatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN UpdatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), UpdatedDate, 126) + '''' END +
    ');' AS insert_statement
FROM dbo.MstSensor
ORDER BY SensorID;

-- ============================================================================
-- 4. MstSensorParameter
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- 4. MstSensorParameter';
PRINT '-- ============================================';

SELECT 
    'INSERT INTO "MstSensorParameter" ("SensorParameterID", "SensorID", "ParameterCode", "NamaParameter", "JenisParameter", "RawUnit", "OutputUnit", "Aktif", "ParameterCategoryID", "CreatedBy", "CreatedDate", "UpdatedBy", "UpdatedDate") VALUES (' +
    CAST(SensorParameterID AS VARCHAR) + ', ' +
    CAST(SensorID AS VARCHAR) + ', ' +
    '''' + REPLACE(ParameterCode, '''', '''''') + ''', ' +
    CASE WHEN NamaParameter IS NULL THEN 'NULL' ELSE '''' + REPLACE(NamaParameter, '''', '''''') + '''' END + ', ' +
    CASE WHEN JenisParameter IS NULL THEN 'NULL' ELSE '''' + REPLACE(JenisParameter, '''', '''''') + '''' END + ', ' +
    CASE WHEN RawUnit IS NULL THEN 'NULL' ELSE '''' + REPLACE(RawUnit, '''', '''''') + '''' END + ', ' +
    CASE WHEN OutputUnit IS NULL THEN 'NULL' ELSE '''' + REPLACE(OutputUnit, '''', '''''') + '''' END + ', ' +
    CASE WHEN Aktif = 1 THEN 'TRUE' ELSE 'FALSE' END + ', ' +
    CASE WHEN ParameterCategoryID IS NULL THEN 'NULL' ELSE CAST(ParameterCategoryID AS VARCHAR) END + ', ' +
    CASE WHEN CreatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(CreatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), CreatedDate, 126) + '''' END + ', ' +
    CASE WHEN UpdatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(UpdatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN UpdatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), UpdatedDate, 126) + '''' END +
    ');' AS insert_statement
FROM dbo.MstSensorParameter
ORDER BY SensorParameterID;

-- ============================================================================
-- 5. MstKalibrasi
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- 5. MstKalibrasi';
PRINT '-- ============================================';

SELECT 
    'INSERT INTO "MstKalibrasi" ("KalibrasiID", "SensorParameterID", "Versi", "TipeKalibrasi", "BerlakuMulai", "BerlakuSampai", "Aktif", "Keterangan", "CreatedBy", "CreatedDate", "UpdatedBy", "UpdatedDate") VALUES (' +
    CAST(KalibrasiID AS VARCHAR) + ', ' +
    CAST(SensorParameterID AS VARCHAR) + ', ' +
    CAST(Versi AS VARCHAR) + ', ' +
    CASE WHEN TipeKalibrasi IS NULL THEN 'NULL' ELSE '''' + REPLACE(TipeKalibrasi, '''', '''''') + '''' END + ', ' +
    '''' + CONVERT(VARCHAR(30), BerlakuMulai, 126) + ''', ' +
    CASE WHEN BerlakuSampai IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), BerlakuSampai, 126) + '''' END + ', ' +
    CASE WHEN Aktif = 1 THEN 'TRUE' ELSE 'FALSE' END + ', ' +
    CASE WHEN Keterangan IS NULL THEN 'NULL' ELSE '''' + REPLACE(Keterangan, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(CreatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), CreatedDate, 126) + '''' END + ', ' +
    CASE WHEN UpdatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(UpdatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN UpdatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), UpdatedDate, 126) + '''' END +
    ');' AS insert_statement
FROM dbo.MstKalibrasi
ORDER BY KalibrasiID;

-- ============================================================================
-- 6. MstKalibrasiParameter
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- 6. MstKalibrasiParameter';
PRINT '-- ============================================';

SELECT 
    'INSERT INTO "MstKalibrasiParameter" ("KalibrasiParameterID", "KalibrasiID", "NamaParameter", "NilaiParameter", "Satuan", "Keterangan", "CreatedBy", "CreatedDate") VALUES (' +
    CAST(KalibrasiParameterID AS VARCHAR) + ', ' +
    CAST(KalibrasiID AS VARCHAR) + ', ' +
    '''' + REPLACE(NamaParameter, '''', '''''') + ''', ' +
    CAST(NilaiParameter AS VARCHAR) + ', ' +
    CASE WHEN Satuan IS NULL THEN 'NULL' ELSE '''' + REPLACE(Satuan, '''', '''''') + '''' END + ', ' +
    CASE WHEN Keterangan IS NULL THEN 'NULL' ELSE '''' + REPLACE(Keterangan, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(CreatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), CreatedDate, 126) + '''' END +
    ');' AS insert_statement
FROM dbo.MstKalibrasiParameter
ORDER BY KalibrasiParameterID;

-- ============================================================================
-- 7. TrnLoggerRawHdr (DATA BESAR - mungkin perlu di-batch)
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- 7. TrnLoggerRawHdr';
PRINT '-- ============================================';

-- Untuk data besar, export per bulan atau per tahun
-- Contoh: export 30 hari terakhir
SELECT 
    'INSERT INTO "TrnLoggerRawHdr" ("RawID", "LoggerID", "TanggalSensor", "ReceivedAt", "Ket", "PayloadRaw", "PayloadJson", "CreatedBy", "CreatedDate") VALUES (' +
    CAST(RawID AS VARCHAR) + ', ' +
    CAST(LoggerID AS VARCHAR) + ', ' +
    '''' + CONVERT(VARCHAR(30), TanggalSensor, 126) + ''', ' +
    '''' + CONVERT(VARCHAR(30), ReceivedAt, 126) + ''', ' +
    CASE WHEN Ket IS NULL THEN 'NULL' ELSE '''' + REPLACE(Ket, '''', '''''') + '''' END + ', ' +
    CASE WHEN PayloadRaw IS NULL THEN 'NULL' ELSE '''' + REPLACE(CAST(PayloadRaw AS VARCHAR(MAX)), '''', '''''') + '''' END + ', ' +
    CASE WHEN PayloadJson IS NULL THEN 'NULL' ELSE '''' + REPLACE(CAST(PayloadJson AS VARCHAR(MAX)), '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(CreatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), CreatedDate, 126) + '''' END +
    ');' AS insert_statement
FROM dbo.TrnLoggerRawHdr
WHERE TanggalSensor >= DATEADD(DAY, -30, GETDATE())  -- Ubah sesuai kebutuhan
ORDER BY RawID;

-- Jika perlu export SEMUA data (hati-hati, bisa sangat besar):
-- SELECT ... FROM dbo.TrnLoggerRawHdr ORDER BY RawID;

-- ============================================================================
-- 8. TrnLoggerRawDtl (DATA BESAR - mungkin perlu di-batch)
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- 8. TrnLoggerRawDtl';
PRINT '-- ============================================';

SELECT 
    'INSERT INTO "TrnLoggerRawDtl" ("RawDtlID", "RawID", "SensorParameterID", "RawValue", "RawText", "StatusData", "CreatedBy", "CreatedDate") VALUES (' +
    CAST(RawDtlID AS VARCHAR) + ', ' +
    CAST(RawID AS VARCHAR) + ', ' +
    CAST(SensorParameterID AS VARCHAR) + ', ' +
    CASE WHEN RawValue IS NULL THEN 'NULL' ELSE CAST(RawValue AS VARCHAR) END + ', ' +
    CASE WHEN RawText IS NULL THEN 'NULL' ELSE '''' + REPLACE(RawText, '''', '''''') + '''' END + ', ' +
    CASE WHEN StatusData IS NULL THEN 'NULL' ELSE '''' + REPLACE(StatusData, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(CreatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), CreatedDate, 126) + '''' END +
    ');' AS insert_statement
FROM dbo.TrnLoggerRawDtl
WHERE RawID IN (
    SELECT RawID FROM dbo.TrnLoggerRawHdr 
    WHERE TanggalSensor >= DATEADD(DAY, -30, GETDATE())  -- Harus match dengan batch TrnLoggerRawHdr
)
ORDER BY RawDtlID;

-- ============================================================================
-- 9. TrnLoggerHasil (DATA BESAR - mungkin perlu di-batch)
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- 9. TrnLoggerHasil';
PRINT '-- ============================================';

SELECT 
    'INSERT INTO "TrnLoggerHasil" ("HasilID", "RawDtlID", "KalibrasiID", "NilaiHasil", "Satuan", "VersiProses", "IsCurrent", "StatusHasil", "ProcessedAt", "CreatedBy", "CreatedDate") VALUES (' +
    CAST(HasilID AS VARCHAR) + ', ' +
    CAST(RawDtlID AS VARCHAR) + ', ' +
    CASE WHEN KalibrasiID IS NULL THEN 'NULL' ELSE CAST(KalibrasiID AS VARCHAR) END + ', ' +
    CASE WHEN NilaiHasil IS NULL THEN 'NULL' ELSE CAST(NilaiHasil AS VARCHAR) END + ', ' +
    CASE WHEN Satuan IS NULL THEN 'NULL' ELSE '''' + REPLACE(Satuan, '''', '''''') + '''' END + ', ' +
    CAST(VersiProses AS VARCHAR) + ', ' +
    CASE WHEN IsCurrent = 1 THEN 'TRUE' ELSE 'FALSE' END + ', ' +
    CASE WHEN StatusHasil IS NULL THEN 'NULL' ELSE '''' + REPLACE(StatusHasil, '''', '''''') + '''' END + ', ' +
    CASE WHEN ProcessedAt IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), ProcessedAt, 126) + '''' END + ', ' +
    CASE WHEN CreatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(CreatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), CreatedDate, 126) + '''' END +
    ');' AS insert_statement
FROM dbo.TrnLoggerHasil
WHERE RawDtlID IN (
    SELECT RawDtlID FROM dbo.TrnLoggerRawDtl
    WHERE RawID IN (
        SELECT RawID FROM dbo.TrnLoggerRawHdr 
        WHERE TanggalSensor >= DATEADD(DAY, -30, GETDATE())
    )
)
ORDER BY HasilID;

-- ============================================================================
-- 10. TrnLoggerStatus (DATA BESAR - mungkin perlu di-batch)
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- 10. TrnLoggerStatus';
PRINT '-- ============================================';

SELECT 
    'INSERT INTO "TrnLoggerStatus" ("StatusID", "LoggerID", "Tanggal", "RSSI", "WiFiConnected", "MQTTConnected", "UptimeSec", "FreeHeap", "Ket", "CreatedBy", "CreatedDate") VALUES (' +
    CAST(StatusID AS VARCHAR) + ', ' +
    CAST(LoggerID AS VARCHAR) + ', ' +
    '''' + CONVERT(VARCHAR(30), Tanggal, 126) + ''', ' +
    CASE WHEN RSSI IS NULL THEN 'NULL' ELSE CAST(RSSI AS VARCHAR) END + ', ' +
    CASE WHEN WiFiConnected IS NULL THEN 'NULL' ELSE CASE WHEN WiFiConnected = 1 THEN 'TRUE' ELSE 'FALSE' END END + ', ' +
    CASE WHEN MQTTConnected IS NULL THEN 'NULL' ELSE CASE WHEN MQTTConnected = 1 THEN 'TRUE' ELSE 'FALSE' END END + ', ' +
    CASE WHEN UptimeSec IS NULL THEN 'NULL' ELSE CAST(UptimeSec AS VARCHAR) END + ', ' +
    CASE WHEN FreeHeap IS NULL THEN 'NULL' ELSE CAST(FreeHeap AS VARCHAR) END + ', ' +
    CASE WHEN Ket IS NULL THEN 'NULL' ELSE '''' + REPLACE(Ket, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedBy IS NULL THEN 'NULL' ELSE '''' + REPLACE(CreatedBy, '''', '''''') + '''' END + ', ' +
    CASE WHEN CreatedDate IS NULL THEN 'NULL' ELSE '''' + CONVERT(VARCHAR(30), CreatedDate, 126) + '''' END +
    ');' AS insert_statement
FROM dbo.TrnLoggerStatus
WHERE Tanggal >= DATEADD(DAY, -30, GETDATE())  -- Ubah sesuai kebutuhan
ORDER BY StatusID;

-- ============================================================================
-- SUMMARY: Row counts untuk verification
-- ============================================================================
PRINT '-- ============================================';
PRINT '-- SUMMARY: Row Counts';
PRINT '-- ============================================';

SELECT 'MstParameterCategory' AS table_name, COUNT(*) AS row_count FROM dbo.MstParameterCategory
UNION ALL
SELECT 'MstLogger', COUNT(*) FROM dbo.MstLogger
UNION ALL
SELECT 'MstSensor', COUNT(*) FROM dbo.MstSensor
UNION ALL
SELECT 'MstSensorParameter', COUNT(*) FROM dbo.MstSensorParameter
UNION ALL
SELECT 'MstKalibrasi', COUNT(*) FROM dbo.MstKalibrasi
UNION ALL
SELECT 'MstKalibrasiParameter', COUNT(*) FROM dbo.MstKalibrasiParameter
UNION ALL
SELECT 'TrnLoggerRawHdr', COUNT(*) FROM dbo.TrnLoggerRawHdr
UNION ALL
SELECT 'TrnLoggerRawDtl', COUNT(*) FROM dbo.TrnLoggerRawDtl
UNION ALL
SELECT 'TrnLoggerHasil', COUNT(*) FROM dbo.TrnLoggerHasil
UNION ALL
SELECT 'TrnLoggerStatus', COUNT(*) FROM dbo.TrnLoggerStatus
ORDER BY table_name;

PRINT '';
PRINT '============================================';
PRINT 'EXTRACTION SELESAI';
PRINT '============================================';
PRINT 'Copy semua output INSERT statements di atas.';
PRINT 'Lalu jalankan di PostgreSQL (helpdeskasd).';
PRINT '';
PRINT 'CATATAN: Untuk data TrnLoggerRaw* yang besar,';
PRINT 'pertimbangkan untuk export per bulan/tahun';
PRINT 'dan import secara batch.';
PRINT '============================================';
