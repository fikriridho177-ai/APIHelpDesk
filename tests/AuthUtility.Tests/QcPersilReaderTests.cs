using AuthUtility.Api.Sensus;

namespace AuthUtility.Tests;

public class QcPersilReaderTests
{
    [Theory]
    [InlineData("RSUP", "NANAS", "MyPAD", "vwNNSTrnInventarisNenasAll")]
    [InlineData("RSUP", "KELAPA", "MyPAD", "vwMstPersilKelapa")]
    [InlineData("GHS", "NANAS", "MyPADGHS", "vwNNSTrnInventarisNenasAll")]
    [InlineData(" ghs ", " kelapa ", "MyPADGHS", "vwMstPersilKelapa")]
    [InlineData("RSTM", "NANAS", "MyPADRSTM", "vwNNSTrnInventarisNenasAll")]
    [InlineData("RSTM", "KELAPA", "MyPADRSTM", "vwMstPersilKelapa")]
    public void QcSourceUsesViewForCompanyAndCommodity(string company, string commodity, string database, string view)
    {
        var source = PersilReader.QcSource(company, commodity);
        Assert.Equal(database, source.Database);
        Assert.Equal(database + "Connection", source.ConnectionName);
        Assert.Equal(view, source.Table);
        Assert.Same(source, PersilReader.Find(source.Key));
        Assert.InRange(source.Key.Length, 1, 20);
    }

    [Theory]
    [InlineData("RSUP", "unknown")]
    [InlineData("unknown", "KELAPA")]
    public void QcSourceRejectsUnknownInputs(string company, string commodity) =>
        Assert.Throws<ArgumentException>(() => PersilReader.QcSource(company, commodity));

    [Fact]
    public void QcMappingKeepsPersilAndSubpersilSeparate()
    {
        var row = PersilReader.MapQcPersil(new Dictionary<string, object?>
        {
            ["PersilID"] = 123, ["KodePersil"] = " P01 ", ["KodeSubPersil"] = " P01A ",
            ["KodeWilayah"] = " W01 ", ["KodeAfdeling"] = " A01 ",
            ["TglTanamKelapa"] = new DateTime(2020, 7, 15)
        });
        Assert.Equal("123", row.PersilId);
        Assert.Equal("P01", row.PersilKode);
        Assert.Equal("P01A", row.Subpersil);
        Assert.Equal("W01", row.Wilayah);
        Assert.Equal("A01", row.Afdeling);
        Assert.Equal("2020-07", row.BulanTanam);
    }

    [Fact]
    public void QcMappingSupportsViewAliasesAndMissingOptionalValues()
    {
        var row = PersilReader.MapQcPersil(new Dictionary<string, object?>
        {
            ["persil"] = " N01 ", ["subpersil"] = " N01-2 ", ["wilayah"] = " II ",
            ["afdeling"] = DBNull.Value
        });
        Assert.Equal("N01", row.PersilKode);
        Assert.Equal("N01-2", row.Subpersil);
        Assert.Equal("II", row.Wilayah);
        Assert.Null(row.Afdeling);
        Assert.Null(row.BulanTanam);
        Assert.False(string.IsNullOrEmpty(row.PersilId));
    }
}
