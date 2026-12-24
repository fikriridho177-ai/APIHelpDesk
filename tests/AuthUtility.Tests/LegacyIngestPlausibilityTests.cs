using AuthUtility.Api.IoT;

namespace AuthUtility.Tests;

public sealed class LegacyIngestPlausibilityTests
{
    [Theory]
    [InlineData("21.7")]
    [InlineData("79.8")]
    [InlineData("106.5")]
    public void Tmak_distance_sah_diterima(string nilai)
    {
        var value = decimal.Parse(nilai, System.Globalization.CultureInfo.InvariantCulture);
        Assert.Null(LegacyLoggerDataStore.ViolationOfPlausibleRange("TMAK_DISTANCE", value));
        Assert.Null(LegacyLoggerDataStore.StuckEchoOf("TMAK_DISTANCE", value));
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

    [Theory]
    [InlineData("80")]
    [InlineData("80.00")]
    public void Tmak_gema_lengket_ditolak_walau_di_dalam_rentang(string nilai)
    {
        var value = decimal.Parse(nilai, System.Globalization.CultureInfo.InvariantCulture);
        Assert.Null(LegacyLoggerDataStore.ViolationOfPlausibleRange("TMAK_DISTANCE", value));
        Assert.Equal("80.00", LegacyLoggerDataStore.StuckEchoOf("TMAK_DISTANCE", value));
    }

    [Fact]
    public void Gema_lengket_hanya_berlaku_pada_jarak()
    {
        // 80 adalah angka sah untuk parameter lain (kelembapan 80 %, arah angin 80 derajat).
        Assert.Null(LegacyLoggerDataStore.StuckEchoOf("HUMIDITY", 80m));
        Assert.Null(LegacyLoggerDataStore.StuckEchoOf("WIND_DIRECTION", 80m));
        Assert.Null(LegacyLoggerDataStore.StuckEchoOf("RAIN_TIP", 80m));
    }

    [Fact]
    public void Parameter_tanpa_aturan_tidak_pernah_ditolak()
    {
        Assert.Null(LegacyLoggerDataStore.ViolationOfPlausibleRange("TEMPERATURE", 27.8m));
        Assert.Null(LegacyLoggerDataStore.ViolationOfPlausibleRange("PRESSURE", 1010.7m));
    }
}
