-- Jalankan setelah migrasi Fase 5 pada database uji. Seluruh data uji di-rollback.
BEGIN;

DO $$
DECLARE
    form_id int;
    inspection_id bigint;
    detail record;
    rekap record;
BEGIN
    SELECT "Id" INTO STRICT form_id
    FROM "MstQcForm"
    WHERE "Code" = 'QC-KEBERSIHAN-NNS'
    ORDER BY "Id" DESC
    LIMIT 1;

    INSERT INTO "TrnQcInspection"
        ("FormId", "InspectionDate", "Commodity", "PeriodYear", "PeriodMonth", "WilayahKode")
    VALUES (form_id, DATE '2026-10-31', 'NANAS', 2026, 10, 'QC-UJI-5')
    RETURNING "Id" INTO inspection_id;

    INSERT INTO "MstQcPenyesuaianPopulasi"
        ("NoReferensi", "Tanggal", "PersilKode", "WilayahKode", "Jenis", "JumlahPohon")
    VALUES
        ('QC-UJI-5-A', DATE '2026-10-01', 'QC-UJI-5-P1', 'QC-UJI-5', 'PENAMBAHAN', 25),
        ('QC-UJI-5-B', DATE '2026-10-18', 'QC-UJI-5-P1', 'QC-UJI-5', 'PENGURANGAN', 5),
        ('QC-UJI-5-C', DATE '2026-11-01', 'QC-UJI-5-P1', 'QC-UJI-5', 'PENAMBAHAN', 90);

    INSERT INTO "TrnQcKebersihanBulanan"
        ("InspectionId", "RowNo", "PeriodYear", "PeriodMonth", "PersilKode", "WilayahKode",
         "BulanTanam", "JumlahTanaman", "LuasHa", "Gulma0to5Ha", "Gulma5to10Ha")
    VALUES
        (inspection_id, 1, 2026, 10, 'QC-UJI-5-P1', 'QC-UJI-5', DATE '2025-05-24', 100, 4, 3, 1),
        (inspection_id, 2, 2026, 10, 'QC-UJI-5-P2', 'QC-UJI-5', NULL, 0, 0, 0, 0);

    SELECT * INTO STRICT detail FROM "vwQcKebersihanDetail"
    WHERE "InspectionId" = inspection_id AND "RowNo" = 1;
    IF ROW(detail."UmurTanam", detail."InventarisEfektif", detail."Sph", detail."PersenBersih")
       IS DISTINCT FROM ROW(17, 120::bigint, 30.00::numeric, 75.00::numeric) THEN
        RAISE EXCEPTION 'Hitungan detail Fase 5 tidak sesuai: %', detail;
    END IF;

    SELECT * INTO STRICT detail FROM "vwQcKebersihanDetail"
    WHERE "InspectionId" = inspection_id AND "RowNo" = 2;
    IF detail."UmurTanam" IS NOT NULL OR detail."Sph" IS NOT NULL OR detail."PersenKotor" IS NOT NULL THEN
        RAISE EXCEPTION 'Tanggal kosong dan pembagi nol harus menghasilkan NULL.';
    END IF;

    SELECT * INTO STRICT rekap FROM "vwQcKebersihanRekapWilayah"
    WHERE "PeriodYear" = 2026 AND "PeriodMonth" = 10 AND "WilayahKode" = 'QC-UJI-5';
    IF ROW(rekap."JumlahPersil", rekap."TotalTanaman", rekap."BersihHa", rekap."KotorHa", rekap."PersenKotor")
       IS DISTINCT FROM ROW(2, 120, 3::numeric, 1::numeric, 25::numeric) THEN
        RAISE EXCEPTION 'Rekap Fase 5 tidak sesuai: %', rekap;
    END IF;
END $$;

ROLLBACK;
