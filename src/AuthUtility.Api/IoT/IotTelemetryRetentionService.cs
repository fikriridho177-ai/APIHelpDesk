using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace AuthUtility.Api.IoT;

public sealed class IotTelemetryRetentionOptions
{
    public int RetentionHours { get; set; } = 24;

    public int IntervalMinutes { get; set; } = 15;
}

/// <summary>
/// Riwayat mqtt-telemetry hanya dipakai untuk inspeksi 24 jam terakhir.
/// Baris yang lebih lama dihapus dari PostgreSQL agar IotDeviceReport tidak
/// tumbuh tanpa batas. Data sensor di MyKTTATest (PostgreSQL) tidak disentuh
/// karena hanya tabel AppDbContext ini yang dibersihkan.
/// </summary>
public sealed class IotTelemetryRetentionService(
    IServiceScopeFactory scopeFactory,
    IOptions<IotTelemetryRetentionOptions> options,
    ILogger<IotTelemetryRetentionService> logger,
    IotWorkerHeartbeatRegistry heartbeat) : BackgroundService
{
    public const string TelemetryKind = "mqtt-telemetry";

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var retention = TimeSpan.FromHours(Math.Clamp(options.Value.RetentionHours, 1, 720));
        var interval = TimeSpan.FromMinutes(Math.Clamp(options.Value.IntervalMinutes, 1, 1440));
        var retryInterval = TimeSpan.FromSeconds(Math.Min(60, interval.TotalSeconds));
        heartbeat.Register(
            IotWorkerHeartbeatRegistry.TelemetryRetentionKey,
            "Retensi riwayat telemetri",
            true);
        logger.LogInformation(
            "Retensi riwayat telemetri MQTT aktif: {Hours} jam, pembersihan tiap {Minutes} menit.",
            retention.TotalHours,
            interval.TotalMinutes);

        while (!stoppingToken.IsCancellationRequested)
        {
            var delay = interval;
            heartbeat.CycleStarted(IotWorkerHeartbeatRegistry.TelemetryRetentionKey);
            try
            {
                var deleted = await PruneAsync(retention, stoppingToken);
                heartbeat.CycleSucceeded(
                    IotWorkerHeartbeatRegistry.TelemetryRetentionKey,
                    deleted > 0 ? $"{deleted} baris dihapus" : "Tidak ada baris dihapus",
                    interval);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
            catch (Exception ex)
            {
                delay = retryInterval;
                logger.LogWarning(ex, "Pembersihan riwayat telemetri MQTT gagal.");
                heartbeat.CycleFailed(
                    IotWorkerHeartbeatRegistry.TelemetryRetentionKey,
                    ex.Message,
                    delay);
            }

            try
            {
                await Task.Delay(delay, stoppingToken);
            }
            catch (OperationCanceledException)
            {
                break;
            }
        }
    }

    private async Task<int> PruneAsync(TimeSpan retention, CancellationToken cancellationToken)
    {
        using var scope = scopeFactory.CreateScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var cutoff = DateTimeOffset.UtcNow - retention;
        var deleted = await db.IotDeviceReports
            .Where(x => x.Kind == TelemetryKind && x.ReceivedAt < cutoff)
            .ExecuteDeleteAsync(cancellationToken);

        if (deleted > 0)
            logger.LogInformation(
                "Menghapus {Count} riwayat telemetri MQTT lebih dari {Hours} jam.",
                deleted,
                retention.TotalHours);

        return deleted;
    }
}
