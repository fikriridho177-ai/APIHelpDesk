-- Tanggal pada vw_WadMon* dipotong memakai zona waktu koneksi (produksi: America/New_York),
-- sehingga sekitar separuh hari WIB masuk ke tanggal sebelumnya. Dikunci ke Asia/Jakarta
-- supaya sama dengan pembagian Pagi/Sore di view yang sama dan dengan vw_WadLoggerDaily.
--
-- Jalankan hanya setelah data TrnLoggerRawHdr."TanggalSensor" diperbaiki
-- (lihat sql/2026-12-15-fix-raw-timestamp-offset.sql).

BEGIN;

CREATE OR REPLACE VIEW public."vw_WadMonCurahHujan" AS
SELECT ("TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date AS "Tanggal",
    "LoggerCode" AS "KodePersil",
    CASE
        WHEN EXTRACT(hour FROM ("TanggalSensor" AT TIME ZONE 'Asia/Jakarta')) < 12 THEN "NilaiKalibrasi"
        ELSE NULL::numeric
    END AS "Pagi",
    CASE
        WHEN EXTRACT(hour FROM ("TanggalSensor" AT TIME ZONE 'Asia/Jakarta')) >= 12 THEN "NilaiKalibrasi"
        ELSE NULL::numeric
    END AS "Sore",
    "Longitude"::varchar AS "KoordinatX",
    "Latitude"::varchar AS "KoordinatY",
    'system'::text AS "UserID",
    "SourceType",
    CASE
        WHEN "LoggerCode"::text LIKE 'AWLC-%' THEN 'INTERNAL_OTA'
        WHEN "LoggerCode"::text LIKE '%-AWS-%' THEN 'VENDOR_AWS'
        WHEN "LoggerCode"::text LIKE '%-LPA-%' THEN 'VENDOR_LPA'
        WHEN "LoggerCode"::text LIKE '%-AWQ-%' THEN 'VENDOR_AWQ'
        ELSE 'VENDOR_OTHER'
    END AS "DeviceType",
    "ParameterCode" AS "SensorParameter"
FROM "vw_WadLoggerKalibrasi" k
WHERE "ParameterCode"::text IN ('RAIN_TIP', 'RAIN', 'LPA_RAIN_NOW')
  AND "NilaiKalibrasi" IS NOT NULL
  AND "StatusKalibrasi" = 'OK';

CREATE OR REPLACE VIEW public."vw_WadMonTmak" AS
SELECT ("TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date AS "Tanggal",
    "LoggerCode" AS "KodeBlok",
    "NilaiKalibrasi" AS "Nilai",
    "Longitude"::varchar AS "KoordinatX",
    "Latitude"::varchar AS "KoordinatY",
    "KeteranganKalibrasi" AS "Ket",
    'system'::text AS "UserID",
    NULL::text AS "KodeWilayah",
    "SourceType",
    CASE
        WHEN "LoggerCode"::text LIKE 'AWLC-%' THEN 'INTERNAL_OTA'
        WHEN "LoggerCode"::text LIKE '%-AWS-%' THEN 'VENDOR_AWS'
        WHEN "LoggerCode"::text LIKE '%-LPA-%' THEN 'VENDOR_LPA'
        ELSE 'VENDOR_OTHER'
    END AS "DeviceType",
    "ParameterCode" AS "SensorParameter",
    "Satuan"
FROM "vw_WadLoggerKalibrasi" k
WHERE "ParameterCode"::text IN ('TMAK_DISTANCE', 'LPA_TMAT')
  AND "NilaiKalibrasi" IS NOT NULL
  AND "StatusKalibrasi" = 'OK';

CREATE OR REPLACE VIEW public."vw_WadMonTmat" AS
SELECT ("TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date AS "Tanggal",
    "LoggerCode" AS "KodePersil",
    NULL::text AS "KodeWilayah",
    "NilaiKalibrasi" AS "Nilai",
    "Longitude"::varchar AS "KoordinatX",
    "Latitude"::varchar AS "KoordinatY",
    "KeteranganKalibrasi" AS ket,
    "SourceType",
    CASE
        WHEN "LoggerCode"::text LIKE 'AWLC-%' THEN 'INTERNAL_OTA'
        WHEN "LoggerCode"::text LIKE '%-AWS-%' THEN 'VENDOR_AWS'
        WHEN "LoggerCode"::text LIKE '%-LPA-%' THEN 'VENDOR_LPA'
        WHEN "LoggerCode"::text LIKE '%-AWQ-%' THEN 'VENDOR_AWQ'
        ELSE 'VENDOR_OTHER'
    END AS "DeviceType",
    "ParameterCode" AS "SensorParameter",
    "Satuan"
FROM "vw_WadLoggerKalibrasi" k
WHERE "ParameterCode"::text = 'LPA_TMAT'
  AND "NilaiKalibrasi" IS NOT NULL
  AND "StatusKalibrasi" = 'OK';

CREATE OR REPLACE VIEW public."vw_WadMonAllSensors" AS
SELECT ("TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date AS "Tanggal",
    "TanggalSensor" AS "Waktu",
    "LoggerCode",
    "NamaLogger",
    "Lokasi",
    "Latitude",
    "Longitude",
    "SourceType",
    CASE
        WHEN "LoggerCode"::text LIKE 'AWLC-%' THEN 'INTERNAL_OTA'
        WHEN "LoggerCode"::text LIKE '%-AWS-%' THEN 'VENDOR_AWS'
        WHEN "LoggerCode"::text LIKE '%-LPA-%' THEN 'VENDOR_LPA'
        WHEN "LoggerCode"::text LIKE '%-AWQ-%' THEN 'VENDOR_AWQ'
        ELSE 'VENDOR_OTHER'
    END AS "DeviceType",
    "ParameterCode",
    "NamaParameter",
    "NilaiKalibrasi" AS "Nilai",
    "Satuan",
    "StatusKalibrasi",
    CASE
        WHEN "ParameterCode"::text IN ('RAIN_TIP', 'RAIN', 'LPA_RAIN_NOW') THEN 'CURAH_HUJAN'
        WHEN "ParameterCode"::text = 'TMAK_DISTANCE' THEN 'TMA'
        WHEN "ParameterCode"::text IN ('TEMPERATURE', 'WATER_TEMPERATURE', 'LPA_BOX_TEMP', 'LPA_SOIL_TEMP') THEN 'SUHU'
        WHEN "ParameterCode"::text IN ('HUMIDITY', 'LPA_BOX_HUM', 'LPA_SM', 'SOIL_MOISTURE') THEN 'KELEMBAPAN'
        WHEN "ParameterCode"::text IN ('PH', 'LPA_PH') THEN 'PH'
        WHEN "ParameterCode"::text IN ('DO', 'BOD1', 'BOD5', 'COD', 'EC') THEN 'KUALITAS_AIR'
        WHEN "ParameterCode"::text IN ('WIND_SPEED', 'WIND_DIRECTION', 'PRESSURE', 'SOLAR', 'DEW_POINT', 'ETO', 'SUNSHINE_DURATION') THEN 'METEOROLOGI'
        ELSE 'LAINNYA'
    END AS "KategoriParameter"
FROM "vw_WadLoggerKalibrasi" k
WHERE "NilaiKalibrasi" IS NOT NULL
  AND "StatusKalibrasi" = 'OK';

COMMIT;
