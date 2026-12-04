-- PostgreSQL Helpdesk. Jalankan setelah 2026-11-26-gis-edit-staging.sql.
BEGIN;
ALTER TABLE public."TrnGisLayerEdit"
    ADD COLUMN IF NOT EXISTS "ActionType" varchar(20) NOT NULL DEFAULT 'EDIT_FEATURE'
        CHECK ("ActionType" IN ('EDIT_FEATURE', 'CREATE_LAYER', 'UPLOAD_LAYER')),
    ADD COLUMN IF NOT EXISTS "LayerType" varchar(6) NOT NULL DEFAULT 'VECTOR'
        CHECK ("LayerType" IN ('VECTOR', 'RASTER')),
    ADD COLUMN IF NOT EXISTS "RasterFile" bytea,
    ADD COLUMN IF NOT EXISTS "RasterPreview" bytea;
COMMIT;
