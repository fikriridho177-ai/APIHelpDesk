/* ============================================================================
   Fix: Tambah Parameter TEMPERATURE & HUMIDITY + Kalibrasi Otomatis
   Target: MyKTTATest (SQL Server)
   
   Script ini:
   1. Tambah sensor TEMPERATURE dan HUMIDITY untuk semua logger aktif
   2. Tambah parameter ke MstSensorParameter (jika belum ada)
   3. Buat kalibrasi bulanan otomatis (SCALE=1, OFFSET=0)
   
   CATATAN: Jalankan sebagai DBA. Script idempotent (aman dijalankan ulang).
   ============================================================================ */

BEGIN TRANSACTION;

-- 1. Tambah Sensor TEMPERATURE dan HUMIDITY untuk logger yang belum punya
--    Struktur: MstSensor (SensorID, LoggerID, SensorCode, NamaSensor, Aktif)
INSERT INTO dbo.MstSensor (LoggerID, SensorCode, NamaSensor, Aktif, CreatedBy, CreatedDate)
SELECT 
    L.LoggerID,
    'TEMP_' + L.LoggerCode AS SensorCode,
    'Temperature Sensor' AS NamaSensor,
    1 AS Aktif,
    'SYSTEM' AS CreatedBy,
    SYSUTCDATETIME() AS CreatedDate
FROM dbo.MstLogger L
WHERE L.Aktif = 1
  AND NOT EXISTS (
      SELECT 1 FROM dbo.MstSensor S 
      WHERE S.LoggerID = L.LoggerID 
        AND UPPER(S.SensorCode) LIKE '%TEMP%'
  );

INSERT INTO dbo.MstSensor (LoggerID, SensorCode, NamaSensor, Aktif, CreatedBy, CreatedDate)
SELECT 
    L.LoggerID,
    'HUM_' + L.LoggerCode AS SensorCode,
    'Humidity Sensor' AS NamaSensor,
    1 AS Aktif,
    'SYSTEM' AS CreatedBy,
    SYSUTCDATETIME() AS CreatedDate
FROM dbo.MstLogger L
WHERE L.Aktif = 1
  AND NOT EXISTS (
      SELECT 1 FROM dbo.MstSensor S 
      WHERE S.LoggerID = L.LoggerID 
        AND UPPER(S.SensorCode) LIKE '%HUM%'
  );

-- 2. Tambah Parameter TEMPERATURE dan HUMIDITY ke MstSensorParameter
--    Struktur: MstSensorParameter (SensorParameterID, SensorID, ParameterCode, NamaParameter, 
--              JenisParameter, RawUnit, OutputUnit, Aktif)
INSERT INTO dbo.MstSensorParameter (SensorID, ParameterCode, NamaParameter, JenisParameter, RawUnit, OutputUnit, Aktif, CreatedBy, CreatedDate)
SELECT 
    S.SensorID,
    'TEMPERATURE' AS ParameterCode,
    'Temperature' AS NamaParameter,
    'ANALOG' AS JenisParameter,
    'raw' AS RawUnit,
    '°C' AS OutputUnit,
    1 AS Aktif,
    'SYSTEM' AS CreatedBy,
    SYSUTCDATETIME() AS CreatedDate
FROM dbo.MstSensor S
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
WHERE S.Aktif = 1 
  AND L.Aktif = 1
  AND UPPER(S.SensorCode) LIKE '%TEMP%'
  AND NOT EXISTS (
      SELECT 1 FROM dbo.MstSensorParameter P 
      WHERE P.SensorID = S.SensorID 
        AND UPPER(P.ParameterCode) = 'TEMPERATURE'
  );

INSERT INTO dbo.MstSensorParameter (SensorID, ParameterCode, NamaParameter, JenisParameter, RawUnit, OutputUnit, Aktif, CreatedBy, CreatedDate)
SELECT 
    S.SensorID,
    'HUMIDITY' AS ParameterCode,
    'Relative Humidity' AS NamaParameter,
    'ANALOG' AS JenisParameter,
    'raw' AS RawUnit,
    '%' AS OutputUnit,
    1 AS Aktif,
    'SYSTEM' AS CreatedBy,
    SYSUTCDATETIME() AS CreatedDate
FROM dbo.MstSensor S
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
WHERE S.Aktif = 1 
  AND L.Aktif = 1
  AND UPPER(S.SensorCode) LIKE '%HUM%'
  AND NOT EXISTS (
      SELECT 1 FROM dbo.MstSensorParameter P 
      WHERE P.SensorID = S.SensorID 
        AND UPPER(P.ParameterCode) = 'HUMIDITY'
  );

-- 3. Buat Kalibrasi Bulanan untuk TEMPERATURE dan HUMIDITY
--    Periode: bulan ini (2026-12)
--    Nilai: SCALE=1, OFFSET=0 (tidak ada transformasi, nilai raw = nilai hasil)
DECLARE @bulanStart datetime2 = '2026-12-01';
DECLARE @bulanEnd datetime2 = '2026-12-31 23:59:59';

-- Kalibrasi untuk TEMPERATURE
INSERT INTO dbo.MstKalibrasi (SensorParameterID, Versi, TipeKalibrasi, BerlakuMulai, BerlakuSampai, Aktif, Keterangan, CreatedBy, CreatedDate)
SELECT 
    P.SensorParameterID,
    1 AS Versi,
    'LINEAR' AS TipeKalibrasi,
    @bulanStart AS BerlakuMulai,
    @bulanEnd AS BerlakuSampai,
    1 AS Aktif,
    'Kalibrasi default: SCALE=1, OFFSET=0 (nilai raw = nilai hasil)' AS Keterangan,
    'SYSTEM' AS CreatedBy,
    SYSUTCDATETIME() AS CreatedDate
FROM dbo.MstSensorParameter P
INNER JOIN dbo.MstSensor S ON S.SensorID = P.SensorID
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
WHERE UPPER(P.ParameterCode) = 'TEMPERATURE'
  AND S.Aktif = 1
  AND L.Aktif = 1
  AND NOT EXISTS (
      SELECT 1 FROM dbo.MstKalibrasi K 
      WHERE K.SensorParameterID = P.SensorParameterID
        AND K.BerlakuMulai >= @bulanStart
        AND K.BerlakuMulai <= @bulanEnd
  );

-- Kalibrasi untuk HUMIDITY
INSERT INTO dbo.MstKalibrasi (SensorParameterID, Versi, TipeKalibrasi, BerlakuMulai, BerlakuSampai, Aktif, Keterangan, CreatedBy, CreatedDate)
SELECT 
    P.SensorParameterID,
    1 AS Versi,
    'LINEAR' AS TipeKalibrasi,
    @bulanStart AS BerlakuMulai,
    @bulanEnd AS BerlakuSampai,
    1 AS Aktif,
    'Kalibrasi default: SCALE=1, OFFSET=0 (nilai raw = nilai hasil)' AS Keterangan,
    'SYSTEM' AS CreatedBy,
    SYSUTCDATETIME() AS CreatedDate
FROM dbo.MstSensorParameter P
INNER JOIN dbo.MstSensor S ON S.SensorID = P.SensorID
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
WHERE UPPER(P.ParameterCode) = 'HUMIDITY'
  AND S.Aktif = 1
  AND L.Aktif = 1
  AND NOT EXISTS (
      SELECT 1 FROM dbo.MstKalibrasi K 
      WHERE K.SensorParameterID = P.SensorParameterID
        AND K.BerlakuMulai >= @bulanStart
        AND K.BerlakuMulai <= @bulanEnd
  );

-- 4. Tambah Nilai Kalibrasi (SCALE=1, OFFSET=0) untuk TEMPERATURE
INSERT INTO dbo.MstKalibrasiParameter (KalibrasiID, NamaParameter, NilaiParameter, Satuan, Keterangan)
SELECT 
    K.KalibrasiID,
    'SCALE' AS NamaParameter,
    1 AS NilaiParameter,
    NULL AS Satuan,
    'Default: tidak ada scaling' AS Keterangan
FROM dbo.MstKalibrasi K
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = K.SensorParameterID
WHERE UPPER(P.ParameterCode) = 'TEMPERATURE'
  AND K.BerlakuMulai >= @bulanStart
  AND K.BerlakuMulai <= @bulanEnd
  AND NOT EXISTS (
      SELECT 1 FROM dbo.MstKalibrasiParameter KP 
      WHERE KP.KalibrasiID = K.KalibrasiID 
        AND UPPER(KP.NamaParameter) = 'SCALE'
  );

INSERT INTO dbo.MstKalibrasiParameter (KalibrasiID, NamaParameter, NilaiParameter, Satuan, Keterangan)
SELECT 
    K.KalibrasiID,
    'OFFSET' AS NamaParameter,
    0 AS NilaiParameter,
    NULL AS Satuan,
    'Default: tidak ada offset' AS Keterangan
FROM dbo.MstKalibrasi K
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = K.SensorParameterID
WHERE UPPER(P.ParameterCode) = 'TEMPERATURE'
  AND K.BerlakuMulai >= @bulanStart
  AND K.BerlakuMulai <= @bulanEnd
  AND NOT EXISTS (
      SELECT 1 FROM dbo.MstKalibrasiParameter KP 
      WHERE KP.KalibrasiID = K.KalibrasiID 
        AND UPPER(KP.NamaParameter) = 'OFFSET'
  );

-- 5. Tambah Nilai Kalibrasi (SCALE=1, OFFSET=0) untuk HUMIDITY
INSERT INTO dbo.MstKalibrasiParameter (KalibrasiID, NamaParameter, NilaiParameter, Satuan, Keterangan)
SELECT 
    K.KalibrasiID,
    'SCALE' AS NamaParameter,
    1 AS NilaiParameter,
    NULL AS Satuan,
    'Default: tidak ada scaling' AS Keterangan
FROM dbo.MstKalibrasi K
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = K.SensorParameterID
WHERE UPPER(P.ParameterCode) = 'HUMIDITY'
  AND K.BerlakuMulai >= @bulanStart
  AND K.BerlakuMulai <= @bulanEnd
  AND NOT EXISTS (
      SELECT 1 FROM dbo.MstKalibrasiParameter KP 
      WHERE KP.KalibrasiID = K.KalibrasiID 
        AND UPPER(KP.NamaParameter) = 'SCALE'
  );

INSERT INTO dbo.MstKalibrasiParameter (KalibrasiID, NamaParameter, NilaiParameter, Satuan, Keterangan)
SELECT 
    K.KalibrasiID,
    'OFFSET' AS NamaParameter,
    0 AS NilaiParameter,
    NULL AS Satuan,
    'Default: tidak ada offset' AS Keterangan
FROM dbo.MstKalibrasi K
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = K.SensorParameterID
WHERE UPPER(P.ParameterCode) = 'HUMIDITY'
  AND K.BerlakuMulai >= @bulanStart
  AND K.BerlakuMulai <= @bulanEnd
  AND NOT EXISTS (
      SELECT 1 FROM dbo.MstKalibrasiParameter KP 
      WHERE KP.KalibrasiID = K.KalibrasiID 
        AND UPPER(KP.NamaParameter) = 'OFFSET'
  );

-- 6. Verifikasi: tampilkan hasil
SELECT 
    'Sensor' AS Tipe,
    L.LoggerCode,
    S.SensorCode,
    S.NamaSensor,
    'Ditambahkan' AS Status
FROM dbo.MstSensor S
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
WHERE UPPER(S.SensorCode) LIKE '%TEMP%' OR UPPER(S.SensorCode) LIKE '%HUM%'
  AND S.CreatedDate >= DATEADD(MINUTE, -5, SYSUTCDATETIME());

SELECT 
    'Parameter' AS Tipe,
    L.LoggerCode,
    P.ParameterCode,
    P.NamaParameter,
    P.OutputUnit AS Satuan,
    'Ditambahkan' AS Status
FROM dbo.MstSensorParameter P
INNER JOIN dbo.MstSensor S ON S.SensorID = P.SensorID
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
WHERE UPPER(P.ParameterCode) IN ('TEMPERATURE', 'HUMIDITY')
  AND P.CreatedDate >= DATEADD(MINUTE, -5, SYSUTCDATETIME());

SELECT 
    'Kalibrasi' AS Tipe,
    L.LoggerCode,
    P.ParameterCode,
    K.BerlakuMulai,
    K.BerlakuSampai,
    'Dibuat' AS Status
FROM dbo.MstKalibrasi K
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = K.SensorParameterID
INNER JOIN dbo.MstSensor S ON S.SensorID = P.SensorID
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
WHERE UPPER(P.ParameterCode) IN ('TEMPERATURE', 'HUMIDITY')
  AND K.CreatedDate >= DATEADD(MINUTE, -5, SYSUTCDATETIME());

SELECT 
    'Nilai Kalibrasi' AS Tipe,
    L.LoggerCode,
    P.ParameterCode,
    KP.NamaParameter,
    KP.NilaiParameter,
    'Ditambahkan' AS Status
FROM dbo.MstKalibrasiParameter KP
INNER JOIN dbo.MstKalibrasi K ON K.KalibrasiID = KP.KalibrasiID
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = K.SensorParameterID
INNER JOIN dbo.MstSensor S ON S.SensorID = P.SensorID
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
WHERE UPPER(P.ParameterCode) IN ('TEMPERATURE', 'HUMIDITY')
  AND K.CreatedDate >= DATEADD(MINUTE, -5, SYSUTCDATETIME());

COMMIT TRANSACTION;

/* ============================================================================
   CATATAN PENTING:
   
   1. Script ini hanya menambah parameter dan kalibrasi di MyKTTATest.
   
   2. Agar data temperature/humidity masuk ke MyKTTATest, MQTT Bridge harus
      dikonfigurasi dengan LegacyLoggerMap di production:
      
      Environment variable:
      IOT_LEGACY_LOGGER_MAP="AWLCR-MEGA2560-001=AWLC-PKB-001;..."
      
      Atau di appsettings.json:
      "IoT": { "Mqtt": { "LegacyLoggerMap": { "AWLCR-MEGA2560-001": "AWLC-PKB-001" } } }
   
   3. Setelah script ini dijalankan, data temperature/humidity yang sudah ada
      di TrnLoggerRawHdr akan otomatis terkalkibrasi (jika ada).
   
   4. Untuk bulan berikutnya, kalibrasi perlu dibuat ulang (atau pakai fitur
      "Buat Periode" di halaman Kalibrasi).
   ============================================================================ */
