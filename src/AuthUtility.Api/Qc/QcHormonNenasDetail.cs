using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Qc;

public static class QcHormonNenasDetail
{
    public const string FormCode = "QC-HORMON-NNS";
    public const int MaxRows = 40;
    public record RawRow(int RowNo, string NomorJalur, int JumlahPohon, int TidakBerbunga, int Umur60to79,
        int Umur80to99, int Umur100to119, int UmurOver120, string? Keterangan);
    public record ViewRow(int RowNo, string NomorJalur, int JumlahPohon, int TidakBerbunga, int Umur60to79,
        int Umur80to99, int Umur100to119, int UmurOver120, string? Keterangan, int BuahMusim, int TotalNonSpec,
        decimal PersenTidakBerbunga, decimal PersenBuahMusim, decimal PersenNonSpec);
    public record Recap(int? Halaman, int JumlahSampel, long JumlahPohon, long TidakBerbunga, long Umur60to79,
        long Umur80to99, long Umur100to119, long UmurOver120, long BuahMusim, long TotalNonSpec,
        decimal PersenTidakBerbunga, decimal PersenBuahMusim, decimal PersenNonSpec);

    public static bool TryParse(JsonElement? data, out List<RawRow> rows, out string? error)
    {
        rows = [];
        error = null;
        if (data is not { ValueKind: JsonValueKind.Object } root ||
            !root.TryGetProperty("samples", out var samples) || samples.ValueKind != JsonValueKind.Array ||
            samples.GetArrayLength() is < 1 or > MaxRows)
        {
            error = $"Isi 1 sampai {MaxRows} baris sampel Hormon Nenas.";
            return false;
        }

        foreach (var item in samples.EnumerateArray())
        {
            var index = rows.Count + 1;
            if (item.ValueKind != JsonValueKind.Object)
            {
                error = $"Sampel Hormon Nenas baris {index} tidak valid.";
                return false;
            }
            var jalur = Text(item, "nomorJalur");
            var note = Text(item, "keterangan");
            if (string.IsNullOrEmpty(jalur) || jalur.Length > 50 || note?.Length > 250 ||
                !Count(item, "jumlahPohon", out var pohon) || pohon == 0 ||
                !Count(item, "tidakBerbunga", out var tidak) || !Count(item, "umur60to79", out var awal) ||
                !Count(item, "umur80to99", out var tengah) || !Count(item, "umur100to119", out var akhir) ||
                !Count(item, "umurOver120", out var lebih) || (long)tidak + awal + tengah + akhir + lebih > pohon)
            {
                error = $"Periksa nomor jalur dan hitungan baris {index}. Jumlah pohon non-spec tidak boleh melebihi sampel.";
                return false;
            }
            rows.Add(new(index, jalur, pohon, tidak, awal, tengah, akhir, lebih, note));
        }
        return true;
    }

    internal static async Task ReplaceAsync(AppDbContext db, long id, IReadOnlyList<RawRow> rows, CancellationToken ct)
    {
        await db.Database.ExecuteSqlInterpolatedAsync($"""DELETE FROM "TrnQcInspSampelHormonNenas" WHERE "InspectionId" = {id}""", ct);
        var json = JsonSerializer.Serialize(rows);
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "TrnQcInspSampelHormonNenas"
                ("InspectionId", "RowNo", "NomorJalur", "JumlahPohon", "TidakBerbunga",
                 "Umur60to79", "Umur80to99", "Umur100to119", "UmurOver120", "Keterangan")
            SELECT {id}, r.* FROM jsonb_to_recordset(CAST({json} AS jsonb))
                AS r("RowNo" int, "NomorJalur" text, "JumlahPohon" int, "TidakBerbunga" int,
                     "Umur60to79" int, "Umur80to99" int, "Umur100to119" int, "UmurOver120" int, "Keterangan" text)
            """, ct);
    }

    public static async Task<JsonDocument> ReadAsync(AppDbContext db, long id, string? header, CancellationToken ct)
    {
        var rows = await db.Database.SqlQuery<ViewRow>($"""
            SELECT "RowNo", "NomorJalur", "JumlahPohon", "TidakBerbunga", "Umur60to79", "Umur80to99",
                   "Umur100to119", "UmurOver120", "Keterangan", "BuahMusim", "TotalNonSpec",
                   "PersenTidakBerbunga", "PersenBuahMusim", "PersenNonSpec"
            FROM "vwQcHormonNenasDetail" WHERE "InspectionId" = {id}
            """).OrderBy(row => row.RowNo).ToListAsync(ct);
        var recap = await db.Database.SqlQuery<Recap>($"""
            SELECT "Halaman", "JumlahSampel", "JumlahPohon", "TidakBerbunga", "Umur60to79", "Umur80to99",
                   "Umur100to119", "UmurOver120", "BuahMusim", "TotalNonSpec",
                   "PersenTidakBerbunga", "PersenBuahMusim", "PersenNonSpec"
            FROM "vwQcHormonNenasRekap" WHERE "InspectionId" = {id}
            """).ToListAsync(ct);
        var data = header == null ? new JsonObject() : JsonNode.Parse(header) as JsonObject ?? new();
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
