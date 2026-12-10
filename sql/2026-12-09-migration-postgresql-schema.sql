/* ============================================================================
   PostgreSQL Schema Migration: MyKTTATest (SQL Server) → helpdeskasd (PostgreSQL)
   
   Schema ini dibuat agar IDENTIK dengan struktur SQL Server MyKTTATest.
   
   ============================================================================ */

-- ============================================================================
-- 1. MstParameterCategory
-- ============================================================================
CREATE TABLE IF NOT EXISTS "MstParameterCategory" (
    "ParameterCategoryID" SERIAL PRIMARY KEY,
    "CategoryCode" VARCHAR(50) NOT NULL UNIQUE,
    "CategoryName" VARCHAR(100) NOT NULL,
    "DisplayOrder" INTEGER DEFAULT 0,
    "IsActive" BOOLEAN DEFAULT TRUE,
    "CreatedAt" TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS "idx_MstParameterCategory_CategoryCode" ON "MstParameterCategory"("CategoryCode");

-- ============================================================================
-- 2. MstLogger
-- ============================================================================
CREATE TABLE IF NOT EXISTS "MstLogger" (
    "LoggerID" SERIAL PRIMARY KEY,
    "LoggerCode" VARCHAR(50) NOT NULL UNIQUE,
    "NamaLogger" VARCHAR(100),
    "Lokasi" VARCHAR(200),
    "Latitude" NUMERIC(10, 7),
    "Longitude" NUMERIC(10, 7),
    "Controller" VARCHAR(50),
    "Communication" VARCHAR(50),
    "MQTTTopic" VARCHAR(150),
    "IntervalMenit" INTEGER,
    "Aktif" BOOLEAN DEFAULT TRUE,
    "CreatedBy" VARCHAR(50),
    "CreatedDate" TIMESTAMPTZ DEFAULT now(),
    "SourceType" VARCHAR(20)
);

CREATE INDEX IF NOT EXISTS "idx_MstLogger_LoggerCode" ON "MstLogger"("LoggerCode");
CREATE INDEX IF NOT EXISTS "idx_MstLogger_SourceType" ON "MstLogger"("SourceType");
CREATE INDEX IF NOT EXISTS "idx_MstLogger_Aktif" ON "MstLogger"("Aktif");

-- ============================================================================
-- 3. MstSensor
-- ============================================================================
CREATE TABLE IF NOT EXISTS "MstSensor" (
    "SensorID" SERIAL PRIMARY KEY,
    "LoggerID" INTEGER NOT NULL REFERENCES "MstLogger"("LoggerID") ON DELETE CASCADE,
    "SensorCode" VARCHAR(50) NOT NULL,
    "NamaSensor" VARCHAR(100),
    "Merk" VARCHAR(100),
    "Model" VARCHAR(100),
    "Interface" VARCHAR(50),
    "Aktif" BOOLEAN DEFAULT TRUE,
    "TanggalPasang" TIMESTAMPTZ,
    "Keterangan" VARCHAR(250),
    "CreatedBy" VARCHAR(50),
    "CreatedDate" TIMESTAMPTZ DEFAULT now(),
    UNIQUE("LoggerID", "SensorCode")
);

CREATE INDEX IF NOT EXISTS "idx_MstSensor_LoggerID" ON "MstSensor"("LoggerID");

-- ============================================================================
-- 4. MstSensorParameter
-- ============================================================================
CREATE TABLE IF NOT EXISTS "MstSensorParameter" (
    "SensorParameterID" SERIAL PRIMARY KEY,
    "SensorID" INTEGER NOT NULL REFERENCES "MstSensor"("SensorID") ON DELETE CASCADE,
    "ParameterCode" VARCHAR(50) NOT NULL,
    "NamaParameter" VARCHAR(100),
    "JenisParameter" VARCHAR(50),
    "RawUnit" VARCHAR(20),
    "OutputUnit" VARCHAR(20),
    "Aktif" BOOLEAN DEFAULT TRUE,
    "CreatedBy" VARCHAR(50),
    "CreatedDate" TIMESTAMPTZ DEFAULT now(),
    "ParameterCategoryID" INTEGER REFERENCES "MstParameterCategory"("ParameterCategoryID")
);

CREATE INDEX IF NOT EXISTS "idx_MstSensorParameter_SensorID" ON "MstSensorParameter"("SensorID");
CREATE INDEX IF NOT EXISTS "idx_MstSensorParameter_ParameterCode" ON "MstSensorParameter"("ParameterCode");

-- ============================================================================
-- 5. MstKalibrasi
-- ============================================================================
CREATE TABLE IF NOT EXISTS "MstKalibrasi" (
    "KalibrasiID" BIGSERIAL PRIMARY KEY,
    "SensorParameterID" INTEGER NOT NULL REFERENCES "MstSensorParameter"("SensorParameterID") ON DELETE CASCADE,
    "Versi" INTEGER DEFAULT 1,
    "TipeKalibrasi" VARCHAR(50),
    "BerlakuMulai" TIMESTAMPTZ,
    "BerlakuSampai" TIMESTAMPTZ,
    "Aktif" BOOLEAN DEFAULT TRUE,
    "Keterangan" VARCHAR(250),
    "CreatedBy" VARCHAR(50),
    "CreatedDate" TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS "idx_MstKalibrasi_SensorParameterID" ON "MstKalibrasi"("SensorParameterID");
CREATE INDEX IF NOT EXISTS "idx_MstKalibrasi_BerlakuMulai" ON "MstKalibrasi"("BerlakuMulai");

-- ============================================================================
-- 6. MstKalibrasiParameter
-- ============================================================================
CREATE TABLE IF NOT EXISTS "MstKalibrasiParameter" (
    "ParameterKalibrasiID" BIGSERIAL PRIMARY KEY,
    "KalibrasiID" BIGINT NOT NULL REFERENCES "MstKalibrasi"("KalibrasiID") ON DELETE CASCADE,
    "NamaParameter" VARCHAR(50) NOT NULL,
    "NilaiParameter" NUMERIC(18, 6),
    "Satuan" VARCHAR(20),
    "Keterangan" VARCHAR(250)
);

CREATE INDEX IF NOT EXISTS "idx_MstKalibrasiParameter_KalibrasiID" ON "MstKalibrasiParameter"("KalibrasiID");

-- ============================================================================
-- 7. TrnLoggerRawHdr
-- ============================================================================
CREATE TABLE IF NOT EXISTS "TrnLoggerRawHdr" (
    "RawID" BIGSERIAL PRIMARY KEY,
    "LoggerID" INTEGER NOT NULL REFERENCES "MstLogger"("LoggerID") ON DELETE CASCADE,
    "TanggalSensor" TIMESTAMPTZ NOT NULL,
    "ReceivedAt" TIMESTAMPTZ,
    "Ket" VARCHAR(250),
    "PayloadRaw" TEXT
);

CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawHdr_LoggerID" ON "TrnLoggerRawHdr"("LoggerID");
CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawHdr_TanggalSensor" ON "TrnLoggerRawHdr"("TanggalSensor");
CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawHdr_LoggerID_TanggalSensor" ON "TrnLoggerRawHdr"("LoggerID", "TanggalSensor");
CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawHdr_ReceivedAt" ON "TrnLoggerRawHdr"("ReceivedAt");

-- ============================================================================
-- 8. TrnLoggerRawDtl
-- ============================================================================
CREATE TABLE IF NOT EXISTS "TrnLoggerRawDtl" (
    "RawDtlID" BIGSERIAL PRIMARY KEY,
    "RawID" BIGINT NOT NULL REFERENCES "TrnLoggerRawHdr"("RawID") ON DELETE CASCADE,
    "SensorParameterID" INTEGER NOT NULL REFERENCES "MstSensorParameter"("SensorParameterID") ON DELETE CASCADE,
    "RawValue" NUMERIC(18, 6),
    "RawText" VARCHAR(250),
    "StatusData" VARCHAR(30) DEFAULT 'UNKNOWN',
    "CreatedDate" TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawDtl_RawID" ON "TrnLoggerRawDtl"("RawID");
CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawDtl_SensorParameterID" ON "TrnLoggerRawDtl"("SensorParameterID");
CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawDtl_RawID_SensorParameterID" ON "TrnLoggerRawDtl"("RawID", "SensorParameterID");
CREATE INDEX IF NOT EXISTS "idx_TrnLoggerRawDtl_StatusData" ON "TrnLoggerRawDtl"("StatusData");

-- ============================================================================
-- 9. TrnLoggerHasil
-- ============================================================================
CREATE TABLE IF NOT EXISTS "TrnLoggerHasil" (
    "HasilID" BIGSERIAL PRIMARY KEY,
    "RawDtlID" BIGINT NOT NULL REFERENCES "TrnLoggerRawDtl"("RawDtlID") ON DELETE CASCADE,
    "KalibrasiID" BIGINT REFERENCES "MstKalibrasi"("KalibrasiID"),
    "NilaiHasil" NUMERIC(18, 6),
    "Satuan" VARCHAR(20),
    "VersiProses" INTEGER DEFAULT 1,
    "IsCurrent" BOOLEAN DEFAULT TRUE,
    "StatusHasil" VARCHAR(30),
    "ProcessedAt" TIMESTAMPTZ DEFAULT now()
);

CREATE INDEX IF NOT EXISTS "idx_TrnLoggerHasil_RawDtlID" ON "TrnLoggerHasil"("RawDtlID");
CREATE INDEX IF NOT EXISTS "idx_TrnLoggerHasil_KalibrasiID" ON "TrnLoggerHasil"("KalibrasiID");
CREATE INDEX IF NOT EXISTS "idx_TrnLoggerHasil_IsCurrent" ON "TrnLoggerHasil"("IsCurrent");

-- ============================================================================
-- 10. TrnLoggerStatus
-- ============================================================================
CREATE TABLE IF NOT EXISTS "TrnLoggerStatus" (
    "StatusID" BIGSERIAL PRIMARY KEY,
    "LoggerID" INTEGER NOT NULL REFERENCES "MstLogger"("LoggerID") ON DELETE CASCADE,
    "Tanggal" TIMESTAMPTZ NOT NULL,
    "RSSI" INTEGER,
    "WiFiConnected" BOOLEAN,
    "MQTTConnected" BOOLEAN,
    "UptimeSec" BIGINT,
    "FreeHeap" BIGINT,
    "Ket" VARCHAR(250)
);

CREATE INDEX IF NOT EXISTS "idx_TrnLoggerStatus_LoggerID" ON "TrnLoggerStatus"("LoggerID");
CREATE INDEX IF NOT EXISTS "idx_TrnLoggerStatus_Tanggal" ON "TrnLoggerStatus"("Tanggal");

-- ============================================================================
-- VIEW: vw_WadLoggerKalibrasi
-- ============================================================================
CREATE OR REPLACE VIEW "vw_WadLoggerKalibrasi" AS
SELECT
    H."RawID",
    H."LoggerID",
    L."LoggerCode",
    L."NamaLogger",
    L."Lokasi",
    L."Latitude",
    L."Longitude",
    L."SourceType",
    L."IntervalMenit",
    H."TanggalSensor",
    H."ReceivedAt",
    EXTRACT(EPOCH FROM (H."ReceivedAt" - H."TanggalSensor"))::INTEGER AS "DelayDetik",
    H."Ket" AS "KetRaw",
    S."SensorID",
    S."SensorCode",
    S."NamaSensor",
    SP."SensorParameterID",
    SP."ParameterCode",
    SP."NamaParameter",
    SP."JenisParameter",
    SP."RawUnit",
    SP."OutputUnit" AS "Satuan",
    D."RawDtlID",
    D."RawValue",
    D."StatusData",
    K."KalibrasiID",
    K."Versi" AS "VersiKalibrasi",
    K."TipeKalibrasi",
    K."BerlakuMulai" AS "KalibrasiBerlakuMulai",
    K."BerlakuSampai" AS "KalibrasiBerlakuSampai",
    K."Keterangan" AS "KeteranganKalibrasi",
    P."ScaleValue",
    P."OffsetValue",
    P."TipFactor",
    CAST(
        CASE
            WHEN K."KalibrasiID" IS NULL OR D."RawValue" IS NULL THEN NULL
            WHEN SP."ParameterCode" = 'RAIN_TIP'
                THEN D."RawValue" * COALESCE(P."TipFactor", 1)
                     * COALESCE(P."ScaleValue", 1)
                     + COALESCE(P."OffsetValue", 0)
            ELSE D."RawValue" * COALESCE(P."ScaleValue", 1) + COALESCE(P."OffsetValue", 0)
        END AS NUMERIC(18, 6)
    ) AS "NilaiKalibrasi",
    CASE
        WHEN K."KalibrasiID" IS NULL THEN 'TANPA_KALIBRASI'
        WHEN D."RawValue" IS NULL THEN 'RAW_NULL'
        ELSE 'OK'
    END AS "StatusKalibrasi"
FROM "TrnLoggerRawHdr" AS H
INNER JOIN "TrnLoggerRawDtl" AS D ON D."RawID" = H."RawID"
INNER JOIN "MstLogger" AS L ON L."LoggerID" = H."LoggerID"
INNER JOIN "MstSensorParameter" AS SP ON SP."SensorParameterID" = D."SensorParameterID"
INNER JOIN "MstSensor" AS S ON S."SensorID" = SP."SensorID"
LEFT JOIN LATERAL (
    SELECT
        K1."KalibrasiID",
        K1."Versi",
        K1."TipeKalibrasi",
        K1."BerlakuMulai",
        K1."BerlakuSampai",
        K1."Keterangan"
    FROM "MstKalibrasi" AS K1
    WHERE K1."SensorParameterID" = D."SensorParameterID"
      AND K1."BerlakuMulai" <= H."TanggalSensor"
      AND (K1."BerlakuSampai" IS NULL OR K1."BerlakuSampai" >= H."TanggalSensor")
    ORDER BY K1."BerlakuMulai" DESC, K1."Versi" DESC
    LIMIT 1
) AS K ON TRUE
LEFT JOIN LATERAL (
    SELECT
        MAX(CASE WHEN KP."NamaParameter" = 'SCALE' THEN KP."NilaiParameter" END) AS "ScaleValue",
        MAX(CASE WHEN KP."NamaParameter" = 'OFFSET' THEN KP."NilaiParameter" END) AS "OffsetValue",
        MAX(CASE WHEN KP."NamaParameter" = 'TIP_FACTOR' THEN KP."NilaiParameter" END) AS "TipFactor"
    FROM "MstKalibrasiParameter" AS KP
    WHERE KP."KalibrasiID" = K."KalibrasiID"
) AS P ON TRUE
WHERE H."TanggalSensor" <= now() + INTERVAL '7 hours';

-- ============================================================================
-- SEED DATA: MstParameterCategory
-- ============================================================================
INSERT INTO "MstParameterCategory" ("CategoryCode", "CategoryName", "DisplayOrder", "IsActive", "CreatedAt")
VALUES
    ('TEMPERATURE', 'Temperature', 1, TRUE, now()),
    ('HUMIDITY', 'Humidity', 2, TRUE, now()),
    ('RAIN', 'Rainfall', 3, TRUE, now()),
    ('TMAK_DISTANCE', 'TMAK Distance', 4, TRUE, now()),
    ('SOIL_MOISTURE', 'Soil Moisture', 5, TRUE, now()),
    ('WATER_LEVEL', 'Water Level', 6, TRUE, now()),
    ('WIND', 'Wind', 7, TRUE, now()),
    ('SOLAR', 'Solar Radiation', 8, TRUE, now()),
    ('PRESSURE', 'Pressure', 9, TRUE, now()),
    ('OTHER', 'Other', 10, TRUE, now())
ON CONFLICT ("CategoryCode") DO NOTHING;
