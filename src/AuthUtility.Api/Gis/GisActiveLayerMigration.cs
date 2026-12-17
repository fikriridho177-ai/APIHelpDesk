using AuthUtility.Api.Controllers;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Gis;

internal static class GisActiveLayerMigration
{
    public static async Task RunAsync(IServiceProvider services, CancellationToken ct)
    {
        await using var scope = services.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var publisher = scope.ServiceProvider.GetRequiredService<GisLayerPublisher>();
        var logger = scope.ServiceProvider.GetRequiredService<ILoggerFactory>().CreateLogger(nameof(GisActiveLayerMigration));
        if (!GisHelpDeskWriteAttribute.IsTarget(db))
            throw new InvalidOperationException("Migrasi hanya boleh dijalankan pada database PostgreSQL helpdeskasd.");

        await using var transaction = await db.Database.BeginTransactionAsync(ct);
        var legacy = db.GisLayerEdits.AsNoTracking().Where(row => row.ActionType != "EDIT_FEATURE" &&
            row.Operation == "CREATE" && row.Status == GisEditStatus.Dipublikasikan && row.PublishState == "PUBLISHED");
        var ids = await legacy.OrderBy(row => row.Id).Select(row => row.Id).ToListAsync(ct);
        foreach (var id in ids)
        {
            var row = await legacy.SingleAsync(edit => edit.Id == id, ct);
            var metadata = GisEditController.DatasetMetadata(row);
            var features = row.LayerType == "RASTER" ? null :
                GisEditController.PublishedCollection(row.FeatureGeojson ??
                    throw new InvalidDataException($"Layer vektor #{id} tidak memiliki geometri."), row.Properties)["features"]!.AsArray();
            var outcome = await publisher.PublishLayerAsync(row, features, metadata, ct, legacy: true);
            if (!outcome.Published)
                throw new InvalidOperationException($"Migrasi layer #{id} ({row.LayerId}) gagal: {outcome.Note}");
            logger.LogInformation("Layer {LayerId} diverifikasi. Jumlah objek dalam riwayat lama: {FeatureCount}", row.LayerId, features?.Count);
        }
        await transaction.CommitAsync(ct);
        logger.LogInformation("Migrasi GIS HelpDesk selesai. Total layer diperiksa: {Count}", ids.Count);
    }
}
