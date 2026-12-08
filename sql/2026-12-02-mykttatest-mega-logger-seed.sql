/* ============================================================================
   MyKTTATest / SQL Server — SEED MASTER UNTUK UNIT MEGA (AWLCR-003)
   ----------------------------------------------------------------------------
   BELUM DIJALANKAN. Script ini menulis ke tabel master, jadi jalankan hanya
   sebagai DBA dan setelah disetujui.

   Isi:
     BAGIAN B (aktif)   : logger BARU + sensor + parameter + kalibrasi awal.
     BAGIAN A (komentar): opsi "nimpa baris 1" (AWLC-PKB-001), tanpa INSERT
                          master karena LoggerID 1 sudah punya semua sensor.

   Pilih salah satu:
     - Upgrade di pos yang sama, unit lama DIHENTIKAN, logger tetap AWLC-PKB-001
       -> TIDAK perlu script ini. Cukup set env map setelah unit lama mati:
          IOT_LEGACY_LOGGER_MAP=AWLCR-MEGA2560-001=AWLC-PKB-001
     - Unit lama tetap hidup dan harus paralel -> pakai BAGIAN B (logger baru).
     - Ganti identitas baris 1 -> BAGIAN A.

   Setelah script dijalankan, set di server API:
     IOT_LEGACY_LOGGER_MAP=AWLCR-MEGA2560-001=<LoggerCode>
   ============================================================================ */

SET NOCOUNT ON;
SET XACT_ABORT ON;

/* ------------------------- parameter seed (ubah bila perlu) --------------- */
DECLARE @LoggerCode   varchar(30)  = 'AWLCR-M001';
DECLARE @NamaLogger   varchar(100) = 'AWLCR-003 Mega 2560 - Pos 2 KM9';
DECLARE @Lokasi       varchar(150) = 'Pos 2 PT RSUP Central KM9';
DECLARE @Latitude     decimal(10,7) = 0.3638889;
DECLARE @Longitude    decimal(10,7) = 103.4896549;
DECLARE @MqttTopic    varchar(150) = 'rsup/wad/devices/AWLCR-MEGA2560-001/telemetry';
DECLARE @TmakaOffset  decimal(18,8) = 51.34000000;  -- cm; ganti dgn tinggi sensor terukur
DECLARE @RainTipFactor decimal(18,8) = 0.07000000;  -- mm/tip (Zhafira)
DECLARE @RainScale    decimal(18,8) = 1.00000000;   -- 0.7 bila koreksi x0.7 disetujui
DECLARE @Mulai        datetime2 = '2026-12-01T00:00:00';

/* ------------------------- BAGIAN B: logger baru -------------------------- */
IF EXISTS (SELECT 1 FROM dbo.MstLogger WHERE LoggerCode = @LoggerCode)
    THROW 50001, 'LoggerCode sudah ada. Seed tidak dijalankan ulang.', 1;

BEGIN TRANSACTION;

DECLARE @LoggerID int;

INSERT INTO dbo.MstLogger
    (LoggerCode, NamaLogger, Lokasi, Latitude, Longitude,
     Controller, Communication, MQTTTopic, IntervalMenit, Aktif,
     CreatedBy, CreatedDate, SourceType)
VALUES
    (@LoggerCode, @NamaLogger, @Lokasi, @Latitude, @Longitude,
     'Arduino Mega 2560 + ESP8266', 'ESP8266 / WiFi / MQTT', @MqttTopic, 5, 1,
     'SEED', SYSDATETIME(), 'INTERNAL');

SET @LoggerID = SCOPE_IDENTITY();

DECLARE @SensorRain int, @SensorTmak int, @SensorTh int;

INSERT INTO dbo.MstSensor
    (LoggerID, SensorCode, NamaSensor, Merk, Model, Interface, Aktif,
     TanggalPasang, Keterangan, CreatedBy, CreatedDate)
VALUES
    (@LoggerID, 'RAIN01', 'Rain Gauge', 'Zhafira', 'Zhafira Rain Gauge', 'PULSE', 1,
     NULL, 'Sensor curah hujan tipping bucket', 'SEED', SYSDATETIME());

SET @SensorRain = SCOPE_IDENTITY();

INSERT INTO dbo.MstSensor
    (LoggerID, SensorCode, NamaSensor, Merk, Model, Interface, Aktif,
     TanggalPasang, Keterangan, CreatedBy, CreatedDate)
VALUES
    (@LoggerID, 'TMAK01', 'Sensor Tinggi Muka Air Kanal', 'Ultrasonik', 'AJ-SR04M', 'TRIG_ECHO', 1,
     NULL, 'Sensor ultrasonic untuk pengukuran tinggi muka air kanal', 'SEED', SYSDATETIME());

SET @SensorTmak = SCOPE_IDENTITY();

INSERT INTO dbo.MstSensor
    (LoggerID, SensorCode, NamaSensor, Merk, Model, Interface, Aktif,
     TanggalPasang, Keterangan, CreatedBy, CreatedDate)
VALUES
    (@LoggerID, 'TH01', 'Temperature & Humidity Sensor', 'SH35', 'SH35 Digital Temperature and Humidity V1.0', 'DIGITAL', 1,
     NULL, 'Sensor digital temperature dan humidity', 'SEED', SYSDATETIME());

SET @SensorTh = SCOPE_IDENTITY();

DECLARE @ParamRain int, @ParamTmak int, @ParamTemp int, @ParamHum int;

INSERT INTO dbo.MstSensorParameter
    (SensorID, ParameterCode, NamaParameter, JenisParameter, RawUnit, OutputUnit,
     Aktif, CreatedBy, CreatedDate, ParameterCategoryID)
VALUES
    (@SensorRain, 'RAIN_TIP', 'Curah Hujan', 'RAIN', 'tip', 'mm', 1, 'SEED', SYSDATETIME(), 4);

SET @ParamRain = SCOPE_IDENTITY();

INSERT INTO dbo.MstSensorParameter
    (SensorID, ParameterCode, NamaParameter, JenisParameter, RawUnit, OutputUnit,
     Aktif, CreatedBy, CreatedDate, ParameterCategoryID)
VALUES
    (@SensorTmak, 'TMAK_DISTANCE', 'TMAK', 'TMAK', 'cm', 'cm', 1, 'SEED', SYSDATETIME(), NULL);

SET @ParamTmak = SCOPE_IDENTITY();

INSERT INTO dbo.MstSensorParameter
    (SensorID, ParameterCode, NamaParameter, JenisParameter, RawUnit, OutputUnit,
     Aktif, CreatedBy, CreatedDate, ParameterCategoryID)
VALUES
    (@SensorTh, 'TEMPERATURE', 'Temperature', 'TEMPERATURE', 'C', 'C', 1, 'SEED', SYSDATETIME(), 1);

SET @ParamTemp = SCOPE_IDENTITY();

INSERT INTO dbo.MstSensorParameter
    (SensorID, ParameterCode, NamaParameter, JenisParameter, RawUnit, OutputUnit,
     Aktif, CreatedBy, CreatedDate, ParameterCategoryID)
VALUES
    (@SensorTh, 'HUMIDITY', 'Relative Humidity', 'HUMIDITY', '%', '%', 1, 'SEED', SYSDATETIME(), 1);

SET @ParamHum = SCOPE_IDENTITY();

/* Kalibrasi awal: satu baris per parameter, terbuka (BerlakuSampai NULL).
   Menjadi dasar "Tambah Periode" di menu Kalibrasi. */
DECLARE @KalRain bigint, @KalTmak bigint, @KalTemp bigint, @KalHum bigint;

INSERT INTO dbo.MstKalibrasi
    (SensorParameterID, Versi, TipeKalibrasi, BerlakuMulai, BerlakuSampai, Aktif,
     Keterangan, CreatedBy, CreatedDate)
VALUES
    (@ParamRain, 1, 'LINEAR', @Mulai, NULL, 1,
     'Kalibrasi awal unit Mega: hujan = tip x TIP_FACTOR x SCALE', 'SEED', SYSDATETIME());

SET @KalRain = SCOPE_IDENTITY();

INSERT INTO dbo.MstKalibrasi
    (SensorParameterID, Versi, TipeKalibrasi, BerlakuMulai, BerlakuSampai, Aktif,
     Keterangan, CreatedBy, CreatedDate)
VALUES
    (@ParamTmak, 1, 'LINEAR', @Mulai, NULL, 1,
     'Kalibrasi awal unit Mega: TMAK = OFFSET - jarak mentah', 'SEED', SYSDATETIME());

SET @KalTmak = SCOPE_IDENTITY();

INSERT INTO dbo.MstKalibrasi
    (SensorParameterID, Versi, TipeKalibrasi, BerlakuMulai, BerlakuSampai, Aktif,
     Keterangan, CreatedBy, CreatedDate)
VALUES
    (@ParamTemp, 1, 'LINEAR', @Mulai, NULL, 1,
     'Kalibrasi awal unit Mega: nilai murni SH35', 'SEED', SYSDATETIME());

SET @KalTemp = SCOPE_IDENTITY();

INSERT INTO dbo.MstKalibrasi
    (SensorParameterID, Versi, TipeKalibrasi, BerlakuMulai, BerlakuSampai, Aktif,
     Keterangan, CreatedBy, CreatedDate)
VALUES
    (@ParamHum, 1, 'LINEAR', @Mulai, NULL, 1,
     'Kalibrasi awal unit Mega: nilai murni SH35', 'SEED', SYSDATETIME());

SET @KalHum = SCOPE_IDENTITY();

INSERT INTO dbo.MstKalibrasiParameter (KalibrasiID, NamaParameter, NilaiParameter, Satuan, Keterangan)
VALUES
    (@KalRain, 'TIP_FACTOR', @RainTipFactor, 'mm/tip', 'Zhafira tipping bucket'),
    (@KalRain, 'SCALE',      @RainScale,     NULL,     'Koreksi pengali; contoh 0.7 = x0.7'),
    (@KalRain, 'OFFSET',     0.00000000,     'mm',     'Belum ada offset'),
    (@KalTmak, 'SCALE',      -1.00000000,    NULL,     'TMAK = OFFSET - RAW'),
    (@KalTmak, 'OFFSET',     @TmakaOffset,   'cm',     'Ganti dgn tinggi sensor terukur'),
    (@KalTemp, 'SCALE',      1.00000000,     NULL,     'Nilai murni sensor'),
    (@KalTemp, 'OFFSET',     0.00000000,     'C',      'Belum ada offset'),
    (@KalHum,  'SCALE',      1.00000000,     NULL,     'Nilai murni sensor'),
    (@KalHum,  'OFFSET',     0.00000000,     '%',      'Belum ada offset');

COMMIT TRANSACTION;

PRINT 'Seed logger Mega selesai. LoggerID = ' + CAST(@LoggerID AS varchar(10))
    + ', LoggerCode = ' + @LoggerCode
    + '. Set IOT_LEGACY_LOGGER_MAP=AWLCR-MEGA2560-001=' + @LoggerCode;

/* ------------------------- verifikasi ------------------------------------- */
-- SELECT L.LoggerID, L.LoggerCode, L.NamaLogger, L.Aktif
-- FROM dbo.MstLogger L WHERE L.LoggerCode = @LoggerCode;
--
-- SELECT SP.ParameterCode, K.KalibrasiID, K.Versi, K.BerlakuMulai, K.BerlakuSampai,
--        KP.NamaParameter, KP.NilaiParameter
-- FROM dbo.MstSensorParameter SP
-- JOIN dbo.MstSensor S ON S.SensorID = SP.SensorID
-- JOIN dbo.MstKalibrasi K ON K.SensorParameterID = SP.SensorParameterID
-- LEFT JOIN dbo.MstKalibrasiParameter KP ON KP.KalibrasiID = K.KalibrasiID
-- WHERE S.LoggerID = @LoggerID
-- ORDER BY SP.SensorParameterID, KP.NamaParameter;

/* ============================================================================
   BAGIAN A (opsional): "NIMPA BARIS 1" — hanya jika unit legacy SaveData
   (AWLC-PKB-001) sudah dimatikan dan digantikan fisik oleh unit Mega.
   Tidak perlu INSERT master: LoggerID 1 sudah punya RAIN01/TMAK01/TH01,
   parameter 1-4, dan kalibrasi bulanan s/d Des 2027.

   BEGIN TRANSACTION;

   UPDATE dbo.MstLogger
   SET LoggerCode   = 'AWLCR-M001',
       NamaLogger   = 'AWLCR-003 Mega 2560 - Pos 2 KM9',
       Controller   = 'Arduino Mega 2560 + ESP8266',
       Communication = 'ESP8266 / WiFi / MQTT',
       MQTTTopic    = 'rsup/wad/devices/AWLCR-MEGA2560-001/telemetry'
   WHERE LoggerID = 1;

   COMMIT;

   Catatan:
   - Riwayat di TrnLoggerRaw* tetap menempel ke LoggerID 1; hanya label kode
     yang berubah (view men-join LoggerCode dari MstLogger).
   - Endpoint SaveData lama dengan LoggerCode lama akan 404 setelah rename,
     jadi pastikan perangkat legacy benar-benar sudah tidak mengirim.
   - Kalibrasi TMAK berjalan (SCALE -1, OFFSET 51.34) s/d Des 2027. Untuk
     hujan x0.7 pada periode tertentu, tambahkan baris SCALE 0.7 ke
     MstKalibrasiParameter milik KalibrasiID periode itu:

     INSERT INTO dbo.MstKalibrasiParameter
         (KalibrasiID, NamaParameter, NilaiParameter, Satuan, Keterangan)
     VALUES
         (<KalibrasiID rain periode ybs>, 'SCALE', 0.7000, NULL, 'Koreksi x0.7');

     dan pastikan view rain-SCALE sudah dipasang:
     sql/2026-12-02-mykttatest-vw-kalibrasi-rain-scale.sql
   ============================================================================ */
