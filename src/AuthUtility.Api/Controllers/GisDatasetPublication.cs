using System.Text.Json.Nodes;
using AuthUtility.Api.Gis;
using AuthUtility.Domain.Entities;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace AuthUtility.Api.Controllers;

public partial class GisEditController
{
    internal static JsonObject DatasetMetadata(GisLayerEdit row) =>
        JsonNode.Parse(row.Properties ?? "{}")?.AsObject() ?? new JsonObject();

    private async Task<PublishOutcome> PublishChangeAsync(GisLayerEdit row, CancellationToken ct)
    {
        if (db.Database.IsRelational() && !GisHelpDeskWriteAttribute.IsTarget(db))
            return new(false, "FAILED", "Publikasi GIS hanya boleh mengubah PostgreSQL helpdeskasd.");
        if (row.ActionType == "EDIT_FEATURE") return await PublishActiveFeatureAsync(row, ct);
        var metadata = DatasetMetadata(row);
        if (row.LayerType == "RASTER")
            return await publisher.PublishLayerAsync(row, null, metadata, ct);

        if (row.FeatureGeojson == null) return new(false, "FAILED", "Geometri impor tidak tersedia.");
        var features = row.Operation == "UPDATE"
            ? JsonNode.Parse(row.FeatureGeojson)!["features"]!.AsArray()
            : PublishedCollection(row.FeatureGeojson, row.Properties)["features"]!.AsArray();
        if (PersilLayerIds.Sumber(row.LayerId) is not string source)
            return await publisher.PublishLayerAsync(row, features, metadata, ct);

        var transaction = db.Database.CurrentTransaction;
        const string savepoint = "publish_persil_import";
        if (transaction == null) return new(false, "FAILED", "Publikasi impor persil membutuhkan transaksi HelpDesk.");
        await transaction.CreateSavepointAsync(savepoint, ct);
        try
        {
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"SELECT pg_advisory_xact_lock(hashtext({row.LayerId.ToString()}))", ct);
            foreach (var feature in features)
            {
                var properties = feature!["properties"]!.AsObject();
                var code = properties["Persil"]!.ToString();
                var region = properties["Wilayah"]!.ToString();
                var block = properties["KodeBlok"]?.ToString() ?? "";
                var division = properties["KodeDivisi"]?.ToString() ?? properties["Divisi"]?.ToString();
                var candidates = db.MstPersilGeoms.AsNoTracking().Where(x => x.Aktif && x.Sumber == source &&
                    x.KodePersil == code && x.KodeWilayah == region && x.KodeBlok == block);
                if (!string.IsNullOrWhiteSpace(division)) candidates = candidates.Where(x => x.KodeDivisi == division);
                // Row ID, when present, disambiguates multiple blocks with the same business key.
                var match = metadata["importMode"]?.ToString() == "UPSERT";
                var featureId = 0L;
                if (match && long.TryParse(properties["Id"]?.ToString(), out featureId))
                    candidates = candidates.Where(x => x.Id == featureId);
                var keys = await candidates.Select(x => x.Id).Take(2).ToListAsync(ct);
                if (keys.Count > 1 && match)
                    throw new InvalidDataException($"Persil {code} cocok dengan beberapa blok. Isi ID baris tujuan.");
                if (!match && keys.Count != 0)
                    throw new InvalidDataException($"Persil {code} sudah tersedia. Pilih mode Tambah atau perbarui.");
                if (match && featureId != 0 && keys.Count == 0)
                    throw new InvalidDataException($"ID baris persil {featureId} tidak cocok dengan {source}/{region}/{code}.");
                var outcome = await persilPublisher.ApplyAsync(source, keys.Count == 0 ? "CREATE" : "UPDATE",
                    keys.Count == 0 ? null : keys[0].ToString(), feature["geometry"]!.ToJsonString(), properties.ToJsonString(), ct);
                if (!outcome.Published) throw new InvalidDataException(outcome.Note);
            }
            await transaction.ReleaseSavepointAsync(savepoint, ct);
            return new(true, "PUBLISHED", null);
        }
        catch (Exception error) when (error is IOException or InvalidDataException or DbUpdateException or NpgsqlException)
        {
            await transaction.RollbackToSavepointAsync(savepoint, ct);
            // PersilGeomPublisher saves each feature inside this transaction. Reset tracked writes after rollback.
            foreach (var entry in db.ChangeTracker.Entries<MstPersilGeom>()) entry.State = EntityState.Detached;
            var edit = db.Entry(row);
            foreach (var property in new[] { nameof(row.Status), nameof(row.UpdatedAt), nameof(row.ReviewedAt),
                nameof(row.ReviewedByUserId), nameof(row.ReviewedByName), nameof(row.ReviewNote) })
                edit.Property(property).IsModified = true;
            return new(false, "FAILED", TrimOr(error is IOException or InvalidDataException ? error.Message : "Impor persil gagal disimpan.", 490));
        }
    }
}
