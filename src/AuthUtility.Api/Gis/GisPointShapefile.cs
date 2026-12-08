using System.Buffers.Binary;
using System.IO.Compression;
using System.Text;

namespace AuthUtility.Api.Gis;

internal static class GisPointShapefile
{
    public static byte[] Write(double x, double y, string code)
    {
        using var output = new MemoryStream();
        using (var zip = new ZipArchive(output, ZipArchiveMode.Create, leaveOpen: true))
        {
            using (var shp = Open(zip, "shp"))
            {
                Header(shp, 64, x, y);
                BigEndian(shp, 1);
                BigEndian(shp, 10);
                shp.Write(1);
                shp.Write(x);
                shp.Write(y);
            }
            using (var shx = Open(zip, "shx"))
            {
                Header(shx, 54, x, y);
                BigEndian(shx, 50);
                BigEndian(shx, 10);
            }
            using (var dbf = Open(zip, "dbf"))
            {
                const int width = 100;
                var date = DateTime.UtcNow;
                dbf.Write(new[] { (byte)3, (byte)(date.Year - 1900), (byte)date.Month, (byte)date.Day });
                dbf.Write(1);
                dbf.Write((short)65);
                dbf.Write((short)(width + 1));
                dbf.Write(new byte[20]);
                dbf.Write("CODE"u8);
                dbf.Write(new byte[7]);
                dbf.Write((byte)'C');
                dbf.Write(0);
                dbf.Write((byte)width);
                dbf.Write(new byte[15]);
                dbf.Write((byte)0x0D);
                dbf.Write((byte)' ');
                var field = new byte[width];
                Array.Fill(field, (byte)' ');
                Encoding.UTF8.GetEncoder().Convert(code.AsSpan(), field, true, out _, out _, out _);
                dbf.Write(field);
                dbf.Write((byte)0x1A);
            }
            using (var prj = Open(zip, "prj"))
                prj.Write("GEOGCS[\"GCS_WGS_1984\",DATUM[\"D_WGS_1984\",SPHEROID[\"WGS_1984\",6378137,298.257223563]],PRIMEM[\"Greenwich\",0],UNIT[\"Degree\",0.0174532925199433]]"u8);
            using (var cpg = Open(zip, "cpg")) cpg.Write("UTF-8"u8);
        }
        return output.ToArray();
    }

    private static BinaryWriter Open(ZipArchive zip, string extension) => new(zip.CreateEntry($"layer.{extension}").Open());

    private static void Header(BinaryWriter writer, int length, double x, double y)
    {
        BigEndian(writer, 9994);
        writer.Write(new byte[20]);
        BigEndian(writer, length);
        writer.Write(1000);
        writer.Write(1);
        writer.Write(x);
        writer.Write(y);
        writer.Write(x);
        writer.Write(y);
        writer.Write(new byte[32]);
    }

    private static void BigEndian(BinaryWriter writer, int value) => writer.Write(BinaryPrimitives.ReverseEndianness(value));
}
