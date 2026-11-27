BEGIN;
DO $$
BEGIN
    IF to_regclass('"TrnQcInspSampelPemupukanKelapa"') IS NOT NULL THEN
        LOCK TABLE "TrnQcInspSampelPemupukanKelapa" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcInspSampelPemupukanKelapa") THEN
            RAISE EXCEPTION 'Rollback Pemupukan Kelapa dibatalkan karena detail sudah berisi data.';
        END IF;
        IF EXISTS (SELECT 1 FROM "MstQcForm" WHERE "Code" = 'QC-PEMUPUKAN-KLP' AND "Active") THEN
            RAISE EXCEPTION 'Rollback Pemupukan Kelapa dibatalkan karena form masih aktif.';
        END IF;
    END IF;
END $$;
DROP VIEW IF EXISTS "vwQcPemupukanKelapaRekap";
DROP VIEW IF EXISTS "vwQcPemupukanKelapaDetail";
DROP TABLE IF EXISTS "TrnQcInspSampelPemupukanKelapa";
COMMIT;
