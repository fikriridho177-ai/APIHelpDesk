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

    [Theory]
    [InlineData(null, "hour")]
    [InlineData("", "hour")]
    [InlineData("HOUR", "hour")]
    [InlineData("30min", "30min")]
    [InlineData(" 5min ", "5min")]
    public void TryParseBucket_accepts_known_intervals_and_defaults_to_hour(string? value, string expected)
    {
        Assert.True(IotHistoryReportPeriod.TryParseBucket(value, out var bucket));
        Assert.Equal(expected, bucket);
    }

    [Theory]
    [InlineData("15min")]
    [InlineData("minute")]
    [InlineData("quarter")]
    public void TryParseBucket_rejects_unknown_interval(string value)
    {
        Assert.False(IotHistoryReportPeriod.TryParseBucket(value, out _));
    }

    [Fact]
    public void Resolve_keeps_calendar_bucket_for_periods_longer_than_a_day()
    {
        var day = IotHistoryReportPeriod.TryCreate("day", out var dayDefinition);
        var week = IotHistoryReportPeriod.TryCreate("week", out var weekDefinition);
        var month = IotHistoryReportPeriod.TryCreate("month", out var monthDefinition);
        var year = IotHistoryReportPeriod.TryCreate("year", out var yearDefinition);

        Assert.True(day && week && month && year);

        var anchor = new DateOnly(2026, 12, 18);
        Assert.Equal("30min", dayDefinition.Resolve(anchor, "30min").BucketUnit);
        Assert.Equal("5min", dayDefinition.Resolve(anchor, "5min").BucketUnit);
        Assert.Equal("hour", dayDefinition.Resolve(anchor, "hour").BucketUnit);
        Assert.Equal("day", weekDefinition.Resolve(anchor, "5min").BucketUnit);
        Assert.Equal("day", monthDefinition.Resolve(anchor, "30min").BucketUnit);
        Assert.Equal("month", yearDefinition.Resolve(anchor, "5min").BucketUnit);
    }

    [Theory]
    [InlineData("day")]
    [InlineData("week")]
    [InlineData("month")]
    [InlineData("year")]
    public void Resolve_without_bucket_keeps_the_period_default(string period)
    {
        Assert.True(IotHistoryReportPeriod.TryCreate(period, out var definition));

        var window = definition.Resolve(new DateOnly(2026, 12, 18));

        Assert.Equal(definition.BucketUnit, window.BucketUnit);
    }

    [Fact]
    public void Sql_reads_calibrated_values_in_wib_buckets()
    {
        var sql = IotHistoryReport.Sql("hour");

        Assert.Contains("\"StatusKalibrasi\" = 'OK'", sql);
        Assert.Contains("AT TIME ZONE 'Asia/Jakarta'", sql);
        Assert.Contains("""date_trunc('hour', R."LocalTs")""", sql);
        Assert.Contains("EXTRACT(HOUR FROM", sql);
        Assert.Contains("'pagi'", sql);
        Assert.Contains("'sore'", sql);
        Assert.Contains("SUM(", sql);
        Assert.Contains("AVG(", sql);
    }

    [Theory]
    [InlineData("hour")]
    [InlineData("30min")]
    [InlineData("5min")]
    [InlineData("day")]
    [InlineData("month")]
    public void Sql_buckets_on_the_wib_wall_clock_without_interpolating_input(string bucketUnit)
    {
        var sql = IotHistoryReport.Sql(bucketUnit);

        Assert.Contains("R.\"LocalTs\"", sql);
        Assert.DoesNotContain("@unit", sql);
        if (bucketUnit is "30min" or "5min")
        {
            var step = bucketUnit == "30min" ? 30 : 5;
            Assert.Contains("make_interval(mins =>", sql);
            Assert.Contains(
                "(EXTRACT(MINUTE FROM R.\"LocalTs\")::int / " + step + ") * " + step,
                sql);
        }
    }

    [Fact]
    public void Sql_rejects_an_unsupported_bucket()
    {
        Assert.Throws<InvalidOperationException>(() => IotHistoryReport.Sql("15min"));
    }
}
