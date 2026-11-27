using AuthUtility.Api.Controllers;

namespace AuthUtility.Tests;

public class QcKebersihanTests
{
    [Fact]
    public void PengukuranMenerimaNolDanMenolakAngkaKosongAtauPresisiBerlebih()
    {
        var row = new QcKebersihanController.Measurement(1, 0, 0.125m, 0, 0, 0, "A", "H", "SEHAT", null);
        Assert.True(QcKebersihanController.ValidMeasurement(row));
        Assert.True(QcKebersihanController.ValidMeasurement(row with { BulanTanam = new DateOnly(2020, 7, 1) }));
        Assert.False(QcKebersihanController.ValidMeasurement(row with { BulanTanam = new DateOnly(2020, 7, 15) }));
        Assert.False(QcKebersihanController.ValidMeasurement(row with { Gulma0to5Ha = null }));
        Assert.False(QcKebersihanController.ValidMeasurement(row with { Gulma0to5Ha = -1 }));
        Assert.False(QcKebersihanController.ValidMeasurement(row with { Gulma0to5Ha = 0.0001m }));
        Assert.False(QcKebersihanController.ValidMeasurement(row with { Grade = "H" }));
    }
}
