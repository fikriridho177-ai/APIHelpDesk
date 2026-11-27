using System.Globalization;
using System.Text.Json;
using System.Text.Json.Nodes;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Qc;

public static class QcPlNenasDetail
{
    public const string FormCode = "QC-PL-NNS";
    public const int MaxRows = 40;

    public record RawRow(int RowNo, string NomorJalur, decimal LuasSampelM2, decimal LuasGulmaM2, int BatangSisa,
        int TunasanMahkota, decimal JarakSampahCm, bool AlangAlangHidup, string? Keterangan);
    public record ViewRow(int RowNo, string NomorJalur, decimal LuasSampelM2, decimal LuasGulmaM2, int BatangSisa,
        int TunasanMahkota, decimal JarakSampahCm, bool AlangAlangHidup, string? Keterangan, decimal PersenGulma);
    public record Recap(int JumlahSampel, decimal LuasSampelM2, decimal LuasGulmaM2, decimal PersenGulma, long BatangSisa,
        long TunasanMahkota, decimal RataJarakSampahCm, int JumlahJarakNonSpec, int JumlahAlangAlangHidup);

    public static bool TryParse(JsonElement? data, out List<RawRow> rows, out string? error)
    {
        rows = [];
        error = null;
        if (data is not { ValueKind: JsonValueKind.Object } root ||
            !root.TryGetProperty("samples", out var samples) || samples.ValueKind != JsonValueKind.Array ||
            samples.GetArrayLength() is < 1 or > MaxRows)
        {
            error = $"Isi 1 sampai {MaxRows} baris sampel PL Nenas.";
            return false;
        }

        foreach (var item in samples.EnumerateArray())
        {
            var index = rows.Count + 1;
            if (item.ValueKind != JsonValueKind.Object)
            {
                error = $"Sampel PL Nenas baris {index} tidak valid.";
                return false;
            }

            var jalur = Text(item, "nomorJalur");
            var note = Text(item, "keterangan");
            var alang = Text(item, "alangAlangHidup")?.ToUpperInvariant();
            if (string.IsNullOrEmpty(jalur) || jalur.Length > 50 || note?.Length > 250 ||
                !Number(item, "luasSampelM2", out var luas) || luas <= 0 ||
                !Number(item, "luasGulmaM2", out var gulma) || gulma > luas ||
                !Count(item, "batangSisa", out var batang) || !Count(item, "tunasanMahkota", out var tunasan) ||
                !Number(item, "jarakSampahCm", out var jarak) || alang is not ("YA" or "TIDAK"))
            {
                error = $"Periksa jalur, angka pengukuran, dan kondisi alang-alang pada baris {index}. Luas gulma tidak boleh melebihi luas sampel.";
                return false;
            }
            rows.Add(new(index, jalur, luas, gulma, batang, tunasan, jarak, alang == "YA", note));
        }

        return true;
    }

    public static async Task ReplaceAsync(AppDbContext db, long inspectionId, IReadOnlyList<RawRow> rows, CancellationToken ct)
    {
        await db.Database.ExecuteSqlInterpolatedAsync($"""DELETE FROM "TrnQcInspSampelPlNenas" WHERE "InspectionId" = {inspectionId}""", ct);
        var json = JsonSerializer.Serialize(rows);
        await db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "TrnQcInspSampelPlNenas"
                ("InspectionId", "RowNo", "NomorJalur", "LuasSampelM2", "LuasGulmaM2", "BatangSisa",
                 "TunasanMahkota", "JarakSampahCm", "AlangAlangHidup", "Keterangan")
            SELECT {inspectionId}, r.*
            FROM jsonb_to_recordset(CAST({json} AS jsonb)) AS r("RowNo" int, "NomorJalur" text,
                "LuasSampelM2" numeric, "LuasGulmaM2" numeric, "BatangSisa" int, "TunasanMahkota" int,
                "JarakSampahCm" numeric, "AlangAlangHidup" boolean, "Keterangan" text)
            """, ct);
    }

    public static async Task<JsonDocument> ReadAsync(AppDbContext db, long id, string? header, CancellationToken ct)
    {
        var rows = await db.Database.SqlQuery<ViewRow>($"""
            SELECT "RowNo", "NomorJalur", "LuasSampelM2", "LuasGulmaM2", "BatangSisa", "TunasanMahkota",
                   "JarakSampahCm", "AlangAlangHidup", "Keterangan", "PersenGulma"
            FROM "vwQcPlNenasDetail" WHERE "InspectionId" = {id}
            """).OrderBy(x => x.RowNo).ToListAsync(ct);
        var recap = await db.Database.SqlQuery<Recap>($"""
            SELECT "JumlahSampel", "LuasSampelM2", "LuasGulmaM2", "PersenGulma", "BatangSisa",
                   "TunasanMahkota", "RataJarakSampahCm", "JumlahJarakNonSpec", "JumlahAlangAlangHidup"
            FROM "vwQcPlNenasRekap" WHERE "InspectionId" = {id}
            """).SingleOrDefaultAsync(ct);
        var data = header == null ? new JsonObject() : JsonNode.Parse(header) as JsonObject ?? new();
        var options = new JsonSerializerOptions(JsonSerializerDefaults.Web);
        data["samples"] = JsonSerializer.SerializeToNode(rows.Select(r => new
        {
            r.NomorJalur, r.LuasSampelM2, r.LuasGulmaM2, r.BatangSisa, r.TunasanMahkota, r.JarakSampahCm,
            alangAlangHidup = r.AlangAlangHidup ? "YA" : "TIDAK", r.Keterangan, r.PersenGulma
        }), options);
        data["rekap"] = JsonSerializer.SerializeToNode(recap, options);
        return JsonDocument.Parse(data.ToJsonString());
    }

    public static string HeaderOnly(JsonElement data)
    {
        var header = new JsonObject();
        foreach (var field in new[] { "tinggiPermukaanAirCm", "subpersil" })
        {
            if (data.TryGetProperty(field, out var value) && value.ValueKind is JsonValueKind.String or JsonValueKind.Number)
                header[field] = JsonNode.Parse(value.GetRawText());
        }
        return header.ToJsonString();
    }

    private static string? Text(JsonElement item, string key) =>
        item.TryGetProperty(key, out var value) && value.ValueKind is JsonValueKind.String or JsonValueKind.Number
            ? value.ToString().Trim() : null;

    private static bool Number(JsonElement item, string key, out decimal value) =>
        decimal.TryParse(Text(item, key), NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out value)
        && value <= 999999999.999m && decimal.Round(value, 3) == value;

    private static bool Count(JsonElement item, string key, out int value) =>
        int.TryParse(Text(item, key), NumberStyles.None, CultureInfo.InvariantCulture, out value);
}
