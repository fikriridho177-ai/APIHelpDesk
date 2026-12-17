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
[GisHelpDeskWrite]
public class GisPersilController(
    AppDbContext db,
    PersilMasterSyncService sync,
    IPermissionService permissions) : ControllerBase
{
    private const string GisMenu = "GIS_PETA";
    private const string PersilMenu = "WAD_ECS_MASTER_PERSIL";
    private static readonly string[] WadFieldMenus =
    [
        "WAD_ECS_LAHAN_TERGENANG", "WAD_ECS_PENGAMATAN_AIR", "WAD_ECS_SUBSIDEN_GAMBUT",
        // Petugas lapangan memilih persil dari daftar ini sebelum mengirim catatan.
        "WAD_ECS_PEKERJAAN",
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

    // CRUD master data persil untuk halaman WAD Master.
    [HttpGet("persil/master")]
    public async Task<IActionResult> ListMaster(
        [FromQuery] string? q,
        [FromQuery] string? wilayah,
        [FromQuery] string? komoditas,
        [FromQuery] bool onlyActive = false,
        CancellationToken ct = default)
    {
        if (!await CanReadPersilMasterAsync()) return Forbid();

        var query = db.PersilMasters.AsNoTracking().AsQueryable();
        if (onlyActive) query = query.Where(x => x.Aktif);
        if (!string.IsNullOrWhiteSpace(wilayah)) query = query.Where(x => x.KodeWilayah == wilayah.Trim());
        if (!string.IsNullOrWhiteSpace(komoditas)) query = query.Where(x => x.Komoditas == komoditas.Trim().ToUpperInvariant());
        if (!string.IsNullOrWhiteSpace(q))
        {
            var term = q.Trim().ToLower();
            query = query.Where(x =>
                x.KodePersil.ToLower().Contains(term)
                || (x.NamaPersil != null && x.NamaPersil.ToLower().Contains(term))
                || (x.Kcb != null && x.Kcb.ToLower().Contains(term))
                || (x.KodeAfdeling != null && x.KodeAfdeling.ToLower().Contains(term)));
        }

        var rows = await query
            .OrderBy(x => x.KodePersil).ThenBy(x => x.Sumber)
            .Select(x => new PersilMasterDto(
                x.Id, x.Sumber, x.KodePersil, x.NamaPersil, x.Komoditas,
                x.KodeWilayah, x.KodeAfdeling, x.KodeDivisi, x.JenisLahan,
                x.LuasHa, x.JumlahBaris, x.JumlahPohon,
                x.TglTanam.HasValue ? x.TglTanam.Value.ToString("yyyy-MM-dd") : null,
                x.Kcb, x.Latitude, x.Longitude, x.StatusLahan, x.Aktif,
                x.SyncedAt, x.CreatedAt))
            .ToListAsync(ct);

        return Ok(new { items = rows });
    }

    [HttpPost("persil/master")]
    public async Task<IActionResult> CreateMaster([FromBody] PersilMasterInput input, CancellationToken ct)
    {
        if (!await CanManagePersilMasterAsync()) return Forbid();
        if (string.IsNullOrWhiteSpace(input.KodePersil))
            return BadRequest(new { message = "Kode persil wajib diisi." });
        if (string.IsNullOrWhiteSpace(input.Sumber))
            return BadRequest(new { message = "Sumber wajib diisi." });

        var exists = await db.PersilMasters.AnyAsync(
            x => x.Sumber == input.Sumber.Trim().ToUpperInvariant()
                 && x.KodePersil == input.KodePersil.Trim(), ct);
        if (exists)
            return Conflict(new { message = "Kode persil dengan sumber yang sama sudah ada." });

        var entity = new PersilMaster
        {
            Sumber = input.Sumber.Trim().ToUpperInvariant(),
            KodePersil = input.KodePersil.Trim(),
            NamaPersil = input.NamaPersil?.Trim(),
            Komoditas = string.IsNullOrWhiteSpace(input.Komoditas) ? "NANAS" : input.Komoditas.Trim().ToUpperInvariant(),
            KodeWilayah = input.KodeWilayah?.Trim(),
            KodeAfdeling = input.KodeAfdeling?.Trim(),
            KodeDivisi = input.KodeDivisi?.Trim(),
            JenisLahan = input.JenisLahan?.Trim(),
            LuasHa = input.LuasHa,
            JumlahBaris = input.JumlahBaris,
            JumlahPohon = input.JumlahPohon,
            Kcb = input.Kcb?.Trim(),
            Latitude = input.Latitude,
            Longitude = input.Longitude,
            StatusLahan = input.StatusLahan?.Trim(),
            Aktif = true,
            SyncedAt = DateTime.UtcNow,
            CreatedAt = DateTime.UtcNow,
        };

        if (!string.IsNullOrWhiteSpace(input.TglTanam) && DateOnly.TryParse(input.TglTanam, out var plantedCreate))
            entity.TglTanam = plantedCreate;

        db.PersilMasters.Add(entity);
        await db.SaveChangesAsync(ct);
        return Ok(new { id = entity.Id, message = "Persil berhasil ditambahkan." });
    }

    [HttpPut("persil/master/{id:long}")]
    public async Task<IActionResult> UpdateMaster(long id, [FromBody] PersilMasterInput input, CancellationToken ct)
    {
        if (!await CanManagePersilMasterAsync()) return Forbid();

        var entity = await db.PersilMasters.FindAsync(new object[] { id }, ct);
        if (entity is null) return NotFound();

        if (string.IsNullOrWhiteSpace(input.KodePersil))
            return BadRequest(new { message = "Kode persil wajib diisi." });

        var duplicate = await db.PersilMasters.AnyAsync(
            x => x.Id != id
                 && x.Sumber == (input.Sumber ?? entity.Sumber).Trim().ToUpperInvariant()
                 && x.KodePersil == input.KodePersil.Trim(), ct);
        if (duplicate)
            return Conflict(new { message = "Kode persil dengan sumber yang sama sudah ada." });

        entity.KodePersil = input.KodePersil.Trim();
        entity.NamaPersil = input.NamaPersil?.Trim();
        if (!string.IsNullOrWhiteSpace(input.Sumber))
            entity.Sumber = input.Sumber.Trim().ToUpperInvariant();
        if (!string.IsNullOrWhiteSpace(input.Komoditas))
            entity.Komoditas = input.Komoditas.Trim().ToUpperInvariant();
        entity.KodeWilayah = input.KodeWilayah?.Trim();
        entity.KodeAfdeling = input.KodeAfdeling?.Trim();
        entity.KodeDivisi = input.KodeDivisi?.Trim();
        entity.JenisLahan = input.JenisLahan?.Trim();
        entity.LuasHa = input.LuasHa;
        entity.JumlahBaris = input.JumlahBaris;
        entity.JumlahPohon = input.JumlahPohon;
        entity.Kcb = input.Kcb?.Trim();
        entity.Latitude = input.Latitude;
        entity.Longitude = input.Longitude;
        entity.StatusLahan = input.StatusLahan?.Trim();
        if (!string.IsNullOrWhiteSpace(input.TglTanam) && DateOnly.TryParse(input.TglTanam, out var plantedUpdate))
            entity.TglTanam = plantedUpdate;
        entity.UpdatedAt = DateTime.UtcNow;

        await db.SaveChangesAsync(ct);
        return Ok(new { message = "Persil berhasil diperbarui." });
    }

    [HttpPatch("persil/master/{id:long}/status")]
    public async Task<IActionResult> ToggleStatus(long id, [FromBody] PersilStatusInput input, CancellationToken ct)
    {
        if (!await CanManagePersilMasterAsync()) return Forbid();

        var entity = await db.PersilMasters.FindAsync(new object[] { id }, ct);
        if (entity is null) return NotFound();

        entity.Aktif = input.Aktif;
        entity.UpdatedAt = DateTime.UtcNow;
        await db.SaveChangesAsync(ct);
        return Ok(new { message = input.Aktif ? "Persil diaktifkan." : "Persil dinonaktifkan." });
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
                x.KodeBlok, x.BlokSeq, x.PerluDiperbaiki,
                x.GeoJson,
            })
            .ToListAsync(ct);

        // Satu sumber kebenaran: properti fitur diambil dari kolom tabel.
        // Nilai GeoJSON lama hanya dipakai bila kolomnya kosong, supaya legenda, tooltip dan popup membaca nama field yang sama.
        var features = rows.Select(r =>
        {
            System.Text.Json.JsonElement? geometry = null;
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
            PutText("KodeBlok", r.KodeBlok);
            merged["Id"] = r.Id.ToString();
            // Satu KodePersil bisa beberapa baris: id baris + blok dipakai editor untuk memilih keping yang tepat.
            merged["BlokSeq"] = r.BlokSeq.ToString(System.Globalization.CultureInfo.InvariantCulture);
            merged["PerluDiperbaiki"] = r.PerluDiperbaiki ? "true" : "false";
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
                properties = mergedDoc.RootElement.Clone(),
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

    private async Task<bool> CanReadPersilMasterAsync() =>
        await permissions.IsSuperAdminAsync(User)
        || await permissions.HasPermissionAsync(User, PersilMenu, MenuPermission.Read)
        || await permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Read);

    private async Task<bool> CanManagePersilMasterAsync() =>
        await permissions.IsSuperAdminAsync(User)
        || await permissions.HasPermissionAsync(User, PersilMenu, MenuPermission.Update)
        || await permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Update);

    private async Task<bool> CanManageAsync() =>
        await permissions.IsSuperAdminAsync(User)
        || await permissions.HasPermissionAsync(User, GisMenu, MenuPermission.Update);
}

public record PersilMasterDto(
    long Id, string Sumber, string KodePersil, string? NamaPersil, string Komoditas,
    string? KodeWilayah, string? KodeAfdeling, string? KodeDivisi, string? JenisLahan,
    decimal? LuasHa, int? JumlahBaris, int? JumlahPohon,
    string? TglTanam, string? Kcb,
    decimal? Latitude, decimal? Longitude, string? StatusLahan,
    bool Aktif, DateTime SyncedAt, DateTime CreatedAt);

public record PersilMasterInput
{
    public string Sumber { get; init; } = "";
    public string KodePersil { get; init; } = "";
    public string? NamaPersil { get; init; }
    public string? Komoditas { get; init; }
    public string? KodeWilayah { get; init; }
    public string? KodeAfdeling { get; init; }
    public string? KodeDivisi { get; init; }
    public string? JenisLahan { get; init; }
    public decimal? LuasHa { get; init; }
    public int? JumlahBaris { get; init; }
    public int? JumlahPohon { get; init; }
    public string? TglTanam { get; init; }
    public string? Kcb { get; init; }
    public decimal? Latitude { get; init; }
    public decimal? Longitude { get; init; }
    public string? StatusLahan { get; init; }
}

public record PersilStatusInput(bool Aktif);
