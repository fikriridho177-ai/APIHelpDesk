namespace AuthUtility.Domain.Entities;

// Draf dan riwayat pengajuan GIS. Hasil publikasi dibaca dari penyimpanan aktif HelpDesk.
public class GisLayerEdit
{
    public long Id { get; set; }

    // Tiket layanan GIS (TrnLynRequest, menu divisi LYN_GIS) yang menaungi edit.
    public long? TicketId { get; set; }
    public Guid? BatchId { get; set; }

    // ID katalog aktif HelpDesk atau ID tetap layer persil, beserta snapshot nama.
    public Guid LayerId { get; set; }
    public string LayerName { get; set; } = "";

    // CREATE | UPDATE | DELETE
    public string Operation { get; set; } = "CREATE";
    public string ActionType { get; set; } = "EDIT_FEATURE";
    public string LayerType { get; set; } = "VECTOR";
    public byte[]? RasterFile { get; set; }
    public byte[]? RasterPreview { get; set; }
    public string? TargetFeatureId { get; set; }

    // GeoJSON geometri (kolom jsonb; string mentah, divalidasi service).
    public string? FeatureGeojson { get; set; }
    public string? Properties { get; set; }

    public string Status { get; set; } = GisEditStatus.Draf;

    public int? SubmittedByUserId { get; set; }
    public string? SubmittedByName { get; set; }
    public DateTime? SubmittedAt { get; set; }

    public int? ReviewedByUserId { get; set; }
    public string? ReviewedByName { get; set; }
    public DateTime? ReviewedAt { get; set; }
    public string? ReviewNote { get; set; }

    // NONE | PUBLISHED | FAILED. Data lama dapat menyimpan status publikasi historis.
    public string PublishState { get; set; } = "NONE";
    public string? PublishNote { get; set; }

    public int CreatedByUserId { get; set; }
    public string CreatedByName { get; set; } = "";
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}

public class WorkflowNoticeRead
{
    public int UserId { get; set; }
    public string Stream { get; set; } = "";
    public long EventId { get; set; }
}

public static class GisEditStatus
{
    public const string Draf = "DRAF";
    public const string MenungguPeriksa = "MENUNGGU_PERIKSA";
    public const string Dipublikasikan = "DIPUBLIKASIKAN";
    public const string PerluPerbaikan = "PERLU_PERBAIKAN";

    public static bool IsDraftable(string status) =>
        status is Draf or PerluPerbaikan;
}

// Master geometri persil (polygon) dari import GeoJSON RSUP/GHS/RSTM.
// Disimpan di helpdeskasd tanpa PostGIS; geometri sebagai GeoJSON jsonb.
public class MstPersilGeom
{
    public int Id { get; set; }
    public string Sumber { get; set; } = ""; // 'RSUP', 'GHS', 'RSTM'
    public string KodePersil { get; set; } = "";
    public string? PersilId { get; set; }
    public string? NamaPersil { get; set; }
    public string? Komoditas { get; set; }
    public string? KodeWilayah { get; set; }
    public string? KodeAfdeling { get; set; }
    public string? KodeDivisi { get; set; }
    public string? JenisLahan { get; set; }
    public decimal? LuasHa { get; set; }
    public string? StatusLahan { get; set; }
    public bool Aktif { get; set; } = true;
    // Satu KodePersil bisa punya beberapa keping (blok/sub-persil). KodeBlok menandai asalnya,
    // BlokSeq memastikan tiap keping punya baris sendiri (kolom Kunci + indeks uniknya di DB).
    public string KodeBlok { get; set; } = "";
    public int BlokSeq { get; set; }
    public bool GeomValid { get; set; } = true;
    public bool PerluDiperbaiki { get; set; }
    public System.Text.Json.JsonElement? GeoJson { get; set; }
    public decimal? BboxWest { get; set; }
    public decimal? BboxSouth { get; set; }
    public decimal? BboxEast { get; set; }
    public decimal? BboxNorth { get; set; }
    public DateTime ImportedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}
