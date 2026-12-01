using AuthUtility.Api.Wad;

namespace AuthUtility.Tests;

public sealed class WadHydrologyContractTests
{
    [Fact]
    public void BuildRegionRain_UsesLatestRegionDateAndDistinctPointCount()
    {
        var points = new List<WadHydrologyReader.RainPoint>
        {
            new("W1-07-15", new DateTime(2026, 11, 25), 10m, 5m),
            new("W1-07-15", new DateTime(2026, 11, 24), 3m, 1m),
            new("W1-02-15", new DateTime(2026, 11, 25), 7m, 0m),
            new("W2-11-03", new DateTime(2026, 11, 25), 99m, 99m),
        };

        var value = WadHydrologyReader.BuildRegionRain(
            "Wilayah 1", points, new DateTime(2026, 11, 25));

        Assert.Equal(11.0m, value.CurahHujanMm);
        Assert.Equal(2, value.HariHujan);
        Assert.Equal("2026-11-25", value.Tanggal);
        Assert.Equal(2, value.PosTerbaca);
    }

    [Fact]
    public void BuildRegionRain_ReturnsEmptyWhenRegionUnavailable()
    {
        var points = new List<WadHydrologyReader.RainPoint>
        {
            new("W1-07-15", new DateTime(2026, 11, 25), 10m, 5m),
        };

        var value = WadHydrologyReader.BuildRegionRain("Wilayah 9", points, null);

        Assert.Null(value.CurahHujanMm);
        Assert.Null(value.HariHujan);
        Assert.Null(value.Tanggal);
        Assert.Equal(0, value.PosTerbaca);
    }

    [Fact]
    public void BuildRegionRain_DoesNotInventRainfallWhenAllTotalsAreNull()
    {
        var points = new List<WadHydrologyReader.RainPoint>
        {
            new("W1-07-15", new DateTime(2026, 11, 25), null, null),
        };

        var value = WadHydrologyReader.BuildRegionRain(
            "Wilayah 1", points, new DateTime(2026, 11, 25));

        Assert.Null(value.CurahHujanMm);
        Assert.Equal(0, value.HariHujan);
        Assert.Equal(1, value.PosTerbaca);
    }
}
