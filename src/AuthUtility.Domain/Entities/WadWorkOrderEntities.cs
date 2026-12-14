namespace AuthUtility.Domain.Entities;

// Status pekerjaan lapangan. Nilai disimpan sebagai kode stabil (string), label
// tampilan Bahasa Indonesia ada di frontend, mengikuti pola WadReportModule.
public static class WadWorkOrderStatus
{
    public const string Draft = "DRAFT";
    public const string Assigned = "DITUGASKAN";
    public const string InProgress = "DIKERJAKAN";
    public const string WaitingVerification = "MENUNGGU_VERIFIKASI";
    public const string NeedsRevision = "PERLU_REVISI";
    public const string Done = "SELESAI";
    public const string Cancelled = "DIBATALKAN";

    public static readonly string[] All =
    {
        Draft, Assigned, InProgress, WaitingVerification, NeedsRevision, Done, Cancelled
    };

    public static bool IsValid(string? status) => status != null && All.Contains(status);
}

public static class WadWorkOrderPriority
{
    public const string Low = "RENDAH";
    public const string Normal = "NORMAL";
    public const string High = "TINGGI";
    public const string Critical = "KRITIS";

    public static readonly string[] All = { Low, Normal, High, Critical };

    public static bool IsValid(string? priority) => priority != null && All.Contains(priority);
}

// Jenis pekerjaan menentukan form pencatatan yang dibuka petugas.
public static class WadWorkOrderType
{
    public const string WaterLevel = "TMAT_TMAK";
    public const string Rainfall = "CURAH_HUJAN";
    public const string Building = "BANGUNAN_AIR";
    public const string Subsidence = "SUBSIDEN";
    public const string Syphon = "SIPON";
    public const string FloodedLand = "LAHAN_TERGENANG";
    public const string Other = "LAINNYA";

    public static readonly string[] All =
    {
        WaterLevel, Rainfall, Building, Subsidence, Syphon, FloodedLand, Other
    };

    public static bool IsValid(string? type) => type != null && All.Contains(type);
}

// Tabel operasional yang ditunjuk hasil pencatatan. Work order hanya mengorkestrasi
// pekerjaan, jadi nilai lapangan tetap pada tabel aslinya (tidak diduplikasi).
public static class WadWorkOrderResultType
{
    public const string Report = "REPORT";
    public const string Building = "BANGUNAN";
    public const string Subsidence = "SUBSIDEN";
    public const string Syphon = "SIPON";
    public const string FloodedLand = "GENANGAN";

    // TrnWadOverflowLog: catatan mingguan pintu/bangunan air dari halaman
    // Pengamatan Air, tabel hasil yang paling sering ditunjuk pekerjaan lapangan.
    public const string OverflowLog = "OVERFLOW";

    public static readonly string[] All =
        { Report, Building, Subsidence, Syphon, FloodedLand, OverflowLog };

    public static bool IsValid(string? resultType) =>
        resultType != null && All.Contains(resultType);
}

public class WadWorkOrder
{
    public long Id { get; set; }

    public string Title { get; set; } = "";

    public string? Description { get; set; }

    public string WorkType { get; set; } = WadWorkOrderType.Other;

    public string Priority { get; set; } = WadWorkOrderPriority.Normal;

    public string Status { get; set; } = WadWorkOrderStatus.Draft;

    public string? Wilayah { get; set; }

    // Snapshot lokasi: pekerjaan tetap terbaca walau master lokasi berubah.
    public string? LocationText { get; set; }

    public decimal? Latitude { get; set; }

    public decimal? Longitude { get; set; }

    public int? ObjectId { get; set; }

    public int? AssigneeUserId { get; set; }

    public string? AssigneeName { get; set; }

    public int CreatedByUserId { get; set; }

    public string CreatedByName { get; set; } = "";

    public DateOnly? DueDate { get; set; }

    public DateTime? StartedAt { get; set; }

    public DateTime? SubmittedAt { get; set; }

    public DateTime? VerifiedAt { get; set; }

    public int? VerifiedByUserId { get; set; }

    public string? VerifiedByName { get; set; }

    // Wajib terisi saat status PERLU_REVISI supaya petugas tahu apa yang diperbaiki.
    public string? ReturnReason { get; set; }

    public string? ResultType { get; set; }

    public long? ResultId { get; set; }

    // Token idempotensi submit: dua permintaan retry dengan id sama hanya
    // menghasilkan satu transisi.
    public Guid? SubmitRequestId { get; set; }

    // Naik satu tiap perubahan lewat API. Dipakai sebagai optimistic concurrency:
    // klien mengirim nilai yang dibacanya, dan permintaan dengan nilai basi ditolak.
    public uint RowVersion { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public DateTime UpdatedAt { get; set; } = DateTime.UtcNow;

    public WadObject? Object { get; set; }

    public ICollection<WadWorkOrderHistory> History { get; set; } = new List<WadWorkOrderHistory>();
}

// Riwayat append-only: API tidak menyediakan endpoint ubah/hapus baris ini.
public class WadWorkOrderHistory
{
    public long Id { get; set; }

    public long WorkOrderId { get; set; }

    public string? FromStatus { get; set; }

    public string ToStatus { get; set; } = "";

    public int? ActorUserId { get; set; }

    public string ActorName { get; set; } = "";

    public string? Note { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;

    public WadWorkOrder? WorkOrder { get; set; }
}
