-- Jalankan dalam satu transaksi. Aktivasi form dilakukan bersama rilis API/UI.
CREATE TABLE IF NOT EXISTS "TrnQcInspSampelHormonNenas" (
    "InspectionId" bigint NOT NULL REFERENCES "TrnQcInspection" ("Id") ON DELETE CASCADE,
    "RowNo" int NOT NULL CHECK ("RowNo" BETWEEN 1 AND 40),
    "NomorJalur" varchar(50) NOT NULL CHECK (btrim("NomorJalur") <> ''),
    "JumlahPohon" int NOT NULL CHECK ("JumlahPohon" > 0),
    "TidakBerbunga" int NOT NULL CHECK ("TidakBerbunga" >= 0),
    "Umur60to79" int NOT NULL CHECK ("Umur60to79" >= 0),
    "Umur80to99" int NOT NULL CHECK ("Umur80to99" >= 0),
    "Umur100to119" int NOT NULL CHECK ("Umur100to119" >= 0),
    "UmurOver120" int NOT NULL CHECK ("UmurOver120" >= 0),
    "Keterangan" varchar(250),
    PRIMARY KEY ("InspectionId", "RowNo"),
    CHECK ("TidakBerbunga"::bigint + "Umur60to79" + "Umur80to99" + "Umur100to119" + "UmurOver120" <= "JumlahPohon")
);

CREATE OR REPLACE VIEW "vwQcHormonNenasDetail" AS
SELECT s.*, (s."RowNo" - 1) / 20 + 1 AS "Halaman",
       buah."BuahMusim", s."TidakBerbunga" + buah."BuahMusim" AS "TotalNonSpec",
       ROUND(100.0 * s."TidakBerbunga" / s."JumlahPohon", 2) AS "PersenTidakBerbunga",
       ROUND(100.0 * buah."BuahMusim" / s."JumlahPohon", 2) AS "PersenBuahMusim",
       ROUND(100.0 * (s."TidakBerbunga" + buah."BuahMusim") / s."JumlahPohon", 2) AS "PersenNonSpec"
FROM "TrnQcInspSampelHormonNenas" s
CROSS JOIN LATERAL (SELECT s."Umur60to79" + s."Umur80to99" + s."Umur100to119" + s."UmurOver120" AS "BuahMusim") buah;

CREATE OR REPLACE VIEW "vwQcHormonNenasRekap" AS
SELECT "InspectionId", "Halaman", COUNT(*)::int AS "JumlahSampel",
       SUM("JumlahPohon") AS "JumlahPohon", SUM("TidakBerbunga") AS "TidakBerbunga",
       SUM("Umur60to79") AS "Umur60to79", SUM("Umur80to99") AS "Umur80to99",
       SUM("Umur100to119") AS "Umur100to119", SUM("UmurOver120") AS "UmurOver120",
       SUM("BuahMusim") AS "BuahMusim", SUM("TotalNonSpec") AS "TotalNonSpec",
       ROUND(100.0 * SUM("TidakBerbunga") / SUM("JumlahPohon"), 2) AS "PersenTidakBerbunga",
       ROUND(100.0 * SUM("BuahMusim") / SUM("JumlahPohon"), 2) AS "PersenBuahMusim",
       ROUND(100.0 * SUM("TotalNonSpec") / SUM("JumlahPohon"), 2) AS "PersenNonSpec"
FROM "vwQcHormonNenasDetail"
GROUP BY "InspectionId", GROUPING SETS (("Halaman"), ());
