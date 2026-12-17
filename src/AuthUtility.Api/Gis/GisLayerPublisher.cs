using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Storage;
using System.Text.Json;
using Npgsql;

namespace AuthUtility.Api.Gis;

public sealed record PublishOutcome(bool Published, string State, string? Note);

public sealed partial class GisLayerPublisher(AppDbContext db)
{
    public async Task<PublishOutcome> ApplyAsync(Guid layerId, string operation, string? targetFeatureId,
        string? featureGeojson, string? properties, long editId, CancellationToken ct = default)
    {
        if (!GisHelpDeskWriteAttribute.IsTarget(db))
            return Fail("Publikasi GIS hanya tersedia pada PostgreSQL helpdeskasd.");

        var transaction = db.Database.CurrentTransaction
            ?? throw new InvalidOperationException("Publikasi GIS membutuhkan transaksi HelpDesk.");
        const string savepoint = "publish_gis_feature";
        await transaction.CreateSavepointAsync(savepoint, ct);
        var conn = (NpgsqlConnection)db.Database.GetDbConnection();
        var tx = (NpgsqlTransaction)transaction.GetDbTransaction();
        bool layerExists;
        try
        {
            await using (var find = new NpgsqlCommand(
                """
                SELECT id::text FROM helpdesk_gis.layers
                WHERE id = @id AND layer_type = 'VECTOR' AND state = 'READY' AND is_visible
                  AND (@operation = 'DELETE' OR (
                    (geometry_type IS NOT NULL AND replace(upper(geometry_type), 'MULTI', '') =
                        replace(upper(@geojson::jsonb->>'type'), 'MULTI', ''))
                    AND (storage_metadata->>'company' IS NULL OR storage_metadata->>'company' = @props::jsonb->>'Company')
                    AND (storage_metadata->>'region' IS NULL OR storage_metadata->>'region' =
                        coalesce(@props::jsonb->>'KodeWilayah', @props::jsonb->>'Wilayah'))
                  )) FOR UPDATE
                """,
                conn, tx))
            {
                find.Parameters.AddWithValue("id", layerId);
                find.Parameters.AddWithValue("operation", operation);
                find.Parameters.AddWithValue("geojson", NpgsqlTypes.NpgsqlDbType.Text, (object?)featureGeojson ?? DBNull.Value);
                find.Parameters.AddWithValue("props", NpgsqlTypes.NpgsqlDbType.Text, (object?)properties ?? DBNull.Value);
                layerExists = await find.ExecuteScalarAsync(ct) is string;
            }
            if (!layerExists)
            {
                await transaction.ReleaseSavepointAsync(savepoint, ct);
                return Fail("Layer vektor, tipe geometri, Company, atau wilayah tujuan tidak sesuai.");
            }

            switch (operation)
            {
                case "CREATE":
                {
                    var featureId = $"hd-{editId}";
                    await using var insert = new NpgsqlCommand("""
                        INSERT INTO helpdesk_gis.features (layer_id, feature_id, properties, geom)
                        VALUES (@id, @fid, COALESCE(@props::jsonb, jsonb_build_object()), ST_SetSRID(ST_Force2D(ST_GeomFromGeoJSON(@geojson)), 4326))
                        ON CONFLICT (layer_id, feature_id) DO NOTHING
                        """, conn, tx);
                    insert.Parameters.AddWithValue("id", layerId);
                    insert.Parameters.AddWithValue("fid", featureId);
                    insert.Parameters.AddWithValue("props", (object?)properties ?? DBNull.Value);
                    insert.Parameters.AddWithValue("geojson", featureGeojson!);
                    await insert.ExecuteNonQueryAsync(ct);
                    targetFeatureId = featureId;
                    break;
                }
                case "UPDATE":
                {
                    await using var update = new NpgsqlCommand("""
                        UPDATE helpdesk_gis.features
                        SET properties = COALESCE(@props::jsonb, properties),
                            geom = ST_SetSRID(ST_Force2D(ST_GeomFromGeoJSON(@geojson)), 4326)
                        WHERE layer_id = @id AND feature_id = @fid
                          AND (properties->>'Company' IS NULL OR properties->>'Company' = @props::jsonb->>'Company')
                          AND (coalesce(properties->>'KodeWilayah', properties->>'Wilayah') IS NULL OR
                            coalesce(properties->>'KodeWilayah', properties->>'Wilayah') =
                            coalesce(@props::jsonb->>'KodeWilayah', @props::jsonb->>'Wilayah'))
                        """, conn, tx);
                    update.Parameters.AddWithValue("id", layerId);
                    update.Parameters.AddWithValue("fid", targetFeatureId!);
                    update.Parameters.AddWithValue("props", (object?)properties ?? DBNull.Value);
                    update.Parameters.AddWithValue("geojson", featureGeojson!);
                    if (await update.ExecuteNonQueryAsync(ct) == 0)
                        return Fail("Feature target tidak ditemukan di layer HelpDesk.");
                    break;
                }
                case "DELETE":
                {
                    await using var delete = new NpgsqlCommand(
                        """DELETE FROM helpdesk_gis.features WHERE layer_id = @id AND feature_id = @fid""", conn, tx);
                    delete.Parameters.AddWithValue("id", layerId);
                    delete.Parameters.AddWithValue("fid", targetFeatureId!);
                    if (await delete.ExecuteNonQueryAsync(ct) == 0)
                        return Fail("Feature target tidak ditemukan di layer HelpDesk.");
                    break;
                }
                default:
                    return Fail($"Operasi tidak dikenal: {operation}");
            }

            // jaga statistik katalog tetap benar
            await using (var refresh = new NpgsqlCommand("""
                UPDATE helpdesk_gis.layers
                SET feature_count = (SELECT count(*)::bigint FROM helpdesk_gis.features WHERE layer_id = @id),
                    bbox = (SELECT ST_SetSRID(ST_Extent(geom)::geometry, 4326)
                            FROM helpdesk_gis.features WHERE layer_id = @id),
                    updated_at = now()
                WHERE id = @id
                """, conn, tx))
            {
                refresh.Parameters.AddWithValue("id", layerId);
                await refresh.ExecuteNonQueryAsync(ct);
            }

            await transaction.ReleaseSavepointAsync(savepoint, ct);
            return new PublishOutcome(true, "PUBLISHED",
                operation == "DELETE" ? null : targetFeatureId);
        }
        catch (Exception error) when (error is NpgsqlException or PostgresException or JsonException)
        {
            await transaction.RollbackToSavepointAsync(savepoint, ct);
            return Fail(error.Message);
        }
    }

    private static PublishOutcome Fail(string note) => new(false, "FAILED", Truncate(note));

    private static string Truncate(string s) => s.Length <= 490 ? s : s[..490];

}
