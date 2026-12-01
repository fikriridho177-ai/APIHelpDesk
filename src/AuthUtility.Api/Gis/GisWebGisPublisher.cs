using System.Text.Json;
using System.Text.RegularExpressions;
using Npgsql;

namespace AuthUtility.Api.Gis;

public sealed record PublishOutcome(bool Published, string State, string? Note);

// Penulis TERPISAH dari WebGisReader (yang dipaksa read-only). Hanya dipakai untuk
// publish edit GIS yang sudah disetujui tim GIS, HANYA ke database WebGIS PostgreSQL.
// Aktif hanya bila ConnectionStrings:WebGisWrite diisi; tanpa itu hasil = MENUNGGU_WEBGIS.
public sealed partial class GisWebGisPublisher(IConfiguration configuration)
{
    private readonly NpgsqlDataSource? dataSource = Create(configuration.GetConnectionString("WebGisWrite"));

    public bool Configured => dataSource != null;

    private static NpgsqlDataSource? Create(string? connectionString)
    {
        if (string.IsNullOrWhiteSpace(connectionString)) return null;
        var builder = new NpgsqlConnectionStringBuilder(connectionString)
        {
            ApplicationName = "HelpDesk-GisEditPublisher",
        };
        return NpgsqlDataSource.Create(builder.ConnectionString);
    }

    // Menerapkan satu edit layer ke tabel gis.layer_<hex> milik WebGIS.
    // feature_id baru dibuat stabil (hd-<editId>) agar idempotent bila publish diulang.
    public async Task<PublishOutcome> ApplyAsync(Guid layerId, string operation, string? targetFeatureId,
        string? featureGeojson, string? properties, long editId, CancellationToken ct = default)
    {
        if (dataSource == null)
            return new PublishOutcome(false, "MENUNGGU_WEBGIS", "ConnectionStrings:WebGisWrite belum diisi.");

        string tableName;
        try
        {
            await using var conn = await dataSource.OpenConnectionAsync(ct);
            await using var tx = await conn.BeginTransactionAsync(ct);

            await using (var find = new NpgsqlCommand(
                "SELECT table_name FROM app.layers WHERE id = @id AND layer_type = 'VECTOR' AND state = 'READY'",
                conn, tx))
            {
                find.Parameters.AddWithValue("id", layerId);
                tableName = await find.ExecuteScalarAsync(ct) as string ?? "";
            }
            if (tableName.Length == 0 || !LayerTablePattern().IsMatch(tableName))
                return Fail("Layer target bukan tabel vektor WebGIS yang aktif.");

            switch (operation)
            {
                case "CREATE":
                {
                    var featureId = $"hd-{editId}";
                    await using var insert = new NpgsqlCommand($"""
                        INSERT INTO gis."{tableName}" (feature_id, properties, geom)
                        VALUES (@fid, COALESCE(@props::jsonb, jsonb_build_object()), ST_SetSRID(ST_GeomFromGeoJSON(@geojson), 4326))
                        ON CONFLICT (feature_id) DO NOTHING
                        """, conn, tx);
                    insert.Parameters.AddWithValue("fid", featureId);
                    insert.Parameters.AddWithValue("props", (object?)properties ?? DBNull.Value);
                    insert.Parameters.AddWithValue("geojson", featureGeojson!);
                    await insert.ExecuteNonQueryAsync(ct);
                    targetFeatureId = featureId;
                    break;
                }
                case "UPDATE":
                {
                    await using var update = new NpgsqlCommand($"""
                        UPDATE gis."{tableName}"
                        SET properties = COALESCE(@props::jsonb, properties),
                            geom = ST_SetSRID(ST_GeomFromGeoJSON(@geojson), 4326)
                        WHERE feature_id = @fid
                        """, conn, tx);
                    update.Parameters.AddWithValue("fid", targetFeatureId!);
                    update.Parameters.AddWithValue("props", (object?)properties ?? DBNull.Value);
                    update.Parameters.AddWithValue("geojson", featureGeojson!);
                    if (await update.ExecuteNonQueryAsync(ct) == 0)
                        return Fail("Feature target tidak ditemukan di layer WebGIS.");
                    break;
                }
                case "DELETE":
                {
                    await using var delete = new NpgsqlCommand(
                        $"""DELETE FROM gis."{tableName}" WHERE feature_id = @fid""", conn, tx);
                    delete.Parameters.AddWithValue("fid", targetFeatureId!);
                    if (await delete.ExecuteNonQueryAsync(ct) == 0)
                        return Fail("Feature target tidak ditemukan di layer WebGIS.");
                    break;
                }
                default:
                    return Fail($"Operasi tidak dikenal: {operation}");
            }

            // jaga statistik katalog tetap benar
            await using (var refresh = new NpgsqlCommand($"""
                UPDATE app.layers
                SET feature_count = (SELECT count(*)::bigint FROM gis."{tableName}"), updated_at = now()
                WHERE id = @id
                """, conn, tx))
            {
                refresh.Parameters.AddWithValue("id", layerId);
                await refresh.ExecuteNonQueryAsync(ct);
            }

            await tx.CommitAsync(ct);
            return new PublishOutcome(true, "PUBLISHED",
                operation == "DELETE" ? null : targetFeatureId);
        }
        catch (Exception error) when (error is NpgsqlException or PostgresException or JsonException)
        {
            return Fail(error.Message);
        }
    }

    private static PublishOutcome Fail(string note) => new(false, "FAILED", Truncate(note));

    private static string Truncate(string s) => s.Length <= 490 ? s : s[..490];

    [GeneratedRegex("^layer_[0-9a-f]{32}$")]
    private static partial Regex LayerTablePattern();
}
