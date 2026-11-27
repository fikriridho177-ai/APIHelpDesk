using System.Text.Json;
using AuthUtility.Api.Qc;

namespace AuthUtility.Tests;

public class QcPemupukanKelapaTests
{
    private const string Data = """
        {"samples":[{"nomorJalur":"J1","jumlahPohon":10,"tertinggalPemupukan":8,"pupukMenggumpal":7,
        "piringanGulma":0,"piringanSerasah":0,"dosisTidakRata":0,"penempatanNonStandar":0,"persenNonSpec":0}]}
        """;

    [Fact]
    public void MenerimaFaktorYangTumpangTindihDanMembatasiSetiapFaktor()
    {
        using var valid = JsonDocument.Parse(Data);
        Assert.True(QcPemupukanKelapaDetail.TryParse(valid.RootElement, out var rows, out _));
        Assert.Equal(8, Assert.Single(rows).TertinggalPemupukan);
        using var invalid = JsonDocument.Parse(Data.Replace("pupukMenggumpal\":7", "pupukMenggumpal\":11"));
        Assert.False(QcPemupukanKelapaDetail.TryParse(invalid.RootElement, out _, out _));
    }
}
