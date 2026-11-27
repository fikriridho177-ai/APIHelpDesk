-- Apply dalam satu transaksi. Sampel lama di DataJson tetap dapat dibaca; edit berikutnya menulis detail bertipe.
ALTER TABLE "MstQcForm" ADD COLUMN IF NOT EXISTS "CompanyId" integer;

CREATE TABLE IF NOT EXISTS "TrnQcInspSampelPanenKelapa" (
    "InspectionId" bigint NOT NULL REFERENCES "TrnQcInspection" ("Id") ON DELETE CASCADE,
    "RowNo" int NOT NULL CHECK ("RowNo" BETWEEN 1 AND 66),
    "JalurSampel" varchar(50) NOT NULL CHECK (btrim("JalurSampel") <> ''),
    "PohonPerJalur" int NOT NULL CHECK ("PohonPerJalur" > 0),
    "BuahTertinggalBlok" int NOT NULL CHECK ("BuahTertinggalBlok" >= 0),
    "BuahTertinggalPohon" int NOT NULL CHECK ("BuahTertinggalPohon" >= 0),
    "BuahMudaDipanen" int NOT NULL CHECK ("BuahMudaDipanen" >= 0),
    "PeletakanSabutPohon" int NOT NULL CHECK ("PeletakanSabutPohon" BETWEEN 0 AND "PohonPerJalur"),
    "BuahLebih24Jam" int NOT NULL CHECK ("BuahLebih24Jam" >= 0),
    "BuahDiTepiKanal" int NOT NULL CHECK ("BuahDiTepiKanal" >= 0),
    "BuahKupasTidakDitutup" int NOT NULL CHECK ("BuahKupasTidakDitutup" >= 0),
    "PohonNormal" int NULL CHECK ("PohonNormal" BETWEEN 0 AND "PohonPerJalur"),
    "PohonPencilPoint" int NULL CHECK ("PohonPencilPoint" BETWEEN 0 AND "PohonPerJalur"),
    "Catatan" varchar(250),
    PRIMARY KEY ("InspectionId", "RowNo")
);

CREATE OR REPLACE VIEW "vwQcPanenKelapaDetail" AS
SELECT s.*, (s."RowNo" - 1) / 22 + 1 AS "Halaman",
       (s."BuahTertinggalBlok"::bigint + s."BuahTertinggalPohon"::bigint + s."BuahMudaDipanen"::bigint) AS "TotalLosses",
       ROUND(100.0 * (s."BuahTertinggalBlok"::bigint + s."BuahTertinggalPohon"::bigint + s."BuahMudaDipanen"::bigint) / s."PohonPerJalur", 2) AS "TotalLossPercent",
       ROUND(100.0 * s."PeletakanSabutPohon" / s."PohonPerJalur", 2) AS "PeletakanSabutPersen"
FROM "TrnQcInspSampelPanenKelapa" s;

CREATE OR REPLACE VIEW "vwQcPanenKelapaRekap" AS
SELECT "InspectionId", "Halaman", COUNT(*)::int AS "JumlahSampel",
       SUM("PohonPerJalur") AS "PohonPerJalur",
       SUM("BuahTertinggalBlok") AS "BuahTertinggalBlok",
       SUM("BuahTertinggalPohon") AS "BuahTertinggalPohon",
       SUM("BuahMudaDipanen") AS "BuahMudaDipanen",
       SUM("PeletakanSabutPohon") AS "PeletakanSabutPohon",
       SUM("BuahLebih24Jam") AS "BuahLebih24Jam",
       SUM("BuahDiTepiKanal") AS "BuahDiTepiKanal",
       SUM("BuahKupasTidakDitutup") AS "BuahKupasTidakDitutup",
       SUM("PohonNormal") AS "PohonNormal",
       SUM("PohonPencilPoint") AS "PohonPencilPoint",
       SUM("TotalLosses")::bigint AS "TotalLosses",
       ROUND(100.0 * SUM("TotalLosses") / SUM("PohonPerJalur"), 2) AS "TotalLossPercent",
       ROUND(100.0 * SUM("PeletakanSabutPohon") / SUM("PohonPerJalur"), 2) AS "PeletakanSabutPersen"
FROM "vwQcPanenKelapaDetail"
GROUP BY "InspectionId", GROUPING SETS (("Halaman"), ());
