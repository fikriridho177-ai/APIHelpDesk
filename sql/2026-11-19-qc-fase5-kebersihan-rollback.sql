BEGIN;

DO $$
BEGIN
    IF to_regclass('"TrnQcKebersihanBulanan"') IS NOT NULL THEN
        LOCK TABLE "TrnQcKebersihanBulanan" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcKebersihanBulanan") THEN
            RAISE EXCEPTION 'Rollback Fase 5 dibatalkan karena detail kebersihan sudah berisi data.';
        END IF;
    END IF;

    IF to_regclass('"MstQcPenyesuaianPopulasi"') IS NOT NULL THEN
        LOCK TABLE "MstQcPenyesuaianPopulasi" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "MstQcPenyesuaianPopulasi") THEN
            RAISE EXCEPTION 'Rollback Fase 5 dibatalkan karena penyesuaian populasi sudah berisi data.';
        END IF;
    END IF;

    IF EXISTS (
        SELECT 1 FROM "UtlGroupMenu" gm
        JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
        LEFT JOIN "UtlGroup" g ON g."Id" = gm."GroupId"
        WHERE m."Code" = 'QC_KEBERSIHAN'
          AND (g."Code" IS DISTINCT FROM 'ADMIN'
            OR (gm."CanView" AND gm."CanRead" AND gm."CanCreate" AND gm."CanUpdate"
                AND gm."CanDelete" AND gm."CanApprove" AND gm."CanExport") IS DISTINCT FROM true)
    ) THEN
        RAISE EXCEPTION 'Rollback Fase 5 dibatalkan karena izin menu Kebersihan sudah disesuaikan.';
    END IF;
END $$;

DROP VIEW IF EXISTS "vwQcKebersihanRekapWilayah";
DROP VIEW IF EXISTS "vwQcKebersihanRekap";
DROP VIEW IF EXISTS "vwQcKebersihanDetail";
DROP TABLE IF EXISTS "TrnQcKebersihanBulanan";
DROP TABLE IF EXISTS "MstQcPenyesuaianPopulasi";

DELETE FROM "UtlGroupMenu" gm
USING "UtlMenu" m
WHERE gm."MenuId" = m."Id" AND m."Code" = 'QC_KEBERSIHAN';

DELETE FROM "UtlMenu" WHERE "Code" = 'QC_KEBERSIHAN';

COMMIT;
