using System.Data;
using System.Security.Claims;
using AuthUtility.Api.Gis;
using AuthUtility.Api.Sensus;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Caching.Memory;

namespace AuthUtility.Api.Controllers;

[Authorize]
[ApiController]
[Route("api/workflow-notifications")]
[GisHelpDeskWrite]
public class WorkflowNotificationsController(
    AppDbContext db,
    PKBPayrollDbContext payroll,
    IPermissionService permissions,
    IMemoryCache cache,
    IConfiguration configuration,
    ILogger<WorkflowNotificationsController> logger) : ControllerBase
{
    private const string GisReceiptStream = "GIS_TICKET";
    private int UserId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);
    public sealed class Notice
    {
        public string Stream { get; init; } = "";
        public long EventId { get; init; }
        public long RequestId { get; init; }
        public string Kind { get; init; } = "";
        public string Title { get; init; } = "";
        public string? Company { get; init; }
        public DateTime OccurredAt { get; init; }
        public bool Read { get; init; }
        public bool Review { get; init; }
    }

    [HttpGet]
    public async Task<IActionResult> List(CancellationToken ct)
    {
        var (gis, rna) = await VisibleAsync(ct);
        var gisCount = await gis.CountAsync(x => !x.Read, ct);
        var rnaCount = await rna.CountAsync(x => !x.Read, ct);
        var items = await gis.OrderByDescending(x => x.OccurredAt).ThenByDescending(x => x.EventId).Take(40).ToListAsync(ct);
        items.AddRange(await rna.OrderByDescending(x => x.OccurredAt).ThenByDescending(x => x.EventId).Take(40).ToListAsync(ct));
        return Ok(new { unread = gisCount + rnaCount, items = items.OrderByDescending(x => x.OccurredAt).ThenByDescending(x => x.EventId).Take(40) });
    }

    [HttpPost("{stream}/{id:long}/read")]
    public async Task<IActionResult> MarkRead(string stream, long id, CancellationToken ct)
    {
        if (stream is not ("GIS" or "RNA")) return NotFound();
        var (gis, rna) = await VisibleAsync(ct);
        if (!await (stream == "GIS" ? gis : rna).AnyAsync(x => x.EventId == id, ct)) return NotFound();
        var userId = UserId;
        var receiptStream = stream == "GIS" ? GisReceiptStream : stream;
        if (db.Database.IsRelational())
            await db.Database.ExecuteSqlInterpolatedAsync($"""
                INSERT INTO "TrnWorkflowNoticeRead" ("UserId", "Stream", "EventId")
                VALUES ({userId}, {receiptStream}, {id}) ON CONFLICT DO NOTHING
                """, ct);
        else if (!await db.WorkflowNoticeReads.AnyAsync(x => x.UserId == userId && x.Stream == receiptStream && x.EventId == id, ct))
        {
            db.WorkflowNoticeReads.Add(new() { UserId = userId, Stream = receiptStream, EventId = id });
            await db.SaveChangesAsync(ct);
        }
        return NoContent();
    }

    private async Task<(IQueryable<Notice> Gis, IQueryable<Notice> Rna)> VisibleAsync(CancellationToken ct)
    {
        var id = UserId;
        var admin = await permissions.IsSuperAdminAsync(User);
        var gisRead = admin || await Has(GisController.MenuCode, MenuPermission.Read);
        var gisReview = gisRead && (admin || await Has(GisController.MenuCode, MenuPermission.Update) ||
            await Has(GisController.MenuCode, MenuPermission.Approve));
        var rnaOwn = admin || await Has(SnsMenu.Mobile, MenuPermission.Create);
        var rnaReview = admin || (await Has(SnsMenu.Approval, MenuPermission.Read) && await Has(SnsMenu.Approval, MenuPermission.Approve));
        var user = await db.Users.AsNoTracking().FirstOrDefaultAsync(x => x.Id == id && x.Active, ct);
        var companyIds = user == null || admin || !(gisReview || rnaReview)
            ? new List<int>()
            : await db.GroupCompanies.AsNoTracking().Where(x => x.GroupId == user.GroupId).Select(x => x.CompanyId).ToListAsync(ct);
        if (user?.CompanyId is int companyId) companyIds.Add(companyId);
        var aliases = admin || companyIds.Count == 0 || !(gisReview || rnaReview)
            ? Array.Empty<string>() : await ResolveCompaniesAsync(companyIds, ct);
        var rsup = aliases.Contains("RSUPPKB");
        var ghs = aliases.Contains("GHS");
        var rstm = aliases.Contains("RSTM");
        var reads = db.WorkflowNoticeReads.AsNoTracking().Where(x => x.UserId == id);

        var gis = from log in db.LynRequestLogs.AsNoTracking()
                  join edit in db.GisLayerEdits.AsNoTracking() on log.GisEditId equals (long?)edit.Id
                  join owner in db.Users.AsNoTracking() on edit.CreatedByUserId equals owner.Id into owners
                  from owner in owners.DefaultIfEmpty()
                  let submitted = log.Action == "GIS_SUBMITTED" || log.Action == "GIS_RESUBMITTED"
                  where log.Action.StartsWith("GIS_") && user != null &&
                      ((gisRead && edit.CreatedByUserId == id && !submitted) ||
                       (gisReview && edit.CreatedByUserId != id && (submitted || log.Action == "GIS_PUBLISH_FAILED") &&
                           (admin || (log.GisCompany != null ? aliases.Contains(log.GisCompany) :
                               owner != null && owner.CompanyId.HasValue && companyIds.Contains(owner.CompanyId.Value)))))
                  select new Notice
                  {
                      Stream = "GIS", EventId = log.Id, RequestId = edit.Id, Kind = log.Action.Substring(4),
                      Title = log.Note ?? edit.LayerName, Company = log.GisCompany, OccurredAt = log.CreatedAt,
                      Review = edit.CreatedByUserId != id,
                      Read = reads.Any(r => r.Stream == GisReceiptStream && r.EventId == log.Id),
                  };

        var rna = from log in db.SnsLogs.AsNoTracking()
                  join header in db.SnsHeaders.AsNoTracking() on log.HeaderId equals header.Id
                  let submitted = log.Action == "SUBMIT" || log.Action == "RESUBMIT"
                  let source = header.PersilSumber
                  let isRsup = source.StartsWith("RSUP") || source == "KLP" || source == "PNN" || source == "TNM_NNS" || source == "LHN_NNS"
                  let isGhs = source.StartsWith("GHS")
                  let isRstm = source.StartsWith("RSTM")
                  where user != null && ((rnaOwn && header.PetugasUserId == id && !submitted &&
                      (log.ToStatus == SnsStatus.Approved || log.ToStatus == SnsStatus.Rejected || log.ToStatus == SnsStatus.Revisi)) ||
                      (rnaReview && header.PetugasUserId != id && submitted && (admin || rsup && isRsup || ghs && isGhs || rstm && isRstm)))
                  select new Notice
                  {
                      Stream = "RNA", EventId = log.Id, RequestId = header.Id,
                      Kind = submitted ? (log.Action == "RESUBMIT" ? "RESUBMITTED" : "SUBMITTED")
                          : log.ToStatus == SnsStatus.Approved ? "APPROVED" :
                            log.ToStatus == SnsStatus.Rejected ? "REJECTED" : "REVISION_REQUIRED",
                      Title = header.SensusNo ?? header.PersilKode,
                      Company = isRsup ? "RSUPPKB" : isGhs ? "GHS" : isRstm ? "RSTM" : null,
                      OccurredAt = log.CreatedAt, Review = header.PetugasUserId != id,
                      Read = reads.Any(r => r.Stream == "RNA" && r.EventId == log.Id),
                  };
        return (gis, rna);
    }

    private Task<bool> Has(string menu, MenuPermission permission) => permissions.HasPermissionAsync(User, menu, permission);

    private async Task<string[]> ResolveCompaniesAsync(List<int> allowed, CancellationToken ct)
    {
        var configured = new[] { "RSUPPKB", "GHS", "RSTM" }
            .Where(code => int.TryParse(configuration[$"WorkflowNotifications:CompanyIds:{code}"], out var id) && allowed.Contains(id))
            .ToList();
        if (!cache.TryGetValue<Dictionary<int, string>>("workflow-notification-payroll-company", out var directory))
        {
            directory = [];
            try
            {
                var connection = payroll.Database.GetDbConnection();
                var opened = connection.State != ConnectionState.Open;
                if (opened) await connection.OpenAsync(ct);
                try
                {
                    await using var command = connection.CreateCommand();
                    command.CommandText = "SELECT Kode, ShortName, Nama FROM tblMstPerusahaan WHERE NotActive = 0";
                    command.CommandTimeout = 5;
                    await using var reader = await command.ExecuteReaderAsync(ct);
                    while (await reader.ReadAsync(ct))
                        if (int.TryParse(reader["Kode"]?.ToString(), out var code) &&
                            (NormalizeCompany(reader["ShortName"]?.ToString()) ?? NormalizeCompany(reader["Nama"]?.ToString())) is string alias)
                            directory[code] = alias;
                }
                finally { if (opened) await connection.CloseAsync(); }
                cache.Set("workflow-notification-payroll-company", directory, TimeSpan.FromMinutes(10));
            }
            catch (Exception e) when (e is System.Data.Common.DbException or InvalidOperationException)
            {
                logger.LogWarning(e, "Pemetaan Company notifikasi dari PKBPayroll tidak tersedia.");
                cache.Set("workflow-notification-payroll-company", directory, TimeSpan.FromMinutes(1));
            }
        }
        return configured.Concat((directory ?? []).Where(item => allowed.Contains(item.Key)).Select(item => item.Value)).Distinct().ToArray();
    }

    private static string? NormalizeCompany(string? value)
    {
        var key = string.Concat((value ?? "").ToUpperInvariant().Where(char.IsLetterOrDigit));
        return key switch
        {
            "RSUPPKB" or "RSUP" or "PULAUSAMBU" or "PTPULAUSAMBU" or "PULAUSAMBUPULAUBURUNG" or "PTPULAUSAMBUPKB" => "RSUPPKB",
            "GHS" or "GREENHOPESYNMAR" or "PTGREENHOPESYNMAR" => "GHS",
            "RSTM" => "RSTM",
            _ => null,
        };
    }
}
