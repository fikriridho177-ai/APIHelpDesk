CREATE TABLE IF NOT EXISTS "TrnQcInspPengirimanNenas" (
    "InspectionId" bigint NOT NULL REFERENCES "TrnQcInspection" ("Id") ON DELETE CASCADE,
    "RowNo" int NOT NULL CHECK ("RowNo" BETWEEN 1 AND 10),
    "PersilKode" varchar(100) NOT NULL CHECK (btrim("PersilKode") <> ''),
    "TkBor" int NOT NULL CHECK ("TkBor" >= 0),
    "TkKhl" int NOT NULL CHECK ("TkKhl" >= 0),
    "N1" int NOT NULL CHECK ("N1" >= 0),
    "N2" int NOT NULL CHECK ("N2" >= 0),
    "N3" int NOT NULL CHECK ("N3" >= 0),
    "N4" int NOT NULL CHECK ("N4" >= 0),
    "N5" int NOT NULL CHECK ("N5" >= 0),
    "Kcb" varchar(50),
    "JenisKegiatan" varchar(100),
    "MulaiMuat" time,
    "SelesaiMuat" time,
    "TindakanPreventif" varchar(250),
    "Keterangan" varchar(250),
    PRIMARY KEY ("InspectionId", "RowNo")
);
CREATE OR REPLACE VIEW "vwQcPengirimanNenasDetail" AS
SELECT s.*,
       s."N1"::bigint + s."N2" + s."N3" + s."N4" + s."N5" AS "TotalKirim"
FROM "TrnQcInspPengirimanNenas" s;

CREATE OR REPLACE VIEW "vwQcPengirimanNenasRekap" AS
SELECT "InspectionId", COUNT(*)::int AS "JumlahSampel",
       SUM("TkBor") AS "TkBor",
       SUM("TkKhl") AS "TkKhl",
       SUM("N1") AS "N1",
       SUM("N2") AS "N2",
       SUM("N3") AS "N3",
       SUM("N4") AS "N4",
       SUM("N5") AS "N5",
       SUM("TotalKirim")::bigint AS "TotalKirim"
FROM "vwQcPengirimanNenasDetail" GROUP BY "InspectionId";
