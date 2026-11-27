BEGIN;
DO $$
BEGIN
    IF to_regclass('"TrnQcInspPengirimanNenas"') IS NOT NULL THEN
        LOCK TABLE "TrnQcInspPengirimanNenas" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcInspPengirimanNenas") THEN
            RAISE EXCEPTION 'Rollback QC-PENGIRIMAN-NNS ditolak karena detail sudah berisi data.';
        END IF;
    END IF;
END $$;
DROP VIEW IF EXISTS "vwQcPengirimanNenasRekap";
DROP VIEW IF EXISTS "vwQcPengirimanNenasDetail";
DROP TABLE IF EXISTS "TrnQcInspPengirimanNenas";
COMMIT;
