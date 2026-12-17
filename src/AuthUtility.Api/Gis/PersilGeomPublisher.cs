using System.Globalization;
using System.Text.Json;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Gis;

// Publisher khusus untuk edit layer persil (target = PersilLayerIds sentinel GUID).
// Semua tulis hanya terjadi di helpdeskasd.MstPersilGeom, bukan ke WebGIS eksternal.
// TargetFeatureId = Id baris MstPersilGeom. KodePersil dipakai untuk tampil saja,
// karena satu kode boleh punya beberapa baris (blok berbeda / wilayah-divisi berbeda).
public sealed class PersilGeomPublisher(AppDbContext db)
{
    public async Task<PublishOutcome> ApplyAsync(string sumber, string operation, string? target,
        string? featureGeojson, string? properties, CancellationToken ct = default)
    {
        if (db.Database.IsRelational() && !GisHelpDeskWriteAttribute.IsTarget(db))
            return Fail("Publikasi persil hanya boleh mengubah PostgreSQL helpdeskasd.");
        if (string.IsNullOrWhiteSpace(sumber)) return Fail("Sumber persil kosong.");
        var normalizedSumber = sumber.Trim().ToUpperInvariant();
        var props = ReadProperties(properties);

        switch (operation)
        {
            case "CREATE":
            {
                if (string.IsNullOrWhiteSpace(featureGeojson)) return Fail("Geometri persil kosong.");
                if (!BisaDiparse(featureGeojson)) return Fail("Geometri persil bukan JSON yang valid.");
                var row = new MstPersilGeom
                {
                    Sumber = normalizedSumber,
                    KodePersil = TrimOr(target, 100) ?? Text(props, 100, "Persil", "KodePersil", "kodePersil", "kode") ?? "",
                    Aktif = true,
                    ImportedAt = DateTime.UtcNow,
                };
                ApplyAttributes(row, props);
                row.GeoJson = BuildGeoJsonElement(row.Sumber, row.KodePersil, featureGeojson, properties);
                row.GeomValid = ApplyBbox(row, featureGeojson);
                row.PerluDiperbaiki = !row.GeomValid;

                // Publish CREATE bisa berjalan dua kali (percobaan ulang setelah draft gagal disimpan).
                // Baris kembar sekode dengan rentang yang sama dianggap percobaan ulang, bukan blok baru.
                if (row.GeomValid)
                {
                    var (kode, blok) = (row.KodePersil, row.KodeBlok);
                    var (w, s, e, n) = (row.BboxWest, row.BboxSouth, row.BboxEast, row.BboxNorth);
                    var kembar = await db.MstPersilGeoms.AsNoTracking().FirstOrDefaultAsync(x => x.Sumber == normalizedSumber
                        && x.Aktif && x.KodePersil == kode && x.KodeBlok == blok
                        && x.KodeWilayah == row.KodeWilayah && x.KodeDivisi == row.KodeDivisi
                        && x.BboxWest == w && x.BboxSouth == s && x.BboxEast == e && x.BboxNorth == n, ct);
                    if (kembar != null) return new PublishOutcome(true, "PUBLISHED", kembar.Id.ToString());
                }

                row.BlokSeq = await NextBlokSeqAsync(row, ct);
                db.MstPersilGeoms.Add(row);
                await db.SaveChangesAsync(ct);

                // Fitur baru dari peta sering belum punya kode resmi. Baris tetap ditulis supaya
                // bagian peta bisa melengkapi kodenya nanti lewat UPDATE.
                if (string.IsNullOrEmpty(row.KodePersil))
                {
                    row.KodePersil = $"BELUM-BERKODE-{row.Id}";
                    row.PerluDiperbaiki = true;
                    row.GeoJson = BuildGeoJsonElement(row.Sumber, row.KodePersil, featureGeojson, properties);
                    await db.SaveChangesAsync(ct);
                }
                return new PublishOutcome(true, "PUBLISHED", row.Id.ToString());
            }
            case "UPDATE":
            {
                if (string.IsNullOrWhiteSpace(target)) return Fail("Objek persil target tidak dipilih.");
                if (string.IsNullOrWhiteSpace(featureGeojson)) return Fail("Geometri persil kosong.");
                if (!BisaDiparse(featureGeojson)) return Fail("Geometri persil bukan JSON yang valid.");

                var (row, note) = await ResolveAsync(normalizedSumber, target!, ct);
                if (row == null) return Fail(note!);

                ApplyAttributes(row, props);
                if (Text(props, 100, "Persil", "KodePersil", "kodePersil") is { } kodeBaru) row.KodePersil = kodeBaru;

                row.GeoJson = BuildGeoJsonElement(normalizedSumber, row.KodePersil, featureGeojson, properties);
                row.GeomValid = ApplyBbox(row, featureGeojson);
                row.PerluDiperbaiki = !row.GeomValid || row.KodePersil.Length == 0;
                row.UpdatedAt = DateTime.UtcNow;
                if (await KunciTakenAsync(row, ct))
                {
                    // Perubahan dibatalkan: baris tidak boleh ikut tersimpan saat controller menyimpan draft.
                    db.Entry(row).State = EntityState.Detached;
                    return Fail($"Kombinasi kode/wilayah/divisi/blok {row.KodePersil} sudah dipakai baris lain pada {normalizedSumber}.");
                }

                await db.SaveChangesAsync(ct);
                return new PublishOutcome(true, "PUBLISHED", row.Id.ToString());
            }
            case "DELETE":
            {
                if (string.IsNullOrWhiteSpace(target)) return Fail("Objek persil target tidak dipilih.");
                var (row, note) = await ResolveAsync(normalizedSumber, target!, ct);
                if (row == null) return Fail(note!);

                // Soft-delete: tandai Aktif=false supaya histori tetap ada.
                row.Aktif = false;
                row.UpdatedAt = DateTime.UtcNow;
                await db.SaveChangesAsync(ct);
                return new PublishOutcome(true, "PUBLISHED", row.Id.ToString());
            }
            default:
                return Fail($"Operasi tidak dikenal: {operation}");
        }
    }

    // Nomor baris lebih dulu; hanya target non-numerik (draf lama) yang dicocokkan ke KodePersil,
    // dan itu pun aman bila tepat satu baris yang cocok.
    private async Task<(MstPersilGeom? Row, string? Note)> ResolveAsync(string sumber, string target, CancellationToken ct)
    {
        if (long.TryParse(target, out var id))
        {
            var byId = await db.MstPersilGeoms.FirstOrDefaultAsync(x => x.Id == id && x.Sumber == sumber, ct);
            return byId != null
                ? (byId, null)
                : (null, $"Baris persil #{id} tidak ditemukan pada sumber {sumber}.");
        }

        var candidates = await db.MstPersilGeoms
            .Where(x => x.Sumber == sumber && x.KodePersil == target)
            .OrderBy(x => x.BlokSeq)
            .Take(2)
            .ToListAsync(ct);
        return candidates.Count switch
        {
            1 => (candidates[0], null),
            0 => (null, $"Persil {sumber}/{target} tidak ditemukan."),
            _ => (null, $"Persil {sumber}/{target} punya beberapa blok. Pilih barisnya dari daftar fitur, bukan kode saja."),
        };
    }

    private static PublishOutcome Fail(string note) => new(false, "FAILED", note.Length <= 490 ? note : note[..490]);

    private static bool BisaDiparse(string? teks)
    {
        try { using var _ = JsonDocument.Parse(teks!); return true; }
        catch (JsonException) { return false; }
    }

    private static string? TrimOr(string? value, int max)
    {
        var s = value?.Trim();
        if (string.IsNullOrEmpty(s)) return null;
        return s.Length <= max ? s : s[..max];
    }

    private static Dictionary<string, JsonElement> ReadProperties(string? properties)
    {
        var result = new Dictionary<string, JsonElement>(StringComparer.OrdinalIgnoreCase);
        if (string.IsNullOrWhiteSpace(properties)) return result;
        try
        {
            using var doc = JsonDocument.Parse(properties);
            if (doc.RootElement.ValueKind != JsonValueKind.Object) return result;
            foreach (var prop in doc.RootElement.EnumerateObject()) result[prop.Name] = prop.Value.Clone();
        }
        catch (JsonException) { /* properties bebas, bukan kolom tabel */ }
        return result;
    }

    private static string? Text(Dictionary<string, JsonElement> props, int max, params string[] names)
    {
        foreach (var name in names)
        {
            if (!props.TryGetValue(name, out var value)) continue;
            var raw = (value.ValueKind == JsonValueKind.String ? value.GetString() : value.ToString())?.Trim();
            if (string.IsNullOrEmpty(raw)) continue;
            return raw.Length <= max ? raw : raw[..max];
        }
        return null;
    }

    private static decimal? Decimal(Dictionary<string, JsonElement> props, params string[] names)
    {
        foreach (var name in names)
        {
            if (!props.TryGetValue(name, out var value)) continue;
            if (value.ValueKind == JsonValueKind.Number && value.TryGetDecimal(out var number)) return number;
            if (value.ValueKind == JsonValueKind.String
                && decimal.TryParse(value.GetString(), NumberStyles.Any, CultureInfo.InvariantCulture, out var parsed)) return parsed;
        }
        return null;
    }

    // Atribut hasil edit ikut menulis kolom tabel, bukan hanya GeoJSON: /gis/persil/geom membaca
    // kolom sebagai sumber kebenaran, jadi perubahan yang tidak naik ke kolom tidak akan terlihat di peta.
    private static void ApplyAttributes(MstPersilGeom row, Dictionary<string, JsonElement> props)
    {
        if (Text(props, 200, "NamaPersil", "namaPersil", "nama") is { } nama) row.NamaPersil = nama;
        if (Text(props, 100, "Komoditas", "komoditas") is { } komoditas) row.Komoditas = komoditas.ToUpperInvariant();
        if (Text(props, 50, "KodeWilayah", "kodeWilayah", "Wilayah", "wilayah") is { } wilayah) row.KodeWilayah = wilayah;
        if (Text(props, 50, "KodeDivisi", "kodeDivisi", "Divisi", "divisi") is { } divisi) row.KodeDivisi = divisi;
        if (Text(props, 50, "KodeAfdeling", "kodeAfdeling", "Afdeling", "afdeling") is { } afdeling) row.KodeAfdeling = afdeling;
        if (Text(props, 50, "KodeBlok", "kodeBlok", "SubPersil", "sub persil") is { } blok) row.KodeBlok = blok;
        if (Text(props, 100, "StatusLahan", "statusLahan") is { } status) row.StatusLahan = status;
        if (Decimal(props, "LuasHa", "luasHa") is { } luas) row.LuasHa = luas;
    }

    private async Task<int> NextBlokSeqAsync(MstPersilGeom row, CancellationToken ct)
    {
        var (sumber, kode, blok) = (row.Sumber, row.KodePersil, row.KodeBlok);
        var (wilayah, divisi) = (row.KodeWilayah ?? "", row.KodeDivisi ?? "");
        var tertinggi = await db.MstPersilGeoms
            .Where(x => x.Sumber == sumber && x.KodePersil == kode && x.KodeBlok == blok
                && (x.KodeWilayah ?? "") == wilayah && (x.KodeDivisi ?? "") == divisi)
            .Select(x => (int?)x.BlokSeq)
            .MaxAsync(ct);
        return (tertinggi ?? -1) + 1;
    }

    private async Task<bool> KunciTakenAsync(MstPersilGeom row, CancellationToken ct)
    {
        var (sumber, kode, blok) = (row.Sumber, row.KodePersil, row.KodeBlok);
        var (wilayah, divisi) = (row.KodeWilayah ?? "", row.KodeDivisi ?? "");
        var seq = row.BlokSeq;
        return await db.MstPersilGeoms.AnyAsync(x => x.Id != row.Id
            && x.Sumber == sumber && x.KodePersil == kode && x.KodeBlok == blok && x.BlokSeq == seq
            && (x.KodeWilayah ?? "") == wilayah && (x.KodeDivisi ?? "") == divisi, ct);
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
            using var geomDoc = JsonDocument.Parse(featureGeojson);
            geomDoc.RootElement.WriteTo(writer);
            writer.WritePropertyName("properties");
            var propertiDitulis = false;
            if (!string.IsNullOrWhiteSpace(properties))
            {
                try
                {
                    using var propsDoc = JsonDocument.Parse(properties);
                    if (propsDoc.RootElement.ValueKind == JsonValueKind.Object)
                    {
                        propsDoc.RootElement.WriteTo(writer);
                        propertiDitulis = true;
                    }
                }
                catch (JsonException) { /* properties bukan objek: pakai identitas baris saja */ }
            }
            if (!propertiDitulis)
            {
                writer.WriteStartObject();
                writer.WriteString("kodePersil", kode);
                writer.WriteString("sumber", sumber);
                writer.WriteEndObject();
            }
            writer.WriteEndObject();
        }
        using var parsed = JsonDocument.Parse(stream.ToArray());
        return parsed.RootElement.Clone();
    }

    // Hitung bounding box WGS84 dari koordinat GeoJSON (tanpa PostGIS). false = tidak ada koordinat terpakai.
    private static bool ApplyBbox(MstPersilGeom row, string featureGeojson)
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
            if (west > east || south > north) return false;
            // Di luar rentang derajat berarti koordinatnya bukan WGS84 (mis. masih UTM 48N dalam meter).
            if (west < -180 || east > 180 || south < -90 || north > 90) return false;
            row.BboxWest = (decimal)west;
            row.BboxSouth = (decimal)south;
            row.BboxEast = (decimal)east;
            row.BboxNorth = (decimal)north;
            return true;
        }
        catch
        {
            row.BboxWest = row.BboxSouth = row.BboxEast = row.BboxNorth = null;
            return false;
        }
    }

    // Menerima bentuk mana pun yang dikirim editor: array koordinat, geometry GeoJSON, atau Feature utuh.
    private static void WalkCoordinates(JsonElement element, Action<double, double> visit, int depth = 0)
    {
        if (depth > 8) return;
        if (element.ValueKind == JsonValueKind.Object)
        {
            foreach (var key in new[] { "geometry", "coordinates", "geometries", "features" })
                if (element.TryGetProperty(key, out var anak)) WalkCoordinates(anak, visit, depth + 1);
            return;
        }
        if (element.ValueKind != JsonValueKind.Array) return;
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
