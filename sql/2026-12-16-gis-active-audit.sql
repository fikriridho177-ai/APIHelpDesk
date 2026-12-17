-- Jalankan sebelum dan sesudah cutover, setelah skrip 2026-12-14-helpdesk-gis.sql berhasil.
-- Jalankan SELECT ini secara terpisah untuk mengecek prasyarat bila muncul 42P01.
SELECT current_database() AS database_aktif,
       to_regclass('helpdesk_gis.layers') AS katalog_layer,
       to_regclass('helpdesk_gis.features') AS tabel_fitur;

-- Query berikut hanya membaca database.
SELECT pending."Id" AS draft_id, pending."LayerId", pending."LayerName", pending."LayerType",
       active.id IS NOT NULL AS in_active_catalog,
       CASE WHEN pending."LayerType" = 'VECTOR' THEN
            CASE WHEN pending."FeatureGeojson"->>'type' = 'FeatureCollection'
                 THEN jsonb_array_length(pending."FeatureGeojson"->'features')
                 WHEN pending."FeatureGeojson" IS NOT NULL THEN 1 END
       END AS source_features,
       active.feature_count AS catalog_features,
       active.storage_metadata->>'managedBy' AS raster_storage,
       active.group_name AS category,
       pending."LayerType" = 'VECTOR' AND pending."LayerName" ILIKE '%persil%' AS review_persil_mapping
FROM "TrnGisLayerEdit" pending
LEFT JOIN helpdesk_gis.layers active ON active.id = pending."LayerId"
WHERE pending."Status" = 'DIPUBLIKASIKAN' AND pending."PublishState" = 'PUBLISHED'
    AND pending."ActionType" <> 'EDIT_FEATURE' AND pending."Operation" = 'CREATE'
ORDER BY pending."Id";

SELECT l.id, l.name, l.feature_count, count(f.feature_id) AS actual_features,
       count(f.feature_id) FILTER (WHERE f.geom IS NULL OR ST_IsEmpty(f.geom)) AS missing_geometry,
       count(f.feature_id) FILTER (WHERE f.geom IS NOT NULL AND NOT ST_IsValid(f.geom)) AS invalid_geometry,
       count(f.feature_id) FILTER (WHERE f.properties IS NOT NULL AND jsonb_typeof(f.properties) <> 'object') AS invalid_attributes
FROM helpdesk_gis.layers l
LEFT JOIN helpdesk_gis.features f ON f.layer_id = l.id
WHERE l.layer_type = 'VECTOR'
GROUP BY l.id, l.name, l.feature_count
ORDER BY l.name, l.id;

SELECT "Sumber", count(*) FILTER (WHERE "Aktif") AS active,
       count(*) FILTER (WHERE "Aktif" AND "GeomValid") AS valid
FROM "MstPersilGeom"
GROUP BY "Sumber"
ORDER BY "Sumber";
