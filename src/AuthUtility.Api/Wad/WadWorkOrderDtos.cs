using AuthUtility.Domain.Entities;

namespace AuthUtility.Api.Wad;

// Kontrak JSON API pekerjaan lapangan WAD. Status tidak dapat ditulis klien:
// perpindahan status hanya lewat endpoint aksi (start/submit/verify/cancel).
public sealed record WadWorkOrderInput(
    string Title,
    string? Description,
    string WorkType,
    string? Priority,
    string? Wilayah,
    string? LocationText,
    decimal? Latitude,
    decimal? Longitude,
    int? ObjectId,
    int? AssigneeUserId,
    DateOnly? DueDate,
    uint? RowVersion);

// Filter daftar. Semua nilai opsional; Page/PageSize dibatasi server.
public sealed record WadWorkOrderQuery(
    string? Status = null,
    string? Priority = null,
    string? Wilayah = null,
    int? AssigneeUserId = null,
    string? WorkType = null,
    DateOnly? DueDari = null,
    DateOnly? DueSampai = null,
    bool? Mine = null,
    string? Search = null,
    int? Page = null,
    int? PageSize = null);

public sealed record WadWorkOrderAssignInput(int? AssigneeUserId, string? Note, uint? RowVersion);

public sealed record WadWorkOrderNoteInput(string? Note, uint? RowVersion);

// RequestId membuat kirim ulang dari lapangan hanya menghasilkan satu transisi.
public sealed record WadWorkOrderSubmitInput(
    Guid RequestId,
    string? ResultType,
    long? ResultId,
    string? Note,
    uint? RowVersion);

// Decision hanya menerima SELESAI atau PERLU_REVISI.
public sealed record WadWorkOrderVerifyInput(string Decision, string? Reason, uint? RowVersion);

public sealed record WadWorkOrderCancelInput(string? Reason, uint? RowVersion);

public sealed record WadWorkOrderHistoryDto(
    long Id,
    string? FromStatus,
    string ToStatus,
    int? ActorUserId,
    string ActorName,
    string? Note,
    DateTime CreatedAt);

public sealed record WadWorkOrderDto(
    long Id,
    string Title,
    string? Description,
    string WorkType,
    string Priority,
    string Status,
    string? Wilayah,
    string? LocationText,
    decimal? Latitude,
    decimal? Longitude,
    int? ObjectId,
    string? ObjectCode,
    string? ObjectName,
    int? AssigneeUserId,
    string? AssigneeName,
    int CreatedByUserId,
    string CreatedByName,
    DateOnly? DueDate,
    DateTime? StartedAt,
    DateTime? SubmittedAt,
    DateTime? VerifiedAt,
    string? VerifiedByName,
    string? ReturnReason,
    string? ResultType,
    long? ResultId,
    Guid? SubmitRequestId,
    bool IsOverdue,
    bool IsDueToday,
    IReadOnlyList<string> NextStatuses,
    uint RowVersion);

public sealed record WadWorkOrderDetailDto(
    WadWorkOrderDto WorkOrder,
    IReadOnlyList<WadWorkOrderHistoryDto> History);

public sealed record WadWorkOrderListDto(
    int Total,
    int Page,
    int PageSize,
    DateOnly Today,
    IReadOnlyList<WadWorkOrderDto> Items);

// Titik peta dashboard; hanya pekerjaan berkoordinat lengkap yang dikirim.
public sealed record WadWorkOrderPointDto(
    long Id,
    string Title,
    decimal Latitude,
    decimal Longitude,
    string Priority,
    string Status,
    DateOnly? DueDate);

public sealed record WadWorkOrderDashboardDto(
    DateOnly Today,
    int Open,
    int Mine,
    int DueToday,
    int Overdue,
    int WaitingVerification,
    int NeedsRevision,
    IReadOnlyList<WadWorkOrderDto> Items,
    IReadOnlyList<WadWorkOrderPointDto> Points);

// Hasil transisi: StatusHttp 200 berarti perubahan tersimpan.
public sealed record WadWorkOrderOutcome(int StatusHttp, string? Message = null, object? Data = null)
{
    public static WadWorkOrderOutcome Ok(object data) => new(200, null, data);
    public static WadWorkOrderOutcome BadRequest(string message) => new(400, message);
    public static WadWorkOrderOutcome Forbidden(string message) => new(403, message);
    public static WadWorkOrderOutcome NotFound(string message) => new(404, message);
    public static WadWorkOrderOutcome Conflict(string message) => new(409, message);
}

// Identitas + hak pemanggil, dihitung sekali oleh controller dari JWT dan menu
// WAD_ECS_PEKERJAAN, dipakai service untuk semua keputusan lingkup.
public sealed record WadWorkOrderActor(
    int UserId,
    string UserName,
    bool CanUpdate,
    bool CanVerify,
    bool IsAdmin)
{
    // Pimpinan (hak verifikasi) dan coordinator (hak ubah) melihat seluruh
    // pekerjaan; petugas umum hanya pekerjaan yang menyangkut dirinya.
    public bool SeesAll => CanVerify || CanUpdate || IsAdmin;

    // Petugas umum hanya membuka pekerjaan yang menugaskan atau dibuat dirinya.
    public bool CanRead(WadWorkOrder order) =>
        SeesAll || order.AssigneeUserId == UserId || order.CreatedByUserId == UserId;

    public bool CanEditPlan(WadWorkOrder order) =>
        IsAdmin || CanUpdate || order.CreatedByUserId == UserId;
}
