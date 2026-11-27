BEGIN;
DO $$
BEGIN
    IF to_regclass('"TrnQcInspDosisPupukTabur"') IS NOT NULL THEN
        LOCK TABLE "TrnQcInspDosisPupukTabur" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcInspDosisPupukTabur") THEN
            RAISE EXCEPTION 'Rollback Pupuk Tabur ditolak karena ada data.';
        END IF;
    END IF;
    IF to_regclass('"TrnQcInspDosisPupukDasar"') IS NOT NULL THEN
        LOCK TABLE "TrnQcInspDosisPupukDasar" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcInspDosisPupukDasar") THEN
            RAISE EXCEPTION 'Rollback Pupuk Dasar ditolak karena ada data.';
        END IF;
    END IF;
    IF to_regclass('"TrnQcInspDosisPupukPower"') IS NOT NULL THEN
        LOCK TABLE "TrnQcInspDosisPupukPower" IN ACCESS EXCLUSIVE MODE;
        IF EXISTS (SELECT 1 FROM "TrnQcInspDosisPupukPower") THEN
            RAISE EXCEPTION 'Rollback Pupuk Power ditolak karena ada data.';
        END IF;
    END IF;
END $$;
DROP VIEW IF EXISTS "vwQcPupukTaburRekap";
DROP VIEW IF EXISTS "vwQcPupukTaburDetail";
DROP TABLE IF EXISTS "TrnQcInspDosisPupukTabur";
DROP VIEW IF EXISTS "vwQcPupukDasarRekap";
DROP VIEW IF EXISTS "vwQcPupukDasarDetail";
DROP TABLE IF EXISTS "TrnQcInspDosisPupukDasar";
DROP VIEW IF EXISTS "vwQcPupukPowerRekap";
DROP VIEW IF EXISTS "vwQcPupukPowerDetail";
DROP TABLE IF EXISTS "TrnQcInspDosisPupukPower";
COMMIT;
