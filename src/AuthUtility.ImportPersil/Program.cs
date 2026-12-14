using System.Text.Json;
using NetTopologySuite.Features;
using NetTopologySuite.Geometries;
using NetTopologySuite.IO;

namespace AuthUtility.ImportPersil;

public class PersilImporter
{
    private static readonly GeometryFactory Wgs84Factory = new(new PrecisionModel(), 4326);

    public static async Task Main(string[] args)
    {
        // Mode database: --db [--yes] [connection-string] [sql-files...]
        if (args.Length > 0 && args[0] == "--db")
        {
            var dbArgs = args.Skip(1).ToArray();
            await DatabaseHelper.RunAsync(dbArgs);
            return;
        }

        var noPostgis = args.Contains("--no-postgis");
        var inputOutputArgs = args.Where(a => !a.StartsWith("--")).ToArray();

        if (inputOutputArgs.Length < 2)
        {
            Console.WriteLine("Usage: AuthUtility.ImportPersil <geojson-file> <output-sql-file> [--no-postgis]");
            Console.WriteLine("       AuthUtility.ImportPersil --db [--yes] [connection-string] [sql-files...]");
            Console.WriteLine("Menghasilkan file SQL INSERT untuk tabel MstPersilGeom.");
            Console.WriteLine("  --no-postgis: generate SQL untuk tabel tanpa PostGIS (GeoJSON jsonb)");
            Console.WriteLine("Catatan: beberapa blok untuk satu kode persil disimpan sebagai baris terpisah (KodeBlok/BlokSeq), tidak ada yang ditimpa.");
            return;
        }

        var inputFile = args[0];
        var outputFile = args[1];

        if (!File.Exists(inputFile))
        {
            Console.Error.WriteLine($"File tidak ditemukan: {inputFile}");
            return;
        }

        Console.WriteLine($"Membaca {inputFile}...");
        var geojsonText = await File.ReadAllTextAsync(inputFile);

        Console.WriteLine("Parsing GeoJSON...");
        var reader = new GeoJsonReader();
        var featureCollection = reader.Read<FeatureCollection>(geojsonText);

        if (featureCollection == null)
        {
            Console.Error.WriteLine("Gagal parse GeoJSON sebagai FeatureCollection");
            return;
        }

        Console.WriteLine($"Ditemukan {featureCollection.Count} fitur");

        var features = new List<PersilFeature>();
        var errors = new List<string>();
        var warnings = new List<string>();
        var sourceFile = Path.GetFileName(inputFile);
        var sumber = DetermineSumber(sourceFile);

        for (var i = 0; i < featureCollection.Count; i++)
        {
            var feature = featureCollection[i];
            var result = ProcessFeature(feature, i, sourceFile, sumber);
            if (result.Error != null) errors.Add(result.Error);
            // Fitur bercatatan tetap ditulis: peta bisa dipakai untuk memperbaiki kode dan geometri.
            if (result.Feature != null)
            {
                features.Add(result.Feature);
                if (result.Warning != null) warnings.Add(result.Warning);
            }
        }

        Console.WriteLine();
        Console.WriteLine($"Fitur ditulis: {features.Count} (dari {featureCollection.Count})");
        if (errors.Count > 0)
        {
            Console.Error.WriteLine($"Error ({errors.Count}):");
            foreach (var error in errors) Console.Error.WriteLine($"  - {error}");
        }
        if (warnings.Count > 0)
        {
            Console.WriteLine($"Perlu diperbaiki dari peta ({warnings.Count}):");
            foreach (var warning in warnings.Take(15)) Console.WriteLine($"  - {warning}");
            if (warnings.Count > 15) Console.WriteLine($"  ... dan {warnings.Count - 15} lainnya");
        }

        AssignBlokSequence(features);

        var persilBerulang = features
            .GroupBy(f => f.KodePersil)
            .Where(g => g.Count() > 1)
            .ToList();

        if (persilBerulang.Count > 0)
        {
            var tambahan = features.Count - features.Select(f => f.KodePersil).Distinct().Count();
            Console.WriteLine();
            Console.WriteLine($"Kode persil dengan lebih dari satu blok: {persilBerulang.Count} grup, " +
                $"{tambahan} baris tambahan disimpan (bukan menimpa).");
        }

        // Generate SQL
        Console.WriteLine();
        Console.WriteLine($"Menulis SQL ke {outputFile}...");
        var sql = GenerateSql(features, sumber, noPostgis);
        await File.WriteAllTextAsync(outputFile, sql);
        Console.WriteLine($"Selesai. {features.Count} INSERT statements ditulis.");
    }

    // Baris dengan kode, wilayah, divisi dan blok yang sama tetap dapat beberapa keping geometri;
    // BlokSeq membuatnya berbeda tanpa saling menimpa.
    private static void AssignBlokSequence(List<PersilFeature> features)
    {
        foreach (var group in features.GroupBy(f => Kunci(f.Sumber, f.KodePersil, f.KodeWilayah, f.KodeDivisi, f.KodeBlok)))
        {
            var seq = 0;
            foreach (var feature in group) feature.BlokSeq = seq++;
        }
    }

    private static string Kunci(string sumber, string kode, string? wilayah, string? divisi, string blok) =>
        $"{sumber}|{kode}|{wilayah?.Trim() ?? ""}|{divisi?.Trim() ?? ""}|{blok}|";

    private static FeatureResult ProcessFeature(IFeature feature, int index, string sourceFile, string sumber)
    {
        try
        {
            // Extract properties from IAttributesTable
            var props = new Dictionary<string, object?>();
            if (feature.Attributes != null)
            {
                foreach (var name in feature.Attributes.GetNames())
                {
                    props[name] = feature.Attributes[name];
                }
            }

            var catatan = new List<string>();
            var kodePersil = props.GetValueOrDefault("Persil")?.ToString()?.Trim()
                ?? props.GetValueOrDefault("kodePersil")?.ToString()?.Trim();

            if (string.IsNullOrEmpty(kodePersil))
            {
                // Nomor fitur stabil selama file sumber tidak berubah, sehingga baris ini dapat
                // dicari dan diberi kode dari peta.
                kodePersil = $"BELUM-BERKODE-{index:D4}";
                catatan.Add("KodePersil kosong");
            }

            var geom = feature.Geometry;
            MultiPolygon? multiPolygon = null;
            var geomValid = false;

            if (geom == null || geom.IsEmpty)
            {
                catatan.Add("Geometri kosong");
            }
            else
            {
                geomValid = geom.IsValid;
                if (!geomValid) catatan.Add("Geometri tidak valid (polygon memotong dirinya sendiri)");

                var transformed = TransformIfNeeded(geom, sourceFile);
                multiPolygon = transformed switch
                {
                    MultiPolygon mp => mp,
                    Polygon p => Wgs84Factory.CreateMultiPolygon(new[] { p }),
                    _ => null
                };
                if (multiPolygon == null) catatan.Add($"Tipe {transformed.GeometryType} tidak didukung, geometri mentah disimpan");
            }

            var geoJsonSource = multiPolygon ?? geom;
            var geoJsonObj = new
            {
                type = "Feature",
                geometry = geoJsonSource is null
                    ? (object?)null
                    : JsonSerializer.Deserialize<JsonElement>(new GeoJsonWriter().Write(geoJsonSource)),
                properties = props
            };

            Polygon? bboxGeom = null;
            if (multiPolygon != null)
            {
                var bbox = multiPolygon.EnvelopeInternal;
                var bboxCoords = new[]
                {
                    new Coordinate(bbox.MinX, bbox.MinY),
                    new Coordinate(bbox.MaxX, bbox.MinY),
                    new Coordinate(bbox.MaxX, bbox.MaxY),
                    new Coordinate(bbox.MinX, bbox.MaxY),
                    new Coordinate(bbox.MinX, bbox.MinY)
                };
                bboxGeom = Wgs84Factory.CreatePolygon(bboxCoords);
            }

            return new FeatureResult
            {
                Warning = catatan.Count > 0 ? $"Feature #{index} ({kodePersil}): {string.Join(" · ", catatan)}" : null,
                Feature = new PersilFeature
                {
                    Sumber = sumber,
                    KodePersil = kodePersil,
                    PersilId = props.GetValueOrDefault("Id")?.ToString(),
                    NamaPersil = props.GetValueOrDefault("NamaPersil")?.ToString()
                        ?? props.GetValueOrDefault("Keterangan")?.ToString(),
                    Komoditas = props.GetValueOrDefault("Komoditas")?.ToString(),
                    KodeWilayah = props.GetValueOrDefault("Wilayah")?.ToString()
                        ?? props.GetValueOrDefault("KodeWilayah")?.ToString(),
                    KodeAfdeling = props.GetValueOrDefault("KodeAfdeling")?.ToString(),
                    KodeDivisi = props.GetValueOrDefault("Divisi")?.ToString(),
                    // Satu persil dapat terbagi jadi beberapa blok; inilah pembeda aslinya.
                    KodeBlok = props.GetValueOrDefault("sub persil")?.ToString()?.Trim()
                        ?? props.GetValueOrDefault("SubPersil")?.ToString()?.Trim()
                        ?? props.GetValueOrDefault("KodeBlok")?.ToString()?.Trim()
                        ?? "",
                    JenisLahan = props.GetValueOrDefault("JenisLahan")?.ToString(),
                    LuasHa = TryParseDecimal(props.GetValueOrDefault("LuasHa")?.ToString()),
                    StatusLahan = props.GetValueOrDefault("StatusLahan")?.ToString(),
                    Aktif = true,
                    Geom = multiPolygon,
                    Bbox = bboxGeom,
                    GeomValid = geomValid,
                    PerluDiperbaiki = catatan.Count > 0,
                    GeoJson = JsonSerializer.SerializeToElement(geoJsonObj)
                }
            };
        }
        catch (Exception ex)
        {
            return new FeatureResult { Error = $"Feature #{index}: Exception - {ex.Message}" };
        }
    }

    private static Geometry TransformIfNeeded(Geometry geom, string sourceFile)
    {
        var fileName = sourceFile.ToUpper();
        var needsTransform = fileName.Contains("GHS") || fileName.Contains("RSTM");

        if (!needsTransform)
        {
            // CRS84 atau sudah WGS84
            geom.SRID = 4326;
            return geom;
        }

        // UTM48N (EPSG:32648) → WGS84 (EPSG:4326) - konversi manual
        Console.WriteLine($"  Transforming CRS: EPSG:32648 → EPSG:4326");
        var transformed = TransformUtm48ToWgs84(geom);
        transformed.SRID = 4326;
        return transformed;
    }

    // Konversi UTM Zone 48N ke WGS84 (manual implementation)
    private static Geometry TransformUtm48ToWgs84(Geometry geom)
    {
        return geom switch
        {
            Point p => TransformPointUtm48(p),
            LineString ls => new LineString(ls.Coordinates.Select(TransformCoordUtm48).ToArray()),
            Polygon poly => new Polygon(
                new LinearRing(poly.Shell.Coordinates.Select(TransformCoordUtm48).ToArray()),
                poly.Holes.Select(h => new LinearRing(h.Coordinates.Select(TransformCoordUtm48).ToArray())).ToArray()),
            MultiPoint mp => new MultiPoint(mp.Geometries.Cast<Point>().Select(TransformPointUtm48).ToArray()),
            MultiLineString mls => new MultiLineString(mls.Geometries.Cast<LineString>().Select(ls =>
                new LineString(ls.Coordinates.Select(TransformCoordUtm48).ToArray())).ToArray()),
            MultiPolygon mpoly => new MultiPolygon(mpoly.Geometries.Cast<Polygon>().Select(poly =>
                new Polygon(
                    new LinearRing(poly.Shell.Coordinates.Select(TransformCoordUtm48).ToArray()),
                    poly.Holes.Select(h => new LinearRing(h.Coordinates.Select(TransformCoordUtm48).ToArray())).ToArray())
                ).ToArray()),
            GeometryCollection gc => new GeometryCollection(gc.Geometries.Select(TransformUtm48ToWgs84).ToArray()),
            _ => geom
        };
    }

    private static Coordinate TransformCoordUtm48(Coordinate utm)
    {
        // UTM Zone 48N parameters
        const double a = 6378137.0; // WGS84 semi-major axis
        const double f = 1 / 298.257223563; // WGS84 flattening
        const double k0 = 0.9996; // UTM scale factor
        var e = Math.Sqrt(2 * f - f * f); // eccentricity
        var e2 = e * e;
        var e4 = e2 * e2;
        var e6 = e4 * e2;

        const double x0 = 500000.0; // false easting
        const double y0 = 0.0; // false northing
        double lon0 = 105.0 * Math.PI / 180.0; // central meridian (zone 48)

        var x = utm.X - x0;
        var y = utm.Y - y0;

        var m = y / k0;
        var mu = m / (a * (1 - e2 / 4 - 3 * e4 / 64 - 5 * e6 / 256));

        var e1 = (1 - Math.Sqrt(1 - e2)) / (1 + Math.Sqrt(1 - e2));
        var e12 = e1 * e1;
        var e13 = e12 * e1;
        var e14 = e13 * e1;

        double j1 = 3 * e1 / 2 - 27 * e13 / 32;
        double j2 = 21 * e12 / 16 - 55 * e14 / 32;
        double j3 = 151 * e13 / 96;
        double j4 = 1097 * e14 / 512;

        var fp = mu + j1 * Math.Sin(2 * mu) + j2 * Math.Sin(4 * mu) + j3 * Math.Sin(6 * mu) + j4 * Math.Sin(8 * mu);

        double c1 = e2 * Math.Cos(fp) * Math.Cos(fp) / (1 - e2);
        double t1 = Math.Tan(fp) * Math.Tan(fp);
        double n1 = a / Math.Sqrt(1 - e2 * Math.Sin(fp) * Math.Sin(fp));
        double r1 = a * (1 - e2) / Math.Pow(1 - e2 * Math.Sin(fp) * Math.Sin(fp), 1.5);
        double d = x / (n1 * k0);

        double q1 = n1 * Math.Tan(fp) / r1;
        double q2 = d * d / 2;
        double q3 = (5 + 3 * t1 + 10 * c1 - 4 * c1 * c1 - 9 * 0.00673949) * d * d * d * d / 24;
        double q4 = (61 + 90 * t1 + 298 * c1 + 45 * t1 * t1 - 252 * 0.00673949 - 3 * c1 * c1) * d * d * d * d * d * d / 720;

        double lat = fp - q1 * (q2 - q3 + q4);

        double q5 = d;
        double q6 = (1 + 2 * t1 + c1) * d * d * d / 6;
        double q7 = (5 - 2 * c1 + 28 * t1 - 3 * c1 * c1 + 8 * 0.00673949 + 24 * t1 * t1) * d * d * d * d * d / 120;

        double lon = lon0 + (q5 - q6 + q7) / Math.Cos(fp);

        return new Coordinate(lon * 180 / Math.PI, lat * 180 / Math.PI);
    }

    private static Point TransformPointUtm48(Point p)
    {
        return new Point(TransformCoordUtm48(p.Coordinate));
    }

    private static string DetermineSumber(string sourceFile)
    {
        var fileName = sourceFile.ToUpper();
        if (fileName.Contains("RSUP")) return "RSUP";
        if (fileName.Contains("GHS")) return "GHS";
        if (fileName.Contains("RSTM")) return "RSTM";
        return "UNKNOWN";
    }

    private static decimal? TryParseDecimal(string? value)
    {
        if (string.IsNullOrEmpty(value)) return null;
        return decimal.TryParse(value.Replace(',', '.'), System.Globalization.NumberStyles.Any,
            System.Globalization.CultureInfo.InvariantCulture, out var result) ? result : null;
    }

    private static string GenerateSql(List<PersilFeature> features, string sumber, bool noPostgis = false)
    {
        var sql = new System.Text.StringBuilder();
        sql.AppendLine($"-- Import persil {sumber}");
        sql.AppendLine($"-- Generated: {DateTime.UtcNow:yyyy-MM-dd HH:mm:ss} UTC");
        sql.AppendLine($"-- Total features: {features.Count}");
        sql.AppendLine($"-- Sumber file: {sumber}");
        sql.AppendLine($"-- Mode: {(noPostgis ? "no-PostGIS (jsonb only)" : "PostGIS (geometry columns)")}");
        sql.AppendLine();
        sql.AppendLine("BEGIN;");
        sql.AppendLine();

        foreach (var feature in features)
        {
            var geoJsonStr = feature.GeoJson.ToString().Replace("'", "''");
            var bbox = new[] { feature.Geom?.EnvelopeInternal.MinX, feature.Geom?.EnvelopeInternal.MinY,
                feature.Geom?.EnvelopeInternal.MaxX, feature.Geom?.EnvelopeInternal.MaxY };

            if (noPostgis)
            {
                // No-PostGIS mode: use bbox columns instead of geometry columns
                var west = NumberText(bbox[0]);
                var south = NumberText(bbox[1]);
                var east = NumberText(bbox[2]);
                var north = NumberText(bbox[3]);

                sql.AppendLine($"INSERT INTO \"MstPersilGeom\" (");
                sql.AppendLine($"  \"Sumber\", \"KodePersil\", \"PersilId\", \"NamaPersil\", \"Komoditas\",");
                sql.AppendLine($"  \"KodeWilayah\", \"KodeAfdeling\", \"KodeDivisi\", \"KodeBlok\", \"BlokSeq\",");
                sql.AppendLine($"  \"JenisLahan\", \"LuasHa\", \"StatusLahan\", \"Aktif\", \"GeomValid\", \"PerluDiperbaiki\",");
                sql.AppendLine($"  \"BboxWest\", \"BboxSouth\", \"BboxEast\", \"BboxNorth\", \"GeoJson\"");
                sql.AppendLine($") VALUES (");
                sql.AppendLine($"  '{sumber}', '{EscapeSql(feature.KodePersil)}', {SqlString(feature.PersilId)}, {SqlString(feature.NamaPersil)}, {SqlString(feature.Komoditas)},");
                sql.AppendLine($"  {SqlString(feature.KodeWilayah)}, {SqlString(feature.KodeAfdeling)}, {SqlString(feature.KodeDivisi)}, '{EscapeSql(feature.KodeBlok)}', {feature.BlokSeq},");
                sql.AppendLine($"  {SqlString(feature.JenisLahan)}, {SqlDecimal(feature.LuasHa)}, {SqlString(feature.StatusLahan)}, {feature.Aktif.ToString().ToUpper()}, {feature.GeomValid.ToString().ToUpper()}, {feature.PerluDiperbaiki.ToString().ToUpper()},");
                sql.AppendLine($"  {west}, {south}, {east}, {north},");
                sql.AppendLine($"  '{geoJsonStr}'::jsonb");
                sql.AppendLine($") ON CONFLICT (\"Kunci\") DO UPDATE SET");
                sql.AppendLine($"  \"BboxWest\" = EXCLUDED.\"BboxWest\",");
                sql.AppendLine($"  \"BboxSouth\" = EXCLUDED.\"BboxSouth\",");
                sql.AppendLine($"  \"BboxEast\" = EXCLUDED.\"BboxEast\",");
                sql.AppendLine($"  \"BboxNorth\" = EXCLUDED.\"BboxNorth\",");
                sql.AppendLine($"  \"GeoJson\" = EXCLUDED.\"GeoJson\",");
                sql.AppendLine($"  \"Aktif\" = EXCLUDED.\"Aktif\",");
                sql.AppendLine($"  \"GeomValid\" = EXCLUDED.\"GeomValid\",");
                sql.AppendLine($"  \"PerluDiperbaiki\" = EXCLUDED.\"PerluDiperbaiki\",");
                sql.AppendLine($"  \"UpdatedAt\" = NOW();");
            }
            else
            {
                // PostGIS mode: use geometry columns
                var geomWkt = feature.Geom?.AsText();
                var bboxWkt = feature.Bbox?.AsText();

                sql.AppendLine($"INSERT INTO \"MstPersilGeom\" (");
                sql.AppendLine($"  \"Sumber\", \"KodePersil\", \"PersilId\", \"NamaPersil\", \"Komoditas\",");
                sql.AppendLine($"  \"KodeWilayah\", \"KodeAfdeling\", \"KodeDivisi\", \"KodeBlok\", \"BlokSeq\",");
                sql.AppendLine($"  \"JenisLahan\", \"LuasHa\", \"StatusLahan\", \"Aktif\", \"GeomValid\", \"PerluDiperbaiki\",");
                sql.AppendLine($"  \"Geom\", \"Bbox\", \"GeoJson\"");
                sql.AppendLine($") VALUES (");
                sql.AppendLine($"  '{sumber}', '{EscapeSql(feature.KodePersil)}', {SqlString(feature.PersilId)}, {SqlString(feature.NamaPersil)}, {SqlString(feature.Komoditas)},");
                sql.AppendLine($"  {SqlString(feature.KodeWilayah)}, {SqlString(feature.KodeAfdeling)}, {SqlString(feature.KodeDivisi)}, '{EscapeSql(feature.KodeBlok)}', {feature.BlokSeq},");
                sql.AppendLine($"  {SqlString(feature.JenisLahan)}, {SqlDecimal(feature.LuasHa)}, {SqlString(feature.StatusLahan)}, {feature.Aktif.ToString().ToUpper()}, {feature.GeomValid.ToString().ToUpper()}, {feature.PerluDiperbaiki.ToString().ToUpper()},");
                sql.AppendLine($"  {(geomWkt is null ? "NULL" : $"ST_GeomFromText('{EscapeSql(geomWkt)}', 4326)")},");
                sql.AppendLine($"  {(bboxWkt is null ? "NULL" : $"ST_GeomFromText('{EscapeSql(bboxWkt)}', 4326)")},");
                sql.AppendLine($"  '{geoJsonStr}'::jsonb");
                sql.AppendLine($") ON CONFLICT (\"Kunci\") DO UPDATE SET");
                sql.AppendLine($"  \"Geom\" = EXCLUDED.\"Geom\",");
                sql.AppendLine($"  \"Bbox\" = EXCLUDED.\"Bbox\",");
                sql.AppendLine($"  \"GeoJson\" = EXCLUDED.\"GeoJson\",");
                sql.AppendLine($"  \"Aktif\" = EXCLUDED.\"Aktif\",");
                sql.AppendLine($"  \"GeomValid\" = EXCLUDED.\"GeomValid\",");
                sql.AppendLine($"  \"PerluDiperbaiki\" = EXCLUDED.\"PerluDiperbaiki\",");
                sql.AppendLine($"  \"UpdatedAt\" = NOW();");
            }
            sql.AppendLine();
        }

        sql.AppendLine("COMMIT;");
        return sql.ToString();
    }

    private static string NumberText(double? value) =>
        value is double v && !double.IsNaN(v) && !double.IsInfinity(v)
            ? v.ToString(System.Globalization.CultureInfo.InvariantCulture) : "NULL";

    private static string EscapeSql(string value) => value.Replace("'", "''");
    private static string? SqlString(string? value) => value == null ? "NULL" : $"'{EscapeSql(value)}'";
    private static string SqlDecimal(decimal? value) => value == null ? "NULL" : value.Value.ToString(System.Globalization.CultureInfo.InvariantCulture);

    private record FeatureResult
    {
        public PersilFeature? Feature { get; init; }
        public string? Error { get; init; }
        public string? Warning { get; init; }
    }
}

public class PersilFeature
{
    public string Sumber { get; init; } = "";
    public string KodePersil { get; init; } = "";
    public string? PersilId { get; init; }
    public string? NamaPersil { get; init; }
    public string? Komoditas { get; init; }
    public string? KodeWilayah { get; init; }
    public string? KodeAfdeling { get; init; }
    public string? KodeDivisi { get; init; }
    public string KodeBlok { get; init; } = "";
    public int BlokSeq { get; set; }
    public string? JenisLahan { get; init; }
    public decimal? LuasHa { get; init; }
    public string? StatusLahan { get; init; }
    public bool Aktif { get; init; }
    public bool GeomValid { get; init; } = true;
    public bool PerluDiperbaiki { get; init; }
    public NetTopologySuite.Geometries.MultiPolygon? Geom { get; init; }
    public NetTopologySuite.Geometries.Polygon? Bbox { get; init; }
    public System.Text.Json.JsonElement GeoJson { get; init; }
}
