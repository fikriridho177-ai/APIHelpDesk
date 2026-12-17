using System.Security.Claims;
using System.Text.Json;
using AuthUtility.Api.Gis;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Npgsql;

namespace AuthUtility.Api.Controllers;

// CRUD + approval edit layer HelpDesk (Tahap 2). Semua state edit disimpan di
// Draf disimpan di TrnGisLayerEdit. Publikasi dilakukan setelah disetujui.
[ApiController]
[Route("api/gis/edit")]
[Authorize]
[GisHelpDeskWrite]
public partial class GisEditController(
    AppDbContext db,
    GisLayerReader gisLayers,
    GisLayerPublisher publisher,
    PersilGeomPublisher persilPublisher,
    IPermissionService permissions) : ControllerBase
{
    private const string GisMenu = "GIS_PETA";

    public record EditInput(
        string? LayerId, string? LayerName, string? Operation,
        string? TargetFeatureId, JsonElement? FeatureGeojson, JsonElement? Properties, long? TicketId);

    public record ReviewInput(string? Decision, string? Note);

    private int CurrentUserId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
    private string CurrentName => User.FindFirstValue(ClaimTypes.Name) ?? CurrentUserId.ToString();

    // Katalog vektor aktif HelpDesk dan layer persil dari master geometri.
    [HttpGet("layers")]
    public async Task<IActionResult> Layers([FromServices] ILogger<GisEditController> logger, CancellationToken ct)
    {
        if (!await CanEditAsync()) return Forbid();

        // Persil selalu tersedia sebagai target edit karena tersimpan di helpdeskasd.
        var persilLayers = PersilCatalog(await PersilCountsAsync(ct));

        if (!gisLayers.Configured)
            return Ok(new { configured = true, items = persilLayers });

        try
        {
            var gisLayersLayers = (await gisLayers.ListEditableLayersAsync(ct))
                .Select(x => (object)new { id = x.Id.ToString(), name = x.Name, geometryType = x.GeometryType, featureCount = x.FeatureCount, company = x.Company, region = x.Region, category = x.Category })
                .ToList();
            return Ok(new { configured = true, items = gisLayersLayers.Concat(persilLayers).ToList() });
        }
        catch (NpgsqlException error)
        {
            logger.LogWarning(error, "Katalog layer target HelpDesk gagal dibaca; hanya persil yang ditampilkan.");
            return Ok(new { configured = true, items = persilLayers });
        }
    }

    private static List<object> PersilCatalog(List<(string Sumber, int Count)> counts)
    {
        return new[] { "RSUP", "GHS", "RSTM" }.Select(source => (object)new
        {
            id = PersilLayerIds.LayerId(source).ToString(),
            name = $"Persil {source}",
            geometryType = "MULTIPOLYGON",
            featureCount = counts.FirstOrDefault(item => item.Sumber == source).Count,
            category = "Data Lahan",
            company = source == "RSUP" ? "RSUPPKB" : source,
            isPersil = true,
            sumber = source,
        }).ToList();
    }

    private async Task<List<(string Sumber, int Count)>> PersilCountsAsync(CancellationToken ct)
    {
        var rows = await db.MstPersilGeoms.AsNoTracking()
            .Where(x => x.Aktif)
            .GroupBy(x => x.Sumber)
            .Select(g => new { Sumber = g.Key, Count = g.Count() })
            .ToListAsync(ct);
        return rows.Select(r => (r.Sumber, r.Count)).ToList();
    }

    // Fitur satu layer HelpDesk, dipakai editor untuk memilih objek yang akan diubah/dihapus.
    [HttpGet("layers/{layerId:guid}/features")]
    public async Task<IActionResult> LayerFeatures(
        [FromServices] ILogger<GisEditController> logger, Guid layerId,
        [FromQuery] string? search, [FromQuery] int limit = 200, CancellationToken ct = default,
        [FromQuery] long? featureId = null)
    {
        if (!await CanEditAsync()) return Forbid();

        // Persil pseudo-layer: baca dari MstPersilGeom.
        var persilSumber = PersilLayerIds.Sumber(layerId);
        if (persilSumber != null)
            return await PersilFeaturesAsync(persilSumber, search, limit, ct, featureId);

        if (!gisLayers.Configured) return Ok(new { configured = false, features = Array.Empty<object>() });

        try
        {
            var collection = await gisLayers.ListFeaturesAsync(layerId, search, limit, ct);
            return collection == null
                ? NotFound(new { message = "Layer vektor HelpDesk tidak ditemukan atau tidak aktif." })
                : Ok(new { configured = true, features = collection ["features"] });
        }
        catch (Exception error) when (error is NpgsqlException or PostgresException)
        {
            logger.LogWarning(error, "Fitur layer HelpDesk gagal dibaca");
            return StatusCode(503, new { message = "Fitur layer HelpDesk sementara tidak tersedia." });
        }
    }

    private async Task<IActionResult> PersilFeaturesAsync(string sumber, string? search, int limit, CancellationToken ct, long? featureId)
    {
        limit = Math.Clamp(limit, 1, 1000);
        var query = db.MstPersilGeoms.AsNoTracking().Where(x => x.Aktif && x.Sumber == sumber);
        if (featureId.HasValue)
            query = query.Where(x => x.Id == featureId.Value);
        else if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim();
            query = query.Where(x => x.KodePersil.Contains(term)
                || x.KodeBlok.Contains(term)
                || (x.NamaPersil != null && x.NamaPersil.Contains(term)));
        }
        var rows = await query.OrderBy(x => x.KodePersil).ThenBy(x => x.BlokSeq).Take(limit).ToListAsync(ct);
        var features = rows.Select(r =>
        {
            JsonElement? geometry = null;
            JsonElement? storedProperties = null;
            if (r.GeoJson is { } gj && gj.ValueKind == JsonValueKind.Object
                && gj.TryGetProperty("geometry", out var g))
            {
                geometry = g;
            }
            if (r.GeoJson is { ValueKind: JsonValueKind.Object } feature &&
                feature.TryGetProperty("properties", out var attributes) && attributes.ValueKind == JsonValueKind.Object)
                storedProperties = attributes;
            return (object)new
            {
                // Id baris, bukan KodePersil: satu kode bisa punya beberapa blok.
                type = "Feature",
                id = r.Id.ToString(),
                geometry,
                properties = new
                {
                    id = r.Id,
                    label = PersilFeatureLabel(r),
                    kodePersil = r.KodePersil,
                    sumber = r.Sumber,
                    namaPersil = r.NamaPersil,
                    komoditas = r.Komoditas,
                    kodeWilayah = r.KodeWilayah,
                    persilId = TryString(storedProperties, "PersilId"),
                    persilSource = TryString(storedProperties, "PersilSource"),
                    kodeAfdeling = r.KodeAfdeling,
                    kodeDivisi = r.KodeDivisi,
                    kodeBlok = r.KodeBlok,
                    blokSeq = r.BlokSeq,
                    perluDiperbaiki = r.PerluDiperbaiki,
                    luasHa = r.LuasHa,
                    statusLahan = r.StatusLahan,
                },
            };
        }).ToList();
        return Ok(new { configured = true, features });
    }

    // Label pilihan fitur: kode saja tidak cukup untuk membedakan beberapa blok dengan kode sama.
    private static string PersilFeatureLabel(MstPersilGeom r)
    {
        var bagian = new List<string>();
        if (!string.IsNullOrWhiteSpace(r.KodeWilayah)) bagian.Add(r.KodeWilayah.Trim());
        if (!string.IsNullOrWhiteSpace(r.KodeDivisi)) bagian.Add(r.KodeDivisi.Trim());
        if (!string.IsNullOrWhiteSpace(r.KodeAfdeling)) bagian.Add(r.KodeAfdeling.Trim());
        if (!string.IsNullOrWhiteSpace(r.KodeBlok)) bagian.Add($"blok {r.KodeBlok.Trim()}");
        var akhir = bagian.Count > 0 ? $" · {string.Join("/", bagian)}" : "";
        return $"{r.KodePersil}{akhir} · baris {r.Id}{(r.PerluDiperbaiki ? " (perlu perbaikan)" : "")}";
    }

    [HttpGet]
    public async Task<IActionResult> List(
        [FromQuery] string? status, [FromQuery] Guid? layerId, [FromQuery] long? ticketId,
        [FromQuery] bool mine = false, CancellationToken ct = default, [FromQuery] bool approvalQueue = false)
    {
        if (!await CanEditAsync()) return Forbid();

        var query = db.GisLayerEdits.AsNoTracking();
        // Cakupan baca: pemeriksa tim GIS melihat semua; pengguna lain hanya entri miliknya.
        // Antrean pemeriksaan dan riwayat orang lain tidak dibuka untuk pemilik izin Read saja.
        var canReview = await CanReviewAsync();
        if (approvalQueue && !canReview) return Forbid();
        if (mine || !canReview)
            query = query.Where(x => x.CreatedByUserId == CurrentUserId);

        if (approvalQueue)
            query = query.Where(x => x.Status == GisEditStatus.MenungguPeriksa ||
                (x.Status == GisEditStatus.Dipublikasikan && x.PublishState != "PUBLISHED"));
        if (!string.IsNullOrWhiteSpace(status)) query = query.Where(x => x.Status == status.Trim().ToUpperInvariant());
        if (layerId.HasValue) query = query.Where(x => x.LayerId == layerId.Value);
        if (ticketId.HasValue) query = query.Where(x => x.TicketId == ticketId.Value);

        var items = await query.OrderByDescending(x => x.Id)
            .Take(200)
            .Select(x => new
            {
                x.Id, x.TicketId, x.BatchId, x.LayerId, x.LayerName, x.Operation, x.TargetFeatureId, x.ActionType, x.LayerType,
                x.Status, x.PublishState, x.PublishNote, x.ReviewNote,
                submittedByName = x.SubmittedByName, x.SubmittedAt,
                reviewedByName = x.ReviewedByName, x.ReviewedAt,
                x.CreatedByUserId, x.CreatedByName, x.CreatedAt, x.UpdatedAt,
            })
            .ToListAsync(ct);

        // TargetFeatureId edit persil adalah nomor baris MstPersilGeom. Antrean pemeriksaan tetap
        // perlu kode agar reviewer tahu persil mana yang dimaksud.
        var barisTerpakai = items
            .Where(x => PersilLayerIds.Sumber(x.LayerId) != null && long.TryParse(x.TargetFeatureId, out _))
            .Select(x => long.Parse(x.TargetFeatureId!))
            .Distinct()
            .ToList();
        Dictionary<long, string> labelBaris;
        if (barisTerpakai.Count == 0) labelBaris = [];
        else
        {
            var persilRows = await db.MstPersilGeoms.AsNoTracking()
                .Where(x => barisTerpakai.Contains(x.Id)).ToListAsync(ct);
            labelBaris = persilRows.ToDictionary(x => (long)x.Id, PersilFeatureLabel);
        }
        var targetLabels = new Dictionary<long, string>();
        foreach (var item in items)
        {
            if (PersilLayerIds.Sumber(item.LayerId) == null) continue;
            if (!long.TryParse(item.TargetFeatureId, out var barisId)) continue;
            if (labelBaris.TryGetValue(barisId, out var label)) targetLabels[item.Id] = label;
        }
        var unlabelled = items.Where(x => (approvalQueue || x.BatchId.HasValue) && !targetLabels.ContainsKey(x.Id)).Select(x => x.Id).ToArray();
        if (unlabelled.Length > 0)
        {
            var attributes = await query.Where(x => unlabelled.Contains(x.Id))
                .Select(x => new { x.Id, x.Properties }).ToListAsync(ct);
            foreach (var row in attributes)
            {
                if (ParseOrText(row.Properties) is not JsonElement { ValueKind: JsonValueKind.Object } metadata) continue;
                var label = string.Join(" · ", new[] { TryString(metadata, "nama"), TryString(metadata, "Persil") ?? TryString(metadata, "parcel") }
                    .Where(value => !string.IsNullOrWhiteSpace(value)));
                if (label.Length > 0) targetLabels[row.Id] = label;
            }
        }
        var batches = items.Where(x => x.BatchId.HasValue).Select(x => x.BatchId!.Value).Distinct().ToArray();
        var batchStatuses = batches.Length == 0 ? [] : await db.GisLayerEdits.AsNoTracking()
            .Where(x => x.BatchId.HasValue && batches.Contains(x.BatchId.Value))
            .GroupBy(x => new { x.BatchId, x.Status, x.PublishState })
            .Select(g => new BatchStatus(g.Key.BatchId!.Value, g.Key.Status, g.Key.PublishState, g.Count())).ToListAsync(ct);
        return Ok(new { items, targetLabels, batchStatuses });
    }

    [HttpGet("{id:long}")]
    public async Task<IActionResult> Detail(long id, CancellationToken ct)
    {
        if (!await CanEditAsync()) return Forbid();
        var row = await db.GisLayerEdits.AsNoTracking().Where(x => x.Id == id)
            .Select(x => new
            {
                x.Id, x.TicketId, x.BatchId, x.LayerId, x.LayerName, x.Operation, x.TargetFeatureId, x.ActionType, x.LayerType,
                x.FeatureGeojson, x.Properties, x.Status, x.PublishState, x.PublishNote, x.ReviewNote,
                x.SubmittedByName, x.SubmittedAt, x.ReviewedByName, x.ReviewedAt,
                x.CreatedByUserId, x.CreatedByName, x.CreatedAt, x.UpdatedAt,
            })
            .FirstOrDefaultAsync(ct);
        if (row == null) return NotFound();
        if (row.CreatedByUserId != CurrentUserId && !await CanReviewAsync())
            return Forbid();

        return Ok(new
        {
            id = row.Id, row.TicketId, row.BatchId, layerId = row.LayerId.ToString(), row.LayerName, row.Operation,
            row.TargetFeatureId,
            row.ActionType, row.LayerType,
            featureGeojson = ParseOrText(row.FeatureGeojson), properties = ParseOrText(row.Properties),
            row.Status, row.PublishState, row.PublishNote, row.ReviewNote,
            row.SubmittedByName, row.SubmittedAt, row.ReviewedByName, row.ReviewedAt,
            row.CreatedByUserId, row.CreatedByName, row.CreatedAt, row.UpdatedAt,
        });
    }

    // Buat draft baru. Boleh tanpa tiket; tiket GIS wajib link saat submit.
    [HttpPost]
    public async Task<IActionResult> Create([FromBody] EditInput input, CancellationToken ct)
    {
        if (!await CanCreateAsync()) return Forbid();
        if (!Guid.TryParse(input.LayerId, out var layerId)) return BadRequest(new { message = "layerId wajib (uuid layer HelpDesk)." });

        var operation = (input.Operation ?? "").Trim().ToUpperInvariant();
        if (operation is not ("CREATE" or "UPDATE" or "DELETE"))
            return BadRequest(new { message = "operation harus CREATE, UPDATE, atau DELETE." });

        var geojson = GeojsonText(input.FeatureGeojson);
        if (operation != "DELETE" && geojson == null)
            return BadRequest(new { message = "featureGeojson wajib untuk CREATE/UPDATE." });
        if (operation != "CREATE" && string.IsNullOrWhiteSpace(input.TargetFeatureId))
            return BadRequest(new { message = "targetFeatureId wajib untuk UPDATE/DELETE." });

        var now = DateTime.UtcNow;
        var row = new GisLayerEdit
        {
            LayerId = layerId,
            LayerName = TrimOr(input.LayerName, 200) ?? "Layer",
            Operation = operation,
            TargetFeatureId = TrimOr(input.TargetFeatureId, 100),
            FeatureGeojson = geojson,
            Properties = input.Properties is { } p ? p.GetRawText() : null,
            Status = GisEditStatus.Draf,
            TicketId = input.TicketId,
            CreatedByUserId = CurrentUserId,
            CreatedByName = CurrentName,
            CreatedAt = now,
        };
        if (row.TicketId.HasValue && !await TicketIsGisAsync(row.TicketId.Value, ct))
            return BadRequest(new { message = "Tiket terkait bukan tiket layanan GIS." });

        if (PrepareFeatureDraft(row) is string issue) return BadRequest(new { message = issue });
        db.GisLayerEdits.Add(row);
        await db.SaveChangesAsync(ct);
        return Ok(new { id = row.Id });
    }

    // Edit draft / draft yang perlu perbaikan. Setelah submit atau publish tidak bisa diubah.
    [HttpPut("{id:long}")]
    public async Task<IActionResult> Update(long id, [FromBody] EditInput input, CancellationToken ct)
    {
        if (!await CanModifyAsync()) return Forbid();
        var row = await db.GisLayerEdits.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (row == null) return NotFound();
        if (!IsOwner(row) && !await permissions.IsSuperAdminAsync(User)) return Forbid();
        if (!GisEditStatus.IsDraftable(row.Status))
            return BadRequest(new { message = $"Edit berstatus {row.Status} tidak bisa diubah." });
        if (row.ActionType != "EDIT_FEATURE")
            return BadRequest(new { message = "Gunakan formulir layer untuk mengubah draf ini." });

        if (!string.IsNullOrWhiteSpace(input.Operation))
        {
            var operation = input.Operation.Trim().ToUpperInvariant();
            if (operation is not ("CREATE" or "UPDATE" or "DELETE"))
                return BadRequest(new { message = "operation harus CREATE, UPDATE, atau DELETE." });
            row.Operation = operation;
        }
        if (input.FeatureGeojson is { } geo)
        {
            var text = GeojsonText(geo) ?? geo.GetRawText();
            row.FeatureGeojson = text;
        }
        if (input.Properties is { } props) row.Properties = props.GetRawText();
        if (input.TargetFeatureId != null) row.TargetFeatureId = TrimOr(input.TargetFeatureId, 100);
        if (input.LayerName != null) row.LayerName = TrimOr(input.LayerName, 200) ?? row.LayerName;
        if (input.TicketId.HasValue)
        {
            if (!await TicketIsGisAsync(input.TicketId.Value, ct))
                return BadRequest(new { message = "Tiket terkait bukan tiket layanan GIS." });
            row.TicketId = input.TicketId;
        }

        if (row.Operation != "CREATE" && string.IsNullOrWhiteSpace(row.TargetFeatureId))
            return BadRequest(new { message = "targetFeatureId wajib untuk UPDATE/DELETE." });
        if (row.Operation != "DELETE" && string.IsNullOrWhiteSpace(row.FeatureGeojson))
            return BadRequest(new { message = "featureGeojson wajib untuk CREATE/UPDATE." });

        if (PrepareFeatureDraft(row) is string issue) return BadRequest(new { message = issue });
        row.UpdatedAt = DateTime.UtcNow;
        await db.SaveChangesAsync(ct);
        return Ok(new { id = row.Id });
    }

    // DRAF/PERLU_PERBAIKAN -> MENUNGGU_PERIKSA. Wajib terhubung tiket layanan GIS.
    [HttpPost("{id:long}/submit")]
    public async Task<IActionResult> Submit(long id, [FromQuery] long? ticketId, CancellationToken ct)
    {
        if (!await CanModifyAsync()) return Forbid();
        await using var transaction = db.Database.IsRelational() ? await db.Database.BeginTransactionAsync(ct) : null;
        var row = await ReadEditForPublicationAsync(id, ct);
        if (row == null) return NotFound();
        if (!IsOwner(row) && !await permissions.IsSuperAdminAsync(User)) return Forbid();
        if (!GisEditStatus.IsDraftable(row.Status))
            return BadRequest(new { message = $"Hanya draft yang bisa disubmit (status: {row.Status})." });

        var link = ticketId ?? row.TicketId;
        if (!link.HasValue) return BadRequest(new { message = "Submit wajib menyertakan tiket layanan GIS." });
        if (!await TicketIsGisAsync(link.Value, ct))
            return BadRequest(new { message = "Tiket terkait bukan tiket layanan GIS." });

        var now = DateTime.UtcNow;
        var eventKind = row.SubmittedAt.HasValue ? "RESUBMITTED" : "SUBMITTED";
        MarkSubmitted(row, link.Value, now);
        AppendGisEvent(row, eventKind, now);
        await db.SaveChangesAsync(ct);
        if (transaction != null) await transaction.CommitAsync(ct);
        return Ok(new { id = row.Id, status = row.Status });
    }

    // Approve menerbitkan perubahan ke penyimpanan aktif HelpDesk.
    [HttpPost("{id:long}/review")]
    public async Task<IActionResult> Review(long id, [FromBody] ReviewInput input, CancellationToken ct)
    {
        if (!await CanReviewAsync()) return Forbid();
        await using var transaction = db.Database.IsRelational() ? await db.Database.BeginTransactionAsync(ct) : null;
        var row = await ReadEditForPublicationAsync(id, ct);
        if (row == null) return NotFound();
        if (row.Status != GisEditStatus.MenungguPeriksa)
            return BadRequest(new { message = $"Hanya antrean MENUNGGU_PERIKSA yang bisa direview (status: {row.Status})." });

        var decision = (input.Decision ?? "").Trim().ToUpperInvariant();
        var now = DateTime.UtcNow;
        row.ReviewedByUserId = CurrentUserId;
        row.ReviewedByName = CurrentName;
        row.ReviewedAt = now;
        row.ReviewNote = TrimOr(input.Note, 1000);
        row.UpdatedAt = now;

        if (decision is "REJECT" or "REVISE")
        {
            row.Status = GisEditStatus.PerluPerbaikan;
            AppendGisEvent(row, decision == "REJECT" ? "REJECTED" : "REVISION_REQUIRED", now);
            await db.SaveChangesAsync(ct);
            if (transaction != null) await transaction.CommitAsync(ct);
            return Ok(new { id = row.Id, status = row.Status, publishState = row.PublishState });
        }
        if (decision != "APPROVE")
            return BadRequest(new { message = "decision harus APPROVE, REJECT, atau REVISE." });

        var outcome = await PublishChangeAsync(row, ct);
        row.Status = GisEditStatus.Dipublikasikan;
        AppendGisEvent(row, "APPROVED", now);
        row.PublishState = outcome.State;
        row.PublishNote = outcome.State == "PUBLISHED" ? null : outcome.Note;
        if (outcome.Published && outcome.Note != null) row.TargetFeatureId = outcome.Note;
        AppendGisEvent(row, outcome.Published ? "PUBLISHED" : "PUBLISH_FAILED", now);
        await db.SaveChangesAsync(ct);
        if (transaction != null) await transaction.CommitAsync(ct);
        return Ok(new { id = row.Id, status = row.Status, publishState = row.PublishState, publishNote = row.PublishNote });
    }

    // Ulangi publikasi untuk edit yang sudah disetujui.
    [HttpPost("{id:long}/publish")]
    public async Task<IActionResult> Publish(long id, CancellationToken ct)
    {
        if (!await CanReviewAsync()) return Forbid();
        await using var transaction = db.Database.IsRelational() ? await db.Database.BeginTransactionAsync(ct) : null;
        var row = await ReadEditForPublicationAsync(id, ct);
        if (row == null) return NotFound();
        if (row.Status != GisEditStatus.Dipublikasikan || row.PublishState == "PUBLISHED")
            return BadRequest(new { message = "Hanya edit yang disetujui dan belum berhasil terbit yang dapat dipublikasikan ulang." });

        var outcome = await PublishChangeAsync(row, ct);
        row.PublishState = outcome.State;
        row.PublishNote = outcome.State == "PUBLISHED" ? null : outcome.Note;
        if (outcome.Published && outcome.Note != null) row.TargetFeatureId = outcome.Note;
        row.UpdatedAt = DateTime.UtcNow;
        AppendGisEvent(row, outcome.Published ? "PUBLISHED" : "PUBLISH_FAILED", row.UpdatedAt.Value);
        await db.SaveChangesAsync(ct);
        if (transaction != null) await transaction.CommitAsync(ct);
        return Ok(new { id = row.Id, publishState = row.PublishState, publishNote = row.PublishNote });
    }

    private async Task<GisLayerEdit?> ReadEditForPublicationAsync(long id, CancellationToken ct)
    {
        if (!db.Database.IsRelational())
            return await db.GisLayerEdits.FirstOrDefaultAsync(x => x.Id == id, ct);

        var rows = await db.GisLayerEdits.FromSqlInterpolated(
            $"""SELECT * FROM "TrnGisLayerEdit" WHERE "Id" = {id} FOR UPDATE""").ToListAsync(ct);
        return rows.SingleOrDefault();
    }

    [HttpDelete("{id:long}")]
    public async Task<IActionResult> Delete(long id, CancellationToken ct)
    {
        if (!await CanModifyAsync()) return Forbid();
        var row = await db.GisLayerEdits.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (row == null) return NotFound();

        var reviewer = await CanReviewAsync();
        if (row.ActionType != "EDIT_FEATURE" && row.Status == GisEditStatus.Dipublikasikan)
            return BadRequest(new { message = "Layer yang sudah terbit tidak dapat dihapus dari daftar draf." });
        if (!reviewer)
        {
            if (!IsOwner(row)) return Forbid();
            if (!GisEditStatus.IsDraftable(row.Status))
                return BadRequest(new { message = "Edit yang sudah disubmit hanya bisa dibatalkan tim GIS." });
        }

        db.GisLayerEdits.Remove(row);
        await db.SaveChangesAsync(ct);
        return Ok(new { deleted = row.Id });
    }

    /* ================= helpers ================= */

    private bool IsOwner(GisLayerEdit row) => row.CreatedByUserId == CurrentUserId;

    // Baca peta/katalog layer dan detail milik sendiri = Read pada GIS_PETA.
    private Task<bool> CanEditAsync() => permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Read);

    // Membuat draft baru butuh izin Create; tanpa itu Read hanya untuk melihat.
    private async Task<bool> CanCreateAsync() =>
        await permissions.IsSuperAdminAsync(User)
        || await permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Create);

    // Mengubah/menghapus draft milik sendiri butuh Create atau Update.
    private async Task<bool> CanModifyAsync() =>
        await permissions.IsSuperAdminAsync(User)
        || await permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Create)
        || await permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Update);

    // Akses reviewer = tim GIS: izin pemeriksa (Update/Approve) atau super admin.
    private async Task<bool> CanReviewAsync() =>
        await permissions.IsSuperAdminAsync(User)
        || await permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Update)
        || await permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Approve);

    // Tiket harus pengajuan layanan GIS (menu divisi LYN_GIS) dan belum tertutup.
    private async Task<bool> TicketIsGisAsync(long ticketId, CancellationToken ct)
    {
        var ticket = await db.LynRequests.AsNoTracking()
            .Where(r => r.Id == ticketId && !LynStatus.Closed.Contains(r.Status))
            .Select(r => new { r.MenuId, JenisDivisionId = r.Jenis == null ? (int?)null : r.Jenis.DivisionMenuId })
            .FirstOrDefaultAsync(ct);
        if (ticket == null) return false;
        var menus = await db.Menus.AsNoTracking()
            .Select(m => new { m.Id, m.Code, m.ParentId })
            .ToDictionaryAsync(m => m.Id, ct);
        if (ticket.JenisDivisionId is int divisionId &&
            menus.TryGetValue(divisionId, out var division) &&
            division.Code.Equals("LYN_GIS", StringComparison.OrdinalIgnoreCase)) return true;

        var seen = new HashSet<int>();
        for (int? id = ticket.MenuId; id is int key && seen.Add(key) && menus.TryGetValue(key, out var menu); id = menu.ParentId)
            if (menu.Code.Equals("LYN_GIS", StringComparison.OrdinalIgnoreCase) ||
                menu.Code.StartsWith("LYN_GIS_", StringComparison.OrdinalIgnoreCase)) return true;
        return false;
    }

    private static object? ParseOrText(string? json)
    {
        if (string.IsNullOrWhiteSpace(json)) return null;
        try
        {
            using var doc = JsonDocument.Parse(json);
            return doc.RootElement.Clone();
        }
        catch (JsonException) { return json; }
    }

    private static string? PrepareFeatureDraft(GisLayerEdit row)
    {
        if (row.Operation == "DELETE" || row.FeatureGeojson == null) return null;

        try
        {
            using var doc = JsonDocument.Parse(row.FeatureGeojson);
            var geometry = doc.RootElement;
            var type = geometry.GetProperty("type").GetString()?.Replace("Multi", "", StringComparison.Ordinal);
            if (type is not ("Point" or "LineString" or "Polygon")) return null;

            var props = row.Properties == null ? new System.Text.Json.Nodes.JsonObject()
                : System.Text.Json.Nodes.JsonNode.Parse(row.Properties) as System.Text.Json.Nodes.JsonObject;
            if (props == null) return "Atribut harus berupa objek JSON.";

            if (PersilLayerIds.Sumber(row.LayerId) is string company && props["Company"] is { } selected &&
                !string.Equals(selected.ToString(), company == "RSUP" ? "RSUPPKB" : company, StringComparison.OrdinalIgnoreCase))
                return "Company persil harus mengikuti layer asal.";

            var metrics = GisLayerGeometry.Analyze(geometry, type);
            SetCalculatedProperty(props, "LuasHa", metrics.AreaHa);
            SetCalculatedProperty(props, "PanjangM", metrics.LineLengthMeters);
            SetCalculatedProperty(props, "KelilingM", metrics.PerimeterMeters);
            SetCalculatedProperty(props, "Bujur", (metrics.Extent[0] + metrics.Extent[2]) / 2);
            SetCalculatedProperty(props, "Lintang", (metrics.Extent[1] + metrics.Extent[3]) / 2);
            foreach (var field in new[] { "Company", "KodeWilayah", "Wilayah", "Persil", "PersilId", "PersilSource" })
                if (props.ContainsKey(field))
                    foreach (var alias in props.Select(item => item.Key).Where(key => key != field &&
                        key.Equals(field, StringComparison.OrdinalIgnoreCase)).ToArray())
                        props.Remove(alias);
            row.Properties = props.ToJsonString();
            return null;
        }
        catch (Exception e) when (e is JsonException or InvalidDataException or InvalidOperationException or KeyNotFoundException or ArgumentException)
        {
            return "Geometri atau atribut tidak valid. " + TrimOr(e.Message, 300);
        }
    }

    private static void SetCalculatedProperty(System.Text.Json.Nodes.JsonObject props, string name, double? value)
    {
        foreach (var key in props.Select(item => item.Key).Where(key => key.Equals(name, StringComparison.OrdinalIgnoreCase)).ToArray())
            props.Remove(key);
        props[name] = value;
    }

    // Validasi GeoJSON: harus objek Polygon/Point/dsb dengan tipe+coordinates.
    private static string? GeojsonText(JsonElement? element)
    {
        if (element is not { } el || el.ValueKind != JsonValueKind.Object) return null;
        if (!el.TryGetProperty("type", out var type) || type.ValueKind != JsonValueKind.String) return null;
        var typeName = type.GetString();
        if (typeName is not ("Point" or "MultiPoint" or "LineString" or "MultiLineString" or "Polygon" or "MultiPolygon" or "GeometryCollection"))
            return null;
        if (typeName != "GeometryCollection" && !el.TryGetProperty("coordinates", out _)) return null;
        return el.GetRawText();
    }

    private static string? TrimOr(string? value, int max)
    {
        var s = value?.Trim();
        if (string.IsNullOrEmpty(s)) return null;
        return s.Length <= max ? s : s[..max];
    }
}
