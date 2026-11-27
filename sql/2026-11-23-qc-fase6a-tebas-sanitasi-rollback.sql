BEGIN;
DO $$
BEGIN
    IF to_regclass('"TrnQcInspSampelTebasSanitasi"') IS NOT NULL THEN
        LOCK TABLE "TrnQcInspSampelTebasSanitasi" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcInspSampelTebasSanitasi") THEN
            RAISE EXCEPTION 'Rollback Tebas dan Sanitasi dibatalkan karena detail sudah berisi data.';
        END IF;
    END IF;
END $$;
DROP VIEW IF EXISTS "vwQcTebasSanitasiRekap";
DROP VIEW IF EXISTS "vwQcTebasSanitasiDetail";
DROP TABLE IF EXISTS "TrnQcInspSampelTebasSanitasi";
COMMIT;
