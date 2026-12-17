using System.Text.Json;
using System.Text.Json.Nodes;
using Npgsql;

namespace AuthUtility.Api.Gis;

public sealed partial class GisLayerReader : IAsyncDisposable
{
    public const string ManagedRasterMarker = "portal-raster-v1";

    // Batas sama dengan WebGIS (vectorTileLimits).
    private const int TileCandidates = 10_000;
    private const int TileBytes = 2 * 1024 * 1024;
    private const int TileTimeoutMs = 5_000;

    private readonly NpgsqlDataSource? dataSource;

    public GisLayerReader(IConfiguration configuration)
    {
        var connectionString = configuration.GetConnectionString("DefaultConnection");
        StorageRoot = configuration["Gis:StorageRoot"] is { Length: > 0 } root ? Path.GetFullPath(root) : null;
        if (string.IsNullOrWhiteSpace(connectionString)) return;

        var builder = new NpgsqlConnectionStringBuilder(connectionString)
        {
            // Setiap transaksi read-only: INSERT/UPDATE/DELETE/DDL ditolak oleh PostgreSQL.
            Options = "-c default_transaction_read_only=on",
            ApplicationName = "HelpDesk-GisLayerReader",
        };
        dataSource = NpgsqlDataSource.Create(builder.ConnectionString);
    }

    public bool Configured => dataSource != null;
    public string? StorageRoot { get; }
    public bool RasterAvailable => Configured;

    public async Task<(bool Connected, string? Message)> CheckAsync(CancellationToken ct)
    {
        if (dataSource == null) return (false, "Koneksi database HelpDesk belum dikonfigurasi.");
        try
        {
            await using var cmd = dataSource.CreateCommand("SELECT 1 FROM helpdesk_gis.layers LIMIT 1");
            await cmd.ExecuteScalarAsync(ct);
            return (true, null);
        }
        catch (Exception error) when (error is NpgsqlException or PostgresException)
        {
            return (false, "Katalog GIS HelpDesk tidak tersedia.");
        }
    }

    /* ---------- Katalog layer (setara listLayers untuk VIEWER) ---------- */

    public sealed record EditableLayer(Guid Id, string Name, string GeometryType, long FeatureCount,
        string? Company, string? Region, string? Category);

    public async Task<List<EditableLayer>> ListEditableLayersAsync(CancellationToken ct)
    {
        await using var cmd = Require().CreateCommand("""
            SELECT id, name, geometry_type, COALESCE(feature_count, 0)::bigint,
                   storage_metadata->>'company', storage_metadata->>'region', group_name
            FROM helpdesk_gis.layers
            WHERE state = 'READY' AND is_visible = true AND layer_type = 'VECTOR'
              AND geometry_type IS NOT NULL
            ORDER BY sort_order, created_at, id
            """);
        await using var reader = await cmd.ExecuteReaderAsync(ct);
        var layers = new List<EditableLayer>();
        while (await reader.ReadAsync(ct))
            layers.Add(new(reader.GetGuid(0), reader.GetString(1), reader.GetString(2), reader.GetInt64(3),
                reader.IsDBNull(4) ? null : reader.GetString(4), reader.IsDBNull(5) ? null : reader.GetString(5),
                reader.IsDBNull(6) ? null : reader.GetString(6)));
        return layers;
    }

    public async Task<List<JsonObject>> ListLayersAsync(CancellationToken ct)
    {
        var source = Require();
        const string sql = """
            SELECT id, name, description, layer_type::text, source_type::text, storage_metadata::text,
                   geometry_type, feature_count, style_json::text, is_visible, default_visible, group_name,
                   sort_order, updated_at,
                   ST_XMin(bbox::box3d), ST_YMin(bbox::box3d), ST_XMax(bbox::box3d), ST_YMax(bbox::box3d)
            FROM helpdesk_gis.layers
            WHERE state = 'READY' AND is_visible = true
              AND (layer_type = 'VECTOR'
                   OR (layer_type = 'RASTER'
                       AND (storage_metadata->>'managedBy' = @upload
                            OR (storage_metadata->>'managedBy' = @marker
                                AND storage_metadata->'raster'->>'stage' = 'READY'))))
            ORDER BY sort_order, created_at, id
            """;
        await using var cmd = source.CreateCommand(sql);
        cmd.Parameters.AddWithValue("marker", ManagedRasterMarker);
        cmd.Parameters.AddWithValue("upload", GisLayerPublisher.RasterDatabaseMarker);
        await using var reader = await cmd.ExecuteReaderAsync(ct);

        var result = new List<JsonObject>();
        while (await reader.ReadAsync(ct))
        {
            var layerType = reader.GetString(3);
            var metadata = JsonNode.Parse(reader.GetString(5));
            // Raster lama tetap dilayani dari media yang sudah tersedia, dalam mode baca.
            if (layerType == "RASTER" && metadata?["managedBy"]?.ToString() == ManagedRasterMarker && StorageRoot == null)
                continue;

            var item = new JsonObject
            {
                ["id"] = reader.GetGuid(0).ToString(),
                ["name"] = reader.GetString(1),
                ["description"] = reader.GetString(2),
                ["layerType"] = layerType,
                ["bounds"] = ReadBounds(reader),
                ["isVisible"] = reader.GetBoolean(9),
                ["defaultVisible"] = reader.GetBoolean(10),
                ["groupName"] = reader.IsDBNull(11) ? null : reader.GetString(11),
                ["sortOrder"] = reader.GetInt32(12),
                ["updatedAt"] = reader.GetFieldValue<DateTime>(13).ToUniversalTime().ToString("O"),
                // Style mentah; frontend menormalkan dengan kode WebGIS (normalizeVectorStyle).
                ["style"] = JsonNode.Parse(reader.GetString(8)),
            };

            item["company"] = metadata?["company"]?.DeepClone();
            item["region"] = metadata?["region"]?.DeepClone();
            if (metadata?["helpdeskEditId"] is JsonValue legacyId && legacyId.TryGetValue<long>(out var id))
                item["legacyId"] = $"helpdesk-{id}";
            if (layerType == "RASTER")
            {
                var raster = metadata?["raster"];
                if (metadata?["managedBy"]?.ToString() == GisLayerPublisher.RasterDatabaseMarker)
                    item["hasPreview"] = true;
                if (raster == null) continue;
                item["sourceType"] = reader.IsDBNull(4) ? null : reader.GetString(4);
                item["raster"] = new JsonObject
                {
                    ["width"] = raster["width"]?.DeepClone(),
                    ["height"] = raster["height"]?.DeepClone(),
                    ["bandCount"] = raster["bandCount"]?.DeepClone(),
                    ["sourceSrid"] = raster["sourceSrid"]?.DeepClone(),
                    ["minZoom"] = raster["minZoom"]?.DeepClone(),
                    ["maxZoom"] = raster["maxZoom"]?.DeepClone(),
                    ["selectedPage"] = raster["selectedPage"]?.DeepClone(),
                };
            }
            else
            {
                if (reader.IsDBNull(6)) continue;
                item["geometryType"] = reader.GetString(6);
                item["featureCount"] = reader.IsDBNull(7) ? 0 : reader.GetInt64(7);
            }

            result.Add(item);
        }

        return result;
    }

    private static JsonArray ReadBounds(NpgsqlDataReader reader)
    {
        if (reader.IsDBNull(14)) return new JsonArray(-180, -85, 180, 85);
        var (west, south, east, north) = (reader.GetDouble(14), reader.GetDouble(15), reader.GetDouble(16), reader.GetDouble(17));
        if (east == west)
        {
            if (east < 180) east = Math.Min(east + .001, 180);
            else west -= .001;
        }
        if (north == south)
        {
            if (north < 90) north = Math.Min(north + .001, 90);
            else south -= .001;
        }
        return new JsonArray(west, south, east, north);
    }

    /* ---------- Daftar fitur untuk dipilih saat mengedit objek ---------- */

    public const int MaxFeaturePage = 500;

    // Mengembalikan FeatureCollection WGS84 (bukan MVT) agar editor bisa menampilkan
    // atribut & koordinat fitur yang akan diubah. Null = layer tidak ditemukan.
    public async Task<JsonObject?> ListFeaturesAsync(Guid id, string? search, int limit, CancellationToken ct)
    {
        var source = Require();
        limit = Math.Clamp(limit, 1, MaxFeaturePage);
        await using var conn = await source.OpenConnectionAsync(ct);
        bool layerExists;
        await using (var find = new NpgsqlCommand(
            "SELECT id::text FROM helpdesk_gis.layers WHERE id = @id AND state = 'READY' AND layer_type = 'VECTOR' AND is_visible = true",
            conn))
        {
            find.Parameters.AddWithValue("id", id);
            layerExists = await find.ExecuteScalarAsync(ct) is string;
        }
        if (!layerExists) return null;

        var pattern = string.IsNullOrWhiteSpace(search) ? null : $"%{search.Trim()}%";
        const string sql = """
            SELECT feature_id, COALESCE(properties, jsonb_build_object())::text,
                   ST_AsGeoJSON(ST_Transform(geom, 4326))::text
            FROM helpdesk_gis.features
            WHERE layer_id = @id AND geom IS NOT NULL
              AND (@pattern::text IS NULL OR feature_id ILIKE @pattern OR properties::text ILIKE @pattern)
            ORDER BY feature_id
            LIMIT @limit
            """;
        await using var cmd = new NpgsqlCommand(sql, conn);
        cmd.Parameters.AddWithValue("id", id);
        cmd.Parameters.AddWithValue("pattern", NpgsqlTypes.NpgsqlDbType.Text, (object?)pattern ?? DBNull.Value);
        cmd.Parameters.AddWithValue("limit", limit);
        await using var reader = await cmd.ExecuteReaderAsync(ct);
        var features = new JsonArray();
        while (await reader.ReadAsync(ct))
        {
            features.Add(new JsonObject
            {
                ["type"] = "Feature",
                ["id"] = reader.GetString(0),
                ["properties"] = JsonNode.Parse(reader.GetString(1)),
                ["geometry"] = JsonNode.Parse(reader.GetString(2)),
            });
        }
        return new JsonObject { ["type"] = "FeatureCollection", ["features"] = features };
    }

    /* ---------- Vector tile (MVT), setara getVectorTile ---------- */

    public async Task<TileResult> GetVectorTileAsync(Guid id, int z, int x, int y, CancellationToken ct)
    {
        var source = Require();
        await using var conn = await source.OpenConnectionAsync(ct);
        await using var tx = await conn.BeginTransactionAsync(ct);

        await using (var timeout = new NpgsqlCommand($"SET LOCAL statement_timeout = {TileTimeoutMs}", conn, tx))
            await timeout.ExecuteNonQueryAsync(ct);

        bool layerExists;
        await using (var find = new NpgsqlCommand(
            "SELECT id::text FROM helpdesk_gis.layers WHERE id = @id AND state = 'READY' AND layer_type = 'VECTOR' AND is_visible = true",
            conn, tx))
        {
            find.Parameters.AddWithValue("id", id);
            layerExists = await find.ExecuteScalarAsync(ct) is string;
        }

        // Layer aktif harus terdaftar di katalog HelpDesk.
        if (!layerExists) return TileResult.NotFound;

        const string sql = """
            WITH bounds AS (SELECT ST_TileEnvelope(@z, @x, @y) AS geom),
            candidates AS MATERIALIZED (
              SELECT source.* FROM helpdesk_gis.features AS source CROSS JOIN bounds
              WHERE source.layer_id = @id AND source.geom && ST_Transform(ST_Expand(bounds.geom, (ST_XMax(bounds.geom)-ST_XMin(bounds.geom))*64/4096),4326)
              LIMIT @limit
            ), total AS (SELECT count(*)::integer AS feature_count FROM candidates),
            features AS (
              SELECT feature_id, properties, ST_AsMVTGeom(ST_Transform(source.geom,3857),bounds.geom,4096,64,true) AS geom
              FROM candidates AS source CROSS JOIN bounds CROSS JOIN total
              WHERE total.feature_count <= @candidates
              ORDER BY feature_id
            ), encoded AS MATERIALIZED (
              SELECT ST_AsMVT(features,'features',4096,'geom','feature_id') AS tile FROM features WHERE geom IS NOT NULL
            ) SELECT total.feature_count, octet_length(encoded.tile) AS tile_bytes,
              CASE WHEN octet_length(encoded.tile) <= @bytes THEN encoded.tile ELSE NULL END AS tile
              FROM encoded CROSS JOIN total
            """;

        try
        {
            await using var cmd = new NpgsqlCommand(sql, conn, tx);
            cmd.Parameters.AddWithValue("id", id);
            cmd.Parameters.AddWithValue("z", z);
            cmd.Parameters.AddWithValue("x", x);
            cmd.Parameters.AddWithValue("y", y);
            cmd.Parameters.AddWithValue("limit", TileCandidates + 1);
            cmd.Parameters.AddWithValue("candidates", TileCandidates);
            cmd.Parameters.AddWithValue("bytes", TileBytes);
            await using var reader = await cmd.ExecuteReaderAsync(ct);
            if (!await reader.ReadAsync(ct)) return TileResult.Empty;

            var count = reader.GetInt32(0);
            if (count > TileCandidates) return TileResult.TooDense;
            if (reader.IsDBNull(2)) return reader.IsDBNull(1) ? TileResult.Empty : TileResult.TooLarge;
            return TileResult.Ok(reader.GetFieldValue<byte[]>(2));
        }
        catch (PostgresException error) when (error.SqlState == "57014")
        {
            return TileResult.Timeout;
        }
    }

    /* ---------- Raster tile (PNG dari folder storage), setara getRasterTile ---------- */

    // PNG transparan 1x1: area tanpa data tidak menjadi kotak putih.
    private static readonly byte[] TransparentTile = Convert.FromBase64String(
        "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNgYAAAAAMAASsJTYQAAAAASUVORK5CYII=");
    private static readonly byte[] PngSignature = [137, 80, 78, 71, 13, 10, 26, 10];

    public async Task<TileResult> GetRasterTileAsync(Guid id, int z, int x, int y, CancellationToken ct)
    {
        var source = Require();
        if (StorageRoot == null) return TileResult.NotFound;

        await using var cmd = source.CreateCommand("""
            SELECT storage_metadata::text FROM helpdesk_gis.layers
            WHERE id = @id AND layer_type = 'RASTER' AND state = 'READY' AND is_visible = true
            """);
        cmd.Parameters.AddWithValue("id", id);
        if (await cmd.ExecuteScalarAsync(ct) is not string metadataText) return TileResult.NotFound;

        var metadata = JsonNode.Parse(metadataText);
        var raster = metadata?["raster"];
        if (metadata?["managedBy"]?.GetValue<string>() != ManagedRasterMarker ||
            raster?["stage"]?.GetValue<string>() != "READY" ||
            !Guid.TryParse(raster["artifactId"]?.GetValue<string>(), out var artifactId))
            return TileResult.NotFound;

        var minZoom = raster["minZoom"]?.GetValue<int>() ?? 0;
        var maxZoom = raster["maxZoom"]?.GetValue<int>() ?? 22;
        if (z < minZoom || z > maxZoom) return TileResult.Invalid;

        // <root>/rasters/<layerId>/<artifactId>/tiles/<z>/<x>/<y>.png (lihat WebGIS src/server/storage/raster.ts).
        var path = Path.GetFullPath(Path.Combine(StorageRoot, "rasters", id.ToString("D"), artifactId.ToString("D"),
            "tiles", z.ToString(), x.ToString(), $"{y}.png"));
        if (!path.StartsWith(Path.TrimEndingDirectorySeparator(StorageRoot) + Path.DirectorySeparatorChar, StringComparison.Ordinal)) return TileResult.NotFound;

        var info = new FileInfo(path);
        if (!info.Exists) return TileResult.Ok(TransparentTile);
        if (info.Length < 8 || info.Length > 1024 * 1024) return TileResult.NotFound;

        var data = await File.ReadAllBytesAsync(path, ct);
        return data.AsSpan(0, 8).SequenceEqual(PngSignature) ? TileResult.Ok(data) : TileResult.NotFound;
    }

    internal async Task<JsonArray> ListUploadedLayersAsync(CancellationToken ct)
    {
        if (dataSource == null) return new JsonArray();
        await using var command = dataSource.CreateCommand("""
            SELECT coalesce(jsonb_agg(jsonb_build_object('id', (storage_metadata->>'helpdeskEditId')::bigint,
                'layerId', id, 'layerName', name, 'layerType', layer_type, 'updatedAt', updated_at,
                'properties', storage_metadata - 'helpdeskEditId' - 'managedBy' - 'sourceOid' - 'previewOid')
                ORDER BY (storage_metadata->>'helpdeskEditId')::bigint DESC), '[]'::jsonb)::text
            FROM helpdesk_gis.layers
            WHERE state = 'READY' AND is_visible AND storage_metadata->>'helpdeskEditId' ~ '^[0-9]+$'
            """);
        return JsonNode.Parse((string)(await command.ExecuteScalarAsync(ct))!)!.AsArray();
    }

    internal async Task<byte[]?> ReadRasterUploadAsync(Guid id, string kind, CancellationToken ct)
    {
        if (dataSource == null) return null;
        var key = kind switch { "preview" => "previewOid", "tiff" => "sourceOid", _ => null };
        if (key == null) return null;
        await using var command = dataSource.CreateCommand("""
            SELECT lo_get((storage_metadata->>@key)::oid) FROM helpdesk_gis.layers
            WHERE id = @id AND layer_type = 'RASTER' AND state = 'READY' AND is_visible
                AND storage_metadata->>'managedBy' = @marker
            """);
        command.Parameters.AddWithValue("id", id);
        command.Parameters.AddWithValue("key", key);
        command.Parameters.AddWithValue("marker", GisLayerPublisher.RasterDatabaseMarker);
        return await command.ExecuteScalarAsync(ct) as byte[];
    }

    internal async Task<string?> ReadVectorCollectionAsync(Guid id, CancellationToken ct)
    {
        if (dataSource == null) return null;
        await using var command = dataSource.CreateCommand("""
            SELECT jsonb_build_object('type', 'FeatureCollection', 'features',
                coalesce((SELECT jsonb_agg(jsonb_build_object('type', 'Feature', 'id', feature_id,
                    'geometry', ST_AsGeoJSON(geom, 15)::jsonb, 'properties', coalesce(properties, '{}'::jsonb)) ORDER BY feature_id)
                    FROM helpdesk_gis.features WHERE layer_id = @id), '[]'::jsonb))::text
            FROM helpdesk_gis.layers WHERE id = @id AND layer_type = 'VECTOR' AND state = 'READY' AND is_visible
            """);
        command.Parameters.AddWithValue("id", id);
        return await command.ExecuteScalarAsync(ct) as string;
    }

    private NpgsqlDataSource Require() =>
        dataSource ?? throw new InvalidOperationException("Koneksi GIS HelpDesk belum dikonfigurasi.");


    public async ValueTask DisposeAsync()
    {
        if (dataSource != null) await dataSource.DisposeAsync();
    }
}

public enum TileStatus { Ok, Empty, NotFound, Invalid, TooDense, TooLarge, Timeout }

public sealed record TileResult(TileStatus Status, byte[]? Data)
{
    public static TileResult Ok(byte[] data) => new(TileStatus.Ok, data);
    public static readonly TileResult Empty = new(TileStatus.Empty, null);
    public static readonly TileResult NotFound = new(TileStatus.NotFound, null);
    public static readonly TileResult Invalid = new(TileStatus.Invalid, null);
    public static readonly TileResult TooDense = new(TileStatus.TooDense, null);
    public static readonly TileResult TooLarge = new(TileStatus.TooLarge, null);
    public static readonly TileResult Timeout = new(TileStatus.Timeout, null);
}
