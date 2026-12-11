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

    // Geometri persil dari MstPersilGeom (hasil import GeoJSON).
    // Mengembalikan GeoJSON FeatureCollection untuk ditampilkan di peta.
    [HttpGet("persil/geom")]
    [ResponseCache(Location = ResponseCacheLocation.None, NoStore = true)]
    public async Task<IActionResult> ListPersilGeom(
        [FromQuery] string? sumber,
        [FromQuery] string? kodePersil,
        [FromQuery] bool onlyActive = true,
        [FromQuery] int limit = 5000,
        CancellationToken ct = default)
    {
        if (!await CanReadAsync()) return Forbid();

        limit = Math.Clamp(limit, 1, 10000);
        var query = db.Set<MstPersilGeom>().AsNoTracking().AsQueryable();
        if (onlyActive) query = query.Where(x => x.Aktif);
        if (!string.IsNullOrWhiteSpace(sumber))
            query = query.Where(x => x.Sumber == sumber.Trim().ToUpperInvariant());
        if (!string.IsNullOrWhiteSpace(kodePersil))
            query = query.Where(x => x.KodePersil == kodePersil.Trim());

        var rows = await query
            .OrderBy(x => x.Sumber).ThenBy(x => x.KodePersil)
            .Take(limit)
            .Select(x => new
            {
                x.Id, x.Sumber, x.KodePersil, x.NamaPersil, x.Komoditas,
                x.KodeWilayah, x.KodeAfdeling, x.KodeDivisi, x.LuasHa, x.StatusLahan,
                x.GeoJson,
            })
            .ToListAsync(ct);

        // Satu sumber kebenaran: properti fitur diambil dari kolom tabel.
        // Nilai GeoJSON lama hanya dipakai bila kolomnya kosong, supaya legenda, tooltip dan popup membaca nama field yang sama.
        var features = rows.Select(r =>
        {
            System.Text.Json.JsonElement geometry = default;
            System.Text.Json.JsonElement jsonProps = default;
            if (r.GeoJson.HasValue && r.GeoJson.Value.ValueKind == System.Text.Json.JsonValueKind.Object)
            {
                if (r.GeoJson.Value.TryGetProperty("geometry", out var geom))
                    geometry = geom;
                if (r.GeoJson.Value.TryGetProperty("properties", out var p))
                    jsonProps = p;
            }

            var merged = new Dictionary<string, string>();
            void PutText(string name, string? value)
            {
                if (!string.IsNullOrWhiteSpace(value))
                    merged[name] = System.Text.Json.JsonSerializer.Serialize(value.Trim());
            }

            PutText("Persil", r.KodePersil);
            PutText("Wilayah", r.KodeWilayah);
            PutText("Divisi", r.KodeDivisi);
            PutText("Afdeling", r.KodeAfdeling);
            PutText("NamaPersil", r.NamaPersil);
            PutText("Komoditas", r.Komoditas);
            PutText("StatusLahan", r.StatusLahan);
            PutText("Sumber", r.Sumber);
            merged["Id"] = r.Id.ToString();
            if (r.LuasHa.HasValue)
                merged["LuasHa"] = r.LuasHa.Value.ToString(System.Globalization.CultureInfo.InvariantCulture);

            // Kode gabungan dari file GIS tetap dipakai bila ada; kolom hanya mengisi yang kosong.
            var punyaKodeGabung = jsonProps.ValueKind == System.Text.Json.JsonValueKind.Object
                && jsonProps.TryGetProperty("kode_join", out var kodeGabung)
                && kodeGabung.ValueKind == System.Text.Json.JsonValueKind.String
                && !string.IsNullOrWhiteSpace(kodeGabung.GetString());
            if (!punyaKodeGabung)
            {
                var gabung = new[] { r.KodeWilayah, r.KodeDivisi, r.KodePersil }
                    .Where(x => !string.IsNullOrWhiteSpace(x))
                    .Select(x => x!.Trim())
                    .ToArray();
                if (gabung.Length > 1)
                    merged["kode_join"] = System.Text.Json.JsonSerializer.Serialize(string.Join("-", gabung));
            }

            if (jsonProps.ValueKind == System.Text.Json.JsonValueKind.Object)
            {
                foreach (var prop in jsonProps.EnumerateObject())
                    if (!merged.ContainsKey(prop.Name))
                        merged[prop.Name] = prop.Value.GetRawText();
            }

            var payload = "{" + string.Join(",", merged.Select(kv =>
                System.Text.Json.JsonSerializer.Serialize(kv.Key) + ":" + kv.Value)) + "}";
            using var mergedDoc = System.Text.Json.JsonDocument.Parse(payload);

            return new
            {
                type = "Feature",
                id = r.Id,
                geometry,
                properties = mergedDoc.RootElement,
            };
        });

        return Ok(new
        {
            type = "FeatureCollection",
            features,
            totalFeatures = rows.Count,
            sumber = sumber?.ToUpperInvariant(),
        });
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
