using System.Security.Claims;
using AuthUtility.Api.Wad;
using AuthUtility.Application.Interfaces;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

// Pekerjaan lapangan WAD: penugasan, eksekusi oleh petugas, dan verifikasi hasil.
// Endpoint aksi (start/submit/verify/cancel) satu-satunya jalan mengubah status;
// PUT hanya mengubah rencana pekerjaan.
[ApiController]
[Route("api/wad")]
[Authorize]
public class WadWorkOrdersController(
    AppDbContext db,
    IPermissionService permissions,
    ILogger<WadWorkOrdersController> logger
) : ControllerBase
{
    private const string WorkMenu = "WAD_ECS_PEKERJAAN";

    private int CurrentUserId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

    /* =========================================================
       BACA
    ========================================================= */

    [HttpGet("pekerjaan")]
    public async Task<IActionResult> List([FromQuery] WadWorkOrderQuery? query, CancellationToken ct)
    {
        var actor = await ReaderAsync(ct);
        if (actor == null) return Forbid();
        return await Send(WadWorkOrderService.ListAsync(db, actor, query, ct), ct);
    }

    [HttpGet("pekerjaan/dashboard")]
    public async Task<IActionResult> Dashboard(CancellationToken ct)
    {
        var actor = await ReaderAsync(ct);
        if (actor == null) return Forbid();
        return await Send(WadWorkOrderService.DashboardAsync(db, actor, ct), ct);
    }

    [HttpGet("pekerjaan/{id:long}")]
    public async Task<IActionResult> Detail(long id, CancellationToken ct)
    {
        var actor = await ReaderAsync(ct);
        if (actor == null) return Forbid();
        return await Send(WadWorkOrderService.DetailAsync(db, actor, id, ct), ct);
    }

    /* =========================================================
       PERENCANAAN
    ========================================================= */

    [HttpPost("pekerjaan")]
    public async Task<IActionResult> Create([FromBody] WadWorkOrderInput input, CancellationToken ct)
    {
        if (!await Can(MenuPermission.Create)) return Forbid();
        var actor = await ReaderAsync(ct);
        if (actor == null) return Forbid();
        return await Send(WadWorkOrderService.CreateAsync(db, actor, input, ct), ct);
    }

    [HttpPut("pekerjaan/{id:long}")]
    public async Task<IActionResult> Update(long id, [FromBody] WadWorkOrderInput input, CancellationToken ct)
    {
        var actor = await WriterAsync(ct);
        if (actor == null) return Forbid();
        return await Send(WadWorkOrderService.UpdateAsync(db, actor, id, input, ct), ct);
    }

    [HttpPost("pekerjaan/{id:long}/assign")]
    public async Task<IActionResult> Assign(
        long id, [FromBody] WadWorkOrderAssignInput input, CancellationToken ct)
    {
        var actor = await WriterAsync(ct);
        if (actor == null) return Forbid();
        return await Send(WadWorkOrderService.AssignAsync(db, actor, id, input, ct), ct);
    }

    [HttpPost("pekerjaan/{id:long}/cancel")]
    public async Task<IActionResult> Cancel(
        long id, [FromBody] WadWorkOrderCancelInput? input, CancellationToken ct)
    {
        var actor = await WriterAsync(ct);
        if (actor == null) return Forbid();
        return await Send(WadWorkOrderService.CancelAsync(db, actor, id, input, ct), ct);
    }

    /* =========================================================
       PELAKSANAAN LAPANGAN
    ========================================================= */

    [HttpPost("pekerjaan/{id:long}/start")]
    public async Task<IActionResult> Start(
        long id, [FromBody] WadWorkOrderNoteInput? input, CancellationToken ct)
    {
        var actor = await ReaderAsync(ct);
        if (actor == null) return Forbid();
        return await Send(WadWorkOrderService.StartAsync(db, actor, id, input, ct), ct);
    }

    [HttpPost("pekerjaan/{id:long}/submit")]
    public async Task<IActionResult> Submit(
        long id, [FromBody] WadWorkOrderSubmitInput input, CancellationToken ct)
    {
        var actor = await ReaderAsync(ct);
        if (actor == null) return Forbid();
        return await Send(WadWorkOrderService.SubmitAsync(db, actor, id, input, ct), ct);
    }

    [HttpPost("pekerjaan/{id:long}/verify")]
    public async Task<IActionResult> Verify(
        long id, [FromBody] WadWorkOrderVerifyInput input, CancellationToken ct)
    {
        var actor = await ReaderAsync(ct);
        if (actor == null) return Forbid();
        if (!actor.CanVerify)
        {
            logger.LogInformation(
                "Pengguna {UserId} mencoba memverifikasi pekerjaan {WorkOrderId} tanpa hak verifikasi",
                CurrentUserId, id);
            return Forbid();
        }

        return await Send(WadWorkOrderService.VerifyAsync(db, actor, id, input, ct), ct);
    }

    /* =========================================================
       BAGIAN DALAM
    ========================================================= */

    private Task<bool> Can(MenuPermission permission) =>
        permissions.HasPermissionAsync(User, WorkMenu, permission);

    // Hak baca menu dipakai semua endpoint; layanan yang memotong lingkup per orang.
    private async Task<WadWorkOrderActor?> ReaderAsync(CancellationToken ct)
    {
        if (!await Can(MenuPermission.Read) && !await permissions.IsSuperAdminAsync(User)) return null;
        return await BuildActorAsync(ct);
    }

    private async Task<WadWorkOrderActor?> WriterAsync(CancellationToken ct)
    {
        var actor = await ReaderAsync(ct);
        if (actor is null) return null;
        return actor.CanUpdate || actor.IsAdmin ? actor : null;
    }

    private async Task<WadWorkOrderActor> BuildActorAsync(CancellationToken ct)
    {
        var isAdmin = await permissions.IsSuperAdminAsync(User);
        var name = await db.Users.AsNoTracking()
            .Where(x => x.Id == CurrentUserId)
            .Select(x => x.Name)
            .FirstOrDefaultAsync(ct)
            ?? User.Identity?.Name
            ?? "Sistem";

        return new WadWorkOrderActor(
            CurrentUserId,
            name,
            isAdmin || await Can(MenuPermission.Update),
            isAdmin || await Can(MenuPermission.Approve),
            isAdmin);
    }

    private async Task<IActionResult> Send(Task<WadWorkOrderOutcome> call, CancellationToken ct)
    {
        WadWorkOrderOutcome outcome;
        try
        {
            outcome = await call;
        }
        catch (DbUpdateConcurrencyException)
        {
            // Dua petugas menyimpan bersamaan: pihak yang kalah diminta memuat ulang,
            // bukan menimpa pekerjaan yang baru masuk.
            return Conflict(new { message = "Pekerjaan sudah diubah pihak lain. Muat ulang halaman lalu ulangi." });
        }
        catch (Exception error) when (error is not OperationCanceledException)
        {
            logger.LogError(error, "Gagal memproses pekerjaan lapangan WAD untuk pengguna {UserId}", CurrentUserId);
            return StatusCode(500, new { message = "Perubahan pekerjaan gagal disimpan. Coba lagi." });
        }

        return outcome.StatusHttp switch
        {
            400 => BadRequest(new { message = outcome.Message }),
            403 => Forbid(),
            404 => NotFound(),
            409 => Conflict(new { message = outcome.Message }),
            _ => Ok(outcome.Data),
        };
    }
}
