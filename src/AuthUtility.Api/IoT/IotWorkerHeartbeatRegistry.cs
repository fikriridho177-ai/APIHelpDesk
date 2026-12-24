namespace AuthUtility.Api.IoT;

/// <summary>
/// Catatan heartbeat proses latar IoT (jembatan MQTT, langganan topik, sweep
/// status, retensi telemetri) agar dashboard bisa menampilkan status tiap
/// worker tanpa membaca log server.
/// </summary>
public sealed class IotWorkerHeartbeatRegistry
{
    public const string MqttBridgeKey = "mqtt-bridge";
    public const string MqttTopicSinkKey = "mqtt-topic-sink";
    public const string DeviceStatusSweepKey = "device-status-sweep";
    public const string TelemetryRetentionKey = "telemetry-retention";

    private readonly object _gate = new();
    private readonly List<WorkerTrack> _order = new();
    private readonly Dictionary<string, WorkerTrack> _workers = new(StringComparer.Ordinal);

    private sealed class WorkerTrack
    {
        public required string Key { get; init; }
        public string Name { get; set; } = "";
        public bool Registered { get; set; }
        public bool Enabled { get; set; }
        public bool? Connected { get; set; }
        public DateTimeOffset? StartedAt { get; set; }
        public DateTimeOffset? LastCycleAt { get; set; }
        public DateTimeOffset? LastSuccessAt { get; set; }
        public DateTimeOffset? LastErrorAt { get; set; }
        public string? LastError { get; set; }
        public DateTimeOffset? NextCycleAt { get; set; }
        public string? Detail { get; set; }
    }

    public void Register(
        string key,
        string name,
        bool enabled,
        string? detail = null,
        DateTimeOffset? now = null)
    {
        lock (_gate)
        {
            var track = Track(key);
            track.Name = name;
            track.Registered = true;
            track.Enabled = enabled;
            track.StartedAt ??= now ?? DateTimeOffset.UtcNow;
            if (detail is not null) track.Detail = detail;
        }
    }

    public void CycleStarted(string key, DateTimeOffset? now = null)
    {
        lock (_gate)
        {
            Track(key).LastCycleAt = now ?? DateTimeOffset.UtcNow;
        }
    }

    public void CycleSucceeded(
        string key,
        string? detail = null,
        TimeSpan? nextIn = null,
        DateTimeOffset? now = null)
    {
        lock (_gate)
        {
            var track = Track(key);
            var at = now ?? DateTimeOffset.UtcNow;
            track.LastCycleAt ??= at;
            track.LastSuccessAt = at;
            track.LastErrorAt = null;
            track.LastError = null;
            track.Detail = detail;
            track.NextCycleAt = nextIn is null ? null : at + nextIn.Value;
        }
    }

    public void CycleFailed(
        string key,
        string error,
        TimeSpan? nextIn = null,
        DateTimeOffset? now = null)
    {
        lock (_gate)
        {
            var track = Track(key);
            var at = now ?? DateTimeOffset.UtcNow;
            track.LastCycleAt ??= at;
            track.LastErrorAt = at;
            track.LastError = Truncate(error, 300);
            track.NextCycleAt = nextIn is null ? null : at + nextIn.Value;
        }
    }

    public void SetConnected(
        string key,
        bool connected,
        string? error = null,
        DateTimeOffset? now = null)
    {
        lock (_gate)
        {
            var track = Track(key);
            var at = now ?? DateTimeOffset.UtcNow;
            track.Connected = connected;
            if (connected)
            {
                track.LastSuccessAt = at;
                track.LastErrorAt = null;
                track.LastError = null;
                return;
            }

            var hasError = !string.IsNullOrWhiteSpace(error);
            track.LastErrorAt = hasError ? at : null;
            track.LastError = hasError ? Truncate(error!, 300) : null;
        }
    }

    public IReadOnlyList<IotWorkerSnapshot> Snapshot()
    {
        lock (_gate)
        {
            return _order
                .Where(track => track.Registered)
                .Select(track => new IotWorkerSnapshot(
                    track.Key,
                    track.Name,
                    track.Enabled,
                    track.Connected,
                    StateOf(track),
                    track.StartedAt,
                    track.LastCycleAt,
                    track.LastSuccessAt,
                    track.LastErrorAt,
                    track.LastError,
                    track.NextCycleAt,
                    track.Detail))
                .ToList();
        }
    }

    public static string OverallState(IEnumerable<IotWorkerSnapshot> workers)
    {
        var enabled = workers.Where(worker => worker.Enabled).ToList();
        if (enabled.Count == 0) return "DISABLED";
        if (enabled.Any(worker => worker.State == "ERROR")) return "ERROR";
        if (enabled.Any(worker => worker.State == "PENDING")) return "STARTING";
        return "SUCCESS";
    }

    private WorkerTrack Track(string key)
    {
        if (_workers.TryGetValue(key, out var track)) return track;
        track = new WorkerTrack { Key = key };
        _workers[key] = track;
        _order.Add(track);
        return track;
    }

    private static string StateOf(WorkerTrack track)
    {
        if (!track.Enabled) return "DISABLED";

        if (track.Connected.HasValue)
        {
            if (track.Connected.Value) return "OK";
            return track.LastError is not null ? "ERROR" : "PENDING";
        }

        if (track.LastErrorAt is not null
            && (track.LastSuccessAt is null || track.LastErrorAt > track.LastSuccessAt))
            return "ERROR";

        return track.LastSuccessAt is not null ? "OK" : "PENDING";
    }

    private static string Truncate(string value, int maxLength)
        => value.Length <= maxLength ? value : value[..maxLength];
}

public sealed record IotWorkerSnapshot(
    string Key,
    string Name,
    bool Enabled,
    bool? Connected,
    string State,
    DateTimeOffset? StartedAt,
    DateTimeOffset? LastCycleAt,
    DateTimeOffset? LastSuccessAt,
    DateTimeOffset? LastErrorAt,
    string? LastError,
    DateTimeOffset? NextCycleAt,
    string? Detail);
