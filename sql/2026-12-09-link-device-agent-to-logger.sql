-- Migration: Link MstIotDeviceAgent ke MstLogger
-- Tanggal: 2026-12-09
-- Deskripsi:
--   Tambah kolom LoggerID (nullable FK) di MstIotDeviceAgent agar
--   MstLogger menjadi hierarchy tertinggi untuk semua entitas IoT.
--
-- Dampak:
--   - Device agent INTERNAL linked langsung ke logger master
--   - Device agent tanpa logger (test unit) tetap NULL
--   - VENDOR logger tidak perlu device agent (tetap NULL)

-- 1. Tambah kolom LoggerID
ALTER TABLE "MstIotDeviceAgent"
ADD COLUMN "LoggerID" INTEGER NULL;

-- 2. FK ke MstLogger
ALTER TABLE "MstIotDeviceAgent"
ADD CONSTRAINT "FK_MstIotDeviceAgent_MstLogger"
FOREIGN KEY ("LoggerID") REFERENCES "MstLogger"("LoggerID");

-- 3. Index untuk query performa
CREATE INDEX "IX_MstIotDeviceAgent_LoggerID"
ON "MstIotDeviceAgent" ("LoggerID");

-- 4. Backfill: link device agent ke logger berdasarkan MQTT topic
-- Logger 1 (AWLC-PKB-001) memiliki MQTTTopic yang mengandung AWLCR-MEGA2560-001
UPDATE "MstIotDeviceAgent"
SET "LoggerID" = 1
WHERE "DeviceId" = 'AWLCR-MEGA2560-001';

-- Verifikasi
SELECT a."DeviceId", a."Name", a."LoggerID", l."LoggerCode", l."NamaLogger"
FROM "MstIotDeviceAgent" a
LEFT JOIN "MstLogger" l ON l."LoggerID" = a."LoggerID"
ORDER BY a."DeviceId";
