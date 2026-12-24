using AuthUtility.Api.IoT;

namespace AuthUtility.Tests;

public sealed class IotWorkerHeartbeatTests
{
    private static readonly DateTimeOffset Now = new(2026, 12, 21, 0, 45, 0, TimeSpan.Zero);

    [Fact]
    public void WorkerNonaktifDilaporkanDisabled()
    {
        var registry = new IotWorkerHeartbeatRegistry();
        registry.Register("mqtt-bridge", "Jembatan MQTT", enabled: false, now: Now);

        var workers = registry.Snapshot();

        Assert.Single(workers);
        Assert.Equal("DISABLED", workers[0].State);
        Assert.Equal("DISABLED", IotWorkerHeartbeatRegistry.OverallState(workers));
    }

    [Fact]
    public void WorkerSiklusBerjalanDariPendingMenjadiOkLaluError()
    {
        var registry = new IotWorkerHeartbeatRegistry();
        registry.Register("device-status-sweep", "Penyegaran status perangkat", enabled: true, now: Now);

        var pending = registry.Snapshot();
        Assert.Equal("PENDING", pending[0].State);
        Assert.Equal("STARTING", IotWorkerHeartbeatRegistry.OverallState(pending));

        var cycleAt = Now.AddSeconds(30);
        registry.CycleStarted("device-status-sweep", cycleAt);
        registry.CycleSucceeded(
            "device-status-sweep",
            "2 status diperbarui",
            TimeSpan.FromSeconds(30),
            cycleAt.AddSeconds(1));

        var ok = registry.Snapshot();
        Assert.Equal("OK", ok[0].State);
        Assert.Equal("2 status diperbarui", ok[0].Detail);
        Assert.Equal(cycleAt, ok[0].LastCycleAt);
        Assert.Equal(cycleAt.AddSeconds(1), ok[0].LastSuccessAt);
        Assert.Equal(cycleAt.AddSeconds(31), ok[0].NextCycleAt);
        Assert.Equal("SUCCESS", IotWorkerHeartbeatRegistry.OverallState(ok));

        registry.CycleFailed("device-status-sweep", "Koneksi database putus", TimeSpan.FromSeconds(30), cycleAt.AddSeconds(32));

        var failed = registry.Snapshot();
        Assert.Equal("ERROR", failed[0].State);
        Assert.Equal("Koneksi database putus", failed[0].LastError);
        Assert.Equal(cycleAt.AddSeconds(32), failed[0].LastErrorAt);
        Assert.Equal(cycleAt.AddSeconds(62), failed[0].NextCycleAt);
        Assert.Equal("ERROR", IotWorkerHeartbeatRegistry.OverallState(failed));

        registry.CycleSucceeded("device-status-sweep", "Tidak ada perubahan", TimeSpan.FromSeconds(30), cycleAt.AddSeconds(63));

        var recovered = registry.Snapshot();
        Assert.Equal("OK", recovered[0].State);
        Assert.Null(recovered[0].LastError);
        Assert.Null(recovered[0].LastErrorAt);
    }

    [Fact]
    public void WorkerKoneksiMembedakanPendingOkDanGangguan()
    {
        var registry = new IotWorkerHeartbeatRegistry();
        registry.Register("mqtt-bridge", "Jembatan MQTT", enabled: true, now: Now);

        Assert.Equal("PENDING", registry.Snapshot()[0].State);

        registry.SetConnected("mqtt-bridge", true, now: Now.AddSeconds(5));
        var connected = registry.Snapshot()[0];
        Assert.Equal("OK", connected.State);
        Assert.True(connected.Connected);
        Assert.Equal(Now.AddSeconds(5), connected.LastSuccessAt);

        registry.SetConnected("mqtt-bridge", false, "BrokerUnavailable", Now.AddSeconds(20));
        var broken = registry.Snapshot()[0];
        Assert.Equal("ERROR", broken.State);
        Assert.Equal("BrokerUnavailable", broken.LastError);
        Assert.False(broken.Connected);

        registry.SetConnected("mqtt-bridge", false, now: Now.AddSeconds(25));
        var retrying = registry.Snapshot()[0];
        Assert.Equal("PENDING", retrying.State);
        Assert.Null(retrying.LastError);
    }

    [Fact]
    public void SnapshotMengikutiUrutanRegistrasi()
    {
        var registry = new IotWorkerHeartbeatRegistry();
        registry.Register("b", "Kedua", enabled: true, now: Now);
        registry.Register("a", "Pertama", enabled: true, now: Now);
        registry.Register("c", "Ketiga", enabled: false, now: Now);

        var keys = registry.Snapshot().Select(worker => worker.Key).ToArray();

        Assert.Equal(new[] { "b", "a", "c" }, keys);
    }
}
