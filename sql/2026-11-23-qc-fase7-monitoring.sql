-- Fase 7. Memerlukan migrasi Fase 2, 3, 5, dan 6. Apply dalam satu transaksi.
CREATE INDEX IF NOT EXISTS "IX_TrnQcInspection_QcMonitoring_Period"
    ON "TrnQcInspection" ((
        COALESCE("PeriodYear", EXTRACT(YEAR FROM "InspectionDate")::int) * 12
        + COALESCE("PeriodMonth", EXTRACT(MONTH FROM "InspectionDate")::int)
    ), "Commodity", "WilayahKode");
CREATE INDEX IF NOT EXISTS "IX_TrnQcInspection_QcCoverage_Parcel"
    ON "TrnQcInspection" ("PersilSumber", "PersilId")
    WHERE "Status" IN ('APPROVED','CLOSED');
CREATE INDEX IF NOT EXISTS "IX_TrnQcFinding_QcAging_Active"
    ON "TrnQcFinding" ("InspectionId", "TargetDate", "CreatedAt")
    WHERE "Status" IN ('OPEN','IN_PROGRESS','DONE');

CREATE OR REPLACE VIEW "vwQcMonitoringHeader" AS
SELECT i."Id" AS "InspectionId", i."InspectionNo", f."Code" AS "FormCode", f."Name" AS "FormName",
       i."Commodity", i."WilayahKode", i."PersilKode", i."PersilSumber", i."PersilId",
       i."Status", i."CreatedBy",
       COALESCE(i."PeriodYear", EXTRACT(YEAR FROM i."InspectionDate")::int) AS "PeriodYear",
       COALESCE(i."PeriodMonth", EXTRACT(MONTH FROM i."InspectionDate")::int) AS "PeriodMonth"
FROM "TrnQcInspection" i JOIN "MstQcForm" f ON f."Id" = i."FormId";

CREATE OR REPLACE VIEW "vwQcRekapWilayahBulanan" AS
WITH metrics AS (
    SELECT "InspectionId", NULL::text AS "PersilKode", NULL::text AS "WilayahKode",
           "LuasGulmaM2"::numeric AS "NonSpec", "LuasSampelM2"::numeric AS "Total"
    FROM "vwQcPlNenasRekap"
    UNION ALL SELECT "InspectionId", NULL, NULL, "TotalNonSpec"::numeric, "JumlahPohon"::numeric
    FROM "vwQcHormonNenasRekap" WHERE "Halaman" IS NULL
    UNION ALL SELECT "InspectionId", NULL, NULL, "TotalNonSpec"::numeric, "JumlahPohon"::numeric
    FROM "vwQcPemupukanKelapaRekap" WHERE "Halaman" IS NULL
    UNION ALL SELECT "InspectionId", NULL, NULL, "TotalLosses"::numeric, "PohonPerJalur"::numeric
    FROM "vwQcPanenKelapaRekap" WHERE "Halaman" IS NULL
    UNION ALL SELECT "InspectionId", NULL, NULL, "TotalBuahTertinggal"::numeric, "TotalBuah"::numeric
    FROM "vwQcPanenNenasRekap"
    UNION ALL SELECT "InspectionId", NULL, NULL, "TebasDiAtas20Cm"::numeric, "LuasM2"::numeric
    FROM "vwQcTebasSanitasiRekap" WHERE "Halaman" IS NULL
    UNION ALL SELECT "InspectionId", NULL, NULL, "Bibit"::numeric, "HitungQc"::numeric
    FROM "vwQcInventarisKelapaRekap"
    UNION ALL SELECT "InspectionId", "PersilKode", "WilayahKode", "KotorHa", "JumlahHa"
    FROM "vwQcKebersihanDetail"
    UNION ALL SELECT "InspectionId", "PersilKode", NULL, NULL, NULL
    FROM "vwQcPengirimanNenasDetail"
)
SELECT h."PeriodYear", h."PeriodMonth", h."FormCode", h."FormName", h."Commodity",
       COALESCE(m."WilayahKode", h."WilayahKode") AS "WilayahKode",
       COALESCE(m."PersilKode", h."PersilKode") AS "PersilKode",
       COUNT(DISTINCT h."InspectionId")::int AS "JumlahInspeksi", SUM(m."NonSpec") AS "NonSpec",
       SUM(m."Total") AS "Total", ROUND(100 * SUM(m."NonSpec") / NULLIF(SUM(m."Total"), 0), 2) AS "PersenNonSpec"
FROM "vwQcMonitoringHeader" h LEFT JOIN metrics m ON m."InspectionId" = h."InspectionId"
WHERE h."Status" IN ('APPROVED','CLOSED')
GROUP BY h."PeriodYear", h."PeriodMonth", h."FormCode", h."FormName", h."Commodity",
         COALESCE(m."WilayahKode", h."WilayahKode"), COALESCE(m."PersilKode", h."PersilKode");

CREATE OR REPLACE VIEW "vwQcCoverage" AS
WITH inspected AS (
    SELECT h."PeriodYear", h."PeriodMonth", h."PersilSumber" AS "Sumber", h."PersilId", h."PersilKode"
    FROM "vwQcMonitoringHeader" h WHERE h."Status" IN ('APPROVED','CLOSED') AND h."PersilKode" IS NOT NULL
    UNION ALL
    SELECT h."PeriodYear", h."PeriodMonth", h."PersilSumber", NULL, s."PersilKode"
    FROM "vwQcMonitoringHeader" h JOIN "TrnQcKebersihanBulanan" s USING ("InspectionId")
    WHERE h."Status" IN ('APPROVED','CLOSED')
    UNION ALL
    SELECT h."PeriodYear", h."PeriodMonth", h."PersilSumber", NULL, s."PersilKode"
    FROM "vwQcMonitoringHeader" h JOIN "TrnQcInspPengirimanNenas" s USING ("InspectionId")
    WHERE h."Status" IN ('APPROVED','CLOSED')
)
SELECT periods."PeriodYear", periods."PeriodMonth", p."Sumber", p."PersilId", p."PersilKode", p."WilayahKode",
       p."Komoditas" AS "Commodity",
       EXISTS (SELECT 1 FROM inspected i
               WHERE i."PeriodYear" = periods."PeriodYear" AND i."PeriodMonth" = periods."PeriodMonth"
                 AND i."Sumber" = p."Sumber"
                 AND (i."PersilId" = p."PersilId" OR i."PersilId" IS NULL AND i."PersilKode" = p."PersilKode"))
        AS "SudahDiinspeksi"
FROM "MstQcPersil" p
CROSS JOIN (
    SELECT year AS "PeriodYear", month AS "PeriodMonth"
    FROM generate_series(2000, 2100) year CROSS JOIN generate_series(1, 12) month
) periods
WHERE p."Active" AND p."Sumber" IN ('RSUP_KELAPA','GHS_KELAPA','RSTM_KELAPA','RSUP_NANAS','GHS_NANAS','RSTM_NANAS');

CREATE OR REPLACE VIEW "vwQcApprovalPending" AS
SELECT p.*, h."PeriodYear", h."PeriodMonth",
       GREATEST(0, (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Jakarta')::date
                     - (p."PendingSince" AT TIME ZONE 'Asia/Jakarta')::date) AS "UmurHari"
FROM "VwQcApprovalPending" p JOIN "vwQcMonitoringHeader" h USING ("InspectionId");

CREATE OR REPLACE VIEW "vwQcFindingAging" AS
SELECT f."Id", f."FindingNo", f."InspectionId", h."InspectionNo", h."WilayahKode", h."Commodity",
       h."PeriodYear", h."PeriodMonth", f."Status", f."Severity", f."TargetDate",
       GREATEST(0, (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Jakarta')::date
                    - (f."CreatedAt" AT TIME ZONE 'Asia/Jakarta')::date) AS "UmurHari",
       CASE WHEN f."TargetDate" IS NULL THEN NULL
            ELSE GREATEST(0, (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Jakarta')::date - f."TargetDate")
       END AS "TerlambatHari"
FROM "TrnQcFinding" f JOIN "vwQcMonitoringHeader" h ON h."InspectionId" = f."InspectionId"
WHERE f."Status" IN ('OPEN','IN_PROGRESS','DONE');
