BEGIN;
DO $$
BEGIN
    IF to_regclass('"TrnQcInspInventarisKelapa"') IS NOT NULL THEN
        LOCK TABLE "TrnQcInspInventarisKelapa" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcInspInventarisKelapa") THEN
            RAISE EXCEPTION 'Rollback QC-INVENTARIS-KLP ditolak karena detail sudah berisi data.';
        END IF;
    END IF;
END $$;
DROP VIEW IF EXISTS "vwQcInventarisKelapaRekap";
DROP VIEW IF EXISTS "vwQcInventarisKelapaDetail";
DROP TABLE IF EXISTS "TrnQcInspInventarisKelapa";
COMMIT;
