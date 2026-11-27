BEGIN;
DO $$
DECLARE
    inspection_id bigint;
    result record;
BEGIN
    INSERT INTO "TrnQcInspection" ("FormId", "InspectionDate", "Commodity")
    SELECT "Id", DATE '2026-10-31', 'KELAPA' FROM "MstQcForm" WHERE "Code" = 'QC-PEMUPUKAN-KLP'
    ORDER BY "Id" DESC LIMIT 1 RETURNING "Id" INTO STRICT inspection_id;
    INSERT INTO "TrnQcInspSampelPemupukanKelapa"
        ("InspectionId", "RowNo", "NomorJalur", "JumlahPohon", "TertinggalPemupukan", "PupukMenggumpal",
         "PiringanGulma", "PiringanSerasah", "DosisTidakRata", "PenempatanNonStandar")
    VALUES (inspection_id, 1, 'J-01', 20, 2, 1, 2, 1, 0, 0),
           (inspection_id, 23, 'J-23', 10, 0, 0, 0, 0, 0, 3);
    SELECT * INTO STRICT result FROM "vwQcPemupukanKelapaRekap"
    WHERE "InspectionId" = inspection_id AND "Halaman" IS NULL;
    IF result."JumlahPohon" <> 30 OR result."TotalNonSpec" <> 9 OR result."PersenNonSpec" <> 30 THEN
        RAISE EXCEPTION 'Rekap Pemupukan Kelapa tidak sesuai.';
    END IF;
END $$;
ROLLBACK;
