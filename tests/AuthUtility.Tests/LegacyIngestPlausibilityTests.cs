using AuthUtility.Api.IoT;

namespace AuthUtility.Tests;

public sealed class LegacyIngestPlausibilityTests
{
    [Theory]
    [InlineData("21.7")]
    [InlineData("80.0")]
    [InlineData("106.5")]
    public void Tmak_distance_sah_diterima(string nilai)
    {
        Assert.Null(LegacyLoggerDataStore.ViolationOfPlausibleRange(
            "TMAK_DISTANCE", decimal.Parse(nilai, System.Globalization.CultureInfo.InvariantCulture)));
    }

    [Theory]
    [InlineData("284.05", "250")]
    [InlineData("351.3", "250")]
    [InlineData("416.6", "250")]
    [InlineData("-35", "-20")]
    public void Tmak_no_echo_ditolak(string nilai, string batas)
    {
        Assert.Equal(batas, LegacyLoggerDataStore.ViolationOfPlausibleRange(
            "TMAK_DISTANCE", decimal.Parse(nilai, System.Globalization.CultureInfo.InvariantCulture)));
    }

    [Theory]
    [InlineData("-91")]
    [InlineData("-140")]
    public void Rssi_nyata_diterima(string nilai)
    {
        Assert.Null(LegacyLoggerDataStore.ViolationOfPlausibleRange(
            "LPA_RSSI", decimal.Parse(nilai, System.Globalization.CultureInfo.InvariantCulture)));
    }

    [Theory]
    [InlineData("-999", "-200")]
    [InlineData("-828.5", "-200")]
    public void Rssi_sentinel_ditolak(string nilai, string batas)
    {
        Assert.Equal(batas, LegacyLoggerDataStore.ViolationOfPlausibleRange(
            "LPA_RSSI", decimal.Parse(nilai, System.Globalization.CultureInfo.InvariantCulture)));
    }

    [Fact]
    public void Lompatan_tip_counter_ditolak_tanpa_menahan_hujan_normal()
    {
        Assert.Equal("300", LegacyLoggerDataStore.ViolationOfPlausibleRange("RAIN_TIP", 1748m));
        Assert.Null(LegacyLoggerDataStore.ViolationOfPlausibleRange("RAIN_TIP", 0m));
        Assert.Null(LegacyLoggerDataStore.ViolationOfPlausibleRange("RAIN_TIP", 28m));
    }

    [Fact]
    public void Parameter_tanpa_aturan_tidak_pernah_ditolak()
    {
        Assert.Null(LegacyLoggerDataStore.ViolationOfPlausibleRange("TEMPERATURE", 27.8m));
        Assert.Null(LegacyLoggerDataStore.ViolationOfPlausibleRange("PRESSURE", 1010.7m));
    }
}
