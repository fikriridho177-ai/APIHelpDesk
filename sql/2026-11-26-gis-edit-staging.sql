-- Tahap 2: staging edit layer GIS + approval terhubung tiket layanan GIS.
-- Target: PostgreSQL helpdeskasd. Idempotent, aman dijalankan ulang.
-- Alur status: DRAF -> MENUNGGU_PERIKSA -> DIPUBLIKASIKAN | PERLU_PERBAIKAN.
-- Publish fisik ke WebGIS (app.layers/gis.layer_*) hanya bila ConnectionStrings:WebGisWrite
-- diaktifkan; selama tidak diisi, hasil review tersimpan sebagai DIPUBLIKASIKAN dicatat
-- dengan PublishState='MENUNGGU_WEBGIS'.

BEGIN;

CREATE TABLE IF NOT EXISTS "TrnGisLayerEdit" (
    "Id"                bigserial PRIMARY KEY,
    "TicketId"          bigint REFERENCES "TrnLynRequest" ("Id") ON DELETE SET NULL,
    "LayerId"           uuid        NOT NULL,
    "LayerName"         varchar(200) NOT NULL,
    "Operation"         varchar(10)  NOT NULL,
    "TargetFeatureId"   varchar(100),
    "FeatureGeojson"    jsonb,
    "Properties"        jsonb,
    "Status"            varchar(20)  NOT NULL DEFAULT 'DRAF',
    "SubmittedByUserId" integer,
    "SubmittedByName"   varchar(150),
    "SubmittedAt"       timestamptz,
    "ReviewedByUserId"  integer,
    "ReviewedByName"    varchar(150),
    "ReviewedAt"        timestamptz,
    "ReviewNote"        varchar(1000),
    "PublishState"      varchar(25)  NOT NULL DEFAULT 'NONE',
    "PublishNote"       varchar(500),
    "CreatedByUserId"   integer      NOT NULL,
    "CreatedByName"     varchar(150) NOT NULL,
    "CreatedAt"         timestamptz  NOT NULL DEFAULT now(),
    "UpdatedAt"         timestamptz,
    CONSTRAINT "ck_trn_gis_layer_edit_operation"
        CHECK ("Operation" IN ('CREATE', 'UPDATE', 'DELETE')),
    CONSTRAINT "ck_trn_gis_layer_edit_status"
        CHECK ("Status" IN ('DRAF', 'MENUNGGU_PERIKSA', 'DIPUBLIKASIKAN', 'PERLU_PERBAIKAN')),
    CONSTRAINT "ck_trn_gis_layer_edit_publish"
        CHECK ("PublishState" IN ('NONE', 'PUBLISHED', 'MENUNGGU_WEBGIS', 'FAILED')),
    CONSTRAINT "ck_trn_gis_layer_edit_update_has_feature"
        CHECK ("Operation" <> 'UPDATE' OR "TargetFeatureId" IS NOT NULL)
);

CREATE INDEX IF NOT EXISTS "ix_gis_layer_edit_status" ON "TrnGisLayerEdit" ("Status", "CreatedAt" DESC);
CREATE INDEX IF NOT EXISTS "ix_gis_layer_edit_layer"  ON "TrnGisLayerEdit" ("LayerId");
CREATE INDEX IF NOT EXISTS "ix_gis_layer_edit_ticket" ON "TrnGisLayerEdit" ("TicketId");
CREATE INDEX IF NOT EXISTS "ix_gis_layer_edit_owner"  ON "TrnGisLayerEdit" ("CreatedByUserId", "Status");

COMMIT;

-- Verifikasi:
--   SELECT "Status", count(*) FROM "TrnGisLayerEdit" GROUP BY 1;
