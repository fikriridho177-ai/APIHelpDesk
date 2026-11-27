CREATE TABLE IF NOT EXISTS "TrnQcInspDosisPupukTabur" (
    "InspectionId" bigint NOT NULL REFERENCES "TrnQcInspection" ("Id") ON DELETE CASCADE,
    "RowNo" int NOT NULL CHECK ("RowNo" BETWEEN 1 AND 7),
    "JenisPupuk" varchar(100) NOT NULL CHECK (btrim("JenisPupuk") <> ''),
    "PupukDicampurKg" numeric(12,3) NOT NULL CHECK ("PupukDicampurKg" >= 0),
    "KgPerEmber" numeric(12,3) NOT NULL CHECK ("KgPerEmber" >= 0),
    "PohonPerBaris" int NOT NULL CHECK ("PohonPerBaris" > 0),
    "JumlahBaris" int NOT NULL CHECK ("JumlahBaris" > 0),
    "DosisJadwal" numeric(12,3) NOT NULL CHECK ("DosisJadwal" >= 0),
    "NomorJalurKontrol" varchar(50),
    "Keterangan" varchar(250),
    PRIMARY KEY ("InspectionId", "RowNo")
);

CREATE OR REPLACE VIEW "vwQcPupukTaburDetail" AS
SELECT s.*, ROUND(d."Dosis", 3) AS "DosisRiil",
       ROUND((d."Dosis" - s."DosisJadwal") * 100 / NULLIF(s."DosisJadwal", 0), 2) AS "Persentase"
FROM "TrnQcInspDosisPupukTabur" s
CROSS JOIN LATERAL (SELECT s."KgPerEmber" * 1000 / (s."PohonPerBaris"::numeric * s."JumlahBaris") AS "Dosis") d;

CREATE OR REPLACE VIEW "vwQcPupukTaburRekap" AS
SELECT "InspectionId", COUNT(*)::int AS "JumlahBarisDetail",
       SUM("KgPerEmber") AS "KgPerEmber", SUM("DosisJadwal") AS "DosisJadwal",
       ROUND(SUM("KgPerEmber" * 1000 / ("PohonPerBaris"::numeric * "JumlahBaris")), 3) AS "DosisRiil",
       ROUND((SUM("KgPerEmber" * 1000 / ("PohonPerBaris"::numeric * "JumlahBaris")) - SUM("DosisJadwal")) *
            100 / NULLIF(SUM("DosisJadwal"), 0), 2) AS "Persentase",
       SUM("PupukDicampurKg") AS "PupukDicampurKg"
FROM "vwQcPupukTaburDetail" GROUP BY "InspectionId";

CREATE TABLE IF NOT EXISTS "TrnQcInspDosisPupukDasar" (
    "InspectionId" bigint NOT NULL REFERENCES "TrnQcInspection" ("Id") ON DELETE CASCADE,
    "RowNo" int NOT NULL CHECK ("RowNo" BETWEEN 1 AND 8),
    "JenisPupuk" varchar(100) NOT NULL CHECK (btrim("JenisPupuk") <> ''),
    "LuasHa" numeric(12,3) NOT NULL CHECK ("LuasHa" >= 0),
    "NomorJalurSampel" varchar(50) NOT NULL CHECK (btrim("NomorJalurSampel") <> ''),
    "KgPerEmber" numeric(12,3) NOT NULL CHECK ("KgPerEmber" >= 0),
    "PohonPerBaris" int NOT NULL CHECK ("PohonPerBaris" > 0),
    "JumlahBaris" int NOT NULL CHECK ("JumlahBaris" > 0),
    "DosisJadwal" numeric(12,3) NOT NULL CHECK ("DosisJadwal" >= 0),
    "NomorJalurKontrol" varchar(50),
    "Keterangan" varchar(250),
    PRIMARY KEY ("InspectionId", "RowNo")
);

CREATE OR REPLACE VIEW "vwQcPupukDasarDetail" AS
SELECT s.*, ROUND(d."Dosis", 3) AS "DosisRiil",
       ROUND((d."Dosis" - s."DosisJadwal") * 100 / NULLIF(s."DosisJadwal", 0), 2) AS "Persentase"
FROM "TrnQcInspDosisPupukDasar" s
CROSS JOIN LATERAL (SELECT s."KgPerEmber" * 1000 / (s."PohonPerBaris"::numeric * s."JumlahBaris") AS "Dosis") d;

CREATE OR REPLACE VIEW "vwQcPupukDasarRekap" AS
SELECT "InspectionId", COUNT(*)::int AS "JumlahBarisDetail",
       SUM("KgPerEmber") AS "KgPerEmber", SUM("DosisJadwal") AS "DosisJadwal",
       ROUND(SUM("KgPerEmber" * 1000 / ("PohonPerBaris"::numeric * "JumlahBaris")), 3) AS "DosisRiil",
       ROUND((SUM("KgPerEmber" * 1000 / ("PohonPerBaris"::numeric * "JumlahBaris")) - SUM("DosisJadwal")) *
            100 / NULLIF(SUM("DosisJadwal"), 0), 2) AS "Persentase"
FROM "vwQcPupukDasarDetail" GROUP BY "InspectionId";

CREATE TABLE IF NOT EXISTS "TrnQcInspDosisPupukPower" (
    "InspectionId" bigint NOT NULL REFERENCES "TrnQcInspection" ("Id") ON DELETE CASCADE,
    "RowNo" int NOT NULL CHECK ("RowNo" BETWEEN 1 AND 11),
    "JenisPupuk" varchar(100) NOT NULL CHECK (btrim("JenisPupuk") <> ''),
    "KgPerEmber" numeric(12,3) NOT NULL CHECK ("KgPerEmber" >= 0),
    "PohonPerBaris" int NOT NULL CHECK ("PohonPerBaris" > 0),
    "JumlahBaris" int NOT NULL CHECK ("JumlahBaris" > 0),
    "DosisJadwal" numeric(12,3) NOT NULL CHECK ("DosisJadwal" >= 0),
    "NomorJalurKontrol" varchar(50),
    "Keterangan" varchar(250),
    PRIMARY KEY ("InspectionId", "RowNo")
);

CREATE OR REPLACE VIEW "vwQcPupukPowerDetail" AS
SELECT s.*, ROUND(d."Dosis", 3) AS "DosisRiil",
       ROUND((d."Dosis" - s."DosisJadwal") * 100 / NULLIF(s."DosisJadwal", 0), 2) AS "Persentase"
FROM "TrnQcInspDosisPupukPower" s
CROSS JOIN LATERAL (SELECT s."KgPerEmber" * 1000 / (s."PohonPerBaris"::numeric * s."JumlahBaris") AS "Dosis") d;

CREATE OR REPLACE VIEW "vwQcPupukPowerRekap" AS
SELECT "InspectionId", COUNT(*)::int AS "JumlahBarisDetail",
       SUM("KgPerEmber") AS "KgPerEmber", SUM("DosisJadwal") AS "DosisJadwal",
       ROUND(SUM("KgPerEmber" * 1000 / ("PohonPerBaris"::numeric * "JumlahBaris")), 3) AS "DosisRiil",
       ROUND((SUM("KgPerEmber" * 1000 / ("PohonPerBaris"::numeric * "JumlahBaris")) - SUM("DosisJadwal")) *
            100 / NULLIF(SUM("DosisJadwal"), 0), 2) AS "Persentase"
FROM "vwQcPupukPowerDetail" GROUP BY "InspectionId";
