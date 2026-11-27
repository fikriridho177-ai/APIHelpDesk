BEGIN;
DO $$
DECLARE
    inspection_id bigint;
    result record;
BEGIN
    INSERT INTO "TrnQcInspection" ("FormId", "InspectionDate", "Commodity")
    SELECT "Id", DATE '2026-10-31', 'KELAPA' FROM "MstQcForm" WHERE "Code" = 'QC-PANEN-KLP-RSTM'
    ORDER BY "Id" DESC LIMIT 1 RETURNING "Id" INTO STRICT inspection_id;
    INSERT INTO "TrnQcInspSampelPanenKelapa"
        ("InspectionId", "RowNo", "JalurSampel", "PohonPerJalur", "BuahTertinggalBlok", "BuahTertinggalPohon",
         "BuahMudaDipanen", "PeletakanSabutPohon", "BuahLebih24Jam", "BuahDiTepiKanal", "BuahKupasTidakDitutup")
    VALUES (inspection_id, 1, 'J01', 20, 2, 3, 1, 12, 3, 2, 0),
           (inspection_id, 23, 'J23', 10, 1, 2, 0, 3, 1, 0, 1);
    SELECT * INTO STRICT result FROM "vwQcPanenKelapaRekap"
    WHERE "InspectionId" = inspection_id AND "Halaman" IS NULL;
    IF result."PohonPerJalur" <> 30 OR result."TotalLosses" <> 9 OR result."TotalLossPercent" <> 30
       OR result."PeletakanSabutPersen" <> 50 OR result."PohonNormal" IS NOT NULL THEN
        RAISE EXCEPTION 'Rekap Panen Kelapa RSTM tidak sesuai.';
    END IF;
END $$;
ROLLBACK;
