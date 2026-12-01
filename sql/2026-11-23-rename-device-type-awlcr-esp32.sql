-- [RENAME 2026-11-26] Skrip pra-rilis: UPDATE pada "IotDeviceAgent".
-- Jalankan HANYA sebelum sql/2026-11-26-rename-tables-mst-utl-trn.sql; setelah
-- rename skrip ini GAGAL (nama baru: MstIotDeviceAgent).
-- ============================================================
-- Ganti label tipe perangkat ESP32 dari DATALOGGER ke AWLCR_ESP32
--
-- Latar belakang:
--   Firmware EnvMonitor_HelpDesk_ASD mengirim deviceType "AWLCR_ESP32".
--   Validasi heartbeat menolak 400 bila DeviceType profil berbeda.
--
-- JANGAN jalankan tanpa persetujuan. Profil lama yang masih DATALOGGER
-- harus diubah agar unit fisik dapat heartbeat setelah firmware baru.
-- Cara pakai:
--   1. Jalankan LANGKAH 1 (read only), periksa daftar perangkat.
--   2. Jalankan LANGKAH 2 dalam satu transaksi; periksa hasil.
--   3. COMMIT hanya jika hasil sesuai, atau ROLLBACK.
-- ============================================================


-- ------------------------------------------------------------
-- LANGKAH 1 - DRY RUN (read only)
-- ------------------------------------------------------------
SELECT a."DeviceId",
       a."Name",
       a."DeviceType",
       a."Platform",
       a."BoardType",
       a."Status",
       a."IsActive"
FROM "IotDeviceAgent" a
WHERE a."BoardType" = 'esp32-devkit-v1'
   OR a."DeviceType" = 'DATALOGGER'
ORDER BY a."DeviceId";


-- ------------------------------------------------------------
-- LANGKAH 2 - UPDATE
-- ------------------------------------------------------------
BEGIN;

CREATE TABLE IF NOT EXISTS "IotDeviceTypeBackup_20261123" AS
SELECT "Id", "DeviceId", "DeviceType", now() AS "BackedUpAt"
FROM "IotDeviceAgent"
WHERE "DeviceType" = 'DATALOGGER';

UPDATE "IotDeviceAgent"
SET "DeviceType" = 'AWLCR_ESP32',
    "UpdatedAt" = now()
WHERE "DeviceType" = 'DATALOGGER';

SELECT a."DeviceId", a."DeviceType", a."Platform", a."BoardType"
FROM "IotDeviceAgent" a
WHERE a."Id" IN (SELECT "Id" FROM "IotDeviceTypeBackup_20261123")
ORDER BY a."DeviceId";

COMMIT;
-- ROLLBACK;


-- ------------------------------------------------------------
-- ROLLBACK SETELAH COMMIT
-- ------------------------------------------------------------
-- BEGIN;
-- UPDATE "IotDeviceAgent" a
-- SET "DeviceType" = 'DATALOGGER',
--     "UpdatedAt" = now()
-- FROM "IotDeviceTypeBackup_20261123" b
-- WHERE a."Id" = b."Id";
-- COMMIT;
