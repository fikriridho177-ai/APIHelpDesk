using System.Globalization;
using System.Security.Claims;
using AuthUtility.Api.Qc;
using AuthUtility.Application.Interfaces;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/qc/monitoring")]
public class QcMonitoringController(AppDbContext db) : ControllerBase
{
    public record Trend(int PeriodYear, int PeriodMonth, string FormCode, string FormName, decimal? PersenNonSpec);
    public record ParcelRecap(int PeriodYear, int PeriodMonth, string FormCode, string FormName, string Commodity,
        string? WilayahKode, string? PersilKode, int JumlahInspeksi, decimal? NonSpec, decimal? Total, decimal? PersenNonSpec);
    public record Coverage(string Commodity, string? WilayahKode, long Total, long Sudah);
    public record Missing(string Sumber, string PersilId, string PersilKode, string? WilayahKode, string Commodity);
    public record Approval(long InspectionId, string? InspectionNo, string FormName, string? WilayahKode,
        int CurrentApprovalLevel, string? StepLabel, int UmurHari);
    public record Finding(long Id, string? FindingNo, long InspectionId, string? InspectionNo, string? WilayahKode,
        string Status, string Severity, int UmurHari, int? TerlambatHari);

    [HttpGet("bulanan")]
    public async Task<IActionResult> Monthly(string? from, string? to, string? wilayah, string? commodity,
        string? formCode, bool export = false, CancellationToken ct = default)
    {
        if (!int.TryParse(User.FindFirstValue(ClaimTypes.NameIdentifier), out var userId)) return Unauthorized();
        var access = await QcAccess.LoadAsync(db, userId);
        if (access == null || !access.Has(QcAccess.MenuMonitoring, MenuPermission.View) ||
            !access.Has(QcAccess.MenuMonitoring, MenuPermission.Read) ||
            (!access.IsHandler && !access.IsSuperAdmin))
            return Forbid();
        var canExport = access.IsSuperAdmin || access.Has(QcAccess.MenuMonitoring, MenuPermission.Export) ||
            access.Has(QcAccess.MenuReport, MenuPermission.Export);
        if (export && !canExport) return Forbid();

        var now = DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7));
        var start = Period(from, new DateOnly(now.Year, now.Month, 1).AddMonths(-5));
        var end = Period(to, now);
        if (start == null || end == null || start.Value.Year is < 2000 or > 2100 || end.Value.Year is < 2000 or > 2100)
            return BadRequest(new { message = "Periode monitoring harus berformat tahun dan bulan yang valid." });
        var lower = start.Value.Year * 12 + start.Value.Month;
        var upper = end.Value.Year * 12 + end.Value.Month;
        if (upper < lower || upper - lower >= 12)
            return BadRequest(new { message = "Pilih rentang monitoring maksimal 12 bulan." });

        wilayah = wilayah?.Trim() ?? "";
        commodity = commodity?.Trim().ToUpperInvariant() ?? "";
        formCode = formCode?.Trim().ToUpperInvariant() ?? "";
        if (commodity is not ("" or "NANAS" or "KELAPA") || wilayah.Length > 50 || formCode.Length > 64)
            return BadRequest(new { message = "Filter monitoring tidak valid." });

        var trend = await db.Database.SqlQuery<Trend>($"""
            SELECT "PeriodYear", "PeriodMonth", "FormCode", max("FormName") AS "FormName",
                   ROUND(100 * SUM("NonSpec") / NULLIF(SUM("Total"), 0), 2) AS "PersenNonSpec"
            FROM "vwQcRekapWilayahBulanan"
            WHERE "PeriodYear" * 12 + "PeriodMonth" BETWEEN {lower} AND {upper}
              AND ({wilayah} = '' OR "WilayahKode" = {wilayah})
              AND ({commodity} = '' OR "Commodity" = {commodity})
              AND ({formCode} = '' OR "FormCode" = {formCode})
            GROUP BY "PeriodYear", "PeriodMonth", "FormCode"
            """).OrderBy(x => x.PeriodYear).ThenBy(x => x.PeriodMonth).ThenBy(x => x.FormCode).ToListAsync(ct);
        var recap = await db.Database.SqlQuery<ParcelRecap>($"""
            SELECT "PeriodYear", "PeriodMonth", "FormCode", "FormName", "Commodity", "WilayahKode", "PersilKode",
                   "JumlahInspeksi", "NonSpec", "Total", "PersenNonSpec"
            FROM "vwQcRekapWilayahBulanan"
            WHERE "PeriodYear" * 12 + "PeriodMonth" BETWEEN {lower} AND {upper}
              AND ({wilayah} = '' OR "WilayahKode" = {wilayah})
              AND ({commodity} = '' OR "Commodity" = {commodity})
              AND ({formCode} = '' OR "FormCode" = {formCode})
            """).OrderByDescending(x => x.PeriodYear).ThenByDescending(x => x.PeriodMonth)
            .ThenBy(x => x.FormCode).ThenBy(x => x.WilayahKode).ThenBy(x => x.PersilKode)
            .Take(export ? 5001 : 101).ToListAsync(ct);
        var coverage = await db.Database.SqlQuery<Coverage>($"""
            SELECT "Commodity", "WilayahKode", COUNT(*) AS "Total",
                   COUNT(*) FILTER (WHERE "SudahDiinspeksi") AS "Sudah"
            FROM "vwQcCoverage"
            WHERE "PeriodYear" = {end.Value.Year} AND "PeriodMonth" = {end.Value.Month}
              AND ({wilayah} = '' OR "WilayahKode" = {wilayah})
              AND ({commodity} = '' OR "Commodity" = {commodity})
            GROUP BY "Commodity", "WilayahKode"
            """).OrderBy(x => x.Commodity).ThenBy(x => x.WilayahKode).ToListAsync(ct);
        var missing = await db.Database.SqlQuery<Missing>($"""
            SELECT "Sumber", "PersilId", "PersilKode", "WilayahKode", "Commodity"
            FROM "vwQcCoverage"
            WHERE "PeriodYear" = {end.Value.Year} AND "PeriodMonth" = {end.Value.Month} AND NOT "SudahDiinspeksi"
              AND ({wilayah} = '' OR "WilayahKode" = {wilayah})
              AND ({commodity} = '' OR "Commodity" = {commodity})
            """).OrderBy(x => x.WilayahKode).ThenBy(x => x.Sumber).ThenBy(x => x.PersilKode).ThenBy(x => x.PersilId)
            .Take(export ? 5001 : 101).ToListAsync(ct);
        var approvals = await db.Database.SqlQuery<Approval>($"""
            SELECT "InspectionId", "InspectionNo", "FormName", "WilayahKode", "CurrentApprovalLevel", "StepLabel", "UmurHari"
            FROM "vwQcApprovalPending"
            WHERE "PeriodYear" * 12 + "PeriodMonth" BETWEEN {lower} AND {upper}
              AND ({wilayah} = '' OR "WilayahKode" = {wilayah})
              AND ({commodity} = '' OR "Commodity" = {commodity})
              AND ({formCode} = '' OR "FormCode" = {formCode})
            """).OrderByDescending(x => x.UmurHari).ThenBy(x => x.InspectionId).Take(export ? 5001 : 101).ToListAsync(ct);
        var findings = await db.Database.SqlQuery<Finding>($"""
            SELECT f."Id", f."FindingNo", f."InspectionId", f."InspectionNo", f."WilayahKode", f."Status", f."Severity",
                   f."UmurHari", f."TerlambatHari"
            FROM "vwQcFindingAging" f JOIN "vwQcMonitoringHeader" h USING ("InspectionId")
            WHERE f."PeriodYear" * 12 + f."PeriodMonth" BETWEEN {lower} AND {upper}
              AND ({wilayah} = '' OR f."WilayahKode" = {wilayah})
              AND ({commodity} = '' OR f."Commodity" = {commodity})
              AND ({formCode} = '' OR h."FormCode" = {formCode})
            """).OrderByDescending(x => x.TerlambatHari ?? 0).ThenByDescending(x => x.UmurHari).ThenBy(x => x.Id)
            .Take(export ? 5001 : 101).ToListAsync(ct);
        var limit = export ? 5000 : 100;
        return Ok(new
        {
            trend, coverage, canExport, limit, coveragePeriod = end.Value.ToString("yyyy-MM", CultureInfo.InvariantCulture),
            recap = recap.Take(limit), missing = missing.Take(limit),
            approvals = approvals.Take(limit), findings = findings.Take(limit),
            truncated = new { recap = recap.Count > limit, missing = missing.Count > limit,
                approvals = approvals.Count > limit, findings = findings.Count > limit }
        });
    }

    private static DateOnly? Period(string? value, DateOnly fallback) =>
        string.IsNullOrWhiteSpace(value) ? fallback :
            DateOnly.TryParseExact(value + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture,
                DateTimeStyles.None, out var month) ? month : null;
}
