-- Migration: 2026-12-10-iot-wad-view-indexes-and-naming.sql
-- Purpose: 
--   1. Add indexes on underlying tables for view performance
--   2. Standardize view naming convention
-- Rollback: See comments at end of file

BEGIN;
SELECT pg_advisory_xact_lock(20261210, 1);

-- ============================================================
-- PART 1: INDEXES ON UNDERLYING TABLES
-- ============================================================
-- Regular views cannot have indexes (they're stored queries).
-- Add indexes on the tables that views query most frequently.

-- Index for vw_WadLoggerKalibrasi and monitoring views
-- Supports: JOIN on LoggerID, SensorParameterID filter, TanggalSensor range
-- Note: TrnLoggerRawDtl links to TrnLoggerRawHdr via RawID, then to MstLogger via LoggerID
CREATE INDEX IF NOT EXISTS idx_trnloggerrawdtl_rawid_sensorparameterid
ON "TrnLoggerRawDtl" ("RawID", "SensorParameterID");

-- Index for vw_WadDashboard (latest payload per logger)
-- Supports: LATERAL join with ORDER BY "ReceivedAt" DESC
-- Note: idx_TrnLoggerRawHdr_ReceivedAt already exists, adding composite for LoggerID+ReceivedAt
CREATE INDEX IF NOT EXISTS idx_trnloggerrawhdr_loggerid_receivedat
ON "TrnLoggerRawHdr" ("LoggerID", "ReceivedAt" DESC);

-- Index for MstSensorParameter lookups
-- Note: idx_MstSensorParameter_ParameterCode already exists
CREATE INDEX IF NOT EXISTS idx_mstsensorparameter_parametercode_aktif
ON "MstSensorParameter" ("ParameterCode") WHERE "Aktif" = true;

-- Index for MstKalibrasi lookups
-- Note: idx_MstKalibrasi_SensorParameterID already exists, adding composite for active calibrations
CREATE INDEX IF NOT EXISTS idx_mstkalibrasi_sensorparameterid_aktif
ON "MstKalibrasi" ("SensorParameterID") WHERE "Aktif" = true;

-- Index for MstLogger lookups
CREATE INDEX IF NOT EXISTS idx_mstlogger_loggercode
ON "MstLogger" ("LoggerCode");

-- ============================================================
-- PART 2: VIEW NAMING STANDARDIZATION
-- ============================================================
-- Convention: vw_<Domain><Purpose>
-- - WAD domain: vw_Wad...
-- - IoT domain: vw_Iot...
-- - ECS domain: vw_ECS... (legacy compatibility)

-- Rename ECS monitoring views to follow convention
-- Old: vw_ECSMonCurahHujan → New: vw_WadMonCurahHujan
ALTER VIEW public."vw_ECSMonCurahHujan" RENAME TO "vw_WadMonCurahHujan";

-- Old: vw_ECSMonTmak → New: vw_WadMonTmak
ALTER VIEW public."vw_ECSMonTmak" RENAME TO "vw_WadMonTmak";

-- Old: vw_ECSMonTmat → New: vw_WadMonTmat
ALTER VIEW public."vw_ECSMonTmat" RENAME TO "vw_WadMonTmat";

-- Old: vw_ECSMonAllSensors → New: vw_WadMonAllSensors
ALTER VIEW public."vw_ECSMonAllSensors" RENAME TO "vw_WadMonAllSensors";

COMMIT;

-- ============================================================
-- ROLLBACK SCRIPT (run separately if needed)
-- ============================================================
/*
BEGIN;
SELECT pg_advisory_xact_lock(20261210, 2);

-- Drop indexes
DROP INDEX IF EXISTS idx_trnloggerrawdtl_rawid_sensorparameterid;
DROP INDEX IF EXISTS idx_trnloggerrawhdr_loggerid_receivedat;
DROP INDEX IF EXISTS idx_mstsensorparameter_parametercode_aktif;
DROP INDEX IF EXISTS idx_mstkalibrasi_sensorparameterid_aktif;
DROP INDEX IF EXISTS idx_mstlogger_loggercode;

-- Rename views back to old names
ALTER VIEW public."vw_WadMonCurahHujan" RENAME TO "vw_ECSMonCurahHujan";
ALTER VIEW public."vw_WadMonTmak" RENAME TO "vw_ECSMonTmak";
ALTER VIEW public."vw_WadMonTmat" RENAME TO "vw_ECSMonTmat";
ALTER VIEW public."vw_WadMonAllSensors" RENAME TO "vw_ECSMonAllSensors";

COMMIT;
*/
