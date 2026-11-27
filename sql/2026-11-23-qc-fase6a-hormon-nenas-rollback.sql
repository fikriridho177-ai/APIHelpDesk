BEGIN;
DO $$
BEGIN
    IF to_regclass('"TrnQcInspSampelHormonNenas"') IS NOT NULL THEN
        LOCK TABLE "TrnQcInspSampelHormonNenas" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcInspSampelHormonNenas") THEN
            RAISE EXCEPTION 'Rollback Hormon Nenas dibatalkan karena detail sudah berisi data.';
        END IF;
        IF EXISTS (SELECT 1 FROM "MstQcForm" WHERE "Code" = 'QC-HORMON-NNS' AND "Active") THEN
            RAISE EXCEPTION 'Rollback Hormon Nenas dibatalkan karena form masih aktif.';
        END IF;
    END IF;
END $$;
DROP VIEW IF EXISTS "vwQcHormonNenasRekap";
DROP VIEW IF EXISTS "vwQcHormonNenasDetail";
DROP TABLE IF EXISTS "TrnQcInspSampelHormonNenas";
COMMIT;
