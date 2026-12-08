namespace AuthUtility.Domain.Entities;

// Staging edit layer WebGIS (Tahap 2) — disimpan di helpdeskasd, bukan di DB WebGIS.
// Alur: DRAF -> MENUNGGU_PERIKSA -> DIPUBLIKASIKAN | PERLU_PERBAIKAN (review tim GIS).
// Publish fisik ke app.layers/gis.layer_* hanya bila ConnectionStrings:WebGisWrite diisi.
public class GisLayerEdit
{
    public long Id { get; set; }

    // Tiket layanan GIS (TrnLynRequest, menu divisi LYN_GIS) yang menaungi edit.
    public long? TicketId { get; set; }

    // id app.layers (WebGIS) + snapshot nama layer saat draft dibuat.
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

    // NONE | PUBLISHED | MENUNGGU_WEBGIS | FAILED
    public string PublishState { get; set; } = "NONE";
    public string? PublishNote { get; set; }

    public int CreatedByUserId { get; set; }
    public string CreatedByName { get; set; } = "";
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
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
