using System.Text.Json;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Gis;

// Publisher khusus untuk edit layer persil (target = PersilLayerIds sentinel GUID).
// Semua tulis hanya terjadi di helpdeskasd.MstPersilGeom, bukan ke WebGIS eksternal.
// TargetFeatureId menyimpan KodePersil (bukan guid fitur WebGIS).
public sealed class PersilGeomPublisher(AppDbContext db)
{
    public async Task<PublishOutcome> ApplyAsync(string sumber, string operation, string? kodePersil,
        string? featureGeojson, string? properties, CancellationToken ct = default)
    {
        if (string.IsNullOrWhiteSpace(sumber)) return Fail("Sumber persil kosong.");
        var normalizedSumber = sumber.Trim().ToUpperInvariant();

        switch (operation)
        {
            case "CREATE":
            {
                if (string.IsNullOrWhiteSpace(featureGeojson)) return Fail("Geometri persil kosong.");
                var kode = TrimOr(kodePersil, 100);
                if (string.IsNullOrEmpty(kode)) return Fail("KodePersil wajib untuk CREATE.");

                var exists = await db.MstPersilGeoms.AnyAsync(x => x.Sumber == normalizedSumber && x.KodePersil == kode, ct);
                if (exists) return Fail($"Persil {normalizedSumber}/{kode} sudah ada. Gunakan UPDATE.");

                var row = new MstPersilGeom
                {
                    Sumber = normalizedSumber,
                    KodePersil = kode,
                    Aktif = true,
                    GeoJson = BuildGeoJsonElement(normalizedSumber, kode, featureGeojson, properties),
                    ImportedAt = DateTime.UtcNow,
                };
                ApplyBbox(row, featureGeojson);
                db.MstPersilGeoms.Add(row);
                await db.SaveChangesAsync(ct);
                return new PublishOutcome(true, "PUBLISHED", kode);
            }
            case "UPDATE":
            {
                var kode = TrimOr(kodePersil, 100);
                if (string.IsNullOrEmpty(kode)) return Fail("KodePersil wajib untuk UPDATE.");
                if (string.IsNullOrWhiteSpace(featureGeojson)) return Fail("Geometri persil kosong.");

                var row = await db.MstPersilGeoms.FirstOrDefaultAsync(
                    x => x.Sumber == normalizedSumber && x.KodePersil == kode, ct);
                if (row == null) return Fail($"Persil {normalizedSumber}/{kode} tidak ditemukan.");

                row.GeoJson = BuildGeoJsonElement(normalizedSumber, kode, featureGeojson, properties);
                ApplyBbox(row, featureGeojson);
                row.UpdatedAt = DateTime.UtcNow;
                await db.SaveChangesAsync(ct);
                return new PublishOutcome(true, "PUBLISHED", kode);
            }
            case "DELETE":
            {
                var kode = TrimOr(kodePersil, 100);
                if (string.IsNullOrEmpty(kode)) return Fail("KodePersil wajib untuk DELETE.");

                var row = await db.MstPersilGeoms.FirstOrDefaultAsync(
                    x => x.Sumber == normalizedSumber && x.KodePersil == kode, ct);
                if (row == null) return Fail($"Persil {normalizedSumber}/{kode} tidak ditemukan.");

                // Soft-delete: tandai Aktif=false supaya histori tetap ada.
                row.Aktif = false;
                row.UpdatedAt = DateTime.UtcNow;
                await db.SaveChangesAsync(ct);
                return new PublishOutcome(true, "PUBLISHED", kode);
            }
            default:
                return Fail($"Operasi tidak dikenal: {operation}");
        }
    }

    private static PublishOutcome Fail(string note) => new(false, "FAILED", note.Length <= 490 ? note : note[..490]);

    private static string? TrimOr(string? value, int max)
    {
        var s = value?.Trim();
        if (string.IsNullOrEmpty(s)) return null;
        return s.Length <= max ? s[..max] : s;
    }

    // Bangun objek GeoJSON {type: "Feature", geometry: <geom>, properties: <props>} sesuai skema MstPersilGeom.
    private static JsonElement? BuildGeoJsonElement(string sumber, string kode, string featureGeojson, string? properties)
    {
        using var stream = new MemoryStream();
        using (var writer = new Utf8JsonWriter(stream))
        {
            writer.WriteStartObject();
            writer.WriteString("type", "Feature");
            writer.WritePropertyName("geometry");
            using (var geomDoc = JsonDocument.Parse(featureGeojson))
                geomDoc.RootElement.WriteTo(writer);
            writer.WritePropertyName("properties");
            if (!string.IsNullOrWhiteSpace(properties))
            {
                try
                {
                    using var propsDoc = JsonDocument.Parse(properties);
                    propsDoc.RootElement.WriteTo(writer);
                }
                catch (JsonException)
                {
                    writer.WriteString("kodePersil", kode);
                    writer.WriteString("sumber", sumber);
                }
            }
            else
            {
                writer.WriteString("kodePersil", kode);
                writer.WriteString("sumber", sumber);
            }
            writer.WriteEndObject();
        }
        using var parsed = JsonDocument.Parse(stream.ToArray());
        return parsed.RootElement.Clone();
    }

    // Hitung bounding box WGS84 dari koordinat GeoJSON (tanpa PostGIS).
    private static void ApplyBbox(MstPersilGeom row, string featureGeojson)
    {
        try
        {
            using var doc = JsonDocument.Parse(featureGeojson);
            double west = double.MaxValue, south = double.MaxValue, east = double.MinValue, north = double.MinValue;
            WalkCoordinates(doc.RootElement, (x, y) =>
            {
                if (x < west) west = x;
                if (x > east) east = x;
                if (y < south) south = y;
                if (y > north) north = y;
            });
            if (west <= east && south <= north)
            {
                row.BboxWest = (decimal)west;
                row.BboxSouth = (decimal)south;
                row.BboxEast = (decimal)east;
                row.BboxNorth = (decimal)north;
            }
        }
        catch { /* geometry invalid -> bbox tetap null */ }
    }

    private static void WalkCoordinates(JsonElement element, Action<double, double> visit, int depth = 0)
    {
        if (depth > 8 || element.ValueKind != JsonValueKind.Array) return;
        var items = element.EnumerateArray().ToList();
        if (items.Count >= 2
            && items[0].ValueKind == JsonValueKind.Number
            && items[1].ValueKind == JsonValueKind.Number)
        {
            visit(items[0].GetDouble(), items[1].GetDouble());
            return;
        }
        foreach (var item in items) WalkCoordinates(item, visit, depth + 1);
    }
}
