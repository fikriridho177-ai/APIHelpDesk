using System.Text.Json;
using AuthUtility.Api.Qc;

namespace AuthUtility.Tests;

public class QcPlNenasTests
{
    private const string ValidRow = """
        {"nomorJalur":"J-01","luasSampelM2":"12.500","luasGulmaM2":"2.5","batangSisa":0,
         "tunasanMahkota":3,"jarakSampahCm":"65","alangAlangHidup":"YA","persenGulma":99}
        """;

    [Fact]
    public void MemisahkanSampelDanRekapDariHeader()
    {
        using var data = JsonDocument.Parse($$$"""{"tinggiPermukaanAirCm":20,"samples":[{{{ValidRow}}}],"rekap":{"persenGulma":99}}""");
        Assert.True(QcPlNenasDetail.TryParse(data.RootElement, out var rows, out _));
        var row = Assert.Single(rows);
        Assert.Equal(12.500m, row.LuasSampelM2);
        Assert.Equal(2.5m, row.LuasGulmaM2);
        Assert.True(row.AlangAlangHidup);
        Assert.Equal("""{"tinggiPermukaanAirCm":20}""", QcPlNenasDetail.HeaderOnly(data.RootElement));
    }

    [Fact]
    public void MenolakLuasGulmaLebihBesarDanSampelKosong()
    {
        using var invalid = JsonDocument.Parse($$"""{"samples":[{{ValidRow.Replace("\"2.5\"", "\"22.5\"")}}]}""");
        using var empty = JsonDocument.Parse("""{"samples":[]}""");
        Assert.False(QcPlNenasDetail.TryParse(invalid.RootElement, out _, out _));
        Assert.False(QcPlNenasDetail.TryParse(empty.RootElement, out _, out _));
    }
}
