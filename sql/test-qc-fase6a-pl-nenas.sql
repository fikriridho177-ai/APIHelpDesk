BEGIN;

DO $$
DECLARE
    inspection_id bigint;
    recap record;
BEGIN
    INSERT INTO "TrnQcInspection" ("FormId", "InspectionDate", "Commodity")
    SELECT "Id", DATE '2026-10-31', 'NANAS' FROM "MstQcForm" WHERE "Code" = 'QC-PL-NNS'
    ORDER BY "Id" DESC LIMIT 1 RETURNING "Id" INTO STRICT inspection_id;

    INSERT INTO "TrnQcInspSampelPlNenas"
        ("InspectionId", "RowNo", "NomorJalur", "LuasSampelM2", "LuasGulmaM2",
         "BatangSisa", "TunasanMahkota", "JarakSampahCm", "AlangAlangHidup")
    VALUES (inspection_id, 1, 'J-01', 10, 5, 1, 3, 69, true),
           (inspection_id, 2, 'J-02', 30, 3, 0, 1, 70, false);

    SELECT * INTO STRICT recap FROM "vwQcPlNenasRekap" WHERE "InspectionId" = inspection_id;
    IF ROW(recap."JumlahSampel", recap."PersenGulma", recap."JumlahJarakNonSpec", recap."RataJarakSampahCm")
        IS DISTINCT FROM ROW(2, 20::numeric, 1, 69.5::numeric) THEN
        RAISE EXCEPTION 'Rekap PL Nenas tidak cocok: %', recap;
    END IF;
END $$;

ROLLBACK;
