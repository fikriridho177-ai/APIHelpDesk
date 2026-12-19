using AuthUtility.Api.IoT;

namespace AuthUtility.Tests;

public sealed class IotHistoryReportTests
{
    [Theory]
    [InlineData("day", "hour", "2026-12-18", "2026-12-18", "2026-12-19")]
    [InlineData("week", "day", "2026-12-18", "2026-12-14", "2026-12-21")]
    [InlineData("week", "day", "2026-12-20", "2026-12-14", "2026-12-21")]
    [InlineData("month", "day", "2026-12-18", "2026-12-01", "2027-01-01")]
    [InlineData("year", "month", "2026-12-18", "2026-01-01", "2027-01-01")]
    public void Resolve_uses_calendar_wib_windows(
        string period,
        string bucketUnit,
        string anchor,
        string expectedFrom,
        string expectedTo)
    {
        var created = IotHistoryReportPeriod.TryCreate(period, out var definition);

        Assert.True(created);
        Assert.Equal(bucketUnit, definition.BucketUnit);

        var window = definition.Resolve(DateOnly.Parse(anchor));

        Assert.Equal(DateOnly.Parse(expectedFrom), window.FromDate);
        Assert.Equal(DateOnly.Parse(expectedTo), window.ToDate);
    }

    [Fact]
    public void Resolve_week_starts_on_monday_for_sunday_anchor()
    {
        var created = IotHistoryReportPeriod.TryCreate("week", out var definition);
        Assert.True(created);

        var window = definition.Resolve(new DateOnly(2026, 12, 21));

        Assert.Equal(new DateOnly(2026, 12, 21), window.FromDate);
        Assert.Equal(new DateOnly(2026, 12, 28), window.ToDate);
    }

    [Fact]
    public void Resolve_offset_uses_wib()
    {
        var created = IotHistoryReportPeriod.TryCreate("day", out var definition);
        Assert.True(created);

        var window = definition.Resolve(new DateOnly(2026, 12, 18));

        Assert.Equal(TimeSpan.FromHours(7), window.FromOffset.Offset);
        Assert.Equal(new DateTimeOffset(2026, 12, 18, 0, 0, 0, TimeSpan.FromHours(7)), window.FromOffset);
        Assert.Equal(new DateTimeOffset(2026, 12, 19, 0, 0, 0, TimeSpan.FromHours(7)), window.ToOffset);
    }

    [Theory]
    [InlineData("quarter")]
    [InlineData("")]
    public void TryCreate_rejects_unknown_period(string value)
    {
        Assert.False(IotHistoryReportPeriod.TryCreate(value, out _));
    }

    [Theory]
    [InlineData(null, "all")]
    [InlineData("", "all")]
    [InlineData("PAGI", "pagi")]
    [InlineData("sore", "sore")]
    [InlineData("all", "all")]
    public void TryParseSession_accepts_known_sessions_and_defaults_to_all(string? value, string expected)
    {
        Assert.True(IotHistoryReport.TryParseSession(value, out var session));
        Assert.Equal(expected, session);
    }

    [Fact]
    public void TryParseSession_rejects_unknown_session()
    {
        Assert.False(IotHistoryReport.TryParseSession("siang", out _));
    }

    [Theory]
    [InlineData("RAIN_TIP", "Curah Hujan")]
    [InlineData("CURAH_HUJAN", "Curah Hujan Harian")]
    [InlineData("LPA_RAIN_HOUR", "Hujan per jam")]
    [InlineData("PRECIP", null)]
    public void IsRainParameter_sums_rainfall_parameters(string code, string? name)
    {
        Assert.True(IotHistoryReport.IsRainParameter(code, name));
    }

    [Theory]
    [InlineData("TMAK", "Tinggi Muka Air Kanal")]
    [InlineData("TEMPERATURE", "Suhu Udara")]
    [InlineData("SOIL_MOISTURE", "Kelembapan Tanah")]
    [InlineData("WIND_DIRECTION", "Arah Angin")]
    public void IsRainParameter_averages_other_parameters(string code, string? name)
    {
        Assert.False(IotHistoryReport.IsRainParameter(code, name));
    }

    [Fact]
    public void Sql_reads_calibrated_values_in_wib_buckets()
    {
        var sql = IotHistoryReport.Sql();

        Assert.Contains("\"StatusKalibrasi\" = 'OK'", sql);
        Assert.Contains("AT TIME ZONE 'Asia/Jakarta'", sql);
        Assert.Contains("date_trunc(@unit", sql);
        Assert.Contains("EXTRACT(HOUR FROM", sql);
        Assert.Contains("'pagi'", sql);
        Assert.Contains("'sore'", sql);
        Assert.Contains("SUM(", sql);
        Assert.Contains("AVG(", sql);
    }
}
