using System.Text.Json;
using AuthUtility.Api.Gis;
using AuthUtility.Domain.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

public partial class GisEditController
{
    public sealed record BatchPoint(double Longitude, double Latitude, JsonElement Properties);
    public sealed record PointBatchInput(Guid LayerId, List<BatchPoint>? Points);
    public sealed record BatchStatus(Guid BatchId, string Status, string PublishState, int Count);

    [HttpPost("point-batches")]
    public async Task<IActionResult> CreatePointBatch(PointBatchInput input, CancellationToken ct)
    {
        if (!await CanCreateAsync()) return Forbid();
        if (input.Points == null || input.Points.Count is < 2 or > 100 || input.LayerId == Guid.Empty)
            return BadRequest(new { message = "Pilih layer titik dan isi 2–100 titik." });
        if (PersilLayerIds.Sumber(input.LayerId) != null)
            return BadRequest(new { message = "Titik harus disimpan pada layer Point, bukan batas persil." });

        GisLayerReader.EditableLayer? layer = null;
        if (gisLayers.Configured)
        {
            try
            {
                layer = (await gisLayers.ListEditableLayersAsync(ct)).FirstOrDefault(x =>
                    x.Id == input.LayerId && x.GeometryType.Equals("Point", StringComparison.OrdinalIgnoreCase));
            }
            catch (Npgsql.NpgsqlException) { return StatusCode(503, new { message = "Katalog layer belum tersedia." }); }
        }
        if (layer == null) return BadRequest(new { message = "Layer Point aktif tidak ditemukan." });

        var batchId = Guid.NewGuid();
        var rows = new List<GisLayerEdit>(input.Points.Count);
        (string Company, string Region, string PersilId, string Source)? scope = null;
        foreach (var point in input.Points)
        {
            if (point.Properties.ValueKind != JsonValueKind.Object)
                return BadRequest(new { message = "Atribut setiap titik harus berupa objek JSON." });
            var company = TryString(point.Properties, "Company");
            var region = TryString(point.Properties, "Wilayah");
            var persil = TryString(point.Properties, "PersilId");
            var source = TryString(point.Properties, "PersilSource");
            if (company is not ("RSUPPKB" or "GHS" or "RSTM") || string.IsNullOrWhiteSpace(region) ||
                string.IsNullOrWhiteSpace(persil) || string.IsNullOrWhiteSpace(TryString(point.Properties, "Persil")))
                return BadRequest(new { message = "Pilih Company, wilayah, dan persil MyPAD." });
            if (layer.Company != null && layer.Company != company || layer.Region != null && layer.Region != region)
                return BadRequest(new { message = "Company dan wilayah harus mengikuti layer tujuan." });
            var prefix = company == "RSUPPKB" ? "RSUP" : company;
            if (source != $"{prefix}_KELAPA" && source != $"{prefix}_NANAS")
                return BadRequest(new { message = "Sumber persil harus sesuai dengan Company." });
            var selected = (company, region, persil, source);
            if (scope.HasValue && scope.Value != selected)
                return BadRequest(new { message = "Semua titik dalam satu pengajuan harus memakai persil yang sama." });
            scope = selected;
            var row = new GisLayerEdit
            {
                BatchId = batchId,
                LayerId = input.LayerId,
                LayerName = layer.Name,
                CreatedByUserId = CurrentUserId,
                CreatedByName = CurrentName,
                FeatureGeojson = JsonSerializer.Serialize(new { type = "Point", coordinates = new[] { point.Longitude, point.Latitude } }),
                Properties = point.Properties.GetRawText(),
            };
            if (PrepareFeatureDraft(row) is { } error) return BadRequest(new { message = error });
            rows.Add(row);
        }

        db.GisLayerEdits.AddRange(rows);
        await db.SaveChangesAsync(ct);
        return Ok(new { batchId, count = rows.Count });
    }

    [HttpPost("point-batches/{batchId:guid}/submit")]
    public async Task<IActionResult> SubmitPointBatch(Guid batchId, [FromQuery] long ticketId, CancellationToken ct)
    {
        if (!await CanModifyAsync()) return Forbid();
        if (!await TicketIsGisAsync(ticketId, ct))
            return BadRequest(new { message = "Pilih tiket layanan GIS yang aktif." });

        await using var transaction = db.Database.IsRelational() ? await db.Database.BeginTransactionAsync(ct) : null;
        var rows = db.Database.IsRelational()
            ? await db.GisLayerEdits.FromSqlInterpolated($"""
                SELECT * FROM "TrnGisLayerEdit"
                WHERE "BatchId" = {batchId} AND "CreatedByUserId" = {CurrentUserId}
                ORDER BY "Id" FOR UPDATE
                """).ToListAsync(ct)
            : await db.GisLayerEdits.Where(x => x.BatchId == batchId && x.CreatedByUserId == CurrentUserId).OrderBy(x => x.Id).ToListAsync(ct);
        var drafts = rows.Where(row => GisEditStatus.IsDraftable(row.Status)).ToList();
        if (drafts.Count == 0) return BadRequest(new { message = "Tidak ada draf atau revisi milik Anda pada pengajuan ini." });

        var now = DateTime.UtcNow;
        foreach (var group in drafts.GroupBy(row => row.SubmittedAt.HasValue ? "RESUBMITTED" : "SUBMITTED"))
        {
            foreach (var row in group) MarkSubmitted(row, ticketId, now);
            AppendGisEvent(group.First(), group.Key, now, $"{group.Count()} titik · {group.First().LayerName}");
        }
        await db.SaveChangesAsync(ct);
        if (transaction != null) await transaction.CommitAsync(ct);
        return Ok(new { batchId, submitted = drafts.Count });
    }

    private void MarkSubmitted(GisLayerEdit row, long ticketId, DateTime now)
    {
        row.TicketId = ticketId;
        row.Status = GisEditStatus.MenungguPeriksa;
        row.SubmittedByUserId = CurrentUserId;
        row.SubmittedByName = CurrentName;
        row.SubmittedAt = now;
        row.UpdatedAt = now;
    }

    private void AppendGisEvent(GisLayerEdit row, string kind, DateTime now, string? title = null)
    {
        if (row.TicketId is not long ticketId) return;

        var metadata = ParseOrText(row.Properties) as JsonElement?;
        var company = PersilLayerIds.Sumber(row.LayerId) ??
            (metadata is { ValueKind: JsonValueKind.Object } ? TryString(metadata, "Company") ?? TryString(metadata, "company") : null);
        db.LynRequestLogs.Add(new LynRequestLog
        {
            RequestId = ticketId,
            UserId = CurrentUserId,
            GisEditId = row.Id,
            GisCompany = company?.Trim().ToUpperInvariant() switch { "RSUP" => "RSUPPKB", var value => value },
            Action = "GIS_" + kind,
            ToStatus = row.Status,
            Note = title ?? row.LayerName,
            CreatedAt = now,
        });
    }
}
