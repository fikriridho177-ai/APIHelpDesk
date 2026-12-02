using AuthUtility.Api.Sensus;

namespace AuthUtility.Tests;

public class SensusPersilHistoryTests
{
    [Fact]
    public void MatchesCurrentIdAcrossWilayahChangesAndKeepsOriginalLegacyIdentity()
    {
        var parcels = new[] { Parcel("RSUP_KELAPA", "new-id", "K01", "W02") };
        var current = Entry("RSUP_KELAPA", "new-id", "K01", "W01", new DateOnly(2026, 11, 1));
        var legacy = Entry("KLP", "old-id", " k01 ", " w02 ", new DateOnly(2026, 11, 2));
        var otherCompany = legacy with { Source = "GHS_KELAPA", Count = 5 };

        var match = Assert.Single(SensusPersilHistory.Match("RSUP_KELAPA", parcels, [current, legacy, otherCompany]));
        Assert.Equal(("new-id", 7), match.Key);
        Assert.Equal(2, match.Value.Count);
        Assert.Equal(("KLP", "old-id"), (match.Value.Latest.Source, match.Value.Latest.PersilId));
    }

    [Fact]
    public void LegacyCodeNeedsMatchingLocationAndAnUnambiguousParcel()
    {
        var parcels = new[] { Parcel("RSUP_NANAS", "1", "N01", "W02"), Parcel("RSUP_NANAS", "2", "N01", "W02") };
        var legacy = Entry("TNM_NNS", "unknown", "N01", "W02", new DateOnly(2026, 11, 2));

        Assert.Empty(SensusPersilHistory.Match("RSUP_NANAS", parcels, [legacy]));
        Assert.Empty(SensusPersilHistory.Match("RSUP_NANAS", parcels, [legacy with { PersilId = "1", Wilayah = "W01" }]));
        Assert.Equal(("1", 7), Assert.Single(SensusPersilHistory.Match("RSUP_NANAS", parcels, [legacy with { PersilId = "1" }])).Key);
        Assert.Empty(SensusPersilHistory.Match("GHS_NANAS", parcels, [legacy with { PersilId = "1" }]));
    }

    private static PersilReader.Persil Parcel(string source, string id, string code, string wilayah) =>
        new(source, code, "A01", wilayah, null, null, id);

    private static SensusPersilHistory.Entry Entry(string source, string id, string code, string wilayah, DateOnly date) =>
        new(source, id, code, wilayah, "A01", 7, date, 1);
}
