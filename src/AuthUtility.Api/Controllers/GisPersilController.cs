using AuthUtility.Api.Gis;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

// Master persil hasil sync SQL Server (read-only source) + pemicu sync manual.
// Seluruh tulis hanya terjadi di PostgreSQL helpdeskasd.
[ApiController]
[Route("api/gis")]
[Authorize]
public class GisPersilController(
    AppDbContext db,
    PersilMasterSyncService sync,
    IPermissionService permissions) : ControllerBase
{
    private const string GisMenu = "GIS_PETA";
    private static readonly string[] WadFieldMenus =
    [
        "WAD_ECS_LAHAN_TERGENANG", "WAD_ECS_PENGAMATAN_AIR", "WAD_ECS_SUBSIDEN_GAMBUT",
    ];

    // Daftar persil untuk pilihan tervalidasi (form WAD, editor GIS).
    [HttpGet("persil")]
    public async Task<IActionResult> List(
        [FromQuery] string? q,
        [FromQuery] string? wilayah,
        [FromQuery] string? sumber,
        [FromQuery] string? komoditas,
        [FromQuery] bool onlyActive = true,
        [FromQuery] int limit = 50,
        CancellationToken ct = default)
    {
        if (!await CanReadAsync()) return Forbid();

        limit = Math.Clamp(limit, 1, 500);
        var query = db.PersilMasters.AsNoTracking().AsQueryable();
        if (onlyActive) query = query.Where(x => x.Aktif);
        if (!string.IsNullOrWhiteSpace(wilayah)) query = query.Where(x => x.KodeWilayah == wilayah.Trim());
        if (!string.IsNullOrWhiteSpace(sumber)) query = query.Where(x => x.Sumber == sumber.Trim().ToUpperInvariant());
        if (!string.IsNullOrWhiteSpace(komoditas)) query = query.Where(x => x.Komoditas == komoditas.Trim().ToUpperInvariant());
        if (!string.IsNullOrWhiteSpace(q))
        {
            var term = q.Trim().ToLower();
            query = query.Where(x =>
                x.KodePersil.ToLower().Contains(term)
                || (x.NamaPersil != null && x.NamaPersil.ToLower().Contains(term))
                || (x.Kcb != null && x.Kcb.ToLower().Contains(term)));
        }

        // Satu kode bisa ada di beberapa sumber; setiap kandidat ditampilkan agar asal sumber jelas.
        // Konsumen wajib memilih baris (Id) dan tidak boleh mengandalkan kode saja.
        var rows = await query
            .OrderBy(x => x.KodePersil).ThenBy(x => x.Sumber)
            .Take(limit)
            .Select(x => new
            {
                x.Id, x.Sumber, x.KodePersil, x.NamaPersil, x.Komoditas,
                x.KodeWilayah, x.KodeAfdeling, x.LuasHa, x.StatusLahan,
                x.Latitude, x.Longitude, x.Aktif, x.SyncedAt,
            })
            .ToListAsync(ct);

        return Ok(new { items = rows, lastSyncedAt = rows.Select(r => (DateTime?)r.SyncedAt).DefaultIfEmpty().Max() });
    }

    // Pemicu manual sync satu arah (SQL Server -> PostgreSQL). Idempotent/upsert.
    [HttpPost("persil/sync")]
    public async Task<IActionResult> SyncPersil([FromQuery] string? sumber, CancellationToken ct)
    {
        if (!await CanManageAsync()) return Forbid();
        var results = await sync.SyncAsync(sumber, ct);
        return Ok(new
        {
            sources = results.Select(r => new
            {
                r.Sumber, r.Dibaca, r.KodeUnik, r.Baru, r.Diperbarui, r.Dinonaktifkan, r.TanpaKoordinat, r.SyncedAt,
            }),
        });
    }

    // Pemicu manual sync titik TMAT MyPAD -> WadObject Module='TMAT'.
    [HttpPost("tmat/sync")]
    public async Task<IActionResult> SyncTmat(CancellationToken ct)
    {
        if (!await CanManageAsync()) return Forbid();
        var r = await sync.SyncTmatAsync(ct);
        return Ok(new { r.Dibaca, r.Baru, r.Diperbarui, r.Dinonaktifkan, r.TanpaKoordinat, r.SyncedAt });
    }

    private async Task<bool> CanReadAsync()
    {
        if (await permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Read)) return true;
        foreach (var menu in WadFieldMenus)
            if (await permissions.HasPermissionAsync(User, menu, MenuPermission.Read)) return true;
        return false;
    }

    private async Task<bool> CanManageAsync() =>
        await permissions.IsSuperAdminAsync(User)
        || await permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Update);
}
