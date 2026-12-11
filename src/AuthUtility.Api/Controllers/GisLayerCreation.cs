using System.Text.Json;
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
        public string? Description { get; set; }
        public string? Geometry { get; set; }
        public long? TicketId { get; set; }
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
            object? metrics = null, raster = null;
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
                row.FeatureGeojson = geometry.GetRawText();
            }

            if (!id.HasValue || input.File != null || !string.IsNullOrWhiteSpace(input.Geometry))
                row.ActionType = input.File != null ? "UPLOAD_LAYER" : "CREATE_LAYER";
            row.LayerType = layerType;
            row.LayerName = TrimOr(input.LayerName, 200)!;
            row.TicketId = input.TicketId;
            row.Properties = JsonSerializer.Serialize(new
            {
                code = TrimOr(input.Code, 100), category = TrimOr(input.Category, 100),
                region = TrimOr(input.Region, 100), parcel = TrimOr(input.Parcel, 100),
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
        var rows = await db.GisLayerEdits.AsNoTracking()
            .Where(x => x.ActionType != "EDIT_FEATURE" && x.Status == GisEditStatus.Dipublikasikan && x.PublishState == "PUBLISHED")
            .OrderByDescending(x => x.Id)
            .Select(x => new { x.Id, x.LayerName, x.LayerType, x.Properties, x.UpdatedAt, x.CreatedAt })
            .ToListAsync(ct);
        return Ok(rows.Select(x => new { x.Id, x.LayerName, x.LayerType, properties = ParseOrText(x.Properties), updatedAt = x.UpdatedAt ?? x.CreatedAt }));
    }

    [HttpGet("{id:long}/layer-content/{kind}")]
    public async Task<IActionResult> LayerContent(long id, string kind, [FromServices] IConfiguration configuration, CancellationToken ct)
    {
        if (!await CanEditAsync()) return Forbid();
        var query = db.GisLayerEdits.AsNoTracking().Where(x => x.Id == id && x.ActionType != "EDIT_FEATURE");
        var access = await query.Select(x => new { x.CreatedByUserId, x.LayerType, x.Status, x.PublishState }).FirstOrDefaultAsync(ct);
        if (access == null) return NotFound();
        var isPublic = access.Status == GisEditStatus.Dipublikasikan && access.PublishState == "PUBLISHED";
        if (!isPublic && access.CreatedByUserId != CurrentUserId && !await CanReviewAsync()) return Forbid();
        if (kind is "geojson" or "shp" && access.LayerType == "VECTOR")
        {
            var vector = await query.Select(x => new { x.FeatureGeojson, x.Properties }).FirstOrDefaultAsync(ct);
            if (vector?.FeatureGeojson is not string data) return NotFound();
            using var doc = JsonDocument.Parse(data);
            var collection = doc.RootElement.GetProperty("type").GetString() == "FeatureCollection"
                ? data
                : JsonSerializer.Serialize(new
                {
                    type = "FeatureCollection",
                    features = new[] { new { type = "Feature", geometry = doc.RootElement, properties = VectorAttributes(vector.Properties) } },
                }, LayerJson);
            if (kind == "geojson") return Content(collection, "application/geo+json");
            if (doc.RootElement.GetProperty("type").GetString() == "Point")
            {
                var coordinates = doc.RootElement.GetProperty("coordinates");
                VectorAttributes(vector.Properties).TryGetValue("code", out var code);
                var bytes = GisPointShapefile.Write(coordinates[0].GetDouble(), coordinates[1].GetDouble(),
                    code.ValueKind == JsonValueKind.String ? code.GetString()! : "");
                return File(bytes, "application/zip", $"layer-{id}.zip");
            }
            try
            {
                return File(await new GisLayerFiles(configuration).WriteShapeAsync(collection, ct), "application/zip", $"layer-{id}.zip");
            }
            catch (InvalidOperationException e) when (e.Message.StartsWith("GDAL", StringComparison.Ordinal))
            {
                return StatusCode(503, new { message = e.Message });
            }
            catch (InvalidDataException e) { return BadRequest(new { message = e.Message }); }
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

    private static int? TryInt(JsonElement? node, string name) =>
        node is { } element && element.TryGetProperty(name, out var value) &&
        value.ValueKind == JsonValueKind.Number && value.TryGetInt32(out var number) ? number : null;

    private static string? TryString(JsonElement? node, string name) =>
        node is { } element && element.TryGetProperty(name, out var value) &&
        value.ValueKind == JsonValueKind.String ? value.GetString() : null;

    private static Dictionary<string, JsonElement> VectorAttributes(string? json)
    {
        var fields = new Dictionary<string, JsonElement>();
        if (ParseOrText(json) is not JsonElement metadata) return fields;
        foreach (var name in new[] { "code", "category", "region", "parcel", "description", "epsg" })
            if (metadata.TryGetProperty(name, out var value) && value.ValueKind != JsonValueKind.Null)
                fields[name] = value;
        return fields;
    }
}
