using System.Text.Json;
using AuthUtility.Api.Dashboards;
using AuthUtility.Application.DTOs.Layanan;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Layanan;

internal sealed record LynReportReadResult(
    ReportGroup Total,
    List<ReportGroup> PerDivisi,
    List<ReportGroup> PerJenis,
    List<ReportGroup> PerPrioritas,
    List<ReportMonth> PerBulan,
    List<DashboardCount> Statuses,
    List<DashboardHistory> Latest,
    List<LynReportRowDto> Rows)
{
    public List<ReportGroup> OrderedKinds() => PerJenis.OrderBy(x => x.Division, StringComparer.OrdinalIgnoreCase)
        .ThenByDescending(x => x.Total).ThenBy(x => x.Label, StringComparer.OrdinalIgnoreCase).ToList();
}

internal static class LynReportReader
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public static async Task<LynReportReadResult> ReadAsync(AppDbContext db, LayananAccess access,
        ICollection<int>? menuIds, DateTime from, DateTime to, int? kind, string? status, DateOnly today,
        string? dashboardDivision, CancellationToken ct)
    {
        var menus = JsonSerializer.Serialize(access.Menus.Values.Select(menu => new
        {
            id = menu.Id,
            name = menu.Name,
            division = dashboardDivision ?? access.GetDivisionName(menu.Id),
            queue_key = access.GetDivisionKey(menu.Id),
        }));
        var visibleMenus = menuIds?.ToArray();
        var handlerMenus = access.HandlerMenuIds();
        var departments = access.DepartmentIds.ToArray();
        var dashboard = dashboardDivision != null;
        var payload = await db.Database.SqlQuery<string>($"""
            SELECT public.fn_lyn_request_report(
                {access.UserId}, {handlerMenus}, {access.AllDepartments}, {departments},
                {visibleMenus}::integer[], {menus}::jsonb, {from}, {to}, {kind}::integer,
                {status}::text, {today}, {dashboard}
            )::text AS "Value"
            """).SingleAsync(ct);

        return JsonSerializer.Deserialize<LynReportReadResult>(payload, JsonOptions)
            ?? throw new InvalidOperationException("Hasil query laporan layanan kosong.");
    }
}
