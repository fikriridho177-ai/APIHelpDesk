using System.Text.Json;

namespace AuthUtility.Api.Gis;

public static class GisLayerGeometry
{
    private const double Radius = 6371008.8;
    private const double Radians = Math.PI / 180;

    public static object Analyze(JsonElement data, string geometryType)
    {
        var analysis = new Analysis(geometryType);
        if (data.ValueKind == JsonValueKind.Object &&
            data.TryGetProperty("type", out var type) && type.GetString() == "FeatureCollection")
        {
            foreach (var feature in data.GetProperty("features").EnumerateArray())
                analysis.Add(feature.GetProperty("geometry"));
        }
        else analysis.Add(data);
        return analysis.Result();
    }

    private sealed class Analysis(string geometryType)
    {
        private readonly double[] extent = [180, 90, -180, -90];
        private double area, length, centerX, centerY, weight;
        private int vertices, features;

        public void Add(JsonElement geometry)
        {
            var type = geometry.GetProperty("type").GetString();
            if (type != geometryType && type != "Multi" + geometryType)
                throw new InvalidDataException("Tipe geometri tidak sesuai atau dataset memuat tipe campuran.");
            var coordinates = geometry.GetProperty("coordinates");
            features++;
            if (type == geometryType) AddPart(coordinates);
            else foreach (var part in coordinates.EnumerateArray()) AddPart(part);
        }

        private (double X, double Y) Position(JsonElement coordinate)
        {
            if (++vertices > 100_000 || coordinate.GetArrayLength() < 2)
                throw new InvalidDataException("Koordinat tidak valid atau melebihi 100.000 titik.");
            var x = coordinate[0].GetDouble();
            var y = coordinate[1].GetDouble();
            if (!(x is >= -180 and <= 180 && y is >= -85.051129 and <= 85.051129))
                throw new InvalidDataException("Koordinat berada di luar cakupan peta WGS 84.");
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
                    if (index == 0) throw new InvalidDataException("Polygon perlu minimal satu ring.");
                    break;
            }
        }

        private void Path(JsonElement coordinates, int? ringSign)
        {
            var points = coordinates.EnumerateArray().Select(Position).ToArray();
            var ring = ringSign.HasValue;
            if (points.Length < (ring ? 4 : 2) || (ring && points[0] != points[^1]))
                throw new InvalidDataException("Line perlu dua titik. Polygon perlu tiga titik dan ring tertutup.");

            double crossSum = 0, cx = 0, cy = 0, sphericalArea = 0, pathLength = 0;
            var (x0, y0) = points[0];
            for (var i = 1; i < points.Length; i++)
            {
                var (ax, ay) = points[i - 1];
                var (bx, by) = points[i];
                if (Math.Abs(bx - ax) > 180)
                    throw new InvalidDataException("Garis atau polygon melintasi antimeridian.");
                var h = Math.Pow(Math.Sin((by - ay) * Radians / 2), 2)
                    + Math.Cos(ay * Radians) * Math.Cos(by * Radians) * Math.Pow(Math.Sin((bx - ax) * Radians / 2), 2);
                var segment = 2 * Radius * Math.Asin(Math.Sqrt(Math.Clamp(h, 0, 1)));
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
                throw new InvalidDataException("Geometri memiliki panjang atau luas nol.");
            length += pathLength;
            if (ring && ringSign is int sign)
            {
                var ringArea = Math.Abs(sphericalArea) * Radius * Radius / 2 * sign;
                area += ringArea;
                Weight(x0 + cx / (3 * crossSum), y0 + cy / (3 * crossSum), ringArea);
            }
        }

        public object Result()
        {
            if (features == 0 || weight <= 0)
                throw new InvalidDataException("Dataset tidak memiliki geometri yang valid.");
            return new { extent, areaSquareMeters = area, lengthMeters = length, centroid = new[] { centerX / weight, centerY / weight }, featureCount = features };
        }
    }
}
