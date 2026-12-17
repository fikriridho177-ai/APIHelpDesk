using System.Text.Json.Nodes;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;
using Npgsql;

namespace AuthUtility.Api.Gis;

public sealed partial class GisLayerPublisher
{
    internal async Task<PublishOutcome> PublishLayerAsync(GisLayerEdit row, JsonArray? features,
        JsonObject metadata, CancellationToken ct, bool legacy = false)
    {
        if (!GisHelpDeskWriteAttribute.IsTarget(db))
            return Fail("Publikasi GIS hanya tersedia pada PostgreSQL helpdeskasd.");
        var transaction = db.Database.CurrentTransaction!;
        var conn = (NpgsqlConnection)db.Database.GetDbConnection();
        var tx = (NpgsqlTransaction)transaction.GetDbTransaction();
        const string savepoint = "publish_gis_layer";
        await transaction.CreateSavepointAsync(savepoint, ct);

        async Task<int> Execute(string sql, params (string Name, object Value)[] args)
        {
            await using var command = new NpgsqlCommand(sql, conn, tx);
            command.Parameters.AddWithValue("layer", row.LayerId);
            foreach (var (name, value) in args) command.Parameters.AddWithValue(name, value);
            return await command.ExecuteNonQueryAsync(ct);
        }

        try
        {
            await Execute("SELECT pg_advisory_xact_lock(hashtext(@layer::text))");
            var updateExisting = row.Operation == "UPDATE";
            var raster = row.LayerType == "RASTER";
            if (!updateExisting && !legacy)
            {
                var key = string.Join("|", new[] { "company", "region", "category", "code" }
                    .Select(field => metadata[field]?.ToString().Trim().ToUpperInvariant() ?? ""));
                await Execute("SELECT pg_advisory_xact_lock(hashtextextended(@key, 1))", ("key", key));
                await using var exists = new NpgsqlCommand("""
                    SELECT 1 FROM helpdesk_gis.layers
                    WHERE id <> @layer AND upper(storage_metadata->>'company') = upper(@metadata::jsonb->>'company')
                      AND upper(storage_metadata->>'region') = upper(@metadata::jsonb->>'region')
                      AND upper(group_name) = upper(@metadata::jsonb->>'category')
                      AND upper(storage_metadata->>'code') = upper(@metadata::jsonb->>'code')
                    LIMIT 1
                    """, conn, tx);
                exists.Parameters.AddWithValue("layer", row.LayerId);
                exists.Parameters.AddWithValue("metadata", metadata.ToJsonString());
                if (await exists.ExecuteScalarAsync(ct) != null)
                    throw new InvalidDataException("Kode layer sudah dipakai pada Company, wilayah, dan kategori ini.");
            }
            uint[] oldRasterObjects = [];
            if (raster)
            {
                if (row.RasterFile == null || row.RasterPreview == null || metadata["raster"] is not JsonObject rasterMetadata)
                    throw new InvalidDataException("Konten GeoTIFF belum tersedia.");
                if (updateExisting)
                {
                    await using var current = new NpgsqlCommand("""
                        SELECT storage_metadata::text FROM helpdesk_gis.layers
                        WHERE id = @layer AND layer_type = 'RASTER' FOR UPDATE
                        """, conn, tx);
                    current.Parameters.AddWithValue("layer", row.LayerId);
                    if (await current.ExecuteScalarAsync(ct) is string json &&
                        JsonNode.Parse(json) is JsonObject original && original["managedBy"]?.ToString() == RasterDatabaseMarker)
                        oldRasterObjects = new[] { "sourceOid", "previewOid" }.Select(key =>
                            original[key]?.GetValue<uint>() ?? 0).Where(oid => oid != 0).Distinct().ToArray();
                }

                async Task<uint> StoreRasterObject(byte[] bytes)
                {
                    await using var save = new NpgsqlCommand("SELECT lo_from_bytea(0::oid, @content)", conn, tx);
                    save.Parameters.AddWithValue("content", bytes);
                    return (uint)(await save.ExecuteScalarAsync(ct))!;
                }

                rasterMetadata["sourceSrid"] = metadata["epsg"]?.DeepClone();
                metadata["managedBy"] = RasterDatabaseMarker;
                metadata["sourceOid"] = await StoreRasterObject(row.RasterFile);
                metadata["previewOid"] = await StoreRasterObject(row.RasterPreview);
            }

            var extent = (raster ? metadata["raster"]?["extent"] : metadata["metrics"]?["extent"]) as JsonArray;
            var bounds = extent?.Select(item => item!.GetValue<double>()).ToArray() ?? [];
            var geometryType = metadata["geometryType"]?.ToString() ?? "";
            metadata["helpdeskEditId"] = row.Id;
            if (updateExisting)
            {
                var affected = await Execute("""
                    UPDATE helpdesk_gis.layers
                    SET updated_at = now(),
                        storage_metadata = CASE WHEN @raster THEN
                            storage_metadata || (@metadata::jsonb - 'helpdeskEditId' - 'category' - 'company' - 'region' - 'code')
                            ELSE storage_metadata END,
                        bbox = CASE WHEN @raster AND cardinality(@bounds) = 4 THEN
                            ST_MakeEnvelope(@bounds[1], @bounds[2], @bounds[3], @bounds[4], 4326) ELSE bbox END
                    WHERE id = @layer AND state = 'READY' AND is_visible AND layer_type = @type
                        AND (@raster OR replace(upper(geometry_type), 'MULTI', '') = upper(@geometry))
                        AND (storage_metadata->>'company' IS NULL OR storage_metadata->>'company' = @metadata::jsonb->>'company')
                        AND (storage_metadata->>'region' IS NULL OR storage_metadata->>'region' = @metadata::jsonb->>'region')
                    """, ("type", row.LayerType), ("raster", raster), ("metadata", metadata.ToJsonString()),
                    ("bounds", bounds), ("geometry", geometryType));
                if (affected != 1) throw new InvalidDataException("Tipe atau layer tujuan impor tidak sesuai dengan katalog GIS aktif.");
            }
            else
            {
                var affected = await Execute("""
                    INSERT INTO helpdesk_gis.layers
                        (id, name, description, layer_type, source_type, storage_metadata, geometry_type, group_name, bbox, style_json)
                    VALUES (@layer, @name, @description, @type, @format, @metadata::jsonb,
                            nullif(@geometry, ''), nullif(@category, ''),
                            CASE WHEN cardinality(@bounds) = 4 THEN ST_MakeEnvelope(@bounds[1], @bounds[2], @bounds[3], @bounds[4], 4326) END,
                            CASE WHEN @type = 'RASTER' THEN '{"opacity":0.8}'::jsonb ELSE '{}'::jsonb END)
                    ON CONFLICT (id) DO NOTHING
                    """, ("name", row.LayerName), ("description", metadata["description"]?.ToString() ?? ""),
                    ("type", row.LayerType), ("format", raster ? "GEOTIFF" : metadata["format"]?.ToString() ?? "draw"),
                    ("metadata", metadata.ToJsonString()), ("geometry", geometryType),
                    ("category", metadata["category"]?.ToString() ?? ""), ("bounds", bounds));
                if (affected == 0)
                {
                    await using var check = new NpgsqlCommand("""
                        SELECT 1 FROM helpdesk_gis.layers WHERE id = @layer AND storage_metadata->>'helpdeskEditId' = @edit
                        """, conn, tx);
                    check.Parameters.AddWithValue("layer", row.LayerId);
                    check.Parameters.AddWithValue("edit", row.Id.ToString(System.Globalization.CultureInfo.InvariantCulture));
                    if (await check.ExecuteScalarAsync(ct) == null)
                        throw new InvalidDataException("ID layer berkonflik dengan katalog HelpDesk.");
                    // Skip legacy rows that were already moved. Discard any raster objects created during this attempt.
                    await transaction.RollbackToSavepointAsync(savepoint, ct);
                    await transaction.ReleaseSavepointAsync(savepoint, ct);
                    return new(true, "PUBLISHED", null);
                }
            }

            if (!raster && features != null)
            {
                // Only an explicit file ID updates an existing object. Generated IDs are unique to this draft.
                var matchIds = updateExisting && metadata["importMode"]?.ToString() == "UPSERT";
                var written = await Execute("""
                    INSERT INTO helpdesk_gis.features AS current_feature (layer_id, feature_id, properties, geom)
                    SELECT @layer,
                           CASE WHEN NOT @existing THEN feature->>'id'
                                WHEN @match AND nullif(btrim(feature->>'id'), '') IS NOT NULL THEN feature->>'id'
                                ELSE 'hd-upload-' || @edit::text || '-' || ordinal::text END,
                           coalesce(nullif(feature->'properties', 'null'::jsonb), '{}'::jsonb),
                           ST_SetSRID(ST_Force2D(ST_GeomFromGeoJSON((feature->'geometry')::text)), 4326)
                    FROM jsonb_array_elements(@features::jsonb) WITH ORDINALITY AS source(feature, ordinal)
                    ON CONFLICT (layer_id, feature_id) DO UPDATE
                    SET properties = coalesce(current_feature.properties, '{}'::jsonb) || excluded.properties,
                        geom = excluded.geom
                    WHERE @match
                      AND (current_feature.properties->>'Company' IS NULL
                           OR current_feature.properties->>'Company' = excluded.properties->>'Company')
                      AND (coalesce(current_feature.properties->>'KodeWilayah', current_feature.properties->>'Wilayah') IS NULL
                           OR coalesce(current_feature.properties->>'KodeWilayah', current_feature.properties->>'Wilayah') =
                              coalesce(excluded.properties->>'KodeWilayah', excluded.properties->>'Wilayah'))
                    """, ("existing", updateExisting), ("match", matchIds), ("edit", row.Id), ("features", features.ToJsonString()));
                if (written != features.Count) throw new InvalidDataException("Jumlah objek tersimpan tidak sesuai. Periksa duplikasi ID, Company, dan wilayah objek tujuan.");
                await Execute("""
                    UPDATE helpdesk_gis.layers SET feature_count = footprint.count,
                        bbox = ST_SetSRID(footprint.bounds::geometry, 4326), updated_at = now()
                    FROM (SELECT count(*) AS count, ST_Extent(geom) AS bounds
                          FROM helpdesk_gis.features WHERE layer_id = @layer) footprint
                    WHERE id = @layer
                    """);
            }

            foreach (var oid in oldRasterObjects)
            {
                await using var unlink = new NpgsqlCommand("SELECT lo_unlink(@oid)", conn, tx);
                unlink.Parameters.AddWithValue("oid", NpgsqlTypes.NpgsqlDbType.Oid, oid);
                await unlink.ExecuteNonQueryAsync(ct);
            }
            await transaction.ReleaseSavepointAsync(savepoint, ct);
            return new(true, "PUBLISHED", null);
        }
        catch (Exception error) when (error is NpgsqlException or IOException or InvalidDataException or UnauthorizedAccessException
            or InvalidOperationException or ArgumentException or System.Text.Json.JsonException)
        {
            await transaction.RollbackToSavepointAsync(savepoint, ct);
            return Fail(error is NpgsqlException ? "Publikasi gagal. Periksa skema PostGIS, ID objek, dan geometri sumber." : error.Message);
        }
    }
    internal const string RasterDatabaseMarker = "helpdesk-postgres-raster-v1";
}
