-- Fase 6A — PL Nenas. Apply dalam satu transaksi.
CREATE TABLE IF NOT EXISTS "TrnQcInspSampelPlNenas" (
    "InspectionId" bigint NOT NULL REFERENCES "TrnQcInspection" ("Id") ON DELETE CASCADE,
    "RowNo" integer NOT NULL CHECK ("RowNo" BETWEEN 1 AND 40),
    "NomorJalur" varchar(50) NOT NULL CHECK (btrim("NomorJalur") <> ''),
    "LuasSampelM2" numeric(12,3) NOT NULL CHECK ("LuasSampelM2" > 0),
    "LuasGulmaM2" numeric(12,3) NOT NULL CHECK ("LuasGulmaM2" >= 0 AND "LuasGulmaM2" <= "LuasSampelM2"),
    "BatangSisa" integer NOT NULL CHECK ("BatangSisa" >= 0),
    "TunasanMahkota" integer NOT NULL CHECK ("TunasanMahkota" >= 0),
    "JarakSampahCm" numeric(12,3) NOT NULL CHECK ("JarakSampahCm" >= 0),
    "AlangAlangHidup" boolean NOT NULL,
    "Keterangan" varchar(250),
    PRIMARY KEY ("InspectionId", "RowNo")
);

CREATE OR REPLACE VIEW "vwQcPlNenasDetail" AS
SELECT s.*, ROUND(s."LuasGulmaM2" * 100 / s."LuasSampelM2", 2) AS "PersenGulma"
FROM "TrnQcInspSampelPlNenas" s;

CREATE OR REPLACE VIEW "vwQcPlNenasRekap" AS
SELECT s."InspectionId", COUNT(*)::int AS "JumlahSampel",
       SUM(s."LuasSampelM2") AS "LuasSampelM2",
       SUM(s."LuasGulmaM2") AS "LuasGulmaM2",
       ROUND(SUM(s."LuasGulmaM2") * 100 / SUM(s."LuasSampelM2"), 2) AS "PersenGulma",
       SUM(s."BatangSisa") AS "BatangSisa",
       SUM(s."TunasanMahkota") AS "TunasanMahkota",
       ROUND(AVG(s."JarakSampahCm"), 2) AS "RataJarakSampahCm",
       COUNT(*) FILTER (WHERE s."JarakSampahCm" < 70)::int AS "JumlahJarakNonSpec",
       COUNT(*) FILTER (WHERE s."AlangAlangHidup")::int AS "JumlahAlangAlangHidup"
FROM "TrnQcInspSampelPlNenas" s
GROUP BY s."InspectionId";

-- Diaktifkan pada rilis bersamaan dengan API dan frontend, setelah uji live.
