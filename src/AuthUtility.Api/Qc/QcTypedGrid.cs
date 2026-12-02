using System.Text.Json;
using AuthUtility.Infrastructure.Data;

namespace AuthUtility.Api.Qc;

internal static class QcTypedGrid
{
    internal record Change(string Header, Func<AppDbContext, long, CancellationToken, Task> Write);

    internal static bool IsTyped(string? code) =>
        code is QcPlNenasDetail.FormCode or QcHormonNenasDetail.FormCode or QcPemupukanKelapaDetail.FormCode
            or QcPanenKelapaDetail.FormCode or QcPanenKelapaDetail.RstmFormCode || QcConfiguredForms.Find(code) != null;

    internal static bool TryPrepare(string? code, JsonElement? data, out Change? change, out string? error)
    {
        change = null;
        error = null;
        if (QcConfiguredForms.Find(code) is { } configured)
            return configured.TryPrepare(data, out change, out error);
        switch (code)
        {
            case QcPlNenasDetail.FormCode:
                if (!QcPlNenasDetail.TryParse(data, out var plRows, out error)) return false;
                change = new(QcPlNenasDetail.HeaderOnly(data!.Value),
                    (db, id, ct) => QcPlNenasDetail.ReplaceAsync(db, id, plRows, ct));
                break;
            case QcHormonNenasDetail.FormCode:
                if (!QcHormonNenasDetail.TryParse(data, out var hormonRows, out error)) return false;
                change = new(SubparcelHeader(data!.Value), (db, id, ct) => QcHormonNenasDetail.ReplaceAsync(db, id, hormonRows, ct));
                break;
            case QcPemupukanKelapaDetail.FormCode:
                if (!QcPemupukanKelapaDetail.TryParse(data, out var pemupukanRows, out error)) return false;
                change = new(SubparcelHeader(data!.Value), (db, id, ct) => QcPemupukanKelapaDetail.ReplaceAsync(db, id, pemupukanRows, ct));
                break;
            case QcPanenKelapaDetail.FormCode:
            case QcPanenKelapaDetail.RstmFormCode:
                if (!QcPanenKelapaDetail.TryParse(code == QcPanenKelapaDetail.RstmFormCode, data, out var panenRows, out error))
                    return false;
                var header = JsonSerializer.Serialize(data!.Value.EnumerateObject()
                    .Where(p => p.Name is "subpersil" or "kriteriaPenerimaan" or "namaPemborong" or "namaMandor")
                    .Where(p => p.Value.ValueKind == JsonValueKind.String)
                    .ToDictionary(p => p.Name, p => p.Value.GetString()));
                change = new(header, (db, id, ct) => QcPanenKelapaDetail.ReplaceAsync(db, id, panenRows, ct));
                break;
        }
        return true;
    }

    internal static Task<JsonDocument> ReadAsync(string? code, AppDbContext db, long id, string? header, CancellationToken ct) =>
        code switch
        {
            QcPlNenasDetail.FormCode => QcPlNenasDetail.ReadAsync(db, id, header, ct),
            QcHormonNenasDetail.FormCode => QcHormonNenasDetail.ReadAsync(db, id, header, ct),
            QcPemupukanKelapaDetail.FormCode => QcPemupukanKelapaDetail.ReadAsync(db, id, header, ct),
            QcPanenKelapaDetail.FormCode or QcPanenKelapaDetail.RstmFormCode => QcPanenKelapaDetail.ReadAsync(db, id, header, ct),
            _ => QcConfiguredForms.Find(code)?.ReadAsync(db, id, header, ct)
                ?? throw new ArgumentException("Form grid QC tidak dikenal.", nameof(code))
        };

    internal static Task<JsonDocument?> ReadRawAsync(string? code, AppDbContext db, long id, string? header, CancellationToken ct)
    {
        if (QcConfiguredForms.Find(code) is { } configured)
            return configured.ReadRawAsync(db, id, header, ct);

        var table = code switch
        {
            QcPlNenasDetail.FormCode => "TrnQcInspSampelPlNenas",
            QcHormonNenasDetail.FormCode => "TrnQcInspSampelHormonNenas",
            QcPemupukanKelapaDetail.FormCode => "TrnQcInspSampelPemupukanKelapa",
            QcPanenKelapaDetail.FormCode or QcPanenKelapaDetail.RstmFormCode => "TrnQcInspSampelPanenKelapa",
            _ => null,
        };
        if (table is null) return Task.FromResult<JsonDocument?>(null);

        return QcConfiguredGrid.ReadRawAsync(db, id, header, table, "samples", ct,
            code == QcPlNenasDetail.FormCode ? row =>
            {
                if (row["alangAlangHidup"] is { } flag)
                    row["alangAlangHidup"] = flag.GetValue<bool>() ? "YA" : "TIDAK";
            } : null);
    }

    private static string SubparcelHeader(JsonElement data) =>
        data.TryGetProperty("subpersil", out var subpersil) && subpersil.ValueKind == JsonValueKind.String
            ? JsonSerializer.Serialize(new { subpersil = subpersil.GetString() }) : "{}";
}
