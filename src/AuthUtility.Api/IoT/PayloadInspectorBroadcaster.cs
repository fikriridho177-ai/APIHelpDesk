using System.Collections.Concurrent;
using Microsoft.AspNetCore.SignalR;

namespace AuthUtility.Api.IoT;

public sealed record PayloadInspectorEvent(
    string Id,
    DateTimeOffset ReceivedAt,
    string DeviceId,
    string Platform,
    string FirmwareMode,
    string MqttStatus,
    string SourceMode,
    string Payload,
    int SizeBytes,
    bool ValidJson);

// Hanya meneruskan event ke browser yang sedang terhubung. Tidak ada
// penyimpanan di memori server, database, file, atau MQTT.
public sealed class PayloadInspectorBroadcaster(
    IHubContext<PayloadInspectorHub> hub,
    ILogger<PayloadInspectorBroadcaster> logger)
{
    private readonly ConcurrentDictionary<string, byte> connections = new(StringComparer.Ordinal);

    public int SubscriberCount => connections.Count;

    public void Connect(string connectionId) => connections[connectionId] = 0;

    public void Disconnect(string connectionId) => connections.TryRemove(connectionId, out _);

    public async Task PublishAsync(PayloadInspectorEvent payload)
    {
        using var timeout = new CancellationTokenSource(TimeSpan.FromSeconds(1));

        try
        {
            await hub.Clients.All.SendAsync("Payload", payload, timeout.Token);
        }
        catch (OperationCanceledException)
        {
            logger.LogDebug("Payload inspector broadcast timeout; payload dropped.");
        }
        catch (Exception exception)
        {
            logger.LogWarning(exception, "Payload inspector broadcast failed; payload dropped.");
        }
    }
}
