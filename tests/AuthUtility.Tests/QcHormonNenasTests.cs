using System.Text.Json;
using AuthUtility.Api.Qc;

namespace AuthUtility.Tests;

public class QcHormonNenasTests
{
    private const string Valid = """
        {"samples":[{"nomorJalur":"J-01","jumlahPohon":"40","tidakBerbunga":"2","umur60to79":"1",
        "umur80to99":"2","umur100to119":"3","umurOver120":"4","persenNonSpec":99}]}
        """;

    [Fact]
    public void MembacaHitunganMentahDanMengabaikanPersentaseDariKlien()
    {
        using var data = JsonDocument.Parse(Valid);
        Assert.True(QcHormonNenasDetail.TryParse(data.RootElement, out var rows, out _));
        var row = Assert.Single(rows);
        Assert.Equal(40, row.JumlahPohon);
        Assert.Equal(4, row.UmurOver120);
    }

    [Fact]
    public void MenolakJumlahPohonNonSpecYangMelebihiSampel()
    {
        using var data = JsonDocument.Parse(Valid.Replace("\"40\"", "\"11\""));
        Assert.False(QcHormonNenasDetail.TryParse(data.RootElement, out _, out _));
    }
}
