using AuthUtility.Api.Wad;

namespace AuthUtility.Tests;

public sealed class WadMonitoringRulesTests
{
    [Theory]
    [InlineData("curah-hujan", "vw_WadMonCurahHujan", "KodePersil")]
    [InlineData("tmak", "vw_WadMonTmak", "KodeBlok")]
    [InlineData("tmat", "vw_WadMonTmat", "KodePersil")]
    public void TryGetSource_UsesAnAllowlistedView(string parameter, string viewName, string positionColumn)
    {
        var found = WadMonitoringRules.TryGetSource(parameter, out var source);

        Assert.True(found);
        Assert.Equal(viewName, source.ViewName);
        Assert.Equal(positionColumn, source.PositionColumn);
    }

    [Fact]
    public void TryGetSource_RejectsUnknownParameter()
    {
        Assert.False(WadMonitoringRules.TryGetSource("dbo.Users; DROP TABLE", out _));
    }

    [Fact]
    public void BuildQuery_UsesInclusiveStartAndExclusiveEndDate()
    {
        Assert.True(WadMonitoringRules.TryGetSource("curah-hujan", out var source));

        var sql = WadMonitoringRules.BuildQuery(
            source,
            hasStartDate: true,
            hasEndDate: true,
            hasWilayah: false,
            hasPos: true);

        Assert.Contains("FROM \"vw_WadMonCurahHujan\" AS v", sql);
        Assert.Contains("v.\"Tanggal\" >= @startDate", sql);
        Assert.Contains("v.\"Tanggal\" < @endDate::date + INTERVAL '1 day'", sql);
        Assert.Contains("v.\"KodePersil\" = @pos", sql);
    }

    [Fact]
    public void BuildQuery_RejectsWilayahFilterWhenTheViewHasNoRegionColumn()
    {
        Assert.True(WadMonitoringRules.TryGetSource("curah-hujan", out var source));

        var error = Assert.Throws<ArgumentException>(() => WadMonitoringRules.BuildQuery(
            source,
            hasStartDate: false,
            hasEndDate: false,
            hasWilayah: true,
            hasPos: false));

        Assert.Contains("wilayah", error.Message, StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public void BuildQuery_ReadsTmakRegionFromMasterJoin()
    {
        Assert.True(WadMonitoringRules.TryGetSource("tmak", out var source));

        var sql = WadMonitoringRules.BuildQuery(
            source,
            hasStartDate: false,
            hasEndDate: false,
            hasWilayah: true,
            hasPos: false,
            isLatestOnly: true);

        Assert.Contains("LEFT JOIN \"tblMstTmak\" AS M ON M.\"KodeBlok\" = v.\"KodeBlok\"", sql);
        Assert.Contains("M.\"KodeWilayah\" AS wilayah", sql);
        Assert.Contains("M.\"KodeWilayah\" = @wilayah", sql);
    }

    [Fact]
    public void BuildQuery_DoesNotClaimOnlineStatusForDailyViews()
    {
        Assert.True(WadMonitoringRules.TryGetSource("tmat", out var source));

        var sql = WadMonitoringRules.BuildQuery(
            source,
            hasStartDate: false,
            hasEndDate: false,
            hasWilayah: false,
            hasPos: false);

        Assert.Contains("CAST(NULL AS boolean) AS isOnline", sql);
        Assert.DoesNotContain("SYSDATETIME", sql);
        // View harian hanya berisi tanggal; status perangkat dihitung dari waktu terima,
        // jadi query ini tidak boleh mengklaim online sendiri.
        Assert.DoesNotContain("now()", sql);
    }

    [Theory]
    [InlineData("103,479595", "103.479595")]
    [InlineData(" 0,358336 ", "0.358336")]
    [InlineData("103.422138", "103.422138")]
    [InlineData("-1,5", "-1.5")]
    public void NormalizeCoordinate_AcceptsCommaOrDotDecimals(string raw, string expected)
    {
        Assert.Equal(expected, WadMonitoringRules.NormalizeCoordinate(raw));
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("tidak ada")]
    [InlineData("103,47,95")]
    public void NormalizeCoordinate_RejectsInvalidValues(string? raw)
    {
        Assert.Null(WadMonitoringRules.NormalizeCoordinate(raw));
    }
}
