-- Migration: Create ECS monitoring views for WAD monitoring pages
-- These views map vw_WadLoggerKalibrasi data to the format expected by
-- WadMonitoringController and the frontend monitoring pages.
--
-- Views created:
--   vw_ECSMonCurahHujan - Rainfall monitoring (Pagi/Sore from RAIN_TIP, RAIN, LPA_RAIN_NOW)
--   vw_ECSMonTmak       - Water level monitoring (TMAK_DISTANCE)
--   vw_ECSMonTmat       - Water temperature/level monitoring (LPA_TMAT)

BEGIN;

-- vw_ECSMonCurahHujan: Curah hujan dari berbagai logger
-- Format: Tanggal, KodePersil, Pagi, Sore, KoordinatX, KoordinatY, UserID
-- UserID diset ke 'system' karena data berasal dari IoT otomatis
CREATE OR REPLACE VIEW public."vw_ECSMonCurahHujan" AS
SELECT
    k."TanggalSensor"::date AS "Tanggal",
    k."LoggerCode" AS "KodePersil",
    CASE
        WHEN EXTRACT(HOUR FROM k."TanggalSensor") < 12 THEN k."NilaiKalibrasi"
        ELSE NULL
    END AS "Pagi",
    CASE
        WHEN EXTRACT(HOUR FROM k."TanggalSensor") >= 12 THEN k."NilaiKalibrasi"
        ELSE NULL
    END AS "Sore",
    k."Longitude"::varchar AS "KoordinatX",
    k."Latitude"::varchar AS "KoordinatY",
    'system' AS "UserID"
FROM "vw_WadLoggerKalibrasi" k
WHERE k."ParameterCode" IN ('RAIN_TIP', 'RAIN', 'LPA_RAIN_NOW')
  AND k."NilaiKalibrasi" IS NOT NULL
  AND k."StatusKalibrasi" = 'OK';

-- vw_ECSMonTmak: Monitoring tinggi muka air (water level)
-- Format: Tanggal, KodeBlok, Nilai, KoordinatX, KoordinatY, Ket, UserID, KodeWilayah
CREATE OR REPLACE VIEW public."vw_ECSMonTmak" AS
SELECT
    k."TanggalSensor"::date AS "Tanggal",
    k."LoggerCode" AS "KodeBlok",
    k."NilaiKalibrasi" AS "Nilai",
    k."Longitude"::varchar AS "KoordinatX",
    k."Latitude"::varchar AS "KoordinatY",
    k."KeteranganKalibrasi" AS "Ket",
    'system' AS "UserID",
    NULL AS "KodeWilayah"
FROM "vw_WadLoggerKalibrasi" k
WHERE k."ParameterCode" = 'TMAK_DISTANCE'
  AND k."NilaiKalibrasi" IS NOT NULL
  AND k."StatusKalibrasi" = 'OK';

-- vw_ECSMonTmat: Monitoring suhu/parameter air dari LPA
-- Format: Tanggal, KodePersil, KodeWilayah, Nilai, KoordinatX, KoordinatY, ket
CREATE OR REPLACE VIEW public."vw_ECSMonTmat" AS
SELECT
    k."TanggalSensor"::date AS "Tanggal",
    k."LoggerCode" AS "KodePersil",
    NULL AS "KodeWilayah",
    k."NilaiKalibrasi" AS "Nilai",
    k."Longitude"::varchar AS "KoordinatX",
    k."Latitude"::varchar AS "KoordinatY",
    k."KeteranganKalibrasi" AS "ket"
FROM "vw_WadLoggerKalibrasi" k
WHERE k."ParameterCode" = 'LPA_TMAT'
  AND k."NilaiKalibrasi" IS NOT NULL
  AND k."StatusKalibrasi" = 'OK';

COMMIT;
