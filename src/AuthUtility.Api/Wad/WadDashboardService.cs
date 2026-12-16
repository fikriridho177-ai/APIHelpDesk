namespace AuthUtility.Api.Wad;

// Aturan kondisi bangunan air yang menentukan baris "perlu perhatian". Dulu dipakai
// dashboard hub WAD (BuildAsync) yang ikut dihapus 2026-12-16; dua penolong ini tetap
// dipakai GET /api/wad/pengamatan-air untuk lapisan peta Portal IoT.
public static class WadDashboardService
{
    public static readonly string[] AttentionConditions =
    {
        "Rusak Parah",
        "Kurang baik",
        "Dalam tahap perbaikan",
        "Kebocoran semakin besar",
        "Longsor tanah samping dan jebol dinding overflow",
    };

    public static bool NeedsAttention(string? condition) =>
        !string.IsNullOrWhiteSpace(condition)
        && AttentionConditions.Contains(condition.Trim(), StringComparer.OrdinalIgnoreCase);

    public static string? AlertLevel(string? condition)
    {
        if (!NeedsAttention(condition)) return null;
        var normalized = condition!.Trim().ToLowerInvariant();
        return normalized.Contains("kurang baik") || normalized.Contains("perbaikan")
            ? "warning"
            : "critical";
    }
}
