using AuthUtility.Api.IoT;

namespace AuthUtility.Tests;

public sealed class LegacyIngestFutureTimestampTests
{
    private static readonly DateTime NowWib = new(2026, 12, 23, 15, 30, 0);

    [Theory]
    [InlineData(2035, 11, 1, 14, 30, 0)]
    [InlineData(2026, 12, 23, 21, 31, 0)]
    [InlineData(2026, 12, 24, 2, 0, 0)]
    public void Tanggal_masa_depan_ditolak(int tahun, int bulan, int hari, int jam, int menit, int detik)
    {
        Assert.True(LegacyLoggerDataStore.IsSensorTimeTooFarFuture(
            new DateTime(tahun, bulan, hari, jam, menit, detik), NowWib));
    }

    [Theory]
    [InlineData(2026, 12, 23, 15, 30, 0)]
    [InlineData(2026, 12, 23, 21, 30, 0)]
    [InlineData(2026, 12, 23, 15, 45, 0)]
    [InlineData(2026, 2, 13, 8, 0, 0)]
    public void Tanggal_masih_diterima(int tahun, int bulan, int hari, int jam, int menit, int detik)
    {
        Assert.False(LegacyLoggerDataStore.IsSensorTimeTooFarFuture(
            new DateTime(tahun, bulan, hari, jam, menit, detik), NowWib));
    }

    [Fact]
    public void Batas_toleransi_termasuk_dalam_yang_diterima()
    {
        var tepatBatas = NowWib.AddHours(LegacyLoggerDataStore.FutureSensorToleranceHours);
        Assert.False(LegacyLoggerDataStore.IsSensorTimeTooFarFuture(tepatBatas, NowWib));
        Assert.True(LegacyLoggerDataStore.IsSensorTimeTooFarFuture(tepatBatas.AddSeconds(1), NowWib));
    }

    [Fact]
    public void Ts_hasil_parse_perangkat_ikut_terjaga()
    {
        Assert.True(LegacyLoggerDataStore.TryParseDeviceTimestamp("2035-11-01 14:30:00", out var sensorTime));
        Assert.True(LegacyLoggerDataStore.IsSensorTimeTooFarFuture(sensorTime, LegacyLoggerDataStore.NowWib()));
    }

    [Fact]
    public void NowWib_adalah_jam_dinding_wib_bukan_zona_server()
    {
        var selisih = Math.Abs((LegacyLoggerDataStore.NowWib() - DateTime.UtcNow.AddHours(7)).TotalSeconds);
        Assert.True(selisih < 60, $"NowWib menyimpang {selisih} detik dari UTC+7.");
    }
}
