using AuthUtility.Api.Wad;

namespace AuthUtility.Tests;

public sealed class WadMonitoringRulesTests
{
    [Theory]
    [InlineData("curah-hujan", "vw_ECSMonCurahHujan", "KodePersil")]
    [InlineData("tmak", "vw_ECSMonTmak", "KodeBlok")]
    [InlineData("tmat", "vw_ECSMonTmat", "KodePersil")]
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

        Assert.Contains("FROM dbo.vw_ECSMonCurahHujan", sql);
        Assert.Contains("v.Tanggal >= @startDate", sql);
        Assert.Contains("v.Tanggal < DATEADD(DAY, 1, @endDate)", sql);
        Assert.Contains("v.KodePersil = @pos", sql);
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

        Assert.Contains("LEFT JOIN dbo.tblMstTmak AS M ON M.KodeBlok = v.KodeBlok", sql);
        Assert.Contains("M.KodeWilayah AS wilayah", sql);
        Assert.Contains("M.KodeWilayah = @wilayah", sql);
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

        Assert.Contains("CAST(NULL AS bit) AS isOnline", sql);
        Assert.DoesNotContain("SYSDATETIME", sql);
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
