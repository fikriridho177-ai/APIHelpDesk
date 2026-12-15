-- ============================================================================
-- Registrasi Device: AWLCR-ESP32-001 (AWLC-PKB-002)
-- Tanggal: 2026-12-14 (revisi dari skrip 2026-12-12)
-- Target:  PostgreSQL helpdeskasd @ 192.168.9.7:5432, schema public
--
-- CATATAN REVISI
--   Versi lama menulis GETDATE() dan menyebut "SQL Server MyKTTATest".
--   Sejak 2026-12-02 pipeline logger (MstLogger, MstSensor, MstSensorParameter,
--   MstKalibrasi, TrnLoggerRawHdr/Dtl, vw_WadLoggerKalibrasi) pindah ke
--   PostgreSQL helpdeskasd — MyKTTATestDbContext memakai UseNpgsql ke DB yang
--   sama dengan DefaultConnection. Skrip ini memakai sintaks PostgreSQL.
--
--   Skrip lama BELUM pernah dijalankan. Kondisi DB saat ini:
--     MstLogger        : AWLC-PKB-002 belum ada (LoggerID 1,2,3,4,6,7,9)
--     MstIotDeviceAgent: AWLCR-ESP32-001 sudah ada, LoggerID = NULL
--     TrnIotDeviceReport: 96 baris mqtt-telemetry untuk AWLCR-ESP32-001
--                        -> MQTT bridge produksi SUDAH menerima telemetri device
--
-- SEMUA NYATA (idempotent): boleh dijalankan dua kali tanpa duplikasi.
-- ============================================================================

BEGIN;

-- ----------------------------------------------------------------------------
-- LANGKAH 1: MstLogger
-- ----------------------------------------------------------------------------
INSERT INTO "MstLogger" (
    "LoggerCode", "NamaLogger", "SourceType", "Lokasi", "Latitude", "Longitude",
    "Controller", "Communication", "MQTTTopic", "IntervalMenit", "Aktif",
    "CreatedBy", "CreatedDate"
)
SELECT
    'AWLC-PKB-002',
    'AWLCR-ESP32-001',
    'INTERNAL',
    'Pos 2 PT RSUP Central KM9',
    -0.3638889,
    103.4896549,
    'ESP32 DevKit v1 + AJ-SR04M + Zhafira Rain Gauge',
    'ESP32 / WiFi / MQTT',
    'rsup/wad/devices/AWLCR-ESP32-001/telemetry',
    5,
    true,
    'SYSTEM',
    NOW()
WHERE NOT EXISTS (
    SELECT 1 FROM "MstLogger" WHERE "LoggerCode" = 'AWLC-PKB-002'
);

-- ----------------------------------------------------------------------------
-- LANGKAH 2: MstSensor (Rain Gauge + Ultrasonik)
-- SensorCode memakai nomor 02 supaya tidak bentrok dengan RAIN01/TMAK01 logger 1.
-- ----------------------------------------------------------------------------
INSERT INTO "MstSensor" (
    "LoggerID", "SensorCode", "NamaSensor", "Merk", "Model", "Interface",
    "Aktif", "TanggalPasang", "Keterangan", "CreatedBy", "CreatedDate"
)
SELECT l."LoggerID", 'RAIN02', 'Rain Gauge', 'Zhafira', 'Zhafira Rain Gauge', 'PULSE',
       true, CURRENT_DATE, 'GPIO27 interrupt, tipping bucket', 'SYSTEM', NOW()
FROM "MstLogger" l
WHERE l."LoggerCode" = 'AWLC-PKB-002'
  AND NOT EXISTS (SELECT 1 FROM "MstSensor" s
                  WHERE s."LoggerID" = l."LoggerID" AND s."SensorCode" = 'RAIN02');

INSERT INTO "MstSensor" (
    "LoggerID", "SensorCode", "NamaSensor", "Merk", "Model", "Interface",
    "Aktif", "TanggalPasang", "Keterangan", "CreatedBy", "CreatedDate"
)
SELECT l."LoggerID", 'TMAK02', 'Sensor Tinggi Muka Air Kanal', 'Ultrasonik', 'AJ-SR04M', 'TRIG_ECHO',
       true, CURRENT_DATE, 'GPIO18 TRIG / GPIO19 ECHO', 'SYSTEM', NOW()
FROM "MstLogger" l
WHERE l."LoggerCode" = 'AWLC-PKB-002'
  AND NOT EXISTS (SELECT 1 FROM "MstSensor" s
                  WHERE s."LoggerID" = l."LoggerID" AND s."SensorCode" = 'TMAK02');

-- ----------------------------------------------------------------------------
-- LANGKAH 3: MstSensorParameter
-- Kode ParameterCode harus sama dengan yang dicari MqttBridgeService
-- (CopyNumber: ds -> TMAK_DISTANCE, tc -> RAIN_TIP).
-- ----------------------------------------------------------------------------
INSERT INTO "MstSensorParameter" (
    "SensorID", "ParameterCode", "NamaParameter", "JenisParameter",
    "RawUnit", "OutputUnit", "Aktif", "ParameterCategoryID", "CreatedBy", "CreatedDate"
)
SELECT s."SensorID", 'RAIN_TIP', 'Curah Hujan', 'RAIN', 'tip', 'mm', true, 4, 'SYSTEM', NOW()
FROM "MstSensor" s JOIN "MstLogger" l ON l."LoggerID" = s."LoggerID"
WHERE l."LoggerCode" = 'AWLC-PKB-002' AND s."SensorCode" = 'RAIN02'
  AND NOT EXISTS (SELECT 1 FROM "MstSensorParameter" p WHERE p."SensorID" = s."SensorID");

INSERT INTO "MstSensorParameter" (
    "SensorID", "ParameterCode", "NamaParameter", "JenisParameter",
    "RawUnit", "OutputUnit", "Aktif", "CreatedBy", "CreatedDate"
)
SELECT s."SensorID", 'TMAK_DISTANCE', 'TMAK', 'TMAK', 'cm', 'cm', true, 'SYSTEM', NOW()
FROM "MstSensor" s JOIN "MstLogger" l ON l."LoggerID" = s."LoggerID"
WHERE l."LoggerCode" = 'AWLC-PKB-002' AND s."SensorCode" = 'TMAK02'
  AND NOT EXISTS (SELECT 1 FROM "MstSensorParameter" p WHERE p."SensorID" = s."SensorID");

-- ----------------------------------------------------------------------------
-- LANGKAH 4: MstKalibrasi + MstKalibrasiParameter
--
-- TANPA baris kalibrasi, vw_WadLoggerKalibrasi memberi StatusKalibrasi
-- 'TANPA_KALIBRASI' dan NilaiKalibrasi NULL -> data tidak muncul di laporan.
--
-- RAIN_TIP  : TIP_FACTOR 0.70 mm/tip, disamakan dengan logger 1 (param 1).
--             Firmware mengirim tc mentah (jumlah pulsa), jadi kalibrasi DB
--             yang mengubahnya menjadi mm.
-- TMAK      : SCALE -1 / OFFSET 200 -> TinggiMukaAir = 200 - jarak_cm.
--             200 diambil dari referenceHeightCm di config.h firmware.
--             GANTI OFFSET ini dengan tinggi pasang sebenarnya setelah
--             sensor terpasang dan dibandingkan dengan papan ukur manual.
-- ----------------------------------------------------------------------------
INSERT INTO "MstKalibrasi" (
    "SensorParameterID", "Versi", "TipeKalibrasi", "BerlakuMulai", "BerlakuSampai",
    "Aktif", "Keterangan", "CreatedBy", "CreatedDate"
)
SELECT p."SensorParameterID", 1, 'LINEAR',
       DATE '2026-12-01', DATE '2027-12-31' + INTERVAL '23:59:59',
       true, 'Periode awal ESP32 LITE AWLC-PKB-002', 'SYSTEM', NOW()
FROM "MstSensorParameter" p
JOIN "MstSensor" s ON s."SensorID" = p."SensorID"
JOIN "MstLogger" l ON l."LoggerID" = s."LoggerID"
WHERE l."LoggerCode" = 'AWLC-PKB-002' AND p."ParameterCode" = 'RAIN_TIP'
  AND NOT EXISTS (SELECT 1 FROM "MstKalibrasi" k WHERE k."SensorParameterID" = p."SensorParameterID");

INSERT INTO "MstKalibrasi" (
    "SensorParameterID", "Versi", "TipeKalibrasi", "BerlakuMulai", "BerlakuSampai",
    "Aktif", "Keterangan", "CreatedBy", "CreatedDate"
)
SELECT p."SensorParameterID", 1, 'LINEAR',
       DATE '2026-12-01', DATE '2027-12-31' + INTERVAL '23:59:59',
       true, 'Tinggi pasang awal 200 cm (perlu verifikasi papan ukur)', 'SYSTEM', NOW()
FROM "MstSensorParameter" p
JOIN "MstSensor" s ON s."SensorID" = p."SensorID"
JOIN "MstLogger" l ON l."LoggerID" = s."LoggerID"
WHERE l."LoggerCode" = 'AWLC-PKB-002' AND p."ParameterCode" = 'TMAK_DISTANCE'
  AND NOT EXISTS (SELECT 1 FROM "MstKalibrasi" k WHERE k."SensorParameterID" = p."SensorParameterID");

INSERT INTO "MstKalibrasiParameter" ("KalibrasiID", "NamaParameter", "NilaiParameter", "Satuan", "Keterangan")
SELECT k."KalibrasiID", 'TIP_FACTOR', 0.700000, 'mm/tip', 'Base praktik Zhafira Rain Gauge'
FROM "MstKalibrasi" k
JOIN "MstSensorParameter" p ON p."SensorParameterID" = k."SensorParameterID"
JOIN "MstSensor" s ON s."SensorID" = p."SensorID"
JOIN "MstLogger" l ON l."LoggerID" = s."LoggerID"
WHERE l."LoggerCode" = 'AWLC-PKB-002' AND p."ParameterCode" = 'RAIN_TIP'
  AND NOT EXISTS (SELECT 1 FROM "MstKalibrasiParameter" kp
                  WHERE kp."KalibrasiID" = k."KalibrasiID" AND kp."NamaParameter" = 'TIP_FACTOR');

INSERT INTO "MstKalibrasiParameter" ("KalibrasiID", "NamaParameter", "NilaiParameter", "Satuan", "Keterangan")
SELECT k."KalibrasiID", 'SCALE', -1, 'ratio', 'Dibalik: jarak -> kedalaman air'
FROM "MstKalibrasi" k
JOIN "MstSensorParameter" p ON p."SensorParameterID" = k."SensorParameterID"
JOIN "MstSensor" s ON s."SensorID" = p."SensorID"
JOIN "MstLogger" l ON l."LoggerID" = s."LoggerID"
WHERE l."LoggerCode" = 'AWLC-PKB-002' AND p."ParameterCode" = 'TMAK_DISTANCE'
  AND NOT EXISTS (SELECT 1 FROM "MstKalibrasiParameter" kp
                  WHERE kp."KalibrasiID" = k."KalibrasiID" AND kp."NamaParameter" = 'SCALE');

INSERT INTO "MstKalibrasiParameter" ("KalibrasiID", "NamaParameter", "NilaiParameter", "Satuan", "Keterangan")
SELECT k."KalibrasiID", 'OFFSET', 200, 'cm', 'Tinggi referensi sensor (referenceHeightCm firmware)'
FROM "MstKalibrasi" k
JOIN "MstSensorParameter" p ON p."SensorParameterID" = k."SensorParameterID"
JOIN "MstSensor" s ON s."SensorID" = p."SensorID"
JOIN "MstLogger" l ON l."LoggerID" = s."LoggerID"
WHERE l."LoggerCode" = 'AWLC-PKB-002' AND p."ParameterCode" = 'TMAK_DISTANCE'
  AND NOT EXISTS (SELECT 1 FROM "MstKalibrasiParameter" kp
                  WHERE kp."KalibrasiID" = k."KalibrasiID" AND kp."NamaParameter" = 'OFFSET');

-- ----------------------------------------------------------------------------
-- LANGKAH 5: Hubungkan device agent ke logger
-- ----------------------------------------------------------------------------
UPDATE "MstIotDeviceAgent" a
SET "LoggerID" = l."LoggerID"
FROM "MstLogger" l
WHERE a."DeviceId" = 'AWLCR-ESP32-001'
  AND l."LoggerCode" = 'AWLC-PKB-002'
  AND a."LoggerID" IS DISTINCT FROM l."LoggerID";

COMMIT;

-- ============================================================================
-- LANGKAH 6: LegacyLoggerMap (di luar transaksi — perubahan konfigurasi)
--
-- Sudah ditambahkan di repo:
--   src/AuthUtility.Api/appsettings.json  -> "AWLCR-ESP32-001": "AWLC-PKB-002"
--   deployment/.env.example               -> IOT_LEGACY_LOGGER_MAP=...;AWLCR-ESP32-001=AWLC-PKB-002
--
-- Program.cs menggabungkan appsettings + env, jadi cukup salah satunya di host.
-- Untuk host produksi (Dokploy), set environment variable:
--   IOT_LEGACY_LOGGER_MAP=AWLCR-MEGA2560-001=AWLC-PKB-001;AWLCR-ESP32-001=AWLC-PKB-002
-- lalu restart container API. Tanpa restart, map tetap kosong di proses berjalan.
--
-- PERINGATAN DOUBLE WRITER:
--   AWLC-PKB-001 (Mega) juga ditulis oleh EMQX rule_4ggx. Baris terbaru
--   TrnLoggerRawHdr LoggerID 1 memakai Ket 'MQTT AWLCR003-AWLCR-MEGA2560-001-005E3087'
--   (format rule EMQX), bukan 'MQTT AWLCR-MEGA2560-001' (format bridge .NET).
--   Keduanya men-upsert kunci (LoggerID, TanggalSensor) yang sama, jadi tidak
--   menghasilkan baris ganda, tapi writer terakhir menang. Putuskan satu writer
--   untuk Mega sebelum menganggap angka logger 1 final.
--   AWLC-PKB-002 tidak punya rule EMQX, jadi bridge adalah satu-satunya writer.
-- ============================================================================


-- ============================================================================
-- LANGKAH 7: Verifikasi
-- ============================================================================

-- 7a. Master lengkap
SELECT l."LoggerID", l."LoggerCode", l."NamaLogger", l."MQTTTopic",
       s."SensorCode", p."SensorParameterID", p."ParameterCode",
       p."RawUnit", p."OutputUnit",
       k."KalibrasiID", k."Versi", k."BerlakuMulai"::date, k."BerlakuSampai"::date,
       STRING_AGG(kp."NamaParameter" || '=' || kp."NilaiParameter", ', '
                  ORDER BY kp."NamaParameter") AS parameter
FROM "MstLogger" l
JOIN "MstSensor" s ON s."LoggerID" = l."LoggerID"
JOIN "MstSensorParameter" p ON p."SensorID" = s."SensorID"
LEFT JOIN "MstKalibrasi" k ON k."SensorParameterID" = p."SensorParameterID"
LEFT JOIN "MstKalibrasiParameter" kp ON kp."KalibrasiID" = k."KalibrasiID"
WHERE l."LoggerCode" = 'AWLC-PKB-002'
GROUP BY l."LoggerID", l."LoggerCode", l."NamaLogger", l."MQTTTopic",
         s."SensorCode", p."SensorParameterID", p."ParameterCode",
         p."RawUnit", p."OutputUnit", k."KalibrasiID", k."Versi",
         k."BerlakuMulai", k."BerlakuSampai"
ORDER BY p."ParameterCode";

-- 7b. Link device agent
SELECT a."DeviceId", a."LoggerID", l."LoggerCode", a."Status", a."IsActive"
FROM "MstIotDeviceAgent" a
LEFT JOIN "MstLogger" l ON l."LoggerID" = a."LoggerID"
WHERE a."DeviceId" = 'AWLCR-ESP32-001';

-- 7c. Setelah API di-restart dan device publish satu slot: raw harus muncul
SELECT h."RawID", h."LoggerID", h."TanggalSensor", h."Ket",
       p."ParameterCode", d."RawValue", d."StatusData"
FROM "TrnLoggerRawHdr" h
JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
JOIN "MstSensorParameter" p ON p."SensorParameterID" = d."SensorParameterID"
WHERE h."LoggerID" = (SELECT "LoggerID" FROM "MstLogger" WHERE "LoggerCode" = 'AWLC-PKB-002')
ORDER BY h."TanggalSensor" DESC
LIMIT 10;

-- 7d. Hasil kalibrasi (inilah yang dibaca laporan)
SELECT "TanggalSensor", "ParameterCode", "RawValue", "KalibrasiID",
       "TipFactor", "ScaleValue", "OffsetValue", "NilaiKalibrasi", "StatusKalibrasi"
FROM "vw_WadLoggerKalibrasi"
WHERE "LoggerCode" = 'AWLC-PKB-002'
ORDER BY "TanggalSensor" DESC
LIMIT 10;

-- ============================================================================
-- ROLLBACK (hanya jika diperlukan; urut karena FK)
-- ============================================================================
-- BEGIN;
-- DELETE FROM "MstKalibrasiParameter" WHERE "KalibrasiID" IN
--   (SELECT k."KalibrasiID" FROM "MstKalibrasi" k
--    JOIN "MstSensorParameter" p ON p."SensorParameterID" = k."SensorParameterID"
--    JOIN "MstSensor" s ON s."SensorID" = p."SensorID"
--    JOIN "MstLogger" l ON l."LoggerID" = s."LoggerID"
--    WHERE l."LoggerCode" = 'AWLC-PKB-002');
-- DELETE FROM "MstKalibrasi" WHERE "SensorParameterID" IN
--   (SELECT p."SensorParameterID" FROM "MstSensorParameter" p
--    JOIN "MstSensor" s ON s."SensorID" = p."SensorID"
--    JOIN "MstLogger" l ON l."LoggerID" = s."LoggerID"
--    WHERE l."LoggerCode" = 'AWLC-PKB-002');
-- DELETE FROM "MstSensorParameter" WHERE "SensorID" IN
--   (SELECT s."SensorID" FROM "MstSensor" s
--    JOIN "MstLogger" l ON l."LoggerID" = s."LoggerID"
--    WHERE l."LoggerCode" = 'AWLC-PKB-002');
-- DELETE FROM "MstSensor" WHERE "LoggerID" IN
--   (SELECT "LoggerID" FROM "MstLogger" WHERE "LoggerCode" = 'AWLC-PKB-002');
-- UPDATE "MstIotDeviceAgent" SET "LoggerID" = NULL WHERE "DeviceId" = 'AWLCR-ESP32-001';
-- DELETE FROM "MstLogger" WHERE "LoggerCode" = 'AWLC-PKB-002';
-- COMMIT;

-- ============================================================================
-- RINGKASAN
-- ============================================================================
--   LoggerCode        : AWLC-PKB-002
--   NamaLogger        : AWLCR-ESP32-001
--   Lokasi            : Pos 2 PT RSUP Central KM9 (-0.3638889, 103.4896549)
--   MQTTTopic         : rsup/wad/devices/AWLCR-ESP32-001/telemetry
--   Sensor            : RAIN02 (Zhafira, GPIO27) + TMAK02 (AJ-SR04M, GPIO18/19)
--   Parameter         : RAIN_TIP (tip->mm), TMAK_DISTANCE (cm->cm)
--   Kalibrasi         : TIP_FACTOR 0.7 mm/tip; TMAK SCALE -1 OFFSET 200 cm
--   Firmware          : AWLCR004_ESP32_LITE_v1.0.0 (build .build-1.0.1)
