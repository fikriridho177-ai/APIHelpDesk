CREATE TABLE IF NOT EXISTS "TrnQcInspInventarisKelapa" (
    "InspectionId" bigint NOT NULL REFERENCES "TrnQcInspection" ("Id") ON DELETE CASCADE,
    "RowNo" int NOT NULL CHECK ("RowNo" BETWEEN 1 AND 50),
    "JalurSampel" varchar(50) NOT NULL CHECK (btrim("JalurSampel") <> ''),
    "BulanTanam" date NOT NULL,
    "HitungWilayah" int NOT NULL CHECK ("HitungWilayah" >= 0),
    "HitungQc" int NOT NULL CHECK ("HitungQc" >= 0),
    "TanamanTm" int NOT NULL CHECK ("TanamanTm" >= 0),
    "TanamanTbm" int NOT NULL CHECK ("TanamanTbm" >= 0),
    "Tumbang" int NOT NULL CHECK ("Tumbang" >= 0),
    "Mati" int NOT NULL CHECK ("Mati" >= 0),
    "Stres" int NOT NULL CHECK ("Stres" >= 0),
    "NonHybrid" int NOT NULL CHECK ("NonHybrid" >= 0),
    "Keterangan" varchar(250),
    PRIMARY KEY ("InspectionId", "RowNo")
);
CREATE OR REPLACE VIEW "vwQcInventarisKelapaDetail" AS
SELECT s.*,
       b."Bibit", ROUND(100.0 * b."Bibit" / NULLIF(s."HitungQc", 0), 2) AS "PersentaseTidakSesuai"
FROM "TrnQcInspInventarisKelapa" s
CROSS JOIN LATERAL (SELECT s."Tumbang"::bigint + s."Mati" + s."Stres" + s."NonHybrid" AS "Bibit") b;

CREATE OR REPLACE VIEW "vwQcInventarisKelapaRekap" AS
SELECT "InspectionId", COUNT(*)::int AS "JumlahSampel",
       SUM("HitungWilayah") AS "HitungWilayah",
       SUM("HitungQc") AS "HitungQc",
       SUM("TanamanTm") AS "TanamanTm",
       SUM("TanamanTbm") AS "TanamanTbm",
       SUM("Tumbang") AS "Tumbang",
       SUM("Mati") AS "Mati",
       SUM("Stres") AS "Stres",
       SUM("NonHybrid") AS "NonHybrid",
       SUM("Bibit")::bigint AS "Bibit",
       ROUND(100.0 * SUM("Bibit") / NULLIF(SUM("HitungQc"), 0), 2) AS "PersentaseTidakSesuai"
FROM "vwQcInventarisKelapaDetail" GROUP BY "InspectionId";
