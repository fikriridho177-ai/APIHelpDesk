namespace AuthUtility.Api.Gis;

// Sync master persil + TMAT terjadwal. Sumber SQL Server hanya dibaca; kegagalan
// dicatat dan dicoba lagi pada interval berikutnya (tidak menghentikan API).
// Aktifkan lewat Gis:PersilMasterSync:Enabled (default: false — jalankan manual via API dulu).
public class PersilMasterSyncHostedService(
    IServiceScopeFactory scopes,
    IConfiguration config,
    ILogger<PersilMasterSyncHostedService> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        if (!config.GetValue("Gis:PersilMasterSync:Enabled", false))
        {
            logger.LogInformation("Sync terjadwal master persil/TMAT dinonaktifkan (Gis:PersilMasterSync:Enabled=false).");
            return;
        }
        var minutes = Math.Clamp(config.GetValue("Gis:PersilMasterSync:IntervalMinutes", 720), 30, 7 * 24 * 60);
        using var timer = new PeriodicTimer(TimeSpan.FromMinutes(minutes));
        await Task.Delay(TimeSpan.FromSeconds(30), stoppingToken);
        do
        {
            try
            {
                await using var scope = scopes.CreateAsyncScope();
                var sync = scope.ServiceProvider.GetRequiredService<PersilMasterSyncService>();
                var results = await sync.SyncAsync(null, stoppingToken);
                var tmat = await sync.SyncTmatAsync(stoppingToken);
                logger.LogInformation(
                    "Sync master persil selesai: {Ringkasan}; TMAT dibaca={Dibaca} baru={Baru} ubah={Ubah}",
                    string.Join("; ", results.Select(r => $"{r.Sumber} kode={r.KodeUnik} baru={r.Baru} ubah={r.Diperbarui} nonaktif={r.Dinonaktifkan} tanpaKoordinat={r.TanpaKoordinat}")),
                    tmat.Dibaca, tmat.Baru, tmat.Diperbarui);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested) { break; }
            catch (Exception e)
            {
                logger.LogWarning(e, "Sync master persil/TMAT gagal; akan dicoba lagi pada interval berikutnya.");
            }
        } while (await timer.WaitForNextTickAsync(stoppingToken));
    }
}
