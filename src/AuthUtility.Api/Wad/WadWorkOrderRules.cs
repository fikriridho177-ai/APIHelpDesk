using AuthUtility.Domain.Entities;

namespace AuthUtility.Api.Wad;

// Aturan state machine work order WAD, murni tanpa database supaya dapat diuji
// terpisah. Satu-satunya sumber kebenaran transisi: tabel di bawah.
public static class WadWorkOrderRules
{
    public const int MaxTitleLength = 200;
    public const int MaxDescriptionLength = 2000;
    public const int MaxReturnReasonLength = 500;
    public const int MaxNoteLength = 500;

    // Status akhir: tidak ada jalan keluar, pekerjaan sudah ditutup.
    private static readonly string[] TerminalStatuses =
    {
        WadWorkOrderStatus.Done,
        WadWorkOrderStatus.Cancelled
    };

    // Status yang masih dihitung sebagai pekerjaan terbuka pada dashboard.
    private static readonly string[] OpenStatuses =
    {
        WadWorkOrderStatus.Draft,
        WadWorkOrderStatus.Assigned,
        WadWorkOrderStatus.InProgress,
        WadWorkOrderStatus.WaitingVerification,
        WadWorkOrderStatus.NeedsRevision
    };

    // Status tempat petugas boleh mengubah hasil pencatatannya sendiri.
    private static readonly string[] EditableStatuses =
    {
        WadWorkOrderStatus.InProgress,
        WadWorkOrderStatus.NeedsRevision
    };

    private static readonly Dictionary<string, string[]> Transitions = new()
    {
        [WadWorkOrderStatus.Draft] =
        [
            WadWorkOrderStatus.Assigned,
            WadWorkOrderStatus.Cancelled
        ],
        [WadWorkOrderStatus.Assigned] =
        [
            WadWorkOrderStatus.InProgress,
            WadWorkOrderStatus.Cancelled
        ],
        [WadWorkOrderStatus.InProgress] =
        [
            WadWorkOrderStatus.WaitingVerification,
            WadWorkOrderStatus.Cancelled
        ],
        // Hanya admin yang memutuskan: disetujui atau dikembalikan.
        [WadWorkOrderStatus.WaitingVerification] =
        [
            WadWorkOrderStatus.Done,
            WadWorkOrderStatus.NeedsRevision
        ],
        [WadWorkOrderStatus.NeedsRevision] =
        [
            WadWorkOrderStatus.InProgress,
            WadWorkOrderStatus.Cancelled
        ],
        [WadWorkOrderStatus.Done] = [],
        [WadWorkOrderStatus.Cancelled] = []
    };

    private static readonly Dictionary<string, int> Priorities = new()
    {
        [WadWorkOrderPriority.Low] = 1,
        [WadWorkOrderPriority.Normal] = 2,
        [WadWorkOrderPriority.High] = 3,
        [WadWorkOrderPriority.Critical] = 4
    };

    public static bool IsValidStatus(string? status) => WadWorkOrderStatus.IsValid(status);

    public static bool IsValidPriority(string? priority) => WadWorkOrderPriority.IsValid(priority);

    public static bool IsValidType(string? type) => WadWorkOrderType.IsValid(type);

    public static bool IsValidResultType(string? resultType) =>
        resultType is null || WadWorkOrderResultType.IsValid(resultType);

    public static bool IsTerminal(string? status) =>
        status != null && Array.IndexOf(TerminalStatuses, status) >= 0;

    public static bool IsOpen(string? status) =>
        status != null && Array.IndexOf(OpenStatuses, status) >= 0;

    public static bool CanVerify(string? status) =>
        status == WadWorkOrderStatus.WaitingVerification;

    // Status asing (mis. hasil impor lama) diperlakukan sebagai terminal: tidak ada
    // transisi yang dibuka, jadi tidak pernah bocor ke antrean kerja.
    public static IReadOnlyList<string> AllowedTargets(string? current) =>
        current is not null && Transitions.TryGetValue(current, out var targets)
            ? targets
            : Array.Empty<string>();

    public static bool CanTransition(string? current, string? target) =>
        target is not null && AllowedTargets(current).Contains(target);

    // Petugas hanya mengubah hasil miliknya; admin boleh menolong bila perlu,
    // tetapi tetap tidak boleh mengirim untuk petugas lain tanpa penugasan ulang.
    public static bool CanEditResult(WadWorkOrder? order, int userId, bool isManager)
    {
        if (order is null) return false;
        if (Array.IndexOf(EditableStatuses, order.Status) < 0) return false;
        return isManager || order.AssigneeUserId == userId;
    }

    public static bool CanStart(WadWorkOrder? order, int userId, bool isSuperAdmin) =>
        order is not null
        && (isSuperAdmin || order.AssigneeUserId == userId)
        && CanTransition(order.Status, WadWorkOrderStatus.InProgress);

    public static bool CanSubmit(WadWorkOrder? order, int userId, bool isSuperAdmin) =>
        order is not null
        && (isSuperAdmin || order.AssigneeUserId == userId)
        && CanTransition(order.Status, WadWorkOrderStatus.WaitingVerification);

    // Terlambat dihitung dari tanggal operasional lokal, bukan jam UTC/browser,
    // supaya angka dashboard tidak berubah saat tengah malam atau pindah zona.
    public static bool IsPastDue(DateOnly? dueDate, DateOnly today) =>
        dueDate is { } due && due.DayNumber < today.DayNumber;

    public static bool IsOverdue(WadWorkOrder? order, DateOnly today) =>
        order is not null && IsOpen(order.Status) && IsPastDue(order.DueDate, today);

    // Dekat tenggat: hari ini atau besok, dan masih terbuka.
    public static bool IsDueSoon(WadWorkOrder? order, DateOnly today) =>
        order is not null
        && IsOpen(order.Status)
        && order.DueDate is { } due
        && due.DayNumber >= today.DayNumber
        && due.DayNumber - today.DayNumber <= 1;

    public static int PriorityRank(string? priority) =>
        priority is not null && Priorities.TryGetValue(priority, out var rank) ? rank : 0;
}
