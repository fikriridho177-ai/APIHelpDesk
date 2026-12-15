using AuthUtility.Api.IoT;

namespace AuthUtility.Tests;

public sealed class LegacyIngestTimestampTests
{
    [Fact]
    public void Sensor_instant_is_always_wib_regardless_of_server_zone()
    {
        // Jam dinding WIB dari perangkat. Dibawa sebagai DateTime UTC karena Npgsql menolak
        // DateTimeOffset ber-offset selain 0, dan nilai tanpa zona ditafsirkan memakai zona
        // koneksi server (produksi: America/New_York = +12 jam).
        var instant = LegacyLoggerDataStore.ToSensorInstant(new DateTime(2026, 12, 14, 11, 45, 0));

        Assert.Equal(DateTimeKind.Utc, instant.Kind);
        Assert.Equal(new DateTime(2026, 12, 14, 4, 45, 0, DateTimeKind.Utc), instant);
    }

    [Fact]
    public void Naive_device_timestamp_keeps_its_wall_clock()
    {
        Assert.True(LegacyLoggerDataStore.TryParseDeviceTimestamp("2026-12-14 11:45:00", out var naive));
        Assert.Equal(new DateTime(2026, 12, 14, 11, 45, 0), naive);

        Assert.True(LegacyLoggerDataStore.TryParseSensorTime("2026-12-14T11:45:00.250", out var fraction));
        Assert.Equal(new DateTime(2026, 12, 14, 11, 45, 0, 250), fraction);
    }

    [Fact]
    public void Offset_aware_device_timestamp_becomes_wib_wall_clock()
    {
        Assert.True(LegacyLoggerDataStore.TryParseDeviceTimestamp("2026-11-24T17:05:00+07:00", out var wib));
        Assert.Equal(new DateTime(2026, 11, 24, 17, 5, 0), wib);

        Assert.True(LegacyLoggerDataStore.TryParseDeviceTimestamp("2026-11-24T10:05:00Z", out var utc));
        Assert.Equal(new DateTime(2026, 11, 24, 17, 5, 0), utc);
    }
}
