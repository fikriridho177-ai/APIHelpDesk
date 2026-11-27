BEGIN;
DO $$
BEGIN
    IF to_regclass('"TrnQcInspSampelPanenKelapa"') IS NOT NULL THEN
        LOCK TABLE "TrnQcInspSampelPanenKelapa" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcInspSampelPanenKelapa") THEN
            RAISE EXCEPTION 'Rollback Panen Kelapa ditolak karena detail sudah berisi data.';
        END IF;
    END IF;
    IF EXISTS (
        SELECT 1 FROM information_schema.columns WHERE table_schema = current_schema()
          AND table_name = 'MstQcForm' AND column_name = 'CompanyId'
    ) THEN
        LOCK TABLE "MstQcForm" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "MstQcForm" WHERE "CompanyId" IS NOT NULL) THEN
            RAISE EXCEPTION 'Rollback Panen Kelapa ditolak karena master memiliki pengikatan company.';
        END IF;
    END IF;
END $$;
DROP VIEW IF EXISTS "vwQcPanenKelapaRekap";
DROP VIEW IF EXISTS "vwQcPanenKelapaDetail";
DROP TABLE IF EXISTS "TrnQcInspSampelPanenKelapa";
ALTER TABLE "MstQcForm" DROP COLUMN IF EXISTS "CompanyId";
COMMIT;
