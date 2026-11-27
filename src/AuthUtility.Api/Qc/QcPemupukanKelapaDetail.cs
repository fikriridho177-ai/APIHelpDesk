using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Qc;

public static class QcPemupukanKelapaDetail
{
    public const string FormCode = "QC-PEMUPUKAN-KLP";
    public const int MaxRows = 44;
    private static readonly string[] Factors =
        ["tertinggalPemupukan", "pupukMenggumpal", "piringanGulma", "piringanSerasah", "dosisTidakRata", "penempatanNonStandar"];

    public record RawRow(int RowNo, string NomorJalur, int JumlahPohon, int TertinggalPemupukan, int PupukMenggumpal,
        int PiringanGulma, int PiringanSerasah, int DosisTidakRata, int PenempatanNonStandar, string? Keterangan);
    public record ViewRow(int RowNo, string NomorJalur, int JumlahPohon, int TertinggalPemupukan, int PupukMenggumpal,
        int PiringanGulma, int PiringanSerasah, int DosisTidakRata, int PenempatanNonStandar, string? Keterangan,
        long TotalNonSpec, decimal PersenNonSpec);
    public record Recap(int? Halaman, int JumlahSampel, long JumlahPohon, long TertinggalPemupukan, long PupukMenggumpal,
        long PiringanGulma, long PiringanSerasah, long DosisTidakRata, long PenempatanNonStandar,
        long TotalNonSpec, decimal PersenNonSpec);

    public static bool TryParse(JsonElement? data, out List<RawRow> rows, out string? error)
    {
        rows = [];
        error = null;
        if (data is not { ValueKind: JsonValueKind.Object } root ||
            !root.TryGetProperty("samples", out var samples) || samples.ValueKind != JsonValueKind.Array ||
            samples.GetArrayLength() is < 1 or > MaxRows)
        {
            error = $"Isi 1 sampai {MaxRows} baris sampel Pemupukan Kelapa.";
            return false;
        }
        foreach (var item in samples.EnumerateArray())
        {
            var index = rows.Count + 1;
            if (item.ValueKind != JsonValueKind.Object)
            {
                error = $"Sampel Pemupukan Kelapa baris {index} tidak valid.";
                return false;
            }
            var jalur = Text(item, "nomorJalur");
            var note = Text(item, "keterangan");
            if (string.IsNullOrEmpty(jalur) || jalur.Length > 50 || note?.Length > 250 ||
                !Count(item, "jumlahPohon", out var pohon) || pohon == 0)
            {
                error = $"Periksa nomor jalur, jumlah pohon sampel, dan keterangan pada baris {index}.";
                return false;
            }
            var values = new int[Factors.Length];
            for (var field = 0; field < Factors.Length; field++)
            {
                if (!Count(item, Factors[field], out values[field]) || values[field] > pohon)
                {
                    error = $"Jumlah pohon untuk setiap faktor non-spec di baris {index} harus antara nol dan jumlah pohon sampel.";
                    return false;
                }
            }
            rows.Add(new(index, jalur, pohon, values[0], values[1], values[2], values[3], values[4], values[5], note));
        }
        return true;
    }

    internal static async Task ReplaceAsync(AppDbContext db, long id, IReadOnlyList<RawRow> rows, CancellationToken ct)
    {
        await db.Database.ExecuteSqlInterpolatedAsync($"""DELETE FROM "TrnQcInspSampelPemupukanKelapa" WHERE "InspectionId" = {id}""", ct);
        var json = JsonSerializer.Serialize(rows);
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "TrnQcInspSampelPemupukanKelapa"
                ("InspectionId", "RowNo", "NomorJalur", "JumlahPohon", "TertinggalPemupukan", "PupukMenggumpal",
                 "PiringanGulma", "PiringanSerasah", "DosisTidakRata", "PenempatanNonStandar", "Keterangan")
            SELECT {id}, r.* FROM jsonb_to_recordset(CAST({json} AS jsonb))
                AS r("RowNo" int, "NomorJalur" text, "JumlahPohon" int, "TertinggalPemupukan" int, "PupukMenggumpal" int,
                     "PiringanGulma" int, "PiringanSerasah" int, "DosisTidakRata" int, "PenempatanNonStandar" int, "Keterangan" text)
            """, ct);
    }

    public static async Task<JsonDocument> ReadAsync(AppDbContext db, long id, string? header, CancellationToken ct)
    {
        var rows = await db.Database.SqlQuery<ViewRow>($"""
            SELECT "RowNo", "NomorJalur", "JumlahPohon", "TertinggalPemupukan", "PupukMenggumpal", "PiringanGulma",
                   "PiringanSerasah", "DosisTidakRata", "PenempatanNonStandar", "Keterangan", "TotalNonSpec", "PersenNonSpec"
            FROM "vwQcPemupukanKelapaDetail" WHERE "InspectionId" = {id}
            """).OrderBy(row => row.RowNo).ToListAsync(ct);
        var recap = await db.Database.SqlQuery<Recap>($"""
            SELECT "Halaman", "JumlahSampel", "JumlahPohon", "TertinggalPemupukan", "PupukMenggumpal",
                   "PiringanGulma", "PiringanSerasah", "DosisTidakRata", "PenempatanNonStandar", "TotalNonSpec", "PersenNonSpec"
            FROM "vwQcPemupukanKelapaRekap" WHERE "InspectionId" = {id}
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
