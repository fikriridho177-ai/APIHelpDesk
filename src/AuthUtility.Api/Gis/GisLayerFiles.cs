using System.ComponentModel;
using System.Diagnostics;
using System.Globalization;
using System.IO.Compression;
using System.Text.Json;
using System.Text.Json.Nodes;
using System.Text.RegularExpressions;

namespace AuthUtility.Api.Gis;

internal sealed partial class GisLayerFiles(IConfiguration configuration)
{
    public const int MaxUpload = 25 * 1024 * 1024;
    private const double MercatorRadius = 6378137;

    public async Task<byte[]> WriteShapeAsync(string geojson, CancellationToken ct)
    {
        using var workspace = new Workspace();
        var source = workspace.PathFor("source.geojson");
        var collection = JsonNode.Parse(geojson)!.AsObject();
        foreach (var feature in collection["features"]!.AsArray())
        {
            if (feature?["id"] is not { } id) continue;
            if (feature["properties"] is not JsonObject props)
            {
                props = new JsonObject();
                feature["properties"] = props;
            }
            props["feature_id"] = id.ToString();
        }
        await File.WriteAllTextAsync(source, collection.ToJsonString(), ct);
        await RunAsync("ogr2ogr", ct, "-if", "GeoJSON", "-f", "ESRI Shapefile", "-a_srs", "EPSG:4326",
            "-lco", "ENCODING=UTF-8", workspace.PathFor("layer.shp"), source);
        using var output = new MemoryStream();
        using (var zip = new ZipArchive(output, ZipArchiveMode.Create, leaveOpen: true))
        {
            foreach (var extension in new[] { ".shp", ".shx", ".dbf", ".prj", ".cpg" })
            {
                var name = "layer" + extension;
                var path = workspace.PathFor(name);
                if (File.Exists(path)) zip.CreateEntryFromFile(path, name);
            }
        }
        return output.ToArray();
    }

    public async Task<(JsonElement Geometry, int Epsg)> ReadShapeAsync(IFormFile file, int? epsg, CancellationToken ct)
    {
        if (!file.FileName.EndsWith(".zip", StringComparison.OrdinalIgnoreCase))
            throw new InvalidDataException("Unggah ZIP berisi SHP, SHX, DBF, dan PRJ (atau isi EPSG).");
        using var workspace = new Workspace();
        using var stream = file.OpenReadStream();
        using var zip = new ZipArchive(stream, ZipArchiveMode.Read);
        if (zip.Entries.Count > 1000) throw new InvalidDataException("ZIP berisi terlalu banyak entri.");
        var shape = zip.Entries.Where(x => Path.GetExtension(x.Name).Equals(".shp", StringComparison.OrdinalIgnoreCase)).ToArray();
        if (shape.Length != 1)
            throw new InvalidDataException("ZIP harus berisi satu shapefile.");

        var baseName = shape[0].FullName[..^4];
        long extracted = 0;
        var extensions = new HashSet<string>();
        foreach (var entry in zip.Entries)
        {
            var ext = Path.GetExtension(entry.Name).ToLowerInvariant();
            if (ext is not (".shp" or ".shx" or ".dbf" or ".prj" or ".cpg") ||
                !string.Equals(entry.FullName[..^ext.Length], baseName, StringComparison.OrdinalIgnoreCase))
                continue;
            if (!extensions.Add(ext) || (extracted += entry.Length) > 4L * MaxUpload)
                throw new InvalidDataException("Isi ZIP duplikat atau melebihi 100 MB.");
            await using var input = entry.Open();
            await using var output = File.Create(workspace.PathFor("source" + ext));
            var buffer = new byte[64 * 1024];
            long written = 0;
            int count;
            while ((count = await input.ReadAsync(buffer, ct)) > 0)
            {
                written += count;
                if (written > entry.Length) throw new InvalidDataException("Ukuran entri ZIP tidak valid.");
                await output.WriteAsync(buffer.AsMemory(0, count), ct);
            }
        }
        if (!extensions.IsSupersetOf(new[] { ".shp", ".shx", ".dbf" }))
            throw new InvalidDataException("SHP, SHX, dan DBF harus berada dalam folder yang sama di ZIP.");

        var shp = workspace.PathFor("source.shp");
        await using (var header = File.OpenRead(shp))
        {
            var signature = new byte[4];
            if (await header.ReadAtLeastAsync(signature, signature.Length, false, ct) != signature.Length ||
                System.Buffers.Binary.BinaryPrimitives.ReadInt32BigEndian(signature) != 9994)
                throw new InvalidDataException("Header SHP tidak valid.");
        }
        var sourceEpsg = await ResolveEpsgAsync(shp, epsg, ct);
        var geojson = workspace.PathFor("output.geojson");
        await RunAsync("ogr2ogr", ct, "-if", "ESRI Shapefile", "-f", "GeoJSON", "-s_srs", $"EPSG:{sourceEpsg}",
            "-t_srs", "EPSG:4326", "-lco", "RFC7946=YES", "-dim", "XY", "-limit", "5001", geojson, shp);
        if (new FileInfo(geojson).Length > 12 * 1024 * 1024)
            throw new InvalidDataException("GeoJSON hasil konversi melebihi 12 MB.");
        await using var result = File.OpenRead(geojson);
        using var doc = await JsonDocument.ParseAsync(result, cancellationToken: ct);
        if (doc.RootElement.GetProperty("features").GetArrayLength() is 0 or > 5000)
            throw new InvalidDataException("Shapefile harus berisi 1 sampai 5.000 feature.");
        return (doc.RootElement.Clone(), sourceEpsg);
    }

    // Impor GeoJSON: EPSG 4326 dibaca langsung tanpa GDAL; CRS lain diproyeksikan dengan ogr2ogr.
    // GeoJSON boleh tidak mencantumkan CRS, jadi urutan sumbernya: EPSG isi form -> anggota "crs" lama -> 4326.
    public async Task<(JsonElement Geometry, int Epsg)> ReadGeoJsonAsync(IFormFile file, int? epsg, CancellationToken ct)
    {
        if (Path.GetExtension(file.FileName).ToLowerInvariant() is not (".geojson" or ".json"))
            throw new InvalidDataException("Pilih file .geojson atau .json.");
        using var workspace = new Workspace();
        var source = workspace.PathFor("source.geojson");
        await using (var output = File.Create(source)) await file.CopyToAsync(output, ct);
        if (new FileInfo(source).Length > MaxUpload)
            throw new InvalidDataException("File GeoJSON melebihi 25 MB.");

        var (declared, outsideRange) = await ProbeGeoJsonAsync(source, ct);
        var sourceEpsg = epsg ?? declared ?? 4326;
        if (sourceEpsg == 4326 && outsideRange is { } sample)
            throw new InvalidDataException(GisLayerGeometry.OutsideWgs84Message(sample[0], sample[1]));
        if (sourceEpsg != 4326)
        {
            var projected = workspace.PathFor("output.geojson");
            await RunAsync("ogr2ogr", ct, "-if", "GeoJSON", "-f", "GeoJSON", "-s_srs", $"EPSG:{sourceEpsg}",
                "-t_srs", "EPSG:4326", "-lco", "RFC7946=YES", "-dim", "XY", projected, source);
            source = projected;
        }
        return (await ParseGeoJsonAsync(source, ct), sourceEpsg);
    }

    private static async Task<(int? Crs, double[]? OutsideWgs84)> ProbeGeoJsonAsync(string path, CancellationToken ct)
    {
        try
        {
            await using var stream = File.OpenRead(path);
            using var document = await JsonDocument.ParseAsync(stream, cancellationToken: ct);
            return (DeclaredCrs(document.RootElement), FirstOutsideWgs84(document.RootElement));
        }
        catch (JsonException)
        {
            throw new InvalidDataException("File bukan JSON/GeoJSON yang valid.");
        }
    }

    private static int? DeclaredCrs(JsonElement root)
    {
        if (root.ValueKind != JsonValueKind.Object || !root.TryGetProperty("crs", out var crs) ||
            !crs.TryGetProperty("properties", out var properties) ||
            !properties.TryGetProperty("name", out var name) || name.ValueKind != JsonValueKind.String) return null;
        var match = GeoJsonCrs().Match(name.GetString()!);
        return match.Success && int.TryParse(match.Groups[1].Value, NumberStyles.Integer, CultureInfo.InvariantCulture, out var code)
            ? code : null;
    }

    private static double[]? FirstOutsideWgs84(JsonElement node, int depth = 0)
    {
        if (depth > 6) return null;
        if (node.ValueKind != JsonValueKind.Object) return ScanCoordinates(node, depth);
        if (node.TryGetProperty("coordinates", out var coordinates)) return ScanCoordinates(coordinates, depth + 1);
        if (node.TryGetProperty("geometry", out var geometry)) return FirstOutsideWgs84(geometry, depth + 1);
        if (node.TryGetProperty("features", out var features) && features.ValueKind == JsonValueKind.Array)
            foreach (var feature in features.EnumerateArray())
                if (FirstOutsideWgs84(feature, depth + 1) is { } found) return found;
        return null;
    }

    private static double[]? ScanCoordinates(JsonElement node, int depth)
    {
        if (depth > 8 || node.ValueKind != JsonValueKind.Array) return null;
        if (node.GetArrayLength() >= 2 && node[0].ValueKind == JsonValueKind.Number && node[1].ValueKind == JsonValueKind.Number)
        {
            var x = node[0].GetDouble();
            var y = node[1].GetDouble();
            return x is >= -180 and <= 180 && y is >= -90 and <= 90 ? null : [x, y];
        }
        foreach (var item in node.EnumerateArray())
            if (ScanCoordinates(item, depth + 1) is { } found) return found;
        return null;
    }

    internal static async Task<JsonElement> ParseGeoJsonAsync(string path, CancellationToken ct)
    {
        if (new FileInfo(path).Length > 12 * 1024 * 1024)
            throw new InvalidDataException("GeoJSON hasil konversi melebihi 12 MB.");
        await using var stream = File.OpenRead(path);
        using var document = await JsonDocument.ParseAsync(stream, cancellationToken: ct);
        var root = document.RootElement;
        var type = root.ValueKind == JsonValueKind.Object && root.TryGetProperty("type", out var name) && name.ValueKind == JsonValueKind.String
            ? name.GetString()
            : null;

        if (type == "FeatureCollection")
        {
            if (!root.TryGetProperty("features", out var features) || features.ValueKind != JsonValueKind.Array)
                throw new InvalidDataException("FeatureCollection GeoJSON harus memiliki larik features.");
            if (features.GetArrayLength() is 0 or > 5000)
                throw new InvalidDataException("GeoJSON harus berisi 1 sampai 5.000 feature.");
            foreach (var feature in features.EnumerateArray()) EnsureFeatureGeometry(feature);
            return root.Clone();
        }
        if (type == "Feature")
        {
            EnsureFeatureGeometry(root);
            return WrapFeatures(root);
        }
        if (type is "Point" or "MultiPoint" or "LineString" or "MultiLineString" or "Polygon" or "MultiPolygon")
        {
            if (!root.TryGetProperty("coordinates", out _))
                throw new InvalidDataException("GeoJSON geometri harus memiliki coordinates.");
            return WrapFeatures(JsonSerializer.SerializeToElement(new
            {
                type = "Feature", properties = (object?)null, geometry = root,
            }));
        }
        throw new InvalidDataException("File harus berisi FeatureCollection, Feature, atau geometri Point/Line/Polygon.");
    }

    private static JsonElement WrapFeatures(params JsonElement[] features) =>
        JsonSerializer.SerializeToElement(new { type = "FeatureCollection", features });

    // Hanya geometri vektor yang bisa dianalisis layer ini; atribut fitur dibiarkan apa adanya.
    private static void EnsureFeatureGeometry(JsonElement feature)
    {
        if (feature.ValueKind != JsonValueKind.Object ||
            !feature.TryGetProperty("type", out var type) || type.GetString() != "Feature" ||
            !feature.TryGetProperty("geometry", out var geometry) || geometry.ValueKind != JsonValueKind.Object ||
            !geometry.TryGetProperty("type", out var geometryType) || geometryType.ValueKind != JsonValueKind.String)
            throw new InvalidDataException("Setiap feature GeoJSON harus memiliki objek geometry.");
        if (geometryType.GetString() is not ("Point" or "MultiPoint" or "LineString" or "MultiLineString" or "Polygon" or "MultiPolygon"))
            throw new InvalidDataException("GeoJSON hanya mendukung geometri Point, Line, dan Polygon.");
        if (!geometry.TryGetProperty("coordinates", out _))
            throw new InvalidDataException("Geometri feature tidak memiliki coordinates.");
    }

    public async Task<(object Metadata, byte[] Original, byte[] Preview)> ReadRasterAsync(
        IFormFile file, int? epsg, string? inputExtent, CancellationToken ct)
    {
        if (Path.GetExtension(file.FileName).ToLowerInvariant() is not (".tif" or ".tiff"))
            throw new InvalidDataException("Pilih file .tif atau .tiff.");
        using var workspace = new Workspace();
        var source = workspace.PathFor("source.tif");
        await using (var output = File.Create(source)) await file.CopyToAsync(output, ct);
        using var original = await InfoAsync(source, ct);
        var sourceInfo = original.RootElement;
        var size = sourceInfo.GetProperty("size");
        var bands = sourceInfo.GetProperty("bands");
        var width = size[0].GetInt32();
        var height = size[1].GetInt32();
        if ((long)width * height > 100_000_000 || bands.GetArrayLength() is 0 or > 32)
            throw new InvalidDataException("Raster dibatasi 100 juta piksel dan 32 band.");
        var sourceEpsg = await ResolveEpsgAsync(source, epsg, ct);
        var hasTransform = sourceInfo.TryGetProperty("geoTransform", out _);
        if (!hasTransform || epsg.HasValue)
        {
            var georeferenced = workspace.PathFor("georeferenced.tif");
            var georeferenceArgs = new List<string> { "-if", "GTiff", "-of", "GTiff", "-co", "COMPRESS=DEFLATE", "-a_srs", $"EPSG:{sourceEpsg}" };
            if (!hasTransform)
            {
                var extent = ParseExtent(inputExtent);
                georeferenceArgs.AddRange(["-a_ullr", Format(extent[0]), Format(extent[3]), Format(extent[2]), Format(extent[1])]);
            }
            georeferenceArgs.AddRange([source, georeferenced]);
            await RunAsync("gdal_translate", ct, georeferenceArgs.ToArray());
            source = georeferenced;
        }
        if (new FileInfo(source).Length > MaxUpload)
            throw new InvalidDataException("GeoTIFF hasil georeferensi melebihi 25 MB.");
        using var projected = await InfoAsync(source, ct);
        var info = projected.RootElement;
        var transform = info.GetProperty("geoTransform");
        var corners = info.GetProperty("cornerCoordinates");
        var sourceExtent = Extent(corners);
        var warped = workspace.PathFor("warp.tif");
        var renderSource = source;
        if (bands[0].GetProperty("colorInterpretation").GetString() == "Palette")
        {
            renderSource = workspace.PathFor("render.tif");
            await RunAsync("gdal_translate", ct, "-if", "GTiff", "-of", "GTiff", "-expand", "rgba", source, renderSource);
        }
        await RunAsync("gdalwarp", ct, "-if", "GTiff", "-of", "GTiff", "-s_srs", $"EPSG:{sourceEpsg}", "-t_srs", "EPSG:3857",
            "-ts", "1024", "1024", "-r", "bilinear", "-dstalpha", renderSource, warped);
        using var warpInfo = await InfoAsync(warped, ct);
        var projectedExtent = Extent(warpInfo.RootElement.GetProperty("cornerCoordinates"));
        var extent4326 = new[] { Longitude(projectedExtent[0]), Latitude(projectedExtent[1]),
            Longitude(projectedExtent[2]), Latitude(projectedExtent[3]) };
        if (extent4326.Any(x => !double.IsFinite(x)) || extent4326[0] < -180 || extent4326[2] > 180 ||
            extent4326[1] < -85.051129 || extent4326[3] > 85.051129)
            throw new InvalidDataException("Extent raster di luar cakupan peta.");

        var warpBands = warpInfo.RootElement.GetProperty("bands");
        var colors = warpBands.EnumerateArray().Where(b => b.GetProperty("colorInterpretation").GetString() != "Alpha").ToArray();
        var rgb = new[] { "Red", "Green", "Blue" }.Select(color =>
            Array.FindIndex(colors, b => b.GetProperty("colorInterpretation").GetString() == color)).ToArray();
        var displayBands = rgb.All(i => i >= 0) ? rgb.Select(i => colors[i]).ToArray() : colors.Take(1).ToArray();
        if (displayBands.Length == 0) throw new InvalidDataException("Raster tidak memiliki band untuk pratinjau.");
        var preview = workspace.PathFor("preview.png");
        var args = new List<string> { "-if", "GTiff", "-of", "PNG", "-ot", "Byte" };
        foreach (var band in displayBands)
            args.AddRange(["-b", band.GetProperty("band").GetInt32().ToString(CultureInfo.InvariantCulture)]);
        args.AddRange(["-b", warpBands.GetArrayLength().ToString(CultureInfo.InvariantCulture)]);
        for (var i = 0; i < displayBands.Length; i++)
            if (displayBands[i].GetProperty("type").GetString() != "Byte") args.Add($"-scale_{i + 1}");
        args.AddRange([warped, preview]);
        await RunAsync("gdal_translate", ct, args.ToArray());
        var metadata = new
        {
            epsg = sourceEpsg, extent = extent4326, sourceExtent, width, height,
            resolution = new[] { Math.Sqrt(Math.Pow(transform[1].GetDouble(), 2) + Math.Pow(transform[4].GetDouble(), 2)),
                Math.Sqrt(Math.Pow(transform[2].GetDouble(), 2) + Math.Pow(transform[5].GetDouble(), 2)) },
            bandCount = bands.GetArrayLength(),
            pixelTypes = bands.EnumerateArray().Select(x => x.GetProperty("type").GetString()).Distinct().ToArray(),
            fileName = Path.GetFileName(file.FileName),
        };
        return (metadata, await File.ReadAllBytesAsync(source, ct), await File.ReadAllBytesAsync(preview, ct));
    }

    private async Task<JsonDocument> InfoAsync(string file, CancellationToken ct) =>
        JsonDocument.Parse(await RunAsync("gdalinfo", ct, "-if", "GTiff", "-json", "-nomd", "-norat", "-noct", file));

    private async Task<int> ResolveEpsgAsync(string path, int? provided, CancellationToken ct)
    {
        if (provided.HasValue) return provided.Value;
        var output = await RunAsync("gdalsrsinfo", ct, "-o", "epsg", path);
        var match = EpsgCode().Match(output);
        return match.Success ? int.Parse(match.Groups[1].Value, CultureInfo.InvariantCulture)
            : throw new InvalidDataException("EPSG sumber tidak terdeteksi. Isi EPSG sesuai CRS file.");
    }

    internal static double[] ParseExtent(string? value)
    {
        var parts = (value ?? "").Split(',').Select(x =>
            double.TryParse(x, NumberStyles.Float, CultureInfo.InvariantCulture, out var n) ? n : double.NaN).ToArray();
        if (parts.Length != 4 || parts.Any(x => !double.IsFinite(x)) || parts[0] >= parts[2] || parts[1] >= parts[3])
            throw new InvalidDataException("TIFF tanpa georeferensi memerlukan extent kiri,bawah,kanan,atas dalam CRS sumber.");
        return parts;
    }

    private static double[] Extent(JsonElement corners)
    {
        var all = new[] { "upperLeft", "upperRight", "lowerLeft", "lowerRight" }
            .Select(corners.GetProperty).ToArray();
        return [all.Min(x => x[0].GetDouble()), all.Min(x => x[1].GetDouble()),
            all.Max(x => x[0].GetDouble()), all.Max(x => x[1].GetDouble())];
    }

    private static string Format(double n) => n.ToString("R", CultureInfo.InvariantCulture);
    private static double Longitude(double x) => x / MercatorRadius * 180 / Math.PI;
    private static double Latitude(double y) => Math.Atan(Math.Sinh(y / MercatorRadius)) * 180 / Math.PI;

    private async Task<string> RunAsync(string program, CancellationToken ct, params string[] args)
    {
        var directory = configuration["Gis:GdalBinPath"];
        var executable = OperatingSystem.IsWindows() ? program + ".exe" : program;
        var start = new ProcessStartInfo(string.IsNullOrWhiteSpace(directory) ? executable : Path.Combine(directory, executable))
        {
            UseShellExecute = false, CreateNoWindow = true, RedirectStandardOutput = true, RedirectStandardError = true,
        };
        start.Environment["PROJ_NETWORK"] = "OFF";
        start.Environment["GDAL_CACHEMAX"] = "64";
        foreach (var arg in args) start.ArgumentList.Add(arg);
        using var process = new Process { StartInfo = start };
        try { process.Start(); }
        catch (Win32Exception)
        {
            throw new InvalidOperationException("GDAL belum tersedia di API. Administrator perlu mengatur Gis:GdalBinPath.");
        }
        using var timeout = CancellationTokenSource.CreateLinkedTokenSource(ct);
        timeout.CancelAfter(TimeSpan.FromSeconds(45));
        var output = process.StandardOutput.ReadToEndAsync(timeout.Token);
        var error = process.StandardError.ReadToEndAsync(timeout.Token);
        try
        {
            await process.WaitForExitAsync(timeout.Token);
            if (process.ExitCode != 0)
                throw new InvalidDataException("GDAL tidak dapat membaca atau memproyeksikan file. Periksa format, CRS/EPSG, dan extent.");
            return await output;
        }
        catch (OperationCanceledException) when (!ct.IsCancellationRequested)
        {
            throw new InvalidDataException("Pemrosesan GIS melebihi batas waktu.");
        }
        finally
        {
            if (!process.HasExited)
            {
                process.Kill(entireProcessTree: true);
                await process.WaitForExitAsync();
            }
            try { await Task.WhenAll(output, error); }
            catch (OperationCanceledException) { }
        }
    }

    private sealed class Workspace : IDisposable
    {
        private readonly DirectoryInfo directory = Directory.CreateTempSubdirectory("helpdesk-gis-");
        public string PathFor(string file) => Path.Combine(directory.FullName, file);
        public void Dispose() => directory.Delete(recursive: true);
    }

    [GeneratedRegex(@"EPSG:(\d+)")]
    private static partial Regex EpsgCode();

    // Bentuk lama GeoJSON: "urn:ogc:def:crs:EPSG::32648" atau "EPSG:32648".
    [GeneratedRegex(@"EPSG:+(\d+)")]
    private static partial Regex GeoJsonCrs();
}
