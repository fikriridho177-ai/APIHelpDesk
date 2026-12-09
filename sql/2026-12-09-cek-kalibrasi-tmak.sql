/* ============================================================================
   Cek Kalibrasi Aktif + Sinkronisasi OTA vs Monitoring
   Target: MyKTTATest (SQL Server)
   
   Script ini:
   1. Cek logger yang aktif + parameter TMAK/TEMPERATURE/HUMIDITY
   2. Cek kalibrasi yang sedang berlaku (SCALE, OFFSET)
   3. Bandingkan raw value vs nilai kalibrasi
   4. Identifikasi masalah sinkronisasi
   ============================================================================ */

-- 1. Daftar logger aktif dengan parameter TMAK/TEMPERATURE/HUMIDITY
SELECT 
    L.LoggerID,
    L.LoggerCode,
    L.NamaLogger,
    L.Lokasi,
    P.SensorParameterID,
    P.ParameterCode,
    P.NamaParameter,
    P.RawUnit,
    P.OutputUnit,
    P.Aktif AS ParameterAktif
FROM dbo.MstLogger L
INNER JOIN dbo.MstSensor S ON S.LoggerID = L.LoggerID
INNER JOIN dbo.MstSensorParameter P ON P.SensorID = S.SensorID
WHERE L.Aktif = 1 
  AND S.Aktif = 1 
  AND P.Aktif = 1
  AND UPPER(P.ParameterCode) IN ('TMAK_DISTANCE', 'TEMPERATURE', 'HUMIDITY', 'TMAK', 'RAIN_TIP')
ORDER BY L.NamaLogger, P.ParameterCode;

-- 2. Kalibrasi aktif untuk TMAK/TEMPERATURE/HUMIDITY (berlaku hari ini)
SELECT 
    K.KalibrasiID,
    L.LoggerCode,
    P.ParameterCode,
    K.Versi,
    K.BerlakuMulai,
    K.BerlakuSampai,
    K.Aktif AS KalibrasiAktif,
    K.Keterangan,
    KP.NamaParameter AS NilaiNama,
    KP.NilaiParameter,
    KP.Satuan
FROM dbo.MstKalibrasi K
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = K.SensorParameterID
INNER JOIN dbo.MstSensor S ON S.SensorID = P.SensorID
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
LEFT JOIN dbo.MstKalibrasiParameter KP ON KP.KalibrasiID = K.KalibrasiID
WHERE UPPER(P.ParameterCode) IN ('TMAK_DISTANCE', 'TEMPERATURE', 'HUMIDITY', 'TMAK', 'RAIN_TIP')
  AND K.Aktif = 1
  AND K.BerlakuMulai <= GETDATE()
  AND (K.BerlakuSampai IS NULL OR K.BerlakuSampai >= GETDATE())
ORDER BY L.LoggerCode, P.ParameterCode, K.BerlakuMulai DESC;

-- 3. Data mentah vs kalibrasi (20 record terakhir untuk semua parameter)
SELECT TOP (20)
    H.LoggerID,
    L.LoggerCode,
    P.ParameterCode,
    H.TanggalSensor,
    D.RawValue,
    V.NilaiKalibrasi,
    V.StatusKalibrasi,
    V.ScaleValue,
    V.OffsetValue,
    -- Hitung manual untuk verifikasi
    (D.RawValue * COALESCE(V.ScaleValue, 1) + COALESCE(V.OffsetValue, 0)) AS HitungManual
FROM dbo.vw_WadLoggerKalibrasi V
INNER JOIN dbo.TrnLoggerRawHdr H ON H.RawID = V.RawID
INNER JOIN dbo.TrnLoggerRawDtl D ON D.RawID = H.RawID AND D.SensorParameterID = V.SensorParameterID
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = V.SensorParameterID
INNER JOIN dbo.MstLogger L ON L.LoggerID = H.LoggerID
WHERE UPPER(P.ParameterCode) IN ('TMAK_DISTANCE', 'TEMPERATURE', 'HUMIDITY', 'TMAK', 'RAIN_TIP')
  AND V.StatusKalibrasi = 'OK'
ORDER BY H.TanggalSensor DESC;

-- 4. Cek apakah ada data raw TANPA kalibrasi (potensi masalah)
SELECT 
    L.LoggerCode,
    P.ParameterCode,
    COUNT(*) AS RawTanpaKalibrasi,
    MIN(H.TanggalSensor) AS Pertama,
    MAX(H.TanggalSensor) AS Terakhir
FROM dbo.TrnLoggerRawHdr H
INNER JOIN dbo.TrnLoggerRawDtl D ON D.RawID = H.RawID
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = D.SensorParameterID
INNER JOIN dbo.MstSensor S ON S.SensorID = P.SensorID
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
LEFT JOIN dbo.MstKalibrasi K ON K.SensorParameterID = P.SensorParameterID
    AND K.BerlakuMulai <= H.TanggalSensor
    AND (K.BerlakuSampai IS NULL OR K.BerlakuSampai >= H.TanggalSensor)
WHERE UPPER(P.ParameterCode) IN ('TMAK_DISTANCE', 'TEMPERATURE', 'HUMIDITY', 'TMAK', 'RAIN_TIP')
  AND H.TanggalSensor >= DATEADD(DAY, -7, GETDATE())
  AND K.KalibrasiID IS NULL
GROUP BY L.LoggerCode, P.ParameterCode
HAVING COUNT(*) > 0;

-- 5. Summary: berapa banyak data yang masuk 7 hari terakhir
SELECT 
    L.LoggerCode,
    P.ParameterCode,
    COUNT(*) AS TotalRaw,
    COUNT(V.NilaiKalibrasi) AS DenganKalibrasi,
    COUNT(*) - COUNT(V.NilaiKalibrasi) AS TanpaKalibrasi,
    MIN(H.TanggalSensor) AS Pertama,
    MAX(H.TanggalSensor) AS Terakhir
FROM dbo.TrnLoggerRawHdr H
INNER JOIN dbo.TrnLoggerRawDtl D ON D.RawID = H.RawID
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = D.SensorParameterID
INNER JOIN dbo.MstSensor S ON S.SensorID = P.SensorID
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
LEFT JOIN dbo.vw_WadLoggerKalibrasi V ON V.RawID = H.RawID AND V.SensorParameterID = D.SensorParameterID
WHERE UPPER(P.ParameterCode) IN ('TMAK_DISTANCE', 'TEMPERATURE', 'HUMIDITY', 'TMAK', 'RAIN_TIP')
  AND H.TanggalSensor >= DATEADD(DAY, -7, GETDATE())
GROUP BY L.LoggerCode, P.ParameterCode
ORDER BY L.LoggerCode, P.ParameterCode;

-- 6. Cek apakah ada data raw sama sekali untuk TEMPERATURE/HUMIDITY (7 hari terakhir)
--    Jika TIDAK ADA, berarti MQTT Bridge tidak forward data (LegacyLoggerMap belum dikonfigurasi)
SELECT 
    L.LoggerCode,
    P.ParameterCode,
    COUNT(*) AS JumlahRaw,
    MIN(H.TanggalSensor) AS Pertama,
    MAX(H.TanggalSensor) AS Terakhir
FROM dbo.TrnLoggerRawHdr H
INNER JOIN dbo.TrnLoggerRawDtl D ON D.RawID = H.RawID
INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = D.SensorParameterID
INNER JOIN dbo.MstSensor S ON S.SensorID = P.SensorID
INNER JOIN dbo.MstLogger L ON L.LoggerID = S.LoggerID
WHERE UPPER(P.ParameterCode) IN ('TEMPERATURE', 'HUMIDITY')
  AND H.TanggalSensor >= DATEADD(DAY, -7, GETDATE())
GROUP BY L.LoggerCode, P.ParameterCode
ORDER BY L.LoggerCode, P.ParameterCode;
