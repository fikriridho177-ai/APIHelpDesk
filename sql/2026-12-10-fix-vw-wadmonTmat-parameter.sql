-- Migration: 2026-12-10-fix-vw-wadmonTmat-parameter.sql
-- Purpose: Fix vw_WadMonTmat to read correct parameter
--   - BEFORE: Read TEMPERATURE parameters (wrong - this is for air/box/soil temperature)
--   - AFTER: Read LPA_TMAT parameter (Tinggi Muka Air Tanah / groundwater level)
-- 
-- Background:
--   Tmat = Tinggi Muka Air Tanah (groundwater level), measured in cm
--   The view was incorrectly reading temperature data instead of groundwater level
--   Correct parameter: LPA_TMAT (Tinggi Muka Air Tanah) from LPA devices
--
-- Rollback: See comments at end of file

BEGIN;
SELECT pg_advisory_xact_lock(20261210, 3);

-- Drop and recreate the view with correct parameter
DROP VIEW IF EXISTS public."vw_WadMonTmat";

CREATE OR REPLACE VIEW public."vw_WadMonTmat" AS
SELECT
    k."TanggalSensor"::date AS "Tanggal",
    k."LoggerCode" AS "KodePersil",
    NULL::text AS "KodeWilayah",
    k."NilaiKalibrasi" AS "Nilai",
    k."Longitude"::character varying AS "KoordinatX",
    k."Latitude"::character varying AS "KoordinatY",
    k."KeteranganKalibrasi" AS ket,
    k."SourceType",
    CASE
        WHEN k."LoggerCode"::text LIKE 'AWLC-%' THEN 'INTERNAL_OTA'
        WHEN k."LoggerCode"::text LIKE '%-AWS-%' THEN 'VENDOR_AWS'
        WHEN k."LoggerCode"::text LIKE '%-LPA-%' THEN 'VENDOR_LPA'
        WHEN k."LoggerCode"::text LIKE '%-AWQ-%' THEN 'VENDOR_AWQ'
        ELSE 'VENDOR_OTHER'
    END AS "DeviceType",
    k."ParameterCode" AS "SensorParameter",
    k."Satuan"
FROM "vw_WadLoggerKalibrasi" k
WHERE k."ParameterCode" = 'LPA_TMAT'  -- Tinggi Muka Air Tanah (groundwater level in cm)
  AND k."NilaiKalibrasi" IS NOT NULL
  AND k."StatusKalibrasi" = 'OK';

COMMENT ON VIEW public."vw_WadMonTmat" IS 
    'Tinggi Muka Air Tanah (Tmat) - Groundwater level monitoring from LPA devices. Reads LPA_TMAT parameter (cm). Source: vw_WadLoggerKalibrasi filtered for groundwater level.';

COMMIT;

-- ============================================================
-- ROLLBACK SCRIPT (run separately if needed)
-- ============================================================
/*
BEGIN;
SELECT pg_advisory_xact_lock(20261210, 4);

-- Restore old view with temperature parameters (incorrect)
DROP VIEW IF EXISTS public."vw_WadMonTmat";

CREATE OR REPLACE VIEW public."vw_WadMonTmat" AS
SELECT
    k."TanggalSensor"::date AS "Tanggal",
    k."LoggerCode" AS "KodePersil",
    NULL::text AS "KodeWilayah",
    k."NilaiKalibrasi" AS "Nilai",
    k."Longitude"::character varying AS "KoordinatX",
    k."Latitude"::character varying AS "KoordinatY",
    k."KeteranganKalibrasi" AS ket,
    k."SourceType",
    CASE
        WHEN k."LoggerCode"::text LIKE 'AWLC-%' THEN 'INTERNAL_OTA'
        WHEN k."LoggerCode"::text LIKE '%-AWS-%' THEN 'VENDOR_AWS'
        WHEN k."LoggerCode"::text LIKE '%-LPA-%' THEN 'VENDOR_LPA'
        WHEN k."LoggerCode"::text LIKE '%-AWQ-%' THEN 'VENDOR_AWQ'
        ELSE 'VENDOR_OTHER'
    END AS "DeviceType",
    k."ParameterCode" AS "SensorParameter",
    k."Satuan"
FROM "vw_WadLoggerKalibrasi" k
WHERE k."ParameterCode" IN ('TEMPERATURE', 'WATER_TEMPERATURE', 'LPA_BOX_TEMP', 'LPA_SOIL_TEMP')
  AND k."NilaiKalibrasi" IS NOT NULL
  AND k."StatusKalibrasi" = 'OK';

COMMIT;
*/
