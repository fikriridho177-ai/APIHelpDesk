BEGIN;
DO $$
BEGIN
    IF to_regclass('"TrnQcInspSampelPlNenas"') IS NOT NULL THEN
        LOCK TABLE "TrnQcInspSampelPlNenas" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcInspSampelPlNenas") THEN
            RAISE EXCEPTION 'Rollback PL Nenas dibatalkan karena detail sudah berisi data.';
        END IF;
        IF EXISTS (SELECT 1 FROM "MstQcForm" WHERE "Code" = 'QC-PL-NNS' AND "Active") THEN
            RAISE EXCEPTION 'Rollback PL Nenas dibatalkan karena form masih aktif.';
        END IF;
    END IF;
END $$;
DROP VIEW IF EXISTS "vwQcPlNenasRekap";
DROP VIEW IF EXISTS "vwQcPlNenasDetail";
DROP TABLE IF EXISTS "TrnQcInspSampelPlNenas";
COMMIT;
