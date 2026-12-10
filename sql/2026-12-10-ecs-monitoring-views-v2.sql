-- Migration: Redesigned ECS monitoring views with unified Internal + Vendor structure
-- Views now combine data from:
--   - INTERNAL: AWLC-PKB-001 (OTA-capable device with RAIN_TIP, TMAK_DISTANCE, etc.)
--   - VENDOR: RSUP-AWS-01 (weather station), RSUP-AWQ-01 (water quality), 
--             GHS/RSTM/RSUP-LPA-* (LPA sensors)
--
-- Views created:
--   vw_ECSMonCurahHujan - Unified rainfall from all sources
--   vw_ECSMonTmak       - Unified water level from all sources  
--   vw_ECSMonTmat       - Unified water temperature from all sources
--   vw_ECSMonAllSensors - Combined view of all monitoring parameters

BEGIN;

-- Drop old views first
DROP VIEW IF EXISTS public."vw_ECSMonCurahHujan";
DROP VIEW IF EXISTS public."vw_ECSMonTmak";
DROP VIEW IF EXISTS public."vw_ECSMonTmat";

-- vw_ECSMonCurahHujan: Unified rainfall monitoring
-- Combines RAIN_TIP (Internal), RAIN (AWS Vendor), LPA_RAIN_NOW (LPA Vendor)
-- Format: Tanggal, KodePersil, Pagi, Sore, KoordinatX, KoordinatY, UserID, SourceType, DeviceType
CREATE OR REPLACE VIEW public."vw_ECSMonCurahHujan" AS
SELECT
    k."TanggalSensor"::date AS "Tanggal",
    k."LoggerCode" AS "KodePersil",
    -- Pagi = readings before 12:00, Sore = readings 12:00 and after
    CASE
        WHEN EXTRACT(HOUR FROM k."TanggalSensor" AT TIME ZONE 'Asia/Jakarta') < 12 
        THEN k."NilaiKalibrasi"
        ELSE NULL
    END AS "Pagi",
    CASE
        WHEN EXTRACT(HOUR FROM k."TanggalSensor" AT TIME ZONE 'Asia/Jakarta') >= 12 
        THEN k."NilaiKalibrasi"
        ELSE NULL
    END AS "Sore",
    k."Longitude"::varchar AS "KoordinatX",
    k."Latitude"::varchar AS "KoordinatY",
    'system' AS "UserID",
    k."SourceType",
    CASE 
        WHEN k."LoggerCode" LIKE 'AWLC-%' THEN 'INTERNAL_OTA'
        WHEN k."LoggerCode" LIKE '%-AWS-%' THEN 'VENDOR_AWS'
        WHEN k."LoggerCode" LIKE '%-LPA-%' THEN 'VENDOR_LPA'
        WHEN k."LoggerCode" LIKE '%-AWQ-%' THEN 'VENDOR_AWQ'
        ELSE 'VENDOR_OTHER'
    END AS "DeviceType",
    k."ParameterCode" AS "SensorParameter"
FROM "vw_WadLoggerKalibrasi" k
WHERE k."ParameterCode" IN ('RAIN_TIP', 'RAIN', 'LPA_RAIN_NOW')
  AND k."NilaiKalibrasi" IS NOT NULL
  AND k."StatusKalibrasi" = 'OK';

-- vw_ECSMonTmak: Unified water level (Tinggi Muka Air) monitoring
-- Combines TMAK_DISTANCE from Internal and any vendor TMAK sensors
CREATE OR REPLACE VIEW public."vw_ECSMonTmak" AS
SELECT
    k."TanggalSensor"::date AS "Tanggal",
    k."LoggerCode" AS "KodeBlok",
    k."NilaiKalibrasi" AS "Nilai",
    k."Longitude"::varchar AS "KoordinatX",
    k."Latitude"::varchar AS "KoordinatY",
    k."KeteranganKalibrasi" AS "Ket",
    'system' AS "UserID",
    NULL AS "KodeWilayah",
    k."SourceType",
    CASE 
        WHEN k."LoggerCode" LIKE 'AWLC-%' THEN 'INTERNAL_OTA'
        WHEN k."LoggerCode" LIKE '%-AWS-%' THEN 'VENDOR_AWS'
        WHEN k."LoggerCode" LIKE '%-LPA-%' THEN 'VENDOR_LPA'
        ELSE 'VENDOR_OTHER'
    END AS "DeviceType",
    k."ParameterCode" AS "SensorParameter",
    k."Satuan"
FROM "vw_WadLoggerKalibrasi" k
WHERE k."ParameterCode" IN ('TMAK_DISTANCE', 'LPA_TMAT')
  AND k."NilaiKalibrasi" IS NOT NULL
  AND k."StatusKalibrasi" = 'OK';

-- vw_ECSMonTmat: Water temperature monitoring from all sources
-- Combines TEMPERATURE, WATER_TEMPERATURE, LPA_BOX_TEMP from all devices
CREATE OR REPLACE VIEW public."vw_ECSMonTmat" AS
SELECT
    k."TanggalSensor"::date AS "Tanggal",
    k."LoggerCode" AS "KodePersil",
    NULL AS "KodeWilayah",
    k."NilaiKalibrasi" AS "Nilai",
    k."Longitude"::varchar AS "KoordinatX",
    k."Latitude"::varchar AS "KoordinatY",
    k."KeteranganKalibrasi" AS "ket",
    k."SourceType",
    CASE 
        WHEN k."LoggerCode" LIKE 'AWLC-%' THEN 'INTERNAL_OTA'
        WHEN k."LoggerCode" LIKE '%-AWS-%' THEN 'VENDOR_AWS'
        WHEN k."LoggerCode" LIKE '%-LPA-%' THEN 'VENDOR_LPA'
        WHEN k."LoggerCode" LIKE '%-AWQ-%' THEN 'VENDOR_AWQ'
        ELSE 'VENDOR_OTHER'
    END AS "DeviceType",
    k."ParameterCode" AS "SensorParameter",
    k."Satuan"
FROM "vw_WadLoggerKalibrasi" k
WHERE k."ParameterCode" IN ('TEMPERATURE', 'WATER_TEMPERATURE', 'LPA_BOX_TEMP', 'LPA_SOIL_TEMP')
  AND k."NilaiKalibrasi" IS NOT NULL
  AND k."StatusKalibrasi" = 'OK';

-- vw_ECSMonAllSensors: Combined view of all monitoring parameters
-- Useful for dashboard and cross-parameter analysis
CREATE OR REPLACE VIEW public."vw_ECSMonAllSensors" AS
SELECT
    k."TanggalSensor"::date AS "Tanggal",
    k."TanggalSensor" AS "Waktu",
    k."LoggerCode",
    k."NamaLogger",
    k."Lokasi",
    k."Latitude",
    k."Longitude",
    k."SourceType",
    CASE 
        WHEN k."LoggerCode" LIKE 'AWLC-%' THEN 'INTERNAL_OTA'
        WHEN k."LoggerCode" LIKE '%-AWS-%' THEN 'VENDOR_AWS'
        WHEN k."LoggerCode" LIKE '%-LPA-%' THEN 'VENDOR_LPA'
        WHEN k."LoggerCode" LIKE '%-AWQ-%' THEN 'VENDOR_AWQ'
        ELSE 'VENDOR_OTHER'
    END AS "DeviceType",
    k."ParameterCode",
    k."NamaParameter",
    k."NilaiKalibrasi" AS "Nilai",
    k."Satuan",
    k."StatusKalibrasi",
    -- Categorize parameter type
    CASE
        WHEN k."ParameterCode" IN ('RAIN_TIP', 'RAIN', 'LPA_RAIN_NOW') THEN 'CURAH_HUJAN'
        WHEN k."ParameterCode" IN ('TMAK_DISTANCE') THEN 'TMA'
        WHEN k."ParameterCode" IN ('TEMPERATURE', 'WATER_TEMPERATURE', 'LPA_BOX_TEMP', 'LPA_SOIL_TEMP') THEN 'SUHU'
        WHEN k."ParameterCode" IN ('HUMIDITY', 'LPA_BOX_HUM', 'LPA_SM', 'SOIL_MOISTURE') THEN 'KELEMBAPAN'
        WHEN k."ParameterCode" IN ('PH', 'LPA_PH') THEN 'PH'
        WHEN k."ParameterCode" IN ('DO', 'BOD1', 'BOD5', 'COD', 'EC') THEN 'KUALITAS_AIR'
        WHEN k."ParameterCode" IN ('WIND_SPEED', 'WIND_DIRECTION', 'PRESSURE', 'SOLAR', 'DEW_POINT', 'ETO', 'SUNSHINE_DURATION') THEN 'METEOROLOGI'
        ELSE 'LAINNYA'
    END AS "KategoriParameter"
FROM "vw_WadLoggerKalibrasi" k
WHERE k."NilaiKalibrasi" IS NOT NULL
  AND k."StatusKalibrasi" = 'OK';

COMMIT;
