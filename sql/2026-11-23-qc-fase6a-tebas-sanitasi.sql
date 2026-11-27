CREATE TABLE IF NOT EXISTS "TrnQcInspSampelTebasSanitasi" (
    "InspectionId" bigint NOT NULL REFERENCES "TrnQcInspection" ("Id") ON DELETE CASCADE,
    "RowNo" int NOT NULL CHECK ("RowNo" BETWEEN 1 AND 44),
    "JalurSampel" varchar(50) NOT NULL CHECK (btrim("JalurSampel") <> ''),
    "LuasM2" numeric(12,3) NOT NULL CHECK ("LuasM2" >= 0),
    "TebasDiAtas20Cm" numeric(12,3) NOT NULL CHECK ("TebasDiAtas20Cm" >= 0),
    "TebasDiBawah20Cm" numeric(12,3) NOT NULL CHECK ("TebasDiBawah20Cm" >= 0),
    "JumlahPohon" int NOT NULL CHECK ("JumlahPohon" >= 0),
    "GulmaMerambatPohon" int NOT NULL CHECK ("GulmaMerambatPohon" >= 0 AND "GulmaMerambatPohon" <= "JumlahPohon"),
    "BuahBajang" int NOT NULL CHECK ("BuahBajang" >= 0 AND "BuahBajang" <= "JumlahPohon"),
    "KelapaTumbuh" int NOT NULL CHECK ("KelapaTumbuh" >= 0 AND "KelapaTumbuh" <= "JumlahPohon"),
    "Perdu" int NOT NULL CHECK ("Perdu" >= 0 AND "Perdu" <= "JumlahPohon"),
    "PelepahTandanSabut" int NOT NULL CHECK ("PelepahTandanSabut" >= 0 AND "PelepahTandanSabut" <= "JumlahPohon"),
    "KategoriHB" varchar(1) NOT NULL CHECK ("KategoriHB" IN ('H','B')),
    PRIMARY KEY ("InspectionId", "RowNo"),
    CHECK ("TebasDiAtas20Cm" + "TebasDiBawah20Cm" <= "LuasM2")
);

CREATE OR REPLACE VIEW "vwQcTebasSanitasiDetail" AS
SELECT s.*, (s."RowNo" - 1) / 22 + 1 AS "Halaman",
       ROUND(s."GulmaMerambatPohon" * 100.0 / NULLIF(s."JumlahPohon", 0), 2) AS "GulmaMerambatPersen",
       ROUND(s."BuahBajang" * 100.0 / NULLIF(s."JumlahPohon", 0), 2) AS "BuahBajangPersen",
       ROUND(s."KelapaTumbuh" * 100.0 / NULLIF(s."JumlahPohon", 0), 2) AS "KelapaTumbuhPersen",
       ROUND(s."Perdu" * 100.0 / NULLIF(s."JumlahPohon", 0), 2) AS "PerduPersen",
       ROUND(s."PelepahTandanSabut" * 100.0 / NULLIF(s."JumlahPohon", 0), 2) AS "PelepahTandanSabutPersen"
FROM "TrnQcInspSampelTebasSanitasi" s;

CREATE OR REPLACE VIEW "vwQcTebasSanitasiRekap" AS
SELECT "InspectionId", "Halaman", COUNT(*)::int AS "JumlahSampel",
       SUM("LuasM2") AS "LuasM2",
       SUM("TebasDiAtas20Cm") AS "TebasDiAtas20Cm",
       SUM("TebasDiBawah20Cm") AS "TebasDiBawah20Cm",
       SUM("JumlahPohon") AS "JumlahPohon",
       SUM("GulmaMerambatPohon") AS "GulmaMerambatPohon",
       SUM("BuahBajang") AS "BuahBajang",
       SUM("KelapaTumbuh") AS "KelapaTumbuh",
       SUM("Perdu") AS "Perdu",
       SUM("PelepahTandanSabut") AS "PelepahTandanSabut",
       ROUND(SUM("TebasDiAtas20Cm") * 100 / NULLIF(SUM("LuasM2"), 0), 2) AS "PersenNonSpec",
       ROUND(SUM("GulmaMerambatPohon") * 100.0 / NULLIF(SUM("JumlahPohon"), 0), 2) AS "GulmaMerambatPersen",
       ROUND(SUM("BuahBajang") * 100.0 / NULLIF(SUM("JumlahPohon"), 0), 2) AS "BuahBajangPersen",
       ROUND(SUM("KelapaTumbuh") * 100.0 / NULLIF(SUM("JumlahPohon"), 0), 2) AS "KelapaTumbuhPersen",
       ROUND(SUM("Perdu") * 100.0 / NULLIF(SUM("JumlahPohon"), 0), 2) AS "PerduPersen",
       ROUND(SUM("PelepahTandanSabut") * 100.0 / NULLIF(SUM("JumlahPohon"), 0), 2) AS "PelepahTandanSabutPersen"
FROM "vwQcTebasSanitasiDetail"
GROUP BY "InspectionId", GROUPING SETS (("Halaman"), ());
