using System.Text.Json;
using System.Text.Json.Nodes;
using Npgsql;
using AuthUtility.Api.Gis;
using AuthUtility.Domain.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

public partial class GisEditController
{
    private static readonly JsonSerializerOptions LayerJson = new(JsonSerializerDefaults.Web);

    public sealed class LayerForm
    {
        public string? LayerName { get; set; }
        public string? Code { get; set; }
        public string? Category { get; set; }
        public string? LayerType { get; set; }
        public string? GeometryType { get; set; }
        public int? Epsg { get; set; }
        public string? Extent { get; set; }
        public string? Region { get; set; }
        public string? Parcel { get; set; }
        public string? Company { get; set; }
        public string? PersilId { get; set; }
        public string? PersilSource { get; set; }
        public string? Description { get; set; }
        public string? Geometry { get; set; }
        public long? TicketId { get; set; }
        public Guid? TargetLayerId { get; set; }
        public string? ImportMode { get; set; }
        public IFormFile? File { get; set; }
    }

    [HttpPost("new-layer")]
    [HttpPut("{id:long}/new-layer")]
    [RequestSizeLimit(27 * 1024 * 1024)]
    [RequestFormLimits(MultipartBodyLengthLimit = 27 * 1024 * 1024, ValueLengthLimit = 256 * 1024)]
    public async Task<IActionResult> SaveLayer(
        [FromRoute] long? id, [FromForm] LayerForm input, [FromServices] IConfiguration configuration, CancellationToken ct)
    {
        if (id.HasValue ? !await CanModifyAsync() : !await CanCreateAsync()) return Forbid();
        var row = id.HasValue
            ? await db.GisLayerEdits.FirstOrDefaultAsync(x => x.Id == id, ct)
            : new GisLayerEdit { LayerId = Guid.NewGuid(), CreatedByUserId = CurrentUserId, CreatedByName = CurrentName, CreatedAt = DateTime.UtcNow };
        if (row == null) return NotFound();
        if (id.HasValue && !IsOwner(row) && !await permissions.IsSuperAdminAsync(User)) return Forbid();
        if (id.HasValue && (row.ActionType == "EDIT_FEATURE" || !GisEditStatus.IsDraftable(row.Status)))
            return BadRequest(new { message = "Hanya draf layer baru yang bisa diubah di formulir ini." });

        var layerType = input.LayerType?.Trim().ToUpperInvariant();
        if (layerType is not ("VECTOR" or "RASTER") || (id.HasValue && row.LayerType != layerType))
            return BadRequest(new { message = "LayerType harus VECTOR atau RASTER dan mengikuti tipe draf." });
        if (string.IsNullOrWhiteSpace(input.LayerName) || string.IsNullOrWhiteSpace(input.Code) ||
            string.IsNullOrWhiteSpace(input.Category) || string.IsNullOrWhiteSpace(input.Region))
            return BadRequest(new { message = "Nama, kode, kategori, dan wilayah layer wajib diisi." });
        var targetId = input.TargetLayerId ?? (row.Operation == "UPDATE" ? row.LayerId : null);
        if (id.HasValue && targetId != (row.Operation == "UPDATE" ? row.LayerId : null))
            return BadRequest(new { message = "Layer tujuan draf sudah ditetapkan." });
        var importMode = input.ImportMode?.Trim().ToUpperInvariant() ?? "APPEND";
        if (importMode is not ("APPEND" or "UPSERT") || (targetId.HasValue && input.File == null && !id.HasValue))
            return BadRequest(new { message = "Pilih mode impor dan file untuk layer tujuan." });
        var company = input.Company?.Trim().ToUpperInvariant();
        if (company is not ("RSUPPKB" or "GHS" or "RSTM"))
            return BadRequest(new { message = "Pilih Company dari daftar MyPAD." });
        var persilTarget = targetId.HasValue ? PersilLayerIds.Sumber(targetId.Value) : null;
        if (persilTarget != null && (layerType != "VECTOR" || company != (persilTarget == "RSUP" ? "RSUPPKB" : persilTarget)))
            return BadRequest(new { message = "Layer persil harus sesuai dengan Company dan format vektor." });
        JsonObject? destination = null;
        if (targetId.HasValue && persilTarget == null)
        {
            try
            {
                destination = (await gisLayers.ListLayersAsync(ct)).FirstOrDefault(x => x["id"]?.ToString() == targetId.Value.ToString());
            }
            catch (Exception error) when (error is NpgsqlException or InvalidOperationException)
            {
                return StatusCode(503, new { message = "Katalog GIS HelpDesk tidak dapat dimuat." });
            }
            if (destination == null || destination["layerType"]?.ToString() != layerType)
                return BadRequest(new { message = "Tipe file dan layer aktif tujuan tidak sesuai." });
            if ((destination["company"] is { } targetCompany && targetCompany.ToString() != company) ||
                (destination["region"] is { } targetRegion && targetRegion.ToString() != input.Region?.Trim()))
                return BadRequest(new { message = "Company dan wilayah harus mengikuti layer tujuan." });
        }
        if (input.TicketId.HasValue && !await TicketIsGisAsync(input.TicketId.Value, ct))
            return BadRequest(new { message = "Tiket terkait bukan tiket layanan GIS yang aktif." });
        if (input.File != null && input.File.Length is <= 0 or > GisLayerFiles.MaxUpload)
            return BadRequest(new { message = "Ukuran file harus antara 1 byte dan 25 MB." });
        if (input.Epsg is <= 0 or > 999999)
            return BadRequest(new { message = "EPSG harus berupa kode positif yang valid." });

        try
        {
            var old = ParseOrText(row.Properties) is JsonElement element ? element : (JsonElement?)null;
            var format = old is { } previous && previous.TryGetProperty("format", out var storedFormat) &&
                storedFormat.ValueKind == JsonValueKind.String ? storedFormat.GetString() : null;
            var geometryType = input.GeometryType;
            var epsg = input.Epsg ?? TryInt(old, "epsg");
            GisLayerGeometry.Metrics? metrics = null;
            object? raster = null;
            if (layerType == "RASTER")
            {
                geometryType = null;
                if (input.File != null)
                {
                    var result = await new GisLayerFiles(configuration).ReadRasterAsync(input.File, input.Epsg, input.Extent, ct);
                    row.RasterFile = result.Original;
                    row.RasterPreview = result.Preview;
                    raster = result.Metadata;
                    epsg = JsonSerializer.SerializeToElement(raster, LayerJson).GetProperty("epsg").GetInt32();
                    format = "tiff";
                }
                else if (old is { } existing && row.RasterFile != null && existing.TryGetProperty("raster", out var storedRaster))
                {
                    raster = storedRaster;
                    epsg = TryInt(existing, "epsg");
                }
                else throw new InvalidDataException("File TIFF wajib diisi.");
            }
            else
            {
                JsonElement geometry;
                if (input.File != null)
                {
                    var files = new GisLayerFiles(configuration);
                    if (Path.GetExtension(input.File.FileName).ToLowerInvariant() is ".geojson" or ".json")
                    {
                        var result = await files.ReadGeoJsonAsync(input.File, input.Epsg, ct);
                        geometry = result.Geometry;
                        epsg = result.Epsg;
                        format = "geojson";
                    }
                    else
                    {
                        var result = await files.ReadShapeAsync(input.File, input.Epsg, ct);
                        geometry = result.Geometry;
                        epsg = result.Epsg;
                        format = "shp";
                    }
                    var sample = geometry.GetProperty("features").EnumerateArray()
                        .Select(feature => feature.TryGetProperty("geometry", out var node) && node.ValueKind == JsonValueKind.Object
                            ? node : (JsonElement?)null)
                        .FirstOrDefault(x => x is not null)
                        ?? throw new InvalidDataException("File GeoJSON tidak memiliki geometri vektor.");
                    geometryType = sample.GetProperty("type").GetString()?.Replace("Multi", "", StringComparison.Ordinal);
                }
                else if (!string.IsNullOrWhiteSpace(input.Geometry))
                {
                    using var document = JsonDocument.Parse(input.Geometry);
                    geometry = document.RootElement.Clone();
                    if (geometryType is not ("Point" or "LineString" or "Polygon") ||
                        geometry.GetProperty("type").GetString() != geometryType || input.Epsg is not (null or 4326))
                        throw new InvalidDataException("Gambar peta harus berupa Point, Line, atau Polygon dalam EPSG:4326.");
                    epsg = 4326;
                    format = "draw";
                }
                else if (old is { } existing && ParseOrText(row.FeatureGeojson) is JsonElement stored)
                {
                    geometry = stored;
                    geometryType = TryString(existing, "geometryType");
                    epsg = TryInt(existing, "epsg");
                }
                else throw new InvalidDataException("Gambar geometri di peta atau unggah shapefile.");
                if (geometryType is not ("Point" or "LineString" or "Polygon"))
                    throw new InvalidDataException("Tipe geometri yang didukung adalah Point, Line, dan Polygon.");
                metrics = GisLayerGeometry.Analyze(geometry, geometryType);
                var expected = persilTarget != null ? "Polygon" : destination?["geometryType"]?.ToString()
                    .Replace("Multi", "", StringComparison.OrdinalIgnoreCase);
                if (expected != null && !string.Equals(expected, geometryType, StringComparison.OrdinalIgnoreCase))
                    throw new InvalidDataException("Tipe geometri file tidak sesuai dengan layer tujuan.");
                row.FeatureGeojson = !string.IsNullOrWhiteSpace(format) && format != "draw"
                    ? PrepareImportedFeatures(geometry, company!, input, persilTarget != null, importMode, format)
                    : geometry.GetRawText();
            }

            if (!id.HasValue || input.File != null || !string.IsNullOrWhiteSpace(input.Geometry))
                row.ActionType = input.File != null ? "UPLOAD_LAYER" : "CREATE_LAYER";
            row.LayerType = layerType;
            row.LayerId = targetId ?? row.LayerId;
            row.Operation = targetId.HasValue ? "UPDATE" : "CREATE";
            row.LayerName = destination?["name"]?.ToString() ?? (persilTarget != null ? $"Persil {persilTarget}" : TrimOr(input.LayerName, 200)!);
            row.TicketId = input.TicketId;
            row.Properties = JsonSerializer.Serialize(new
            {
                code = TrimOr(input.Code, 100), category = persilTarget != null ? "Data Lahan" : destination?["groupName"]?.ToString() ?? TrimOr(input.Category, 100), importMode,
                region = TrimOr(input.Region, 100), parcel = TrimOr(input.Parcel, 100),
                company, persilId = TrimOr(input.PersilId, 100), persilSource = TrimOr(input.PersilSource, 40),
                bujur = metrics == null ? (double?)null : (metrics.Extent[0] + metrics.Extent[2]) / 2,
                lintang = metrics == null ? (double?)null : (metrics.Extent[1] + metrics.Extent[3]) / 2,
                description = TrimOr(input.Description, 2000), epsg, geometryType, format, metrics, raster,
            }, LayerJson);
        }
        catch (InvalidOperationException e) when (e.Message.StartsWith("GDAL", StringComparison.Ordinal))
        {
            return StatusCode(503, new { message = e.Message });
        }
        catch (InvalidDataException e) { return BadRequest(new { message = e.Message }); }
        catch (Exception e) when (e is JsonException or InvalidOperationException or KeyNotFoundException or FormatException or OverflowException)
        {
            return BadRequest(new { message = "Geometri atau metadata file tidak valid." });
        }

        if (!id.HasValue) db.GisLayerEdits.Add(row);
        else row.UpdatedAt = DateTime.UtcNow;
        await db.SaveChangesAsync(ct);
        return Ok(new { id = row.Id });
    }

    [HttpGet("published-layers")]
    public async Task<IActionResult> PublishedLayers(CancellationToken ct)
    {
        if (!await CanEditAsync()) return Forbid();
        return Ok(await gisLayers.ListUploadedLayersAsync(ct));
    }

    [HttpGet("{id:long}/layer-content/{kind}")]
    public async Task<IActionResult> LayerContent(long id, string kind, [FromServices] IConfiguration configuration, CancellationToken ct)
    {
        if (!await CanEditAsync()) return Forbid();
        var query = db.GisLayerEdits.AsNoTracking().Where(x => x.Id == id && x.ActionType != "EDIT_FEATURE");
        var access = await query.Select(x => new { x.CreatedByUserId, x.LayerType, x.Status, x.PublishState, x.LayerId }).FirstOrDefaultAsync(ct);
        if (access == null) return NotFound();
        var isPublic = access.Status == GisEditStatus.Dipublikasikan && access.PublishState == "PUBLISHED";
        if (!isPublic && access.CreatedByUserId != CurrentUserId && !await CanReviewAsync()) return Forbid();
        if (kind is "geojson" or "shp" && access.LayerType == "VECTOR")
        {
            var active = isPublic && PersilLayerIds.Sumber(access.LayerId) == null;
            var vector = active ? null : await query.Select(x => new { x.FeatureGeojson, x.Properties }).FirstOrDefaultAsync(ct);
            var data = active ? await gisLayers.ReadVectorCollectionAsync(access.LayerId, ct) : vector?.FeatureGeojson;
            if (data == null) return NotFound();
            var collection = active ? data : PublishedCollection(data, vector?.Properties).ToJsonString();
            if (kind == "geojson") return Content(collection, "application/geo+json");
            using var shape = JsonDocument.Parse(collection);
            var features = shape.RootElement.GetProperty("features");
            var point = features.GetArrayLength() == 1 && features[0].GetProperty("geometry").GetProperty("type").GetString() == "Point"
                ? features[0] : (JsonElement?)null;
            FileContentResult WritePoint(JsonElement feature)
            {
                var coordinates = feature.GetProperty("geometry").GetProperty("coordinates");
                var code = TryString(feature.GetProperty("properties"), "code") ?? "";
                var bytes = GisPointShapefile.Write(coordinates[0].GetDouble(), coordinates[1].GetDouble(), code,
                    TryString(feature, "id"));
                return File(bytes, "application/zip", $"layer-{id}.zip");
            }
            if (!active && point.HasValue) return WritePoint(point.Value);
            try
            {
                return File(await new GisLayerFiles(configuration).WriteShapeAsync(collection, ct), "application/zip", $"layer-{id}.zip");
            }
            catch (InvalidOperationException e) when (e.Message.StartsWith("GDAL", StringComparison.Ordinal))
            {
                if (point.HasValue) return WritePoint(point.Value);
                return StatusCode(503, new { message = e.Message });
            }
            catch (InvalidDataException e) { return BadRequest(new { message = e.Message }); }
        }
        if (isPublic && access.LayerType == "RASTER" && kind is "preview" or "tiff")
        {
            var data = await gisLayers.ReadRasterUploadAsync(access.LayerId, kind, ct);
            if (data == null) return NotFound();
            return kind == "preview" ? File(data, "image/png") : File(data, "image/tiff", $"layer-{id}.tif");
        }
        if (kind == "preview" && access.LayerType == "RASTER")
        {
            var preview = await query.Select(x => x.RasterPreview).FirstOrDefaultAsync(ct);
            return preview == null ? NotFound() : File(preview, "image/png");
        }
        if (kind == "tiff" && access.LayerType == "RASTER")
        {
            var raster = await query.Select(x => x.RasterFile).FirstOrDefaultAsync(ct);
            return raster == null ? NotFound() : File(raster, "image/tiff", $"layer-{id}.tif");
        }
        return NotFound();
    }

    private static string PrepareImportedFeatures(JsonElement geometry, string company, LayerForm input, bool persil, string mode, string format)
    {
        var collection = JsonNode.Parse(geometry.GetRawText())!.AsObject();
        var ids = new HashSet<string>(StringComparer.Ordinal);
        foreach (var item in collection["features"]!.AsArray())
        {
            var feature = item!.AsObject();
            if (feature["geometry"] is not JsonObject shape)
                throw new InvalidDataException("Setiap objek impor harus memiliki geometri.");
            var props = feature["properties"] as JsonObject ?? new JsonObject();
            string? Value(params string[] keys) => props.FirstOrDefault(property =>
                keys.Contains(property.Key, StringComparer.OrdinalIgnoreCase)).Value?.ToString().Trim();
            var fileCompany = Value("Company");
            var fileRegion = Value("Wilayah", "KodeWilayah");
            if (!string.IsNullOrEmpty(fileCompany) && !company.Equals(fileCompany == "RSUP" ? "RSUPPKB" : fileCompany,
                    StringComparison.OrdinalIgnoreCase) ||
                !string.IsNullOrEmpty(fileRegion) && !string.Equals(fileRegion, input.Region?.Trim(), StringComparison.OrdinalIgnoreCase))
                throw new InvalidDataException("Company atau wilayah pada file berbeda dengan tujuan impor.");
            props["Company"] = company;
            props["Wilayah"] = input.Region?.Trim();
            props["KodeWilayah"] = input.Region?.Trim();
            if (persil)
            {
                var code = Value("Persil", "KodePersil", "kode") ?? input.Parcel?.Trim();
                if (string.IsNullOrWhiteSpace(code))
                    throw new InvalidDataException("Isi kode persil pada setiap objek file atau pilih persil MyPAD.");
                if (!string.IsNullOrWhiteSpace(input.Parcel) && !input.Parcel.Equals(code, StringComparison.OrdinalIgnoreCase))
                    throw new InvalidDataException("Kode persil pada file berbeda dengan persil MyPAD yang dipilih.");
                props["Persil"] = code;
                if (Value("Id") is { Length: > 0 } persilRowId) props["Id"] = persilRowId;
                if (Value("KodeBlok", "SubPersil", "sub persil") is { Length: > 0 } block) props["KodeBlok"] = block;
                props["PersilId"] = input.PersilId ?? Value("PersilId");
                props["PersilSource"] = input.PersilSource ?? Value("PersilSource");
            }
            else if (!string.IsNullOrWhiteSpace(input.Parcel))
            {
                props["Persil"] = input.Parcel;
                props["PersilId"] = input.PersilId;
                props["PersilSource"] = input.PersilSource;
            }
            // SHP record numbers are not stable across exports. Only a stored feature_id can match.
            var id = Value("feature_id") ?? (format == "shp" ? null : feature["id"]?.ToString().Trim());
            if (string.IsNullOrWhiteSpace(id)) feature.Remove("id");
            if (!string.IsNullOrWhiteSpace(id))
            {
                if (id.Length > 100) throw new InvalidDataException("ID objek impor melebihi 100 karakter.");
                if (mode == "UPSERT" && !ids.Add(id))
                    throw new InvalidDataException($"ID objek {id} berulang di file impor.");
                feature["id"] = id;
            }
            var draft = new GisLayerEdit { FeatureGeojson = shape.ToJsonString(), Properties = props.ToJsonString() };
            if (PrepareFeatureDraft(draft) is string error) throw new InvalidDataException(error);
            feature["properties"] = JsonNode.Parse(draft.Properties!);
        }
        return collection.ToJsonString();
    }

    private static int? TryInt(JsonElement? node, string name) =>
        node is { ValueKind: JsonValueKind.Object } element && element.TryGetProperty(name, out var value) &&
        value.ValueKind == JsonValueKind.Number && value.TryGetInt32(out var number) ? number : null;

    private static string? TryString(JsonElement? node, string name) =>
        node is { ValueKind: JsonValueKind.Object } element && element.TryGetProperty(name, out var value) &&
        value.ValueKind == JsonValueKind.String ? value.GetString() : null;

    internal static Dictionary<string, JsonElement> VectorAttributes(string? json)
    {
        var fields = new Dictionary<string, JsonElement>();
        if (ParseOrText(json) is not JsonElement metadata) return fields;
        foreach (var name in new[] { "code", "category", "region", "parcel", "company", "persilId", "persilSource", "bujur", "lintang", "description", "epsg", "metrics" })
            if (metadata.TryGetProperty(name, out var value) && value.ValueKind != JsonValueKind.Null)
                fields[name] = value;
        return fields;
    }
}
