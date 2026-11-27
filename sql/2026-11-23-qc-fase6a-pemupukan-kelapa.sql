-- Apply dalam satu transaksi bersama rilis QC.
CREATE TABLE IF NOT EXISTS "TrnQcInspSampelPemupukanKelapa" (
    "InspectionId" bigint NOT NULL REFERENCES "TrnQcInspection" ("Id") ON DELETE CASCADE,
    "RowNo" int NOT NULL CHECK ("RowNo" BETWEEN 1 AND 44),
    "NomorJalur" varchar(50) NOT NULL CHECK (btrim("NomorJalur") <> ''),
    "JumlahPohon" int NOT NULL CHECK ("JumlahPohon" > 0),
    "TertinggalPemupukan" int NOT NULL CHECK ("TertinggalPemupukan" BETWEEN 0 AND "JumlahPohon"),
    "PupukMenggumpal" int NOT NULL CHECK ("PupukMenggumpal" BETWEEN 0 AND "JumlahPohon"),
    "PiringanGulma" int NOT NULL CHECK ("PiringanGulma" BETWEEN 0 AND "JumlahPohon"),
    "PiringanSerasah" int NOT NULL CHECK ("PiringanSerasah" BETWEEN 0 AND "JumlahPohon"),
    "DosisTidakRata" int NOT NULL CHECK ("DosisTidakRata" BETWEEN 0 AND "JumlahPohon"),
    "PenempatanNonStandar" int NOT NULL CHECK ("PenempatanNonStandar" BETWEEN 0 AND "JumlahPohon"),
    "Keterangan" varchar(250),
    PRIMARY KEY ("InspectionId", "RowNo")
);

CREATE OR REPLACE VIEW "vwQcPemupukanKelapaDetail" AS
SELECT s.*, (s."RowNo" - 1) / 22 + 1 AS "Halaman",
       (s."TertinggalPemupukan"::bigint + s."PupukMenggumpal"::bigint + s."PiringanGulma"::bigint + s."PiringanSerasah"::bigint + s."DosisTidakRata"::bigint + s."PenempatanNonStandar"::bigint) AS "TotalNonSpec",
       ROUND(100.0 * (s."TertinggalPemupukan"::bigint + s."PupukMenggumpal"::bigint + s."PiringanGulma"::bigint + s."PiringanSerasah"::bigint + s."DosisTidakRata"::bigint + s."PenempatanNonStandar"::bigint) / s."JumlahPohon", 2) AS "PersenNonSpec"
FROM "TrnQcInspSampelPemupukanKelapa" s;

CREATE OR REPLACE VIEW "vwQcPemupukanKelapaRekap" AS
SELECT "InspectionId", "Halaman", COUNT(*)::int AS "JumlahSampel",
       SUM("JumlahPohon") AS "JumlahPohon",
       SUM("TertinggalPemupukan") AS "TertinggalPemupukan",
       SUM("PupukMenggumpal") AS "PupukMenggumpal",
       SUM("PiringanGulma") AS "PiringanGulma",
       SUM("PiringanSerasah") AS "PiringanSerasah",
       SUM("DosisTidakRata") AS "DosisTidakRata",
       SUM("PenempatanNonStandar") AS "PenempatanNonStandar",
       SUM("TotalNonSpec")::bigint AS "TotalNonSpec",
       ROUND(100.0 * SUM("TotalNonSpec") / SUM("JumlahPohon"), 2) AS "PersenNonSpec"
FROM "vwQcPemupukanKelapaDetail"
GROUP BY "InspectionId", GROUPING SETS (("Halaman"), ());
