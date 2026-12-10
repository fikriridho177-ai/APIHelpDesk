/* ============================================================================
   OPTIMIZED VIEWS: Lightweight views for portal/dashboard
   
   Views ini dirancang agar lebih cepat dari vw_WadLoggerKalibrasi yang kompleks.
   Gunakan view ini untuk dashboard, monitoring realtime, dan summary.
   
   ============================================================================ */

-- ============================================================================
-- VIEW 1: vw_WadLoggerLatest
-- Deskripsi: Baca terakhir per logger + parameter (untuk dashboard realtime)
-- Performance: Cepat karena hanya ambil 1 row per logger+parameter
-- ============================================================================
CREATE OR REPLACE VIEW "vw_WadLoggerLatest" AS
SELECT DISTINCT ON (l."LoggerCode", sp."ParameterCode")
    l."LoggerCode",
    l."NamaLogger",
    l."Lokasi",
    l."Latitude",
    l."Longitude",
    l."SourceType",
    sp."ParameterCode",
    sp."NamaParameter",
    sp."OutputUnit" AS "Satuan",
    h."TanggalSensor" AS "WaktuData",
    d."RawValue" AS "NilaiMentah",
    CASE
        WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
        WHEN sp."ParameterCode" = 'RAIN_TIP'
            THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
        ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
    END AS "NilaiKalibrasi",
    CASE
        WHEN k."KalibrasiID" IS NULL THEN 'TANPA_KALIBRASI'
        WHEN d."RawValue" IS NULL THEN 'RAW_NULL'
        ELSE 'OK'
    END AS "StatusKalibrasi",
    EXTRACT(EPOCH FROM (now() AT TIME ZONE 'UTC' - h."ReceivedAt"))::INTEGER AS "DelayDetik"
FROM "TrnLoggerRawHdr" h
INNER JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
INNER JOIN "MstLogger" l ON l."LoggerID" = h."LoggerID"
INNER JOIN "MstSensorParameter" sp ON sp."SensorParameterID" = d."SensorParameterID"
LEFT JOIN LATERAL (
    SELECT k1."KalibrasiID", k1."BerlakuMulai", k1."BerlakuSampai"
    FROM "MstKalibrasi" k1
    WHERE k1."SensorParameterID" = d."SensorParameterID"
      AND k1."BerlakuMulai" <= h."TanggalSensor"
      AND (k1."BerlakuSampai" IS NULL OR k1."BerlakuSampai" >= h."TanggalSensor")
    ORDER BY k1."BerlakuMulai" DESC LIMIT 1
) k ON TRUE
LEFT JOIN LATERAL (
    SELECT
        MAX(CASE WHEN kp."NamaParameter" = 'SCALE' THEN kp."NilaiParameter" END) AS "ScaleValue",
        MAX(CASE WHEN kp."NamaParameter" = 'OFFSET' THEN kp."NilaiParameter" END) AS "OffsetValue",
        MAX(CASE WHEN kp."NamaParameter" = 'TIP_FACTOR' THEN kp."NilaiParameter" END) AS "TipFactor"
    FROM "MstKalibrasiParameter" kp
    WHERE kp."KalibrasiID" = k."KalibrasiID"
) p ON TRUE
WHERE l."Aktif" = TRUE
ORDER BY l."LoggerCode", sp."ParameterCode", h."TanggalSensor" DESC;

-- ============================================================================
-- VIEW 2: vw_WadLoggerHourly
-- Deskripsi: Data per jam (avg, min, max) - untuk grafik hourly
-- Performance: Lebih cepat karena data sudah di-aggregate per jam
-- ============================================================================
CREATE OR REPLACE VIEW "vw_WadLoggerHourly" AS
SELECT
    l."LoggerCode",
    l."NamaLogger",
    l."Lokasi",
    l."SourceType",
    sp."ParameterCode",
    sp."NamaParameter",
    sp."OutputUnit" AS "Satuan",
    date_trunc('hour', h."TanggalSensor") AS "JamData",
    COUNT(d."RawDtlID") AS "JumlahBaca",
    AVG(d."RawValue")::NUMERIC(18,4) AS "RataMentah",
    MIN(d."RawValue")::NUMERIC(18,4) AS "MinMentah",
    MAX(d."RawValue")::NUMERIC(18,4) AS "MaxMentah",
    AVG(
        CASE
            WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
            WHEN sp."ParameterCode" = 'RAIN_TIP'
                THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
            ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
        END
    )::NUMERIC(18,4) AS "RataKalibrasi",
    MIN(
        CASE
            WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
            WHEN sp."ParameterCode" = 'RAIN_TIP'
                THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
            ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
        END
    )::NUMERIC(18,4) AS "MinKalibrasi",
    MAX(
        CASE
            WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
            WHEN sp."ParameterCode" = 'RAIN_TIP'
                THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
            ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
        END
    )::NUMERIC(18,4) AS "MaxKalibrasi"
FROM "TrnLoggerRawHdr" h
INNER JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
INNER JOIN "MstLogger" l ON l."LoggerID" = h."LoggerID"
INNER JOIN "MstSensorParameter" sp ON sp."SensorParameterID" = d."SensorParameterID"
LEFT JOIN LATERAL (
    SELECT k1."KalibrasiID"
    FROM "MstKalibrasi" k1
    WHERE k1."SensorParameterID" = d."SensorParameterID"
      AND k1."BerlakuMulai" <= h."TanggalSensor"
      AND (k1."BerlakuSampai" IS NULL OR k1."BerlakuSampai" >= h."TanggalSensor")
    ORDER BY k1."BerlakuMulai" DESC LIMIT 1
) k ON TRUE
LEFT JOIN LATERAL (
    SELECT
        MAX(CASE WHEN kp."NamaParameter" = 'SCALE' THEN kp."NilaiParameter" END) AS "ScaleValue",
        MAX(CASE WHEN kp."NamaParameter" = 'OFFSET' THEN kp."NilaiParameter" END) AS "OffsetValue",
        MAX(CASE WHEN kp."NamaParameter" = 'TIP_FACTOR' THEN kp."NilaiParameter" END) AS "TipFactor"
    FROM "MstKalibrasiParameter" kp
    WHERE kp."KalibrasiID" = k."KalibrasiID"
) p ON TRUE
WHERE l."Aktif" = TRUE
  AND h."TanggalSensor" <= now() + INTERVAL '7 hours'
GROUP BY l."LoggerCode", l."NamaLogger", l."Lokasi", l."SourceType",
         sp."ParameterCode", sp."NamaParameter", sp."OutputUnit",
         date_trunc('hour', h."TanggalSensor");

-- ============================================================================
-- VIEW 3: vw_WadLoggerDaily
-- Deskripsi: Data per hari (avg, min, max, sum) - untuk laporan harian
-- Performance: Sangat cepat karena data di-aggregate per hari
-- ============================================================================
CREATE OR REPLACE VIEW "vw_WadLoggerDaily" AS
SELECT
    l."LoggerCode",
    l."NamaLogger",
    l."Lokasi",
    l."SourceType",
    sp."ParameterCode",
    sp."NamaParameter",
    sp."OutputUnit" AS "Satuan",
    (h."TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date AS "TanggalData",
    COUNT(d."RawDtlID") AS "JumlahBaca",
    AVG(d."RawValue")::NUMERIC(18,4) AS "RataMentah",
    MIN(d."RawValue")::NUMERIC(18,4) AS "MinMentah",
    MAX(d."RawValue")::NUMERIC(18,4) AS "MaxMentah",
    AVG(
        CASE
            WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
            WHEN sp."ParameterCode" = 'RAIN_TIP'
                THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
            ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
        END
    )::NUMERIC(18,4) AS "RataKalibrasi",
    MIN(
        CASE
            WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
            WHEN sp."ParameterCode" = 'RAIN_TIP'
                THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
            ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
        END
    )::NUMERIC(18,4) AS "MinKalibrasi",
    MAX(
        CASE
            WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
            WHEN sp."ParameterCode" = 'RAIN_TIP'
                THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
            ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
        END
    )::NUMERIC(18,4) AS "MaxKalibrasi",
    SUM(
        CASE
            WHEN sp."ParameterCode" IN ('RAIN', 'RAIN_TIP', 'LPA_RAIN_HOUR') 
                 AND k."KalibrasiID" IS NOT NULL 
                 AND d."RawValue" IS NOT NULL
            THEN
                CASE
                    WHEN sp."ParameterCode" = 'RAIN_TIP'
                        THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
                    ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
                END
            ELSE 0
        END
    )::NUMERIC(18,4) AS "TotalHujan"
FROM "TrnLoggerRawHdr" h
INNER JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
INNER JOIN "MstLogger" l ON l."LoggerID" = h."LoggerID"
INNER JOIN "MstSensorParameter" sp ON sp."SensorParameterID" = d."SensorParameterID"
LEFT JOIN LATERAL (
    SELECT k1."KalibrasiID"
    FROM "MstKalibrasi" k1
    WHERE k1."SensorParameterID" = d."SensorParameterID"
      AND k1."BerlakuMulai" <= h."TanggalSensor"
      AND (k1."BerlakuSampai" IS NULL OR k1."BerlakuSampai" >= h."TanggalSensor")
    ORDER BY k1."BerlakuMulai" DESC LIMIT 1
) k ON TRUE
LEFT JOIN LATERAL (
    SELECT
        MAX(CASE WHEN kp."NamaParameter" = 'SCALE' THEN kp."NilaiParameter" END) AS "ScaleValue",
        MAX(CASE WHEN kp."NamaParameter" = 'OFFSET' THEN kp."NilaiParameter" END) AS "OffsetValue",
        MAX(CASE WHEN kp."NamaParameter" = 'TIP_FACTOR' THEN kp."NilaiParameter" END) AS "TipFactor"
    FROM "MstKalibrasiParameter" kp
    WHERE kp."KalibrasiID" = k."KalibrasiID"
) p ON TRUE
WHERE l."Aktif" = TRUE
  AND h."TanggalSensor" <= now() + INTERVAL '7 hours'
GROUP BY l."LoggerCode", l."NamaLogger", l."Lokasi", l."SourceType",
         sp."ParameterCode", sp."NamaParameter", sp."OutputUnit",
         (h."TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date;

-- ============================================================================
-- VIEW 4: vw_WadVendorSummary
-- Deskripsi: Summary khusus vendor (LPA, Sinaubumi) - pivot per logger
-- Performance: Cepat, hanya ambil data terbaru per logger dalam format pivot
-- ============================================================================
CREATE OR REPLACE VIEW "vw_WadVendorSummary" AS
SELECT
    l."LoggerCode",
    l."NamaLogger",
    l."Lokasi",
    l."SourceType",
    MAX(CASE WHEN sp."ParameterCode" = 'TEMPERATURE' THEN d."RawValue" END) AS "Temperature",
    MAX(CASE WHEN sp."ParameterCode" = 'HUMIDITY' THEN d."RawValue" END) AS "Humidity",
    MAX(CASE WHEN sp."ParameterCode" = 'RAIN' THEN d."RawValue" END) AS "Rain",
    MAX(CASE WHEN sp."ParameterCode" = 'LPA_SM' THEN d."RawValue" END) AS "SoilMoisture",
    MAX(CASE WHEN sp."ParameterCode" = 'LPA_BOX_TEMP' THEN d."RawValue" END) AS "BoxTemperature",
    MAX(CASE WHEN sp."ParameterCode" = 'LPA_BOX_HUM' THEN d."RawValue" END) AS "BoxHumidity",
    MAX(CASE WHEN sp."ParameterCode" = 'LPA_RAIN_HOUR' THEN d."RawValue" END) AS "RainPerHour",
    MAX(CASE WHEN sp."ParameterCode" = 'WATER_TEMPERATURE' THEN d."RawValue" END) AS "WaterTemperature",
    MAX(CASE WHEN sp."ParameterCode" = 'PH' THEN d."RawValue" END) AS "PH",
    MAX(CASE WHEN sp."ParameterCode" = 'DO' THEN d."RawValue" END) AS "DissolvedOxygen",
    MAX(CASE WHEN sp."ParameterCode" = 'WIND_SPEED' THEN d."RawValue" END) AS "WindSpeed",
    MAX(CASE WHEN sp."ParameterCode" = 'WIND_DIRECTION' THEN d."RawValue" END) AS "WindDirection",
    MAX(CASE WHEN sp."ParameterCode" = 'PRESSURE' THEN d."RawValue" END) AS "Pressure",
    MAX(CASE WHEN sp."ParameterCode" = 'SOLAR' THEN d."RawValue" END) AS "SolarRadiation",
    MAX(h."TanggalSensor") AS "LastUpdate",
    EXTRACT(EPOCH FROM (now() - MAX(h."TanggalSensor")))::INTEGER AS "AgeSeconds"
FROM (
    SELECT DISTINCT ON ("LoggerID") 
        "LoggerID", "RawID", "TanggalSensor"
    FROM "TrnLoggerRawHdr"
    ORDER BY "LoggerID", "TanggalSensor" DESC
) latest
INNER JOIN "TrnLoggerRawDtl" d ON d."RawID" = latest."RawID"
INNER JOIN "MstLogger" l ON l."LoggerID" = latest."LoggerID"
INNER JOIN "MstSensorParameter" sp ON sp."SensorParameterID" = d."SensorParameterID"
INNER JOIN "TrnLoggerRawHdr" h ON h."RawID" = latest."RawID"
WHERE l."Aktif" = TRUE
  AND l."SourceType" = 'VENDOR'
GROUP BY l."LoggerCode", l."NamaLogger", l."Lokasi", l."SourceType";

-- ============================================================================
-- VIEW 5: vw_WadDashboard
-- Deskripsi: Dashboard overview - semua logger dengan status dan data terakhir
-- Performance: Sangat cepat, hanya 1 row per logger
-- ============================================================================
CREATE OR REPLACE VIEW "vw_WadDashboard" AS
SELECT
    l."LoggerCode",
    l."NamaLogger",
    l."Lokasi",
    l."Latitude",
    l."Longitude",
    l."SourceType",
    l."IntervalMenit",
    l."Aktif",
    latest."TanggalSensor" AS "LastDataTime",
    latest."ReceivedAt" AS "LastReceivedTime",
    EXTRACT(EPOCH FROM (now() - latest."TanggalSensor"))::INTEGER AS "DataAgeSeconds",
    EXTRACT(EPOCH FROM (latest."ReceivedAt" - latest."TanggalSensor"))::INTEGER AS "DelayDetik",
    COALESCE(param_count.cnt, 0) AS "ParameterCount",
    CASE
        WHEN latest."TanggalSensor" IS NULL THEN 'NO_DATA'
        WHEN EXTRACT(EPOCH FROM (now() - latest."TanggalSensor")) > 3600 THEN 'STALE'
        ELSE 'ACTIVE'
    END AS "Status"
FROM "MstLogger" l
LEFT JOIN LATERAL (
    SELECT "TanggalSensor", "ReceivedAt"
    FROM "TrnLoggerRawHdr"
    WHERE "LoggerID" = l."LoggerID"
    ORDER BY "TanggalSensor" DESC
    LIMIT 1
) latest ON TRUE
LEFT JOIN (
    SELECT h."LoggerID", COUNT(DISTINCT d."SensorParameterID") as cnt
    FROM "TrnLoggerRawHdr" h
    INNER JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
    WHERE h."TanggalSensor" >= now() - INTERVAL '1 day'
    GROUP BY h."LoggerID"
) param_count ON param_count."LoggerID" = l."LoggerID"
WHERE l."Aktif" = TRUE;

-- ============================================================================
-- INDEXES: Tambahan index untuk performa view
-- ============================================================================
CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawHdr_LoggerID_TanggalSensor_DESC" 
    ON "TrnLoggerRawHdr"("LoggerID", "TanggalSensor" DESC);

CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawDtl_RawID_SensorParameterID" 
    ON "TrnLoggerRawDtl"("RawID", "SensorParameterID");

-- ============================================================================
-- GRANT: Berikan akses ke view baru (sesuaikan role)
-- ============================================================================
-- GRANT SELECT ON "vw_WadLoggerLatest" TO helpdesk_app;
-- GRANT SELECT ON "vw_WadLoggerHourly" TO helpdesk_app;
-- GRANT SELECT ON "vw_WadLoggerDaily" TO helpdesk_app;
-- GRANT SELECT ON "vw_WadVendorSummary" TO helpdesk_app;
-- GRANT SELECT ON "vw_WadDashboard" TO helpdesk_app;
