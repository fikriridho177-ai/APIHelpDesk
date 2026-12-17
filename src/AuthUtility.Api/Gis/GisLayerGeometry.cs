using System.Globalization;
using System.Text.Json;
using System.Text.Json.Serialization;

namespace AuthUtility.Api.Gis;

public static class GisLayerGeometry
{
    private const double Radius = 6371008.8;
    private const double Radians = Math.PI / 180;

    public sealed record Metrics(
        [property: JsonPropertyName("extent")] double[] Extent,
        [property: JsonPropertyName("areaSquareMeters")] double AreaSquareMeters,
        [property: JsonPropertyName("lengthMeters")] double LengthMeters,
        [property: JsonPropertyName("centroid")] double[] Centroid,
        [property: JsonPropertyName("featureCount")] int FeatureCount,
        [property: JsonPropertyName("areaHa")] double? AreaHa,
        [property: JsonPropertyName("lineLengthMeters")] double? LineLengthMeters,
        [property: JsonPropertyName("perimeterMeters")] double? PerimeterMeters);

    public static Metrics Analyze(JsonElement data, string geometryType)
    {
        var analysis = new Analysis(geometryType);
        if (data.ValueKind == JsonValueKind.Object &&
            data.TryGetProperty("type", out var type) && type.GetString() == "FeatureCollection")
        {
            foreach (var feature in data.GetProperty("features").EnumerateArray())
                analysis.Add(feature.TryGetProperty("geometry", out var geometry) ? geometry : (JsonElement?)null);
        }
        else analysis.Add(data);
        return analysis.Result();
    }

    // Pesan yang sama dipakai validasi unggah GeoJSON agar pengguna melihat satu penjelasan CRS.
    internal static string OutsideWgs84Message(double x, double y)
    {
        var sample = $"({Number(x)}, {Number(y)})";
        return Math.Abs(x) > 180 || Math.Abs(y) > 180
            ? $"Koordinat {sample} masih dalam meter, bukan derajat. Isi kolom EPSG sumber sesuai CRS file (mis. 32648 untuk UTM 48N), lalu unggah ulang."
            : $"Koordinat {sample} berada di luar cakupan peta WGS 84. GeoJSON mewajibkan urutan (bujur, lintang); bila file berisi (lintang, bujur), tukar sumbunya di QGIS lalu unggah ulang.";
    }

    private static string Number(double value) => value.ToString("0.######", CultureInfo.InvariantCulture);

    private sealed class Analysis(string geometryType)
    {
        private readonly double[] extent = [180, 90, -180, -90];
        private double area, length, centerX, centerY, weight;
        private int vertices, features;

        public void Add(JsonElement? geometry)
        {
            features++;
            if (geometry is not { } value || value.ValueKind != JsonValueKind.Object)
                throw Fail("tidak memiliki objek geometry.");
            if (!value.TryGetProperty("type", out var typeNode) || typeNode.ValueKind != JsonValueKind.String)
                throw Fail("geometry tanpa tipe.");
            var type = typeNode.GetString();
            if (type != geometryType && type != "Multi" + geometryType)
                throw Fail($"geometrinya {type}, bukan {geometryType}. Satu layer tidak boleh mencampur tipe geometri.");
            if (!value.TryGetProperty("coordinates", out var coordinates))
                throw Fail("geometry tidak memiliki coordinates.");
            if (type == geometryType) AddPart(coordinates);
            else foreach (var part in coordinates.EnumerateArray()) AddPart(part);
        }

        private InvalidDataException Fail(string message) =>
            new($"Fitur ke-{features}: {message}");

        private (double X, double Y) Position(JsonElement coordinate)
        {
            if (coordinate.GetArrayLength() < 2) throw Fail("koordinat butuh nilai (x, y).");
            if (++vertices > 100_000) throw new InvalidDataException("Geometri melebihi 100.000 titik. Sederhanakan dulu (simplify) file-nya.");
            var x = coordinate[0].GetDouble();
            var y = coordinate[1].GetDouble();
            if (!(x is >= -180 and <= 180 && y is >= -85.051129 and <= 85.051129))
                throw new InvalidDataException(OutsideWgs84Message(x, y));
            extent[0] = Math.Min(extent[0], x);
            extent[1] = Math.Min(extent[1], y);
            extent[2] = Math.Max(extent[2], x);
            extent[3] = Math.Max(extent[3], y);
            return (x, y);
        }

        private void Weight(double x, double y, double amount)
        {
            centerX += x * amount;
            centerY += y * amount;
            weight += amount;
        }

        private void AddPart(JsonElement coordinates)
        {
            switch (geometryType)
            {
                case "Point":
                    var point = Position(coordinates);
                    Weight(point.X, point.Y, 1);
                    break;
                case "LineString":
                    Path(coordinates, null);
                    break;
                case "Polygon":
                    var index = 0;
                    foreach (var ring in coordinates.EnumerateArray()) Path(ring, index++ == 0 ? 1 : -1);
                    if (index == 0) throw Fail("polygon tidak punya ring.");
                    break;
            }
        }

        private void Path(JsonElement coordinates, int? ringSign)
        {
            var points = coordinates.EnumerateArray().Select(Position).ToArray();
            var ring = ringSign.HasValue;
            if (points.Length == 0) throw Fail(ring ? "ring polygon kosong." : "garis kosong.");
            if (ring) points = CloseRing(points);
            points = DropRepeats(points);
            if (points.Length < (ring ? 4 : 2))
                throw Fail(ring
                    ? "ring polygon butuh 3 titik berbeda plus titik penutup."
                    : "garis butuh 2 titik berbeda.");
            if (ring && SelfIntersects(points))
                throw Fail("polygon memotong dirinya sendiri. Perbaiki lewat Geometry Tools di QGIS, lalu unggah ulang.");

            double crossSum = 0, cx = 0, cy = 0, sphericalArea = 0, pathLength = 0;
            var (x0, y0) = points[0];
            for (var i = 1; i < points.Length; i++)
            {
                var (ax, ay) = points[i - 1];
                var (bx, by) = points[i];
                if (Math.Abs(bx - ax) > 180)
                    throw Fail("garis atau polygon melintasi antimeridian.");
                var segment = Meters(ax, ay, bx, by);
                pathLength += segment;
                if (!ring) Weight((ax + bx) / 2, (ay + by) / 2, segment);
                else
                {
                    var cross = (ax - x0) * (by - y0) - (bx - x0) * (ay - y0);
                    crossSum += cross;
                    cx += (ax + bx - 2 * x0) * cross;
                    cy += (ay + by - 2 * y0) * cross;
                    sphericalArea += (bx - ax) * Radians * (Math.Sin(ay * Radians) + Math.Sin(by * Radians));
                }
            }
            if (pathLength == 0 || (ring && Math.Abs(crossSum) < 1e-20))
                throw Fail("geometri punya panjang atau luas nol.");
            length += pathLength;
            if (ring && ringSign is int sign)
            {
                var ringArea = Math.Abs(sphericalArea) * Radius * Radius / 2 * sign;
                area += ringArea;
                Weight(x0 + cx / (3 * crossSum), y0 + cy / (3 * crossSum), ringArea);
            }
        }

        private (double X, double Y)[] CloseRing((double X, double Y)[] points)
        {
            var first = points[0];
            var gap = Meters(first.X, first.Y, points[^1].X, points[^1].Y);
            if (gap == 0) return points;
            if (gap > 0.5)
                throw Fail($"ring polygon tidak tertutup (titik pertama dan terakhir berjarak ±{gap.ToString("0.0", CultureInfo.InvariantCulture)} m).");
            points[^1] = first;
            return points;
        }

        // Titik ganda berurutan biasa muncul pada hasil ekspor CAD/shapefile dan tidak mengubah bentuk.
        private static (double X, double Y)[] DropRepeats((double X, double Y)[] points)
        {
            var kept = new List<(double X, double Y)>(points.Length);
            foreach (var point in points)
                if (kept.Count == 0 || kept[^1] != point) kept.Add(point);
            return [.. kept];
        }

        private static double Meters(double ax, double ay, double bx, double by)
        {
            var h = Math.Pow(Math.Sin((by - ay) * Radians / 2), 2)
                + Math.Cos(ay * Radians) * Math.Cos(by * Radians) * Math.Pow(Math.Sin((bx - ax) * Radians / 2), 2);
            return 2 * Radius * Math.Asin(Math.Sqrt(Math.Clamp(h, 0, 1)));
        }

        // Ring tertutup berisi n+1 titik (titik pertama = terakhir). Hanya segmen tak bertetangga yang diperiksa.
        // Yang dihitung memotong ialah persilangan sungguhan: titik yang bersentuhan atau segmen kolinear
        // wajar pada polygon persil hasil ekspor. Dataset besar dilewati agar tidak menjadi O(n^2) mahal.
        private static bool SelfIntersects((double X, double Y)[] points)
        {
            var count = points.Length - 1;
            if (count < 4 || count > 3000) return false;
            for (var i = 0; i < count; i++)
            {
                for (var j = i + 2; j < count; j++)
                {
                    if (i == 0 && j == count - 1) continue;
                    if (Crosses(points[i], points[i + 1], points[j], points[j + 1])) return true;
                }
            }
            return false;
        }

        private static bool Crosses((double X, double Y) a, (double X, double Y) b, (double X, double Y) c, (double X, double Y) d)
        {
            var o1 = Cross(a, b, c);
            var o2 = Cross(a, b, d);
            var o3 = Cross(c, d, a);
            var o4 = Cross(c, d, b);
            return ((o1 > 0 && o2 < 0) || (o1 < 0 && o2 > 0)) && ((o3 > 0 && o4 < 0) || (o3 < 0 && o4 > 0));
        }

        private static double Cross((double X, double Y) a, (double X, double Y) b, (double X, double Y) c) =>
            (b.X - a.X) * (c.Y - a.Y) - (b.Y - a.Y) * (c.X - a.X);

        public Metrics Result()
        {
            if (features == 0 || weight <= 0)
                throw new InvalidDataException("Dataset tidak memiliki geometri yang valid.");
            return new(extent, area, length, [centerX / weight, centerY / weight], features,
                geometryType == "Polygon" ? area / 10_000 : null,
                geometryType == "LineString" ? length : null,
                geometryType == "Polygon" ? length : null);
        }
    }
}
