using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Qc;

public static class QcPanenKelapaDetail
{
    public const string FormCode = "QC-PANEN-KLP";
    public const string RstmFormCode = "QC-PANEN-KLP-RSTM";
    private static readonly string[] Factors =
        ["buahTertinggalBlok","buahTertinggalPohon","buahMudaDipanen","peletakanSabutPohon","buahLebih24Jam","buahDiTepiKanal","buahKupasTidakDitutup"];

    public record RawRow(int RowNo, string JalurSampel, int PohonPerJalur, int BuahTertinggalBlok, int BuahTertinggalPohon, int BuahMudaDipanen, int PeletakanSabutPohon, int BuahLebih24Jam, int BuahDiTepiKanal, int BuahKupasTidakDitutup, int? PohonNormal, int? PohonPencilPoint, string? Catatan);
    public record ViewRow(int RowNo, string JalurSampel, int PohonPerJalur, int BuahTertinggalBlok, int BuahTertinggalPohon, int BuahMudaDipanen, int PeletakanSabutPohon, int BuahLebih24Jam, int BuahDiTepiKanal, int BuahKupasTidakDitutup, int? PohonNormal, int? PohonPencilPoint, string? Catatan,
        long TotalLosses, decimal TotalLossPercent, decimal PeletakanSabutPersen);
    public record Recap(int? Halaman, int JumlahSampel, long PohonPerJalur, long BuahTertinggalBlok, long BuahTertinggalPohon, long BuahMudaDipanen, long PeletakanSabutPohon, long BuahLebih24Jam, long BuahDiTepiKanal, long BuahKupasTidakDitutup, long? PohonNormal, long? PohonPencilPoint,
        long TotalLosses, decimal TotalLossPercent, decimal PeletakanSabutPersen);

    public static bool TryParse(bool rstm, JsonElement? data, out List<RawRow> rows, out string? error)
    {
        var maxRows = rstm ? 44 : 66;
        rows = [];
        error = null;
        if (data is not { ValueKind: JsonValueKind.Object } root ||
            !root.TryGetProperty("samples", out var samples) || samples.ValueKind != JsonValueKind.Array ||
            (samples.GetArrayLength() < 1 || samples.GetArrayLength() > maxRows))
        {
            error = $"Isi 1 sampai {maxRows} baris sampel Panen Kelapa.";
            return false;
        }
        foreach (var item in samples.EnumerateArray())
        {
            var index = rows.Count + 1;
            if (item.ValueKind != JsonValueKind.Object)
            {
                error = $"Sampel Panen Kelapa baris {index} tidak valid.";
                return false;
            }
            var jalur = Text(item, "jalurSampel");
            var note = Text(item, "catatan");
            if (string.IsNullOrEmpty(jalur) || jalur.Length > 50 || note?.Length > 250 ||
                !Count(item, "pohonPerJalur", out var pohon) || pohon == 0)
            {
                error = $"Periksa nomor jalur, jumlah pohon sampel, dan keterangan pada baris {index}.";
                return false;
            }
            var values = new int[Factors.Length];
            for (var field = 0; field < Factors.Length; field++)
            {
                if (!Count(item, Factors[field], out values[field]) || Factors[field] == "peletakanSabutPohon" && values[field] > pohon)
                {
                    error = $"Isi semua hitungan mentah pada baris {index}. Peletakan sabut tidak boleh melebihi pohon sampel.";
                    return false;
                }
            }
            int? normal = null;
            int? pencil = null;
            if (!rstm)
            {
                if (!Count(item, "pohonNormal", out var normalCount) || !Count(item, "pohonPencilPoint", out var pencilCount) ||
                    (long)normalCount + pencilCount > pohon)
                {
                    error = $"Jumlah kondisi pohon di baris {index} tidak boleh melebihi pohon sampel.";
                    return false;
                }
                normal = normalCount;
                pencil = pencilCount;
            }
            rows.Add(new(index, jalur, pohon, values[0], values[1], values[2], values[3], values[4], values[5], values[6], normal, pencil, note));
        }
        return true;
    }

    internal static async Task ReplaceAsync(AppDbContext db, long id, IReadOnlyList<RawRow> rows, CancellationToken ct)
    {
        await db.Database.ExecuteSqlInterpolatedAsync($"""DELETE FROM "TrnQcInspSampelPanenKelapa" WHERE "InspectionId" = {id}""", ct);
        var json = JsonSerializer.Serialize(rows);
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "TrnQcInspSampelPanenKelapa"
                ("InspectionId", "RowNo", "JalurSampel", "PohonPerJalur", "BuahTertinggalBlok", "BuahTertinggalPohon", "BuahMudaDipanen", "PeletakanSabutPohon", "BuahLebih24Jam", "BuahDiTepiKanal", "BuahKupasTidakDitutup", "PohonNormal", "PohonPencilPoint", "Catatan")
            SELECT {id}, r.* FROM jsonb_to_recordset(CAST({json} AS jsonb))
                AS r("RowNo" int, "JalurSampel" text, "PohonPerJalur" int, "BuahTertinggalBlok" int, "BuahTertinggalPohon" int, "BuahMudaDipanen" int, "PeletakanSabutPohon" int, "BuahLebih24Jam" int, "BuahDiTepiKanal" int, "BuahKupasTidakDitutup" int, "PohonNormal" int, "PohonPencilPoint" int, "Catatan" text)
            """, ct);
    }

    public static async Task<JsonDocument> ReadAsync(AppDbContext db, long id, string? header, CancellationToken ct)
    {
        var rows = await db.Database.SqlQuery<ViewRow>($"""
            SELECT "RowNo", "JalurSampel", "PohonPerJalur", "BuahTertinggalBlok", "BuahTertinggalPohon", "BuahMudaDipanen", "PeletakanSabutPohon", "BuahLebih24Jam", "BuahDiTepiKanal", "BuahKupasTidakDitutup", "PohonNormal", "PohonPencilPoint",
                   "Catatan", "TotalLosses", "TotalLossPercent", "PeletakanSabutPersen"
            FROM "vwQcPanenKelapaDetail" WHERE "InspectionId" = {id}
            """).OrderBy(row => row.RowNo).ToListAsync(ct);
        var recap = await db.Database.SqlQuery<Recap>($"""
            SELECT "Halaman", "JumlahSampel", "PohonPerJalur", "BuahTertinggalBlok", "BuahTertinggalPohon", "BuahMudaDipanen", "PeletakanSabutPohon", "BuahLebih24Jam", "BuahDiTepiKanal", "BuahKupasTidakDitutup", "PohonNormal", "PohonPencilPoint",
                   "TotalLosses", "TotalLossPercent", "PeletakanSabutPersen"
            FROM "vwQcPanenKelapaRekap" WHERE "InspectionId" = {id}
            """).ToListAsync(ct);
        var data = header == null ? new JsonObject() : JsonNode.Parse(header) as JsonObject ?? new();
        if (rows.Count == 0 && data["samples"] is JsonArray) return JsonDocument.Parse(data.ToJsonString());
        var options = new JsonSerializerOptions(JsonSerializerDefaults.Web);
        data["samples"] = JsonSerializer.SerializeToNode(rows, options);
        data["rekap"] = JsonSerializer.SerializeToNode(recap.SingleOrDefault(row => row.Halaman == null), options);
        data["rekapHalaman"] = JsonSerializer.SerializeToNode(recap.Where(row => row.Halaman != null).OrderBy(row => row.Halaman), options);
        return JsonDocument.Parse(data.ToJsonString());
    }

    private static string? Text(JsonElement item, string key) =>
        item.TryGetProperty(key, out var value) && value.ValueKind is JsonValueKind.String or JsonValueKind.Number
            ? value.ToString().Trim() : null;

    private static bool Count(JsonElement item, string key, out int value) =>
        int.TryParse(Text(item, key), NumberStyles.None, CultureInfo.InvariantCulture, out value);
}
