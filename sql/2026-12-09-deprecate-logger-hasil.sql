-- Migration: Deprekasi TrnLoggerHasil, Kalibrasi On-the-Fly
-- Tanggal: 2026-12-09
-- Deskripsi:
--   1. Update vw_WadLoggerDaily untuk compute kalibrasi on-the-fly
--   2. Truncate TrnLoggerHasil (tidak lagi dipakai)
--
-- Dampak:
--   - Ingest lebih cepat (tidak ada write ke TrnLoggerHasil)
--   - Kalibrasi selalu update sesuai MstKalibrasi terbaru
--   - TrnLoggerHasil bisa di-drop di masa depan

-- 1. Update vw_WadLoggerDaily: tambahkan nilai terkalibrasi
DROP VIEW IF EXISTS "vw_WadLoggerDaily";

CREATE VIEW "vw_WadLoggerDaily" AS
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
    -- Nilai terkalibrasi (on-the-fly dari MstKalibrasi + MstKalibrasiParameter)
    AVG(
        CASE
            WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
            WHEN sp."ParameterCode" = 'RAIN_TIP'
                THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
            ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
        END
    )::NUMERIC(18,6) AS "RataKalibrasi",
    MIN(
        CASE
            WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
            WHEN sp."ParameterCode" = 'RAIN_TIP'
                THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
            ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
        END
    )::NUMERIC(18,6) AS "MinKalibrasi",
    MAX(
        CASE
            WHEN k."KalibrasiID" IS NULL OR d."RawValue" IS NULL THEN NULL
            WHEN sp."ParameterCode" = 'RAIN_TIP'
                THEN d."RawValue" * COALESCE(p."TipFactor", 1) * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
            ELSE d."RawValue" * COALESCE(p."ScaleValue", 1) + COALESCE(p."OffsetValue", 0)
        END
    )::NUMERIC(18,6) AS "MaxKalibrasi"
FROM "TrnLoggerRawHdr" h
JOIN "TrnLoggerRawDtl" d ON d."RawID" = h."RawID"
JOIN "MstLogger" l ON l."LoggerID" = h."LoggerID"
JOIN "MstSensorParameter" sp ON sp."SensorParameterID" = d."SensorParameterID"
LEFT JOIN LATERAL (
    SELECT k1."KalibrasiID", k1."BerlakuMulai", k1."BerlakuSampai"
    FROM "MstKalibrasi" k1
    WHERE k1."SensorParameterID" = d."SensorParameterID"
      AND k1."BerlakuMulai" <= h."TanggalSensor"
      AND (k1."BerlakuSampai" IS NULL OR k1."BerlakuSampai" >= h."TanggalSensor")
    ORDER BY k1."BerlakuMulai" DESC, k1."Versi" DESC
    LIMIT 1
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
GROUP BY
    l."LoggerCode", l."NamaLogger", l."Lokasi", l."SourceType",
    sp."ParameterCode", sp."NamaParameter", sp."OutputUnit",
    (h."TanggalSensor" AT TIME ZONE 'Asia/Jakarta')::date;

-- 2. Truncate TrnLoggerHasil (tidak lagi dipakai)
-- Data sudah tidak di-write oleh LegacyLoggerDataStore.SaveAsync()
-- Semua pembaca sudah pakai view yang compute on-the-fly
TRUNCATE TABLE "TrnLoggerHasil";

-- Catatan: Tabel TrnLoggerHasil dipertahankan dulu untuk rollback jika diperlukan.
-- Setelah 1-2 minggu stabil, bisa di-drop dengan:
--   DROP TABLE IF EXISTS "TrnLoggerHasil";
