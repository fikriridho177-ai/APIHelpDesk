using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Wad;

// Logika work order WAD: transisi status, lingkup baca/tulis per peran, riwayat
// append-only, idempotensi submit, dan optimistic lock lewat RowVersion.
// Semua keputusan keamanan ada di sini supaya controller tetap tipis.
public static class WadWorkOrderService
{
    public const int DefaultPageSize = 20;
    public const int MaxPageSize = 50;

    // Antrean dashboard cukup lima pekerjaan teratas; sisanya lewat halaman daftar.
    private const int PriorityListLimit = 5;
    private const int MapPointLimit = 200;

    // Tanggal operasional lokal (WIB) dipakai supaya angka "terlambat" tidak
    // berubah saat tengah malam UTC atau karena zona waktu browser.
    public static DateOnly OperationalDate() => DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7));

    /* =========================================================
       BACA
    ========================================================= */

    public static async Task<WadWorkOrderOutcome> ListAsync(
        AppDbContext db, WadWorkOrderActor actor, WadWorkOrderQuery? query, CancellationToken ct)
    {
        query ??= new WadWorkOrderQuery();

        if (query.Status is not null && !WadWorkOrderRules.IsValidStatus(query.Status))
            return WadWorkOrderOutcome.BadRequest("Status pekerjaan tidak dikenal.");
        if (query.Priority is not null && !WadWorkOrderRules.IsValidPriority(query.Priority))
            return WadWorkOrderOutcome.BadRequest("Prioritas pekerjaan tidak dikenal.");
        if (query.WorkType is not null && !WadWorkOrderRules.IsValidType(query.WorkType))
            return WadWorkOrderOutcome.BadRequest("Jenis pekerjaan tidak dikenal.");

        var page = Math.Max(1, query.Page ?? 1);
        var pageSize = Math.Clamp(query.PageSize ?? DefaultPageSize, 1, MaxPageSize);
        var q = ApplyFilters(Scoped(db, actor), query, actor);

        var total = await q.CountAsync(ct);
        var orders = await q
            .OrderByDescending(x => x.Priority == WadWorkOrderPriority.Critical
                ? 4
                : x.Priority == WadWorkOrderPriority.High
                    ? 3
                    : x.Priority == WadWorkOrderPriority.Normal
                        ? 2
                        : x.Priority == WadWorkOrderPriority.Low ? 1 : 0)
            .ThenBy(x => x.DueDate == null)
            .ThenBy(x => x.DueDate)
            .ThenByDescending(x => x.Id)
            .Skip((page - 1) * pageSize)
            .Take(pageSize)
            .ToListAsync(ct);

        var items = await ProjectAsync(db, orders, ct);
        return WadWorkOrderOutcome.Ok(new WadWorkOrderListDto(
            total, page, pageSize, OperationalDate(), items));
    }

    public static async Task<WadWorkOrderOutcome> DashboardAsync(
        AppDbContext db, WadWorkOrderActor actor, CancellationToken ct)
    {
        var today = OperationalDate();
        var orders = await Scoped(db, actor)
            .Where(x => x.Status != WadWorkOrderStatus.Done && x.Status != WadWorkOrderStatus.Cancelled)
            .ToListAsync(ct);

        var dueToday = orders.Where(x => x.DueDate == today).ToList();
        var priority = orders
            .OrderByDescending(x => WadWorkOrderRules.PriorityRank(x.Priority))
            .ThenBy(x => x.DueDate == null)
            .ThenBy(x => x.DueDate)
            .ThenByDescending(x => x.Id)
            .Take(PriorityListLimit)
            .ToList();

        var points = orders
            .Where(x => x.Latitude.HasValue && x.Longitude.HasValue)
            .OrderByDescending(x => WadWorkOrderRules.PriorityRank(x.Priority))
            .ThenBy(x => x.DueDate == null)
            .ThenBy(x => x.DueDate)
            .Take(MapPointLimit)
            .Select(x => new WadWorkOrderPointDto(
                x.Id, x.Title, x.Latitude!.Value, x.Longitude!.Value, x.Priority, x.Status, x.DueDate))
            .ToList();

        var items = await ProjectAsync(db, priority, ct);
        return WadWorkOrderOutcome.Ok(new WadWorkOrderDashboardDto(
            today,
            orders.Count,
            orders.Count(x => x.AssigneeUserId == actor.UserId),
            dueToday.Count,
            orders.Count(x => WadWorkOrderRules.IsOverdue(x, today)),
            orders.Count(x => x.Status == WadWorkOrderStatus.WaitingVerification),
            orders.Count(x => x.Status == WadWorkOrderStatus.NeedsRevision),
            items,
            points));
    }

    public static async Task<WadWorkOrderOutcome> DetailAsync(
        AppDbContext db, WadWorkOrderActor actor, long id, CancellationToken ct)
    {
        var order = await FindAsync(db, actor, id, ct);
        if (order.Value == null) return order.Error ?? WadWorkOrderOutcome.NotFound("Pekerjaan tidak ditemukan.");

        var items = await ProjectAsync(db, new[] { order.Value }, ct);
        var history = await db.WadWorkOrderHistories.AsNoTracking()
            .Where(x => x.WorkOrderId == id)
            .OrderByDescending(x => x.CreatedAt).ThenByDescending(x => x.Id)
            .Select(x => new WadWorkOrderHistoryDto(
                x.Id, x.FromStatus, x.ToStatus, x.ActorUserId, x.ActorName, x.Note, x.CreatedAt))
            .ToListAsync(ct);

        return WadWorkOrderOutcome.Ok(new WadWorkOrderDetailDto(items[0], history));
    }

    /* =========================================================
       TULIS
    ========================================================= */

    public static async Task<WadWorkOrderOutcome> CreateAsync(
        AppDbContext db, WadWorkOrderActor actor, WadWorkOrderInput input, CancellationToken ct)
    {
        var error = ValidatePlan(input);
        if (error != null) return WadWorkOrderOutcome.BadRequest(error);

        var assignee = await ResolveUserAsync(db, input.AssigneeUserId, ct);
        if (assignee.Error != null) return WadWorkOrderOutcome.BadRequest(assignee.Error);
        var objectError = await ObjectErrorAsync(db, input.ObjectId, ct);
        if (objectError != null) return WadWorkOrderOutcome.BadRequest(objectError);

        var now = DateTime.UtcNow;
        var order = new WadWorkOrder
        {
            Title = input.Title.Trim(),
            Description = Trimmed(input.Description, WadWorkOrderRules.MaxDescriptionLength),
            WorkType = input.WorkType,
            Priority = string.IsNullOrWhiteSpace(input.Priority)
                ? WadWorkOrderPriority.Normal
                : input.Priority!,
            Status = WadWorkOrderStatus.Draft,
            Wilayah = Trimmed(input.Wilayah, 100),
            LocationText = Trimmed(input.LocationText, 200),
            Latitude = input.Latitude,
            Longitude = input.Longitude,
            ObjectId = input.ObjectId,
            DueDate = input.DueDate,
            CreatedByUserId = actor.UserId,
            CreatedByName = actor.UserName,
            CreatedAt = now,
            UpdatedAt = now,
            RowVersion = 0,
        };

        db.WadWorkOrders.Add(order);
        AddHistory(order, null, WadWorkOrderStatus.Draft, actor, "Pekerjaan dibuat");

        if (assignee.Value != null)
        {
            order.AssigneeUserId = assignee.Value.Id;
            order.AssigneeName = assignee.Value.Name;
            AddHistory(order, WadWorkOrderStatus.Draft, WadWorkOrderStatus.Assigned, actor, "Pekerjaan ditugaskan");
            order.Status = WadWorkOrderStatus.Assigned;
        }

        await db.SaveChangesAsync(ct);
        var items = await ProjectAsync(db, new[] { order }, ct);
        return WadWorkOrderOutcome.Ok(items[0]);
    }

    public static async Task<WadWorkOrderOutcome> UpdateAsync(
        AppDbContext db, WadWorkOrderActor actor, long id, WadWorkOrderInput input, CancellationToken ct)
    {
        var found = await LoadAsync(db, actor, id, ct);
        if (found.Error != null) return found.Error;
        var order = found.Value!;

        if (!actor.CanEditPlan(order))
            return WadWorkOrderOutcome.Forbidden("Anda tidak berhak mengubah rencana pekerjaan ini.");

        var error = ValidatePlan(input);
        if (error != null) return WadWorkOrderOutcome.BadRequest(error);

        // Rencana dibekukan saat pekerjaan menunggu verifikasi agar angka yang
        // sedang diperiksa verifikator tidak berubah di bawah kakinya.
        if (order.Status != WadWorkOrderStatus.Draft
            && order.Status != WadWorkOrderStatus.Assigned
            && order.Status != WadWorkOrderStatus.InProgress
            && order.Status != WadWorkOrderStatus.NeedsRevision)
            return WadWorkOrderOutcome.Conflict(
                $"Rencana pekerjaan berstatus {order.Status} tidak dapat diubah lagi.");

        var assignee = await ResolveUserAsync(db, input.AssigneeUserId, ct);
        if (assignee.Error != null) return WadWorkOrderOutcome.BadRequest(assignee.Error);
        var objectError = await ObjectErrorAsync(db, input.ObjectId, ct);
        if (objectError != null) return WadWorkOrderOutcome.BadRequest(objectError);

        var versionError = CheckVersion(order, input.RowVersion);
        if (versionError != null) return versionError;

        var from = order.Status;
        order.Title = input.Title.Trim();
        order.Description = Trimmed(input.Description, WadWorkOrderRules.MaxDescriptionLength);
        order.WorkType = input.WorkType;
        order.Priority = string.IsNullOrWhiteSpace(input.Priority) ? WadWorkOrderPriority.Normal : input.Priority!;
        order.Wilayah = Trimmed(input.Wilayah, 100);
        order.LocationText = Trimmed(input.LocationText, 200);
        order.Latitude = input.Latitude;
        order.Longitude = input.Longitude;
        order.ObjectId = input.ObjectId;
        order.DueDate = input.DueDate;
        order.AssigneeUserId = assignee.Value?.Id;
        order.AssigneeName = assignee.Value?.Name;
        if (order.AssigneeUserId is null && order.Status == WadWorkOrderStatus.Assigned)
        {
            order.Status = WadWorkOrderStatus.Draft;
            AddHistory(order, from, order.Status, actor, "Penugasan dilepas, pekerjaan kembali menjadi konsep.");
        }

        return await SaveAsync(db, actor, order, ct);
    }

    public static async Task<WadWorkOrderOutcome> AssignAsync(
        AppDbContext db, WadWorkOrderActor actor, long id, WadWorkOrderAssignInput input, CancellationToken ct)
    {
        var found = await LoadAsync(db, actor, id, ct);
        if (found.Error != null) return found.Error;
        var order = found.Value!;

        if (!actor.CanUpdate && !actor.IsAdmin)
            return WadWorkOrderOutcome.Forbidden("Hanya coordinator atau admin yang dapat menugaskan pekerjaan.");

        if (WadWorkOrderRules.IsTerminal(order.Status))
            return WadWorkOrderOutcome.Conflict("Pekerjaan sudah ditutup dan tidak dapat ditugaskan ulang.");
        if (order.Status == WadWorkOrderStatus.WaitingVerification)
            return WadWorkOrderOutcome.Conflict(
                "Pekerjaan sedang menunggu verifikasi; putuskan verifikasi terlebih dahulu.");

        var assignee = await ResolveUserAsync(db, input.AssigneeUserId, ct);
        if (assignee.Value == null)
            return WadWorkOrderOutcome.BadRequest(assignee.Error ?? "Petugas belum dipilih.");

        var versionError = CheckVersion(order, input.RowVersion);
        if (versionError != null) return versionError;

        var from = order.Status;
        order.AssigneeUserId = assignee.Value.Id;
        order.AssigneeName = assignee.Value.Name;
        if (from == WadWorkOrderStatus.Draft) order.Status = WadWorkOrderStatus.Assigned;
        Touch(order);
        AddHistory(order, from, order.Status, actor,
            Trimmed(input.Note, WadWorkOrderRules.MaxNoteLength) ?? $"Ditugaskan kepada {assignee.Value.Name}");

        await db.SaveChangesAsync(ct);
        var items = await ProjectAsync(db, new[] { order }, ct);
        return WadWorkOrderOutcome.Ok(items[0]);
    }

    public static async Task<WadWorkOrderOutcome> StartAsync(
        AppDbContext db, WadWorkOrderActor actor, long id, WadWorkOrderNoteInput? input, CancellationToken ct)
    {
        var found = await LoadAsync(db, actor, id, ct);
        if (found.Error != null) return found.Error;
        var order = found.Value!;

        if (!WadWorkOrderRules.IsDoer(order, actor.UserId, actor.IsAdmin))
            return WadWorkOrderOutcome.Forbidden("Hanya petugas yang ditugaskan yang dapat memulai pekerjaan ini.");

        if (!WadWorkOrderRules.CanTransition(order.Status, WadWorkOrderStatus.InProgress))
            return WadWorkOrderOutcome.Conflict(
                $"Pekerjaan berstatus {order.Status} tidak dapat dimulai.");

        var versionError = CheckVersion(order, input?.RowVersion);
        if (versionError != null) return versionError;

        var note = Trimmed(input?.Note, WadWorkOrderRules.MaxNoteLength);
        var error = Transition(order, WadWorkOrderStatus.InProgress, actor,
            note ?? "Pekerjaan dimulai");
        if (error != null) return error;
        order.StartedAt ??= DateTime.UtcNow;

        return await SaveAsync(db, actor, order, ct);
    }

    // Catatan lapangan belum tentu punya nomor hasil saat dikirim (foto masih
    // diunggah), jadi ResultType/ResultId boleh kosong asal keduanya konsisten.
    public static async Task<WadWorkOrderOutcome> SubmitAsync(
        AppDbContext db, WadWorkOrderActor actor, long id, WadWorkOrderSubmitInput input, CancellationToken ct)
    {
        var found = await LoadAsync(db, actor, id, ct);
        if (found.Error != null) return found.Error;
        var order = found.Value!;

        if (order.SubmitRequestId == input.RequestId)
        {
            var replay = await ProjectAsync(db, new[] { order }, ct);
            return WadWorkOrderOutcome.Ok(replay[0]);
        }

        if (!WadWorkOrderRules.IsDoer(order, actor.UserId, actor.IsAdmin))
            return WadWorkOrderOutcome.Forbidden("Hanya petugas yang ditugaskan yang dapat mengirim pekerjaan ini.");

        var versionError = CheckVersion(order, input.RowVersion);
        if (versionError != null) return versionError;

        if (!WadWorkOrderRules.IsValidResultType(input.ResultType))
            return WadWorkOrderOutcome.BadRequest("Jenis hasil pencatatan tidak dikenal.");
        if ((input.ResultType is null) != (input.ResultId is null))
            return WadWorkOrderOutcome.BadRequest(
                "Jenis dan nomor hasil pencatatan harus diisi bersamaan.");
        if (input.ResultId is < 0)
            return WadWorkOrderOutcome.BadRequest("Nomor hasil pencatatan tidak valid.");

        if (!WadWorkOrderRules.CanTransition(order.Status, WadWorkOrderStatus.WaitingVerification))
            return WadWorkOrderOutcome.Conflict(
                $"Pekerjaan berstatus {order.Status} belum dapat dikirim untuk verifikasi.");

        // Verifikator membuka catatan dari tautan hasil, jadi nomor yang dikirim
        // petugas harus benar-benar ada pada tabel operasional yang ditunjuk.
        var resultError = await ResultErrorAsync(db, input.ResultType, input.ResultId, ct);
        if (resultError != null) return WadWorkOrderOutcome.BadRequest(resultError);

        var note = Trimmed(input.Note, WadWorkOrderRules.MaxNoteLength);
        var error = Transition(order, WadWorkOrderStatus.WaitingVerification, actor,
            note ?? "Catatan lapangan dikirim untuk verifikasi");
        if (error != null) return error;

        order.SubmittedAt = DateTime.UtcNow;
        order.SubmitRequestId = input.RequestId;
        order.ResultType = input.ResultType;
        order.ResultId = input.ResultId;
        order.ReturnReason = null;

        return await SaveAsync(db, actor, order, ct);
    }

    public static async Task<WadWorkOrderOutcome> VerifyAsync(
        AppDbContext db, WadWorkOrderActor actor, long id, WadWorkOrderVerifyInput input, CancellationToken ct)
    {
        var found = await LoadAsync(db, actor, id, ct);
        if (found.Error != null) return found.Error;
        var order = found.Value!;

        if (!actor.CanVerify && !actor.IsAdmin)
            return WadWorkOrderOutcome.Forbidden("Hanya verifikator atau admin yang dapat memverifikasi pekerjaan.");

        var decision = input.Decision;
        if (decision != WadWorkOrderStatus.Done && decision != WadWorkOrderStatus.NeedsRevision)
            return WadWorkOrderOutcome.BadRequest("Keputusan verifikasi harus SELESAI atau PERLU_REVISI.");

        var reason = Trimmed(input.Reason, WadWorkOrderRules.MaxReturnReasonLength);
        if (decision == WadWorkOrderStatus.NeedsRevision && reason is null)
            return WadWorkOrderOutcome.BadRequest(
                "Pekerjaan yang dikembalikan wajib disertai alasan agar petugas tahu apa yang harus diperbaiki.");

        var versionError = CheckVersion(order, input.RowVersion);
        if (versionError != null) return versionError;

        if (!WadWorkOrderRules.CanTransition(order.Status, decision))
            return WadWorkOrderOutcome.Conflict(
                $"Pekerjaan berstatus {order.Status} tidak dapat diverifikasi.");

        var error = Transition(order, decision, actor, reason ?? "Hasil pencatatan disetujui");
        if (error != null) return error;

        order.VerifiedAt = DateTime.UtcNow;
        order.VerifiedByUserId = actor.UserId;
        order.VerifiedByName = actor.UserName;
        order.ReturnReason = decision == WadWorkOrderStatus.NeedsRevision ? reason : null;

        return await SaveAsync(db, actor, order, ct);
    }

    public static async Task<WadWorkOrderOutcome> CancelAsync(
        AppDbContext db, WadWorkOrderActor actor, long id, WadWorkOrderCancelInput? input, CancellationToken ct)
    {
        var found = await LoadAsync(db, actor, id, ct);
        if (found.Error != null) return found.Error;
        var order = found.Value!;

        if (!actor.CanEditPlan(order))
            return WadWorkOrderOutcome.Forbidden("Anda tidak berhak membatalkan pekerjaan ini.");

        var versionError = CheckVersion(order, input?.RowVersion);
        if (versionError != null) return versionError;

        if (!WadWorkOrderRules.CanTransition(order.Status, WadWorkOrderStatus.Cancelled))
            return WadWorkOrderOutcome.Conflict(
                $"Pekerjaan berstatus {order.Status} tidak dapat dibatalkan.");

        var error = Transition(order, WadWorkOrderStatus.Cancelled, actor,
            Trimmed(input?.Reason, WadWorkOrderRules.MaxNoteLength) ?? "Pekerjaan dibatalkan");
        if (error != null) return error;

        return await SaveAsync(db, actor, order, ct);
    }

    /* =========================================================
       BAGIAN DALAM
    ========================================================= */

    // Transisi tunggal: aturan status hanya boleh dibaca dari WadWorkOrderRules,
    // sehingga tidak ada jalur yang bisa melompati status.
    private static WadWorkOrderOutcome? Transition(
        WadWorkOrder order, string target, WadWorkOrderActor actor, string note)
    {
        if (!WadWorkOrderRules.IsValidStatus(order.Status))
            return WadWorkOrderOutcome.Conflict("Status pekerjaan tidak dikenali, periksa data sumber.");

        var from = order.Status;
        order.Status = target;
        AddHistory(order, from, target, actor, note);
        return null;
    }

    private static async Task<WadWorkOrderOutcome> SaveAsync(
        AppDbContext db, WadWorkOrderActor actor, WadWorkOrder order, CancellationToken ct)
    {
        Touch(order);
        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateConcurrencyException)
        {
            return WadWorkOrderOutcome.Conflict(
                "Pekerjaan sudah diubah pihak lain. Muat ulang halaman lalu ulangi.");
        }

        var items = await ProjectAsync(db, new[] { order }, ct);
        return WadWorkOrderOutcome.Ok(items[0]);
    }

    private static void Touch(WadWorkOrder order)
    {
        order.UpdatedAt = DateTime.UtcNow;
        order.RowVersion = unchecked(order.RowVersion + 1);
    }

    private static WadWorkOrderOutcome? CheckVersion(WadWorkOrder order, uint? expected)
    {
        if (expected is null)
            return WadWorkOrderOutcome.BadRequest("Versi data (rowVersion) wajib dikirim untuk perubahan.");
        if (expected != order.RowVersion)
            return WadWorkOrderOutcome.Conflict(
                "Pekerjaan sudah diubah pihak lain. Muat ulang halaman lalu ulangi.");
        return null;
    }

    private static IQueryable<WadWorkOrder> Scoped(AppDbContext db, WadWorkOrderActor actor)
    {
        var q = db.WadWorkOrders.AsNoTracking();
        return actor.SeesAll
            ? q
            : q.Where(x => x.AssigneeUserId == actor.UserId || x.CreatedByUserId == actor.UserId);
    }

    private static IQueryable<WadWorkOrder> ApplyFilters(
        IQueryable<WadWorkOrder> q, WadWorkOrderQuery query, WadWorkOrderActor actor)
    {
        if (!string.IsNullOrWhiteSpace(query.Status)) q = q.Where(x => x.Status == query.Status);
        if (!string.IsNullOrWhiteSpace(query.Priority)) q = q.Where(x => x.Priority == query.Priority);
        if (!string.IsNullOrWhiteSpace(query.Wilayah)) q = q.Where(x => x.Wilayah == query.Wilayah.Trim());
        if (query.AssigneeUserId is { } assignee) q = q.Where(x => x.AssigneeUserId == assignee);
        if (!string.IsNullOrWhiteSpace(query.WorkType)) q = q.Where(x => x.WorkType == query.WorkType);
        if (query.DueDari is { } dari) q = q.Where(x => x.DueDate >= dari);
        if (query.DueSampai is { } sampai) q = q.Where(x => x.DueDate <= sampai);
        if (query.Mine == true) q = q.Where(x => x.AssigneeUserId == actor.UserId);
        if (!string.IsNullOrWhiteSpace(query.Search))
        {
            var term = query.Search.Trim().ToLower();
            q = q.Where(x =>
                x.Title.ToLower().Contains(term)
                || (x.Description != null && x.Description.ToLower().Contains(term))
                || (x.Wilayah != null && x.Wilayah.ToLower().Contains(term))
                || (x.LocationText != null && x.LocationText.ToLower().Contains(term)));
        }

        return q;
    }

    private static async Task<(WadWorkOrder? Value, WadWorkOrderOutcome? Error)> LoadAsync(
        AppDbContext db, WadWorkOrderActor actor, long id, CancellationToken ct)
    {
        var order = await db.WadWorkOrders
            .FirstOrDefaultAsync(x => x.Id == id, ct);
        if (order == null) return (null, WadWorkOrderOutcome.NotFound("Pekerjaan tidak ditemukan."));
        if (!actor.CanRead(order))
            return (null, WadWorkOrderOutcome.Forbidden("Pekerjaan ini bukan milik Anda."));
        return (order, null);
    }

    private static async Task<(WadWorkOrder? Value, WadWorkOrderOutcome? Error)> FindAsync(
        AppDbContext db, WadWorkOrderActor actor, long id, CancellationToken ct)
    {
        var order = await db.WadWorkOrders.AsNoTracking().FirstOrDefaultAsync(x => x.Id == id, ct);
        if (order == null) return (null, WadWorkOrderOutcome.NotFound("Pekerjaan tidak ditemukan."));
        if (!actor.CanRead(order))
            return (null, WadWorkOrderOutcome.Forbidden("Pekerjaan ini bukan milik Anda."));
        return (order, null);
    }

    // ObjectId menunjuk master objek; FK menolak nilai palsu dengan error 500,
    // jadi keberadaan barisnya diperiksa lebih dulu.
    private static async Task<string?> ObjectErrorAsync(AppDbContext db, int? objectId, CancellationToken ct)
    {
        if (objectId is not { } id) return null;
        return await db.WadObjects.AnyAsync(x => x.Id == id, ct)
            ? null
            : "Objek laporan tidak ditemukan.";
    }

    // ResultType memilih tabel, ResultId memilih barisnya. Tanpa pemeriksaan ini
    // pekerjaan bisa terkunci menunggu verifikasi di atas tautan hasil yang mati.
    private static async Task<string?> ResultErrorAsync(
        AppDbContext db, string? resultType, long? resultId, CancellationToken ct)
    {
        if (resultType is null || resultId is not { } id) return null;

        var exists = resultType switch
        {
            WadWorkOrderResultType.Report => await db.WadReports.AnyAsync(x => x.Id == id, ct),
            WadWorkOrderResultType.Building => await db.WadBuildings.AnyAsync(x => x.Id == id, ct),
            WadWorkOrderResultType.Subsidence => await db.WadSubsidenObservations.AnyAsync(x => x.Id == id, ct),
            WadWorkOrderResultType.Syphon => await db.WadSiponInspections.AnyAsync(x => x.Id == id, ct),
            WadWorkOrderResultType.FloodedLand => await db.WadFloodedLandObservations.AnyAsync(x => x.Id == id, ct),
            WadWorkOrderResultType.OverflowLog => await db.WadOverflowLogs.AnyAsync(x => x.Id == id, ct),
            _ => false,
        };

        return exists ? null : "Hasil pencatatan yang ditunjuk tidak ditemukan pada tabel operasional.";
    }

    private static async Task<(UtlUser? Value, string? Error)> ResolveUserAsync(
        AppDbContext db, int? userId, CancellationToken ct)
    {
        if (userId is null) return (null, null);
        var person = await db.Users.AsNoTracking()
            .FirstOrDefaultAsync(x => x.Id == userId && x.Active, ct);
        return person is null
            ? (null, "Petugas tidak ditemukan atau sudah tidak aktif.")
            : (person, null);
    }

    private static async Task<List<WadWorkOrderDto>> ProjectAsync(
        AppDbContext db, IReadOnlyCollection<WadWorkOrder> orders, CancellationToken ct)
    {
        var today = OperationalDate();
        var objectIds = orders.Where(x => x.ObjectId.HasValue).Select(x => x.ObjectId!.Value).Distinct().ToList();
        var objects = objectIds.Count == 0
            ? new Dictionary<int, (string Code, string Name)>()
            : (await db.WadObjects.AsNoTracking()
                .Where(x => objectIds.Contains(x.Id))
                .Select(x => new { x.Id, x.Code, x.Name })
                .ToListAsync(ct)).ToDictionary(x => x.Id, x => (x.Code, x.Name));

        return orders.Select(x => new WadWorkOrderDto(
            x.Id, x.Title, x.Description, x.WorkType, x.Priority, x.Status, x.Wilayah, x.LocationText,
            x.Latitude, x.Longitude, x.ObjectId,
            x.ObjectId is { } objectId ? objects.GetValueOrDefault(objectId).Code : null,
            x.ObjectId is { } named ? objects.GetValueOrDefault(named).Name : null,
            x.AssigneeUserId, x.AssigneeName, x.CreatedByUserId, x.CreatedByName, x.DueDate,
            x.StartedAt, x.SubmittedAt, x.VerifiedAt, x.VerifiedByName, x.ReturnReason,
            x.ResultType, x.ResultId, x.SubmitRequestId,
            WadWorkOrderRules.IsOverdue(x, today),
            x.DueDate == today && WadWorkOrderRules.IsOpen(x.Status),
            WadWorkOrderRules.AllowedTargets(x.Status),
            x.RowVersion)).ToList();
    }

    private static void AddHistory(
        WadWorkOrder order, string? from, string to, WadWorkOrderActor actor, string note)
    {
        order.History.Add(new WadWorkOrderHistory
        {
            WorkOrderId = order.Id,
            FromStatus = from,
            ToStatus = to,
            ActorUserId = actor.UserId,
            ActorName = actor.UserName,
            Note = note,
            CreatedAt = DateTime.UtcNow,
        });
    }

    private static string? ValidatePlan(WadWorkOrderInput input)
    {
        if (input is null) return "Data pekerjaan tidak dikirim.";
        if (string.IsNullOrWhiteSpace(input.Title)) return "Judul pekerjaan wajib diisi.";
        if (input.Title.Trim().Length > WadWorkOrderRules.MaxTitleLength)
            return $"Judul pekerjaan maksimal {WadWorkOrderRules.MaxTitleLength} karakter.";
        if (input.Description is not null && input.Description.Length > WadWorkOrderRules.MaxDescriptionLength)
            return $"Uraian pekerjaan maksimal {WadWorkOrderRules.MaxDescriptionLength} karakter.";
        if (!WadWorkOrderRules.IsValidType(input.WorkType)) return "Jenis pekerjaan tidak dikenal.";
        if (!string.IsNullOrWhiteSpace(input.Priority) && !WadWorkOrderRules.IsValidPriority(input.Priority))
            return "Prioritas pekerjaan tidak dikenal.";
        if (input.Latitude is < -90 or > 90) return "Lintang harus berada di rentang -90 sampai 90.";
        if (input.Longitude is < -180 or > 180) return "Bujur harus berada di rentang -180 sampai 180.";
        if ((input.Latitude is null) != (input.Longitude is null))
            return "Lintang dan bujur harus diisi bersamaan.";
        if (input.DueDate == DateOnly.MinValue) return "Tanggal tenggat tidak boleh kosong.";
        return null;
    }

    private static string? Trimmed(string? value, int maxLength)
    {
        if (string.IsNullOrWhiteSpace(value)) return null;
        var trimmed = value.Trim();
        return trimmed.Length > maxLength ? trimmed[..maxLength] : trimmed;
    }
}
