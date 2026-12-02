using System.Globalization;
using System.Runtime.CompilerServices;
using System.Text.Json;
using System.Text.Json.Nodes;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Qc;

// Hanya definisi C# statis yang memasok nama tabel/kolom. Data pengguna selalu parameter SQL.
internal sealed class QcConfiguredGrid(
    string label, string table, string detailView, string recapView, string rowKey, int maxRows,
    QcConfiguredGrid.Field[] fields, string[] headerFields,
    Func<JsonObject, string?>? check = null)
{
    internal enum Kind { Text, Integer, Numeric, Month, Time }
    internal record Field(string Key, string Column, Kind Type, int MaxLength = 0, string[]? Choices = null, bool Optional = false)
    {
        internal string SqlType => Type switch
        {
            Kind.Integer => "int",
            Kind.Numeric => "numeric",
            Kind.Month => "date",
            Kind.Time => "time",
            _ => "text"
        };
    }

    internal bool TryPrepare(JsonElement? data, out QcTypedGrid.Change? change, out string? error)
    {
        change = null;
        error = null;
        if (data is not { ValueKind: JsonValueKind.Object } root ||
            !root.TryGetProperty(rowKey, out var rows) || rows.ValueKind != JsonValueKind.Array ||
            rows.GetArrayLength() < 1 || rows.GetArrayLength() > maxRows)
        {
            error = $"Isi 1 sampai {maxRows} baris {label}.";
            return false;
        }

        var raw = new JsonArray();
        foreach (var row in rows.EnumerateArray())
        {
            var index = raw.Count + 1;
            if (row.ValueKind != JsonValueKind.Object)
            {
                error = $"Baris {index} {label} tidak valid.";
                return false;
            }
            var values = new JsonObject { ["RowNo"] = index };
            foreach (var field in fields)
            {
                var present = row.TryGetProperty(field.Key, out var input) &&
                    input.ValueKind != JsonValueKind.Null &&
                    !(input.ValueKind == JsonValueKind.String && string.IsNullOrWhiteSpace(input.GetString()));
                if (!present && field.Optional) continue;
                if (!present || ParseValue(input, field) is not { } value)
                {
                    error = $"Periksa kolom {field.Key} pada baris {index} {label}.";
                    return false;
                }
                values[field.Column] = value;
            }
            if (check?.Invoke(values) is { } reason)
            {
                error = $"Baris {index} {label}: {reason}";
                return false;
            }
            raw.Add(values);
        }
        var header = new JsonObject();
        foreach (var key in headerFields)
        {
            if (root.TryGetProperty(key, out var value) && value.ValueKind is JsonValueKind.String or JsonValueKind.Number)
                header[key] = JsonNode.Parse(value.GetRawText());
        }
        change = new(header.ToJsonString(), (db, id, ct) => WriteAsync(db, id, raw.ToJsonString(), ct));
        return true;
    }

    private async Task WriteAsync(AppDbContext db, long id, string json, CancellationToken ct)
    {
        await db.Database.ExecuteSqlInterpolatedAsync(
            FormattableStringFactory.Create($"DELETE FROM \"{table}\" WHERE \"InspectionId\" = {{0}}", id), ct);
        var columns = string.Join(", ", fields.Select(f => $"\"{f.Column}\""));
        var typed = string.Join(", ", fields.Select(f => $"\"{f.Column}\" {f.SqlType}"));
        await db.Database.ExecuteSqlInterpolatedAsync(FormattableStringFactory.Create($$"""
            INSERT INTO "{{table}}" ("InspectionId", "RowNo", {{columns}})
            SELECT {0}, r.* FROM jsonb_to_recordset(CAST({1} AS jsonb)) AS r("RowNo" int, {{typed}})
            """, id, json), ct);
    }

    internal async Task<JsonDocument> ReadAsync(AppDbContext db, long id, string? header, CancellationToken ct)
    {
        var data = header == null ? new JsonObject() : JsonNode.Parse(header) as JsonObject ?? new();
        var rows = await db.Database.SqlQuery<string>(FormattableStringFactory.Create($$"""
            SELECT (to_jsonb(s) - 'InspectionId')::text AS "Value"
            FROM "{{detailView}}" s WHERE s."InspectionId" = {0} ORDER BY s."RowNo"
            """, id)).ToListAsync(ct);
        if (rows.Count == 0 && data[rowKey] is JsonArray) return JsonDocument.Parse(data.ToJsonString());

        var sums = await db.Database.SqlQuery<string>(FormattableStringFactory.Create($$"""
            SELECT (to_jsonb(s) - 'InspectionId')::text AS "Value"
            FROM "{{recapView}}" s WHERE s."InspectionId" = {0}
            """, id)).ToListAsync(ct);
        var recap = sums.Select(CamelObject).ToList();
        data[rowKey] = new JsonArray(rows.Select(row => (JsonNode)CamelObject(row)).ToArray());
        data["rekap"] = recap.SingleOrDefault(row => row["halaman"] == null);
        data["rekapHalaman"] = new JsonArray(recap.Where(row => row["halaman"] != null)
            .OrderBy(row => row["halaman"]!.GetValue<int>()).Select(row => (JsonNode)row).ToArray());
        return JsonDocument.Parse(data.ToJsonString());
    }

    internal Task<JsonDocument?> ReadRawAsync(AppDbContext db, long id, string? header, CancellationToken ct) =>
        ReadRawAsync(db, id, header, table, rowKey, ct);

    internal static async Task<JsonDocument?> ReadRawAsync(AppDbContext db, long id, string? header,
        string table, string rowKey, CancellationToken ct, Action<JsonObject>? normalize = null)
    {
        var data = header == null ? new JsonObject() : JsonNode.Parse(header) as JsonObject ?? new();
        if (data[rowKey] is JsonArray { Count: > 0 }) return JsonDocument.Parse(data.ToJsonString());

        var rows = await db.Database.SqlQuery<string>(FormattableStringFactory.Create($$"""
            SELECT (to_jsonb(s) - 'InspectionId' - 'Id')::text AS "Value"
            FROM "{{table}}" s WHERE s."InspectionId" = {0} ORDER BY s."RowNo"
            """, id)).ToListAsync(ct);
        if (rows.Count == 0) return null;

        var samples = new JsonArray();
        foreach (var row in rows)
        {
            var sample = CamelObject(row);
            normalize?.Invoke(sample);
            samples.Add(sample);
        }
        data[rowKey] = samples;
        return JsonDocument.Parse(data.ToJsonString());
    }

    private static JsonObject CamelObject(string json)
    {
        var input = JsonNode.Parse(json)!.AsObject();
        var fields = input.Select(p => KeyValuePair.Create(
            JsonNamingPolicy.CamelCase.ConvertName(p.Key), p.Value?.DeepClone()));
        return new JsonObject(fields);
    }

    private static JsonNode? ParseValue(JsonElement input, Field field)
    {
        if (input.ValueKind is not (JsonValueKind.Number or JsonValueKind.String)) return null;
        var value = input.ToString().Trim();
        return field.Type switch
        {
            Kind.Text when value.Length > 0 && value.Length <= field.MaxLength &&
                (field.Choices == null || field.Choices.Contains(value, StringComparer.Ordinal)) => JsonValue.Create(value),
            Kind.Integer when int.TryParse(value, NumberStyles.None, CultureInfo.InvariantCulture, out var count) => JsonValue.Create(count),
            Kind.Numeric when decimal.TryParse(value.Replace(',', '.'), NumberStyles.AllowDecimalPoint, CultureInfo.InvariantCulture, out var number)
                && number <= 999999999.999m && decimal.Round(number, 3) == number => JsonValue.Create(number),
            Kind.Month when DateOnly.TryParseExact(value.Length == 7 ? value + "-01" : value, "yyyy-MM-dd",
                CultureInfo.InvariantCulture, DateTimeStyles.None, out var date) => JsonValue.Create(date.ToString("yyyy-MM-01", CultureInfo.InvariantCulture)),
            Kind.Time when TimeOnly.TryParseExact(value, ["HH:mm", "HH:mm:ss"],
                CultureInfo.InvariantCulture, DateTimeStyles.None, out var time) => JsonValue.Create(time.ToString("HH:mm:ss", CultureInfo.InvariantCulture)),
            _ => null
        };
    }
}
