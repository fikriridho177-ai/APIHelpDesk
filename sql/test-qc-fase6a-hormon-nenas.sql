BEGIN;
DO $$
DECLARE
    inspection_id bigint;
    all_pages record;
    second_page record;
BEGIN
    INSERT INTO "TrnQcInspection" ("FormId", "InspectionDate", "Commodity")
    SELECT "Id", DATE '2026-10-31', 'NANAS' FROM "MstQcForm" WHERE "Code" = 'QC-HORMON-NNS'
    ORDER BY "Id" DESC LIMIT 1 RETURNING "Id" INTO STRICT inspection_id;

    INSERT INTO "TrnQcInspSampelHormonNenas"
        ("InspectionId", "RowNo", "NomorJalur", "JumlahPohon", "TidakBerbunga",
         "Umur60to79", "Umur80to99", "Umur100to119", "UmurOver120")
    VALUES (inspection_id, 1, 'J-01', 40, 2, 1, 2, 3, 4),
           (inspection_id, 21, 'J-21', 50, 1, 0, 2, 0, 0);

    SELECT * INTO STRICT all_pages FROM "vwQcHormonNenasRekap"
    WHERE "InspectionId" = inspection_id AND "Halaman" IS NULL;
    SELECT * INTO STRICT second_page FROM "vwQcHormonNenasRekap"
    WHERE "InspectionId" = inspection_id AND "Halaman" = 2;
    IF ROW(all_pages."JumlahPohon", all_pages."BuahMusim", all_pages."TotalNonSpec", all_pages."PersenNonSpec")
        IS DISTINCT FROM ROW(90::bigint, 12::bigint, 15::bigint, 16.67::numeric)
       OR second_page."PersenNonSpec" <> 6 THEN
        RAISE EXCEPTION 'Rekap Hormon Nenas tidak sesuai: %, %', all_pages, second_page;
    END IF;
END $$;
ROLLBACK;
