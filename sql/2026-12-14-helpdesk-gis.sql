BEGIN;

DO $check$
BEGIN
    IF current_database() <> 'helpdeskasd' THEN
        RAISE EXCEPTION 'Jalankan skrip ini pada database helpdeskasd. Database saat ini: %', current_database();
    END IF;
END $check$;

CREATE EXTENSION IF NOT EXISTS postgis;
CREATE SCHEMA IF NOT EXISTS helpdesk_gis;

CREATE TABLE IF NOT EXISTS helpdesk_gis.layers (
    id uuid PRIMARY KEY,
    name text NOT NULL,
    description text NOT NULL DEFAULT '',
    layer_type text NOT NULL CHECK (layer_type IN ('VECTOR', 'RASTER')),
    source_type text,
    storage_metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
    geometry_type text,
    feature_count bigint NOT NULL DEFAULT 0,
    style_json jsonb NOT NULL DEFAULT '{}'::jsonb,
    is_visible boolean NOT NULL DEFAULT true,
    default_visible boolean NOT NULL DEFAULT false,
    group_name text,
    sort_order integer NOT NULL DEFAULT 0,
    created_at timestamptz NOT NULL DEFAULT now(),
    updated_at timestamptz NOT NULL DEFAULT now(),
    bbox geometry(Geometry, 4326),
    state text NOT NULL DEFAULT 'READY'
);

CREATE TABLE IF NOT EXISTS helpdesk_gis.features (
    layer_id uuid NOT NULL REFERENCES helpdesk_gis.layers(id),
    feature_id text NOT NULL,
    properties jsonb,
    geom geometry(Geometry, 4326),
    PRIMARY KEY (layer_id, feature_id)
);

CREATE INDEX IF NOT EXISTS ix_helpdesk_gis_features_geom
    ON helpdesk_gis.features USING gist (geom);

COMMIT;
