using AuthUtility.Api.Wad;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using System.Globalization;

namespace AuthUtility.Api.Controllers;

// Hasil pencatatan lapangan "1. Helpdesk ASD" yang masih dibaca Portal IoT: lapisan
// Peta Monitoring. endpoint tulis (log, impor, sipon, lahan tergenang, master) ikut
// dihapus bersama Portal WAD pada 2026-12-16 dan akan ditulis ulang mengikuti skema
// tabel per modul.
[ApiController]
[Route("api/wad")]
[Authorize]
public class WadOperationsController(
    AppDbContext db,
    MyKTTATestDbContext iotDb,
    IPermissionService permissions,
    ILogger<WadOperationsController> logger
) : ControllerBase
{
    private const string PengamatanMenu = "WAD_ECS_PENGAMATAN_AIR";
    private const string SubsidenMenu = "WAD_ECS_SUBSIDEN_GAMBUT";
    private const string MasterMenu = "WAD_ECS_MASTER_BANGUNAN";
    private const string MasterPatokMenu = "WAD_ECS_MASTER_PATOK";
    private const string XlsxMime = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
    private static readonly string[] NamaBulan =
    {
        "Januari", "Februari", "Maret", "April", "Mei", "Juni",
        "Juli", "Agustus", "September", "Oktober", "November", "Desember"
    };

    /* =========================================================
       PENGAMATAN AIR
    ========================================================= */

    [HttpGet("pengamatan-air")]
    public async Task<IActionResult> GetPengamatanAir(
        [FromQuery] string? wilayah,
        [FromQuery] string? jenis,
        [FromQuery] string? statusOperasi,
        [FromQuery] string? search,
        [FromQuery] bool? perluPerhatian,
        [FromQuery] DateOnly? dari,
        [FromQuery] DateOnly? sampai,
        CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Read)) return Forbid();

        var buildingsQuery = db.WadBuildings.AsNoTracking().Where(x => x.Aktif);
        if (!string.IsNullOrWhiteSpace(wilayah)) buildingsQuery = buildingsQuery.Where(x => x.Wilayah == wilayah.Trim());
        if (!string.IsNullOrWhiteSpace(jenis))
        {
            var normalizedJenis = jenis.Trim().ToUpperInvariant();
            buildingsQuery = buildingsQuery.Where(x => x.JenisBangunan.ToUpper() == normalizedJenis);
        }
        if (!string.IsNullOrWhiteSpace(search))
        {
            var term = search.Trim().ToLower();
            buildingsQuery = buildingsQuery.Where(x =>
                x.NamaBangunan.ToLower().Contains(term)
                || x.Kanal.ToLower().Contains(term)
                || x.KodeAset.ToLower().Contains(term));
        }

        var buildings = await buildingsQuery
            .OrderBy(x => x.SortOrder)
            .ThenBy(x => x.KodeAset)
            .ToListAsync(ct);

        var latestLogSql = (dari.HasValue, sampai.HasValue) switch
        {
            (true, true) => """
                SELECT DISTINCT ON (kode_aset) *
                FROM "TrnWadOverflowLog"
                WHERE tanggal_log >= {0} AND tanggal_log <= {1}
                ORDER BY kode_aset, tanggal_log DESC, id DESC
                """,
            (true, false) => """
                SELECT DISTINCT ON (kode_aset) *
                FROM "TrnWadOverflowLog"
                WHERE tanggal_log >= {0}
                ORDER BY kode_aset, tanggal_log DESC, id DESC
                """,
            (false, true) => """
                SELECT DISTINCT ON (kode_aset) *
                FROM "TrnWadOverflowLog"
                WHERE tanggal_log <= {0}
                ORDER BY kode_aset, tanggal_log DESC, id DESC
                """,
            _ => """
                SELECT DISTINCT ON (kode_aset) *
                FROM "TrnWadOverflowLog"
                ORDER BY kode_aset, tanggal_log DESC, id DESC
                """,
        };
        var latestLogDates = new List<object>();
        if (dari.HasValue) latestLogDates.Add(dari.Value);
        if (sampai.HasValue) latestLogDates.Add(sampai.Value);
        var latestLogs = await db.WadOverflowLogs
            .FromSqlRaw(latestLogSql, latestLogDates.ToArray())
            .AsNoTracking()
            .ToListAsync(ct);
        var latestByKode = latestLogs.ToDictionary(x => x.KodeAset, StringComparer.OrdinalIgnoreCase);

        var logIds = latestLogs.Select(x => x.Id).ToList();
        var photos = await db.WadOverflowLogPhotos.AsNoTracking()
            .Where(x => logIds.Contains(x.LogId))
            .OrderBy(x => x.Id)
            .Select(x => new { x.LogId, x.Id })
            .ToListAsync(ct);
        var firstPhoto = photos
            .GroupBy(x => x.LogId)
            .ToDictionary(group => group.Key, group => (long?)group.First().Id);

        var warnings = new List<string>();
        var todayWib = DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7));

        var tmakValues = new Dictionary<string, WadHydrologyReader.TmakPoint>(StringComparer.OrdinalIgnoreCase);
        var tmatValues = new Dictionary<string, WadHydrologyReader.TmatPoint>(StringComparer.OrdinalIgnoreCase);
        var rainPoints = new List<WadHydrologyReader.RainPoint>();
        try { tmakValues = await WadHydrologyReader.ReadLatestTmak(iotDb, ct); }
        catch (Exception error) { logger.LogWarning(error, "Nilai TMAK tidak dapat dibaca"); warnings.Add("Nilai TMAK belum dapat dimuat dari sumber sensor."); }
        try { tmatValues = await WadHydrologyReader.ReadLatestTmat(iotDb, ct); }
        catch (Exception error) { logger.LogWarning(error, "Nilai TMAT tidak dapat dibaca"); warnings.Add("Nilai TMAT belum dapat dimuat dari sumber sensor."); }
        try
        {
            rainPoints = await WadHydrologyReader.ReadLatestRain(
                iotDb, todayWib.AddDays(-29).ToDateTime(TimeOnly.MinValue), ct);
        }
        catch (Exception error) { logger.LogWarning(error, "Nilai curah hujan tidak dapat dibaca"); warnings.Add("Nilai curah hujan belum dapat dimuat dari sumber sensor."); }

        var rainByWilayah = new Dictionary<string, WadAirRainValue>(StringComparer.OrdinalIgnoreCase);
        foreach (var region in buildings.Select(x => x.Wilayah).Distinct())
            rainByWilayah[region] = WadHydrologyReader.BuildRegionRain(
                region, rainPoints, todayWib.ToDateTime(TimeOnly.MinValue));

        var items = buildings.Select(building =>
        {
            latestByKode.TryGetValue(building.KodeAset, out var log);
            firstPhoto.TryGetValue(log?.Id ?? 0, out var photoId);
            return new WadAirItemDto(
                building.KodeAset,
                building.Wilayah,
                building.Kanal,
                building.NamaBangunan,
                building.UkuranDimensi,
                building.JumlahPapan,
                building.JenisBangunan,
                log?.StatusOperasi,
                log?.DetailBukaan,
                log?.KondisiFisik,
                WadDashboardService.NeedsAttention(log?.KondisiFisik),
                WadDashboardService.AlertLevel(log?.KondisiFisik),
                log?.TanggalLog.ToString("yyyy-MM-dd"),
                log?.Minggu,
                WadHydrologyReader.ToValue(building.RefTmakLokasi, tmakValues, "cm"),
                WadHydrologyReader.ToValue(building.RefTpmatLokasi, tmatValues, "cm"),
                rainByWilayah.GetValueOrDefault(building.Wilayah) ?? new WadAirRainValue(null, null, null, 0),
                log?.PetugasNama,
                log?.CreatedAt,
                photoId != null,
                photoId,
                log?.MukaAirCm,
                log?.TinggiLuapanCm);
        }).ToList();

        if (!string.IsNullOrWhiteSpace(statusOperasi))
        {
            var normalized = NormalizeStatus(statusOperasi);
            items = items.Where(x => string.Equals(x.StatusOperasi, normalized, StringComparison.OrdinalIgnoreCase)).ToList();
        }
        if (perluPerhatian == true)
            items = items.Where(x => x.PerluPerhatian).ToList();

        var latestDate = items.Count == 0
            ? null
            : items
                .Where(x => !string.IsNullOrWhiteSpace(x.TanggalLog))
                .Select(x => x.TanggalLog)
                .OrderByDescending(value => value, StringComparer.Ordinal)
                .FirstOrDefault();
        return Ok(new WadAirListDto(items.Count, latestDate, items, warnings));
    }

    /* =========================================================
       SUBSIDEN GAMBUT
    ========================================================= */

    [HttpGet("subsiden")]
    public async Task<IActionResult> GetSubsiden(
        [FromQuery] string? wilayah,
        [FromQuery] DateOnly? dari,
        [FromQuery] DateOnly? sampai,
        CancellationToken ct)
    {
        if (!await HasPermission(SubsidenMenu, MenuPermission.Read)) return Forbid();
        if (dari.HasValue && sampai.HasValue && dari > sampai)
            return BadRequest(new { message = "Tanggal awal tidak boleh setelah tanggal akhir." });

        var wilayahFilter = wilayah?.Trim();
        var periodeDari = dari?.ToString("yyyy-MM", CultureInfo.InvariantCulture);
        var periodeSampai = sampai?.ToString("yyyy-MM", CultureInfo.InvariantCulture);

        var semuaMaster = await db.WadSubsidenStakes.AsNoTracking()
            .OrderBy(x => x.KodePatok)
            .ToListAsync(ct);
        var masters = string.IsNullOrWhiteSpace(wilayahFilter)
            ? semuaMaster
            : semuaMaster.Where(x => string.Equals(x.Wilayah, wilayahFilter, StringComparison.OrdinalIgnoreCase)).ToList();
        var observations = await db.WadSubsidenObservations.AsNoTracking()
            .OrderBy(x => x.Periode)
            .ThenBy(x => x.KodePatok)
            .ToListAsync(ct);
        if (!string.IsNullOrEmpty(periodeDari))
            observations = observations.Where(x => string.CompareOrdinal(x.Periode, periodeDari) >= 0).ToList();
        if (!string.IsNullOrEmpty(periodeSampai))
            observations = observations.Where(x => string.CompareOrdinal(x.Periode, periodeSampai) <= 0).ToList();
        if (!string.IsNullOrWhiteSpace(wilayahFilter))
        {
            var kodeTampil = masters.Select(x => x.KodePatok).ToHashSet(StringComparer.OrdinalIgnoreCase);
            var kodeMaster = semuaMaster.Select(x => x.KodePatok).ToHashSet(StringComparer.OrdinalIgnoreCase);
            observations = observations.Where(x =>
                kodeTampil.Contains(x.KodePatok)
                || (!kodeMaster.Contains(x.KodePatok)
                    && string.Equals(x.Wilayah, wilayahFilter, StringComparison.OrdinalIgnoreCase))).ToList();
        }

        var photos = await db.WadSubsidenPhotos.AsNoTracking()
            .OrderBy(x => x.SortOrder)
            .ThenBy(x => x.Id)
            .Select(x => new { x.KodePatok, x.Periode, x.Id })
            .ToListAsync(ct);
        var photoBySlot = photos
            .GroupBy(x => (x.KodePatok, x.Periode))
            .ToDictionary(group => group.Key, group => (long?)group.First().Id);

        var periods = observations
            .GroupBy(x => x.Periode)
            .OrderBy(group => group.Key)
            .Select(group => new WadSubsidenPeriodDto(
                group.Key,
                group.Select(x => x.PeriodeLabel).FirstOrDefault() ?? group.Key))
            .ToList();

        var observationsByStake = observations
            .GroupBy(x => x.KodePatok, StringComparer.OrdinalIgnoreCase)
            .ToDictionary(group => group.Key, group => group.OrderBy(x => x.Periode).ToList(), StringComparer.OrdinalIgnoreCase);

        var stakes = new List<WadSubsidenStakeDto>();
        var seenStakes = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        foreach (var master in masters)
        {
            observationsByStake.TryGetValue(master.KodePatok, out var grouped);
            stakes.Add(BangunStakeSubsiden(
                master.Id, master.Aktif, master.KodePatok, master.Wilayah, master.Blok,
                master.LintangRaw, master.Lintang, master.BujurRaw, master.Bujur,
                master.TahunTanam, master.KedalamanGambut, grouped ?? new List<WadSubsidenObservation>(), photoBySlot));
            seenStakes.Add(master.KodePatok);
        }

        foreach (var group in observationsByStake.Where(entry => !seenStakes.Contains(entry.Key)))
        {
            var ordered = group.Value;
            var first = ordered[0];
            stakes.Add(BangunStakeSubsiden(
                null, null, first.KodePatok, first.Wilayah, first.Blok,
                first.LintangRaw, first.Lintang, first.BujurRaw, first.Bujur,
                first.TahunTanam, first.KedalamanGambut, ordered, photoBySlot));
        }

        stakes = stakes.OrderBy(x => x.KodePatok, StringComparer.OrdinalIgnoreCase).ToList();

        var averages = periods.Select(period =>
        {
            var periodValues = observations
                .Where(x => x.Periode == period.Key)
                .Select(x => (decimal?)x.NilaiCm)
                .ToList();
            return new WadSubsidenAverageDto(
                period.Key,
                period.Label,
                periodValues.Count == 0
                    ? null
                    : Math.Round(periodValues.Average() ?? 0, 2, MidpointRounding.AwayFromZero));
        }).ToList();

        return Ok(new WadSubsidenResponse(periods, stakes, averages, "Input Portal WAD"));
    }

    /* =========================================================
       TULIS PENGAMATAN SUBSIDEN
       Satu baris per (patok, periode). Periode memakai format yyyy-MM dan label
       bulan Bahasa Indonesia dihitung server supaya tabel laporan tetap rapi.
    ========================================================= */

    [HttpPost("subsiden")]
    public async Task<IActionResult> CreateSubsiden(WadSubsidenObservationInput input, CancellationToken ct)
    {
        if (!await HasPermission(SubsidenMenu, MenuPermission.Create)) return Forbid();

        var kode = input.KodePatok?.Trim();
        if (string.IsNullOrWhiteSpace(kode)) return BadRequest(new { message = "Patok belum dipilih." });
        if (!TryParsePeriode(input.Periode, out var periode, out var label))
            return BadRequest(new { message = "Periode wajib diisi dengan format bulan, misalnya 2026-12." });
        if (input.NilaiCm == null)
            return BadRequest(new { message = "Nilai subsiden (cm) wajib diisi." });
        if (Math.Abs(input.NilaiCm.Value) > 99_999_999m)
            return BadRequest(new { message = "Nilai subsiden di luar batas yang dapat disimpan." });

        var stake = await db.WadSubsidenStakes.FirstOrDefaultAsync(x => x.KodePatok == kode, ct);
        if (stake == null)
            return BadRequest(new { message = $"Patok {kode} belum ada di Master Patok Subsiden." });
        if (!stake.Aktif)
            return BadRequest(new { message = $"Patok {kode} nonaktif. Aktifkan kembali di Master Patok Subsiden." });
        if (await db.WadSubsidenObservations.AnyAsync(x => x.KodePatok == stake.KodePatok && x.Periode == periode, ct))
            return Conflict(new { message = $"Pengamatan {stake.KodePatok} periode {label} sudah ada. Ubah nilai pada sel yang tersedia." });

        var observation = new WadSubsidenObservation
        {
            KodePatok = stake.KodePatok,
            Periode = periode,
            PeriodeLabel = label,
            NilaiCm = Math.Round(input.NilaiCm.Value, 2, MidpointRounding.AwayFromZero),
            CreatedAt = DateTime.UtcNow,
        };
        SalinMasterPatok(stake, observation);

        db.WadSubsidenObservations.Add(observation);
        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateException conflict)
        {
            logger.LogWarning(conflict, "Bentrok penyimpanan subsiden untuk {KodePatok} {Periode}", stake.KodePatok, periode);
            return Conflict(new { message = "Pengamatan baru saja disimpan orang lain. Muat ulang data sebelum mencoba lagi." });
        }

        return Ok(new
        {
            id = observation.Id,
            kodePatok = observation.KodePatok,
            periode = observation.Periode,
            periodeLabel = observation.PeriodeLabel,
            nilaiCm = observation.NilaiCm,
        });
    }

    [HttpPut("subsiden/{id:long}")]
    public async Task<IActionResult> UpdateSubsiden(long id, WadSubsidenObservationInput input, CancellationToken ct)
    {
        if (!await HasPermission(SubsidenMenu, MenuPermission.Update)) return Forbid();

        var observation = await db.WadSubsidenObservations.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (observation == null) return NotFound(new { message = "Pengamatan subsiden tidak ditemukan." });

        var kode = input.KodePatok?.Trim();
        if (string.IsNullOrWhiteSpace(kode)) return BadRequest(new { message = "Patok belum dipilih." });
        if (!TryParsePeriode(input.Periode, out var periode, out var label))
            return BadRequest(new { message = "Periode wajib diisi dengan format bulan, misalnya 2026-12." });
        if (input.NilaiCm == null)
            return BadRequest(new { message = "Nilai subsiden (cm) wajib diisi." });
        if (Math.Abs(input.NilaiCm.Value) > 99_999_999m)
            return BadRequest(new { message = "Nilai subsiden di luar batas yang dapat disimpan." });

        var stake = await db.WadSubsidenStakes.FirstOrDefaultAsync(x => x.KodePatok == kode, ct);
        if (stake == null)
            return BadRequest(new { message = $"Patok {kode} belum ada di Master Patok Subsiden." });

        var pairChanged = !string.Equals(observation.KodePatok, stake.KodePatok, StringComparison.Ordinal)
            || !string.Equals(observation.Periode, periode, StringComparison.Ordinal);
        if (pairChanged)
        {
            if (!stake.Aktif)
                return BadRequest(new { message = $"Patok {kode} nonaktif. Aktifkan kembali di Master Patok Subsiden." });
            var hasPhoto = await db.WadSubsidenPhotos.AsNoTracking().AnyAsync(
                x => x.KodePatok == observation.KodePatok && x.Periode == observation.Periode, ct);
            if (hasPhoto)
                return Conflict(new { message = "Pengamatan ini sudah punya foto; patok dan periode tidak dapat diubah." });
            if (await db.WadSubsidenObservations.AnyAsync(
                    x => x.Id != id && x.KodePatok == stake.KodePatok && x.Periode == periode, ct))
                return Conflict(new { message = $"Pengamatan {stake.KodePatok} periode {label} sudah ada." });
        }

        observation.KodePatok = stake.KodePatok;
        observation.Periode = periode;
        observation.PeriodeLabel = label;
        observation.NilaiCm = Math.Round(input.NilaiCm.Value, 2, MidpointRounding.AwayFromZero);
        SalinMasterPatok(stake, observation);

        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateException conflict)
        {
            logger.LogWarning(conflict, "Bentrok perubahan subsiden untuk {KodePatok} {Periode}", stake.KodePatok, periode);
            return Conflict(new { message = "Pengamatan baru saja diubah orang lain. Muat ulang data sebelum mencoba lagi." });
        }

        return Ok(new
        {
            id = observation.Id,
            kodePatok = observation.KodePatok,
            periode = observation.Periode,
            periodeLabel = observation.PeriodeLabel,
            nilaiCm = observation.NilaiCm,
        });
    }

    [HttpDelete("subsiden/{id:long}")]
    public async Task<IActionResult> DeleteSubsiden(long id, CancellationToken ct)
    {
        if (!await HasPermission(SubsidenMenu, MenuPermission.Delete)) return Forbid();

        var observation = await db.WadSubsidenObservations.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (observation == null) return NotFound(new { message = "Pengamatan subsiden sudah tidak ada." });

        db.WadSubsidenObservations.Remove(observation);
        await db.SaveChangesAsync(ct);
        return Ok(new { id });
    }

    /* =========================================================
       MASTER PATOK SUBSIDEN
       Kolom mengikuti tabel MstWadPatokSubsiden. Patok yang sudah punya
       pengamatan tidak dihapus permanen, melainkan dinonaktifkan.
    ========================================================= */

    [HttpGet("master/patok")]
    public async Task<IActionResult> GetMasterPatok([FromQuery] bool denganNonaktif = false, CancellationToken ct = default)
    {
        if (!await HasPermission(MasterPatokMenu, MenuPermission.Read)) return Forbid();

        var query = db.WadSubsidenStakes.AsNoTracking();
        if (!denganNonaktif) query = query.Where(x => x.Aktif);
        var stakes = await query
            .OrderBy(x => x.Wilayah)
            .ThenBy(x => x.KodePatok)
            .ToListAsync(ct);

        var observationCounts = await db.WadSubsidenObservations.AsNoTracking()
            .GroupBy(x => x.KodePatok)
            .Select(g => new { g.Key, Jumlah = g.Count() })
            .ToListAsync(ct);
        var counts = observationCounts.ToDictionary(x => x.Key, x => x.Jumlah);

        return Ok(stakes.Select(x => new WadSubsidenStakeMasterDto(
            x.Id, x.KodePatok, x.Wilayah, x.Blok, x.LintangRaw, x.Lintang,
            x.BujurRaw, x.Bujur, x.TahunTanam, x.KedalamanGambut, x.Aktif,
            counts.GetValueOrDefault(x.KodePatok))).ToList());
    }

    [HttpPost("master/patok")]
    public async Task<IActionResult> CreateMasterPatok(WadSubsidenStakeInput input, CancellationToken ct)
    {
        if (!await HasPermission(MasterPatokMenu, MenuPermission.Create)) return Forbid();

        var kode = input.KodePatok?.Trim();
        if (string.IsNullOrWhiteSpace(kode)) return BadRequest(new { message = "Kode patok wajib diisi." });
        if (string.IsNullOrWhiteSpace(input.Wilayah)) return BadRequest(new { message = "Wilayah wajib diisi." });
        if (ValidasiMasterPatok(input) is { } pesanPatok) return BadRequest(new { message = pesanPatok });
        if (await db.WadSubsidenStakes.AnyAsync(x => x.KodePatok.ToLower() == kode.ToLower(), ct))
            return Conflict(new { message = $"Kode patok {kode} sudah dipakai patok lain." });

        var now = DateTime.UtcNow;
        var stake = new WadSubsidenStake
        {
            KodePatok = kode,
            Wilayah = input.Wilayah!.Trim(),
            Blok = input.Blok?.Trim() ?? "",
            LintangRaw = TrimTo(input.LintangRaw, 40),
            Lintang = input.Lintang,
            BujurRaw = TrimTo(input.BujurRaw, 40),
            Bujur = input.Bujur,
            TahunTanam = input.TahunTanam,
            KedalamanGambut = TrimTo(input.KedalamanGambut, 30),
            Aktif = input.Aktif ?? true,
            CreatedAt = now,
            UpdatedAt = now,
        };

        db.WadSubsidenStakes.Add(stake);
        await db.SaveChangesAsync(ct);
        return Ok(new { id = stake.Id, kodePatok = stake.KodePatok });
    }

    [HttpPut("master/patok/{id:long}")]
    public async Task<IActionResult> UpdateMasterPatok(long id, WadSubsidenStakeInput input, CancellationToken ct)
    {
        if (!await HasPermission(MasterPatokMenu, MenuPermission.Update)) return Forbid();

        var stake = await db.WadSubsidenStakes.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (stake == null) return NotFound(new { message = "Patok subsiden tidak ditemukan." });

        var kode = input.KodePatok?.Trim();
        if (string.IsNullOrWhiteSpace(input.Wilayah))
            return BadRequest(new { message = "Wilayah wajib diisi." });
        if (ValidasiMasterPatok(input) is { } pesanPatok)
            return BadRequest(new { message = pesanPatok });
        if (!string.IsNullOrWhiteSpace(kode) && !string.Equals(kode, stake.KodePatok, StringComparison.Ordinal))
        {
            if (await db.WadSubsidenObservations.AsNoTracking().AnyAsync(x => x.KodePatok == stake.KodePatok, ct))
                return Conflict(new { message = "Kode patok sudah punya pengamatan dan tidak dapat diubah." });
            if (await db.WadSubsidenStakes.AnyAsync(x => x.Id != id && x.KodePatok.ToLower() == kode.ToLower(), ct))
                return Conflict(new { message = $"Kode patok {kode} sudah dipakai patok lain." });
            stake.KodePatok = kode;
        }

        stake.Wilayah = input.Wilayah.Trim();
        stake.Blok = input.Blok?.Trim() ?? "";
        stake.LintangRaw = TrimTo(input.LintangRaw, 40);
        stake.Lintang = input.Lintang;
        stake.BujurRaw = TrimTo(input.BujurRaw, 40);
        stake.Bujur = input.Bujur;
        stake.TahunTanam = input.TahunTanam;
        stake.KedalamanGambut = TrimTo(input.KedalamanGambut, 30);
        stake.Aktif = input.Aktif ?? stake.Aktif;
        stake.UpdatedAt = DateTime.UtcNow;

        await db.SaveChangesAsync(ct);
        return Ok(new { id = stake.Id, kodePatok = stake.KodePatok });
    }

    [HttpDelete("master/patok/{id:long}")]
    public async Task<IActionResult> DeleteMasterPatok(long id, CancellationToken ct)
    {
        if (!await HasPermission(MasterPatokMenu, MenuPermission.Delete)) return Forbid();

        var stake = await db.WadSubsidenStakes.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (stake == null) return NotFound(new { message = "Patok subsiden tidak ditemukan." });

        var hasObservations = await db.WadSubsidenObservations.AsNoTracking()
            .AnyAsync(x => x.KodePatok == stake.KodePatok, ct);
        if (hasObservations)
        {
            stake.Aktif = false;
            stake.UpdatedAt = DateTime.UtcNow;
            await db.SaveChangesAsync(ct);
            return Ok(new { id, dihapus = false, aktif = false });
        }

        db.WadSubsidenStakes.Remove(stake);
        await db.SaveChangesAsync(ct);
        return Ok(new { id, dihapus = true, aktif = false });
    }

    /* =========================================================
       LEMBAR BLANGKO OVERFLOW
       Satu sheet Blangko Overflow.xlsx = satu Wilayah x satu minggu: tiap bangunan air
       mendapat tujuh baris (Senin-Minggu). Baris tanpa log tetap dikirim dengan Id 0
       supaya halaman menampilkan blangko penuh, bukan hanya hari yang terisi.
    ========================================================= */

    [HttpGet("pengamatan-air/lembar")]
    public async Task<IActionResult> GetLembarOverflow(
        [FromQuery] string? wilayah,
        [FromQuery] string? tanggal,
        [FromQuery] string? kodeAset,
        CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Read)) return Forbid();
        return Ok(await BangunLembarOverflow(wilayah, tanggal, kodeAset, ct));
    }

    /* =========================================================
       UNDUHAN BLANGKO OVERFLOW XLSX
       Minggu yang sama dengan lembar di halaman, diisi ke template resmi Blangko
       Overflow.xlsx. Hanya nilai sel yang ditulis, jadi logo, gaya, merge, kolom
       dokumentasi, dan blok tanda tangan tetap seperti blangko kertas.
    ========================================================= */

    [HttpGet("pengamatan-air/lembar.xlsx")]
    public async Task<IActionResult> UnduhBlangkoOverflow(
        [FromQuery] string? wilayah,
        [FromQuery] string? tanggal,
        CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Export)) return Forbid();

        var lembar = await BangunLembarOverflow(wilayah, tanggal, null, ct);
        var peringatan = new List<string>();
        byte[] bytes;
        try
        {
            bytes = WadOverflowBlangkoService.Bangun(lembar, peringatan);
        }
        catch (WadBlangkoException error)
        {
            logger.LogWarning(error, "Blangko overflow gagal diisi untuk {Wilayah} {Tanggal}", wilayah, tanggal);
            return BadRequest(new { message = error.Message });
        }

        foreach (var item in peringatan) logger.LogWarning("Blangko overflow tidak lengkap: {Peringatan}", item);
        if (peringatan.Count > 0)
            Response.Headers["X-Wad-Peringatan"] = string.Join("|", peringatan.Select(Uri.EscapeDataString));

        var wilayahFile = string.IsNullOrWhiteSpace(wilayah) ? "Semua-Wilayah" : wilayah.Trim();
        var namaFile = $"Blangko-Overflow-{NamaFile(wilayahFile)}-{lembar.Minggu}-{lembar.Tahun}.xlsx";
        return File(bytes, XlsxMime, namaFile);
    }

    private async Task<WadOverflowLembarDto> BangunLembarOverflow(
        string? wilayah,
        string? tanggal,
        string? kodeAset,
        CancellationToken ct)
    {
        var anchor = ParseDate(tanggal) ?? DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7));
        var offset = ((int)anchor.DayOfWeek + 6) % 7;
        var senin = anchor.AddDays(-offset);
        var minggu = MingguOf(senin);
        var hari = Enumerable.Range(0, 7).Select(senin.AddDays).ToList();

        var buildingsQuery = db.WadBuildings.AsNoTracking().Where(x => x.Aktif);
        if (!string.IsNullOrWhiteSpace(wilayah)) buildingsQuery = buildingsQuery.Where(x => x.Wilayah == wilayah.Trim());
        if (!string.IsNullOrWhiteSpace(kodeAset)) buildingsQuery = buildingsQuery.Where(x => x.KodeAset == kodeAset.Trim());

        var buildings = await buildingsQuery
            .OrderBy(x => x.SortOrder)
            .ThenBy(x => x.KodeAset)
            .ToListAsync(ct);

        var codes = buildings.Select(x => x.KodeAset).ToList();
        var logs = await db.WadOverflowLogs.AsNoTracking()
            .Where(x => x.TanggalLog >= senin && x.TanggalLog <= senin.AddDays(6))
            .ToListAsync(ct);

        var logIds = logs.Select(x => x.Id).ToList();
        var photos = await db.WadOverflowLogPhotos.AsNoTracking()
            .Where(x => logIds.Contains(x.LogId))
            .OrderBy(x => x.Id)
            .Select(x => new { x.LogId, x.Id })
            .ToListAsync(ct);
        var firstPhotoByLog = photos
            .GroupBy(x => x.LogId)
            .ToDictionary(group => group.Key, group => (long?)group.First().Id);
        var withPhoto = firstPhotoByLog.Keys.ToHashSet();

        // Data lama bisa punya lebih dari satu baris untuk (kode_aset, tanggal_log) dengan
        // minggu berbeda. Lembar memilih baris yang minggunya cocok dengan tanggal, lalu id
        // terbaru, supaya satu hari hanya tampil sekali dan endpoint tidak gagal 500.
        var bySlot = logs
            .GroupBy(x => (x.KodeAset, x.TanggalLog))
            .ToDictionary(
                group => group.Key,
                group => group
                    .OrderBy(x => string.Equals(x.Minggu, MingguOf(x.TanggalLog), StringComparison.Ordinal) ? 0 : 1)
                    .ThenByDescending(x => x.Id)
                    .First());
        var uniqueLogs = bySlot.Values.ToList();
        var perWeek = uniqueLogs
            .GroupBy(x => x.KodeAset)
            .ToDictionary(
                g => g.Key,
                g => (Buka: g.Count(x => x.StatusOperasi == "Buka"), Tutup: g.Count(x => x.StatusOperasi == "Tutup")));

        var rows = new List<WadOverflowRowDto>();
        foreach (var building in buildings)
        {
            perWeek.TryGetValue(building.KodeAset, out var count);
            foreach (var day in hari)
            {
                bySlot.TryGetValue((building.KodeAset, day), out var log);
                rows.Add(new WadOverflowRowDto(
                    log?.Id ?? 0,
                    building.KodeAset,
                    building.Wilayah,
                    building.Kanal,
                    building.NamaBangunan,
                    building.UkuranDimensi,
                    building.JumlahPapan,
                    minggu,
                    day.ToString("yyyy-MM-dd"),
                    log?.StatusOperasi,
                    count.Buka,
                    count.Tutup,
                    log?.MukaAirCm,
                    log?.TinggiLuapanCm,
                    log?.KondisiFisik,
                    log?.DetailBukaan,
                    log?.PetugasNama,
                    log?.PemeriksaNama,
                    log?.PenandatanganWad,
                    log != null && withPhoto.Contains(log.Id),
                    log != null ? firstPhotoByLog.GetValueOrDefault(log.Id) : null));
            }
        }

        var codeSet = codes.ToHashSet(StringComparer.OrdinalIgnoreCase);
        var luarDaftar = uniqueLogs
            .Where(x => !codeSet.Contains(x.KodeAset))
            .Select(x => x.KodeAset)
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .Count();

        var warnings = new List<string>();
        if (luarDaftar > 0)
        {
            warnings.Add(
                $"{luarDaftar} bangunan air punya catatan minggu ini tapi tidak tampil karena nonaktif atau berada di wilayah lain.");
        }

        return new WadOverflowLembarDto(
            string.IsNullOrWhiteSpace(wilayah) ? null : wilayah.Trim(),
            minggu,
            anchor.Month,
            anchor.Year,
            senin.ToString("yyyy-MM-dd"),
            senin.AddDays(6).ToString("yyyy-MM-dd"),
            rows.Count(x => x.Id != 0),
            rows,
            warnings);
    }

    /* =========================================================
       TULIS LOG OVERFLOW
       Satu baris per (bangunan, tanggal) mengikuti kunci unik uq_TrnWadOverflowLog_week.
       status_operasi cuma boleh "Buka" atau "Tutup" (check constraint ck_TrnWadOverflowLog_status)
       dan tidak boleh null, jadi kondisi kosong berarti "jangan ubah kondisi yang sudah ada";
       untuk catatan baru kondisi wajib dipilih.
    ========================================================= */

    [HttpPost("pengamatan-air/log")]
    public async Task<IActionResult> SaveOverflowLog(WadOverflowLogInput input, CancellationToken ct)
    {
        var canCreate = await HasPermission(PengamatanMenu, MenuPermission.Create);
        var canUpdate = await HasPermission(PengamatanMenu, MenuPermission.Update);
        if (!canCreate && !canUpdate) return Forbid();

        if (string.IsNullOrWhiteSpace(input.KodeAset))
            return BadRequest(new { message = "Bangunan air belum dipilih." });

        var tanggal = ParseDate(input.Tanggal);
        if (tanggal == null)
            return BadRequest(new { message = "Tanggal belum terbaca. Pakai format yyyy-MM-dd." });

        var status = NormalizeStatus(input.StatusOperasi);
        if (status == null && !string.IsNullOrWhiteSpace(input.StatusOperasi))
            return BadRequest(new { message = "Kondisi hanya boleh Buka atau Tutup." });
        if (input.MukaAirCm is { } mukaAir && Math.Abs(mukaAir) > 999_999.99m)
            return BadRequest(new { message = "Muka air di luar batas angka yang dapat disimpan." });
        if (input.TinggiLuapanCm is { } tinggiLuapan && Math.Abs(tinggiLuapan) > 999_999.99m)
            return BadRequest(new { message = "Tinggi luapan di luar batas angka yang dapat disimpan." });
        if (ValidasiPanjang(input.DetailBukaan, 250, "Keterangan bukaan") is { } pesanDetail)
            return BadRequest(new { message = pesanDetail });
        if (ValidasiPanjang(input.KondisiFisik, 250, "Kondisi fisik") is { } pesanFisik)
            return BadRequest(new { message = pesanFisik });
        if (ValidasiPanjang(input.PetugasNama, 150, "Nama petugas") is { } pesanPetugas)
            return BadRequest(new { message = pesanPetugas });
        if (ValidasiPanjang(input.PemeriksaNama, 150, "Nama pemeriksa") is { } pesanPemeriksa)
            return BadRequest(new { message = pesanPemeriksa });
        if (ValidasiPanjang(input.PenandatanganWad, 300, "Nama penandatangan") is { } pesanTtd)
            return BadRequest(new { message = pesanTtd });

        var kode = input.KodeAset.Trim();
        var building = await db.WadBuildings.FirstOrDefaultAsync(
            x => x.KodeAset.ToLower() == kode.ToLower(), ct);
        if (building == null)
            return BadRequest(new { message = $"Bangunan air {kode} tidak ada di daftar." });

        var minggu = MingguOf(tanggal.Value);
        var candidates = await db.WadOverflowLogs
            .Where(x => x.KodeAset.ToLower() == building.KodeAset.ToLower() && x.TanggalLog == tanggal.Value)
            .OrderBy(x => x.Id)
            .ToListAsync(ct);
        var existing = candidates
            .FirstOrDefault(x => string.Equals(x.Minggu, minggu, StringComparison.Ordinal))
            ?? candidates.LastOrDefault();

        if (existing == null)
        {
            if (!canCreate) return Forbid();
            if (!building.Aktif)
                return BadRequest(new { message = $"Bangunan air {building.KodeAset} nonaktif dan tidak dapat diisi catatan baru." });
            if (status == null)
                return BadRequest(new { message = "Kondisi Buka atau Tutup belum dipilih. Catatan baru harus punya kondisi." });

            existing = new WadOverflowLog
            {
                KodeAset = building.KodeAset,
                TanggalLog = tanggal.Value,
                Minggu = minggu,
                StatusOperasi = status,
                RequestId = input.RequestId ?? Guid.NewGuid(),
            };
            db.WadOverflowLogs.Add(existing);
        }
        else
        {
            if (!canUpdate) return Forbid();
            if (status != null) existing.StatusOperasi = status;
            existing.Minggu = minggu;
        }

        existing.DetailBukaan = TrimTo(input.DetailBukaan, 250);
        existing.KondisiFisik = TrimTo(input.KondisiFisik, 250);
        existing.MukaAirCm = input.MukaAirCm == null ? null : Math.Round(input.MukaAirCm.Value, 2, MidpointRounding.AwayFromZero);
        existing.TinggiLuapanCm = input.TinggiLuapanCm == null ? null : Math.Round(input.TinggiLuapanCm.Value, 2, MidpointRounding.AwayFromZero);
        existing.PetugasNama = TrimTo(input.PetugasNama, 150);
        existing.PemeriksaNama = TrimTo(input.PemeriksaNama, 150);
        existing.PenandatanganWad = TrimTo(input.PenandatanganWad, 300);

        var otherLogs = db.WadOverflowLogs.AsNoTracking().Where(x => x.KodeAset == building.KodeAset);
        if (existing.Id != 0) otherLogs = otherLogs.Where(x => x.Id != existing.Id);
        var latestOtherDate = await otherLogs
            .OrderByDescending(x => x.TanggalLog)
            .Select(x => (DateOnly?)x.TanggalLog)
            .FirstOrDefaultAsync(ct);
        if (latestOtherDate == null || tanggal.Value >= latestOtherDate.Value)
        {
            building.KondisiTerakhir = existing.KondisiFisik;
            building.UpdatedAt = DateTime.UtcNow;
        }

        try
        {
            await db.SaveChangesAsync(ct);
        }
        catch (DbUpdateException conflict)
        {
            logger.LogWarning(conflict, "Bentrok penyimpanan log overflow untuk {KodeAset} {Tanggal}", building.KodeAset, tanggal);
            return Conflict(new { message = "Catatan hari ini baru saja disimpan orang lain. Muat ulang lembar sebelum mencoba lagi." });
        }

        return Ok(new { id = existing.Id, minggu = existing.Minggu, tanggal = existing.TanggalLog.ToString("yyyy-MM-dd") });
    }

    [HttpDelete("pengamatan-air/log/{id:long}")]
    public async Task<IActionResult> DeleteOverflowLog(long id, CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Delete)) return Forbid();

        var log = await db.WadOverflowLogs.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (log == null) return NotFound(new { message = "Catatan sudah tidak ada." });

        var building = await db.WadBuildings.FirstOrDefaultAsync(x => x.KodeAset == log.KodeAset, ct);
        db.WadOverflowLogs.Remove(log);
        await db.SaveChangesAsync(ct);

        if (building != null)
        {
            var latest = await db.WadOverflowLogs.AsNoTracking()
                .Where(x => x.KodeAset == building.KodeAset)
                .OrderByDescending(x => x.TanggalLog)
                .ThenByDescending(x => x.Id)
                .FirstOrDefaultAsync(ct);
            building.KondisiTerakhir = latest?.KondisiFisik;
            building.UpdatedAt = DateTime.UtcNow;
            await db.SaveChangesAsync(ct);
        }

        return Ok(new { id });
    }

    /* =========================================================
       MASTER BANGUNAN AIR
       Kolomnya persis bagian kepala Blangko Overflow: Kanal, Nama, Ukuran (p x l x t)
       dan jumlah papan. Nonaktif dipakai sebagai pengganti hapus supaya log historis
       tetap punya induknya.
    ========================================================= */

    [HttpGet("master/bangunan")]
    public async Task<IActionResult> GetBangunan([FromQuery] bool denganNonaktif = false, CancellationToken ct = default)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Read)) return Forbid();

        var query = db.WadBuildings.AsNoTracking();
        if (!denganNonaktif) query = query.Where(x => x.Aktif);

        var buildings = await query.OrderBy(x => x.SortOrder).ThenBy(x => x.KodeAset).ToListAsync(ct);
        var logCounts = await db.WadOverflowLogs.AsNoTracking()
            .GroupBy(x => x.KodeAset)
            .Select(g => new { g.Key, Jumlah = g.Count() })
            .ToListAsync(ct);
        var counts = logCounts.ToDictionary(x => x.Key, x => x.Jumlah);

        return Ok(buildings.Select(x => new WadBuildingDto(
            x.Id, x.KodeAset, x.Wilayah, x.Kanal, x.NamaBangunan, x.UkuranDimensi, x.JumlahPapan,
            x.JenisBangunan, x.RefTmakLokasi, x.RefTpmatLokasi, x.Aktif, x.KondisiTerakhir, x.SortOrder,
            counts.GetValueOrDefault(x.KodeAset))).ToList());
    }

    [HttpPost("master/bangunan")]
    public async Task<IActionResult> CreateBangunan(WadBuildingInput input, CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Create)) return Forbid();

        var kode = input.KodeAset?.Trim();
        if (string.IsNullOrWhiteSpace(kode)) return BadRequest(new { message = "Kode aset wajib diisi." });
        if (string.IsNullOrWhiteSpace(input.Wilayah)) return BadRequest(new { message = "Wilayah wajib diisi." });
        if (string.IsNullOrWhiteSpace(input.NamaBangunan)) return BadRequest(new { message = "Nama bangunan wajib diisi." });
        if (ValidasiBangunanInput(input, kode) is { } pesanBangunan)
            return BadRequest(new { message = pesanBangunan });
        if (await db.WadBuildings.AnyAsync(x => x.KodeAset.ToLower() == kode.ToLower(), ct))
            return Conflict(new { message = $"Kode {kode} sudah dipakai bangunan lain." });

        var jenis = NormalizeJenisBangunan(input.JenisBangunan) ?? "OVERFLOW";
        if (!JenisBangunanValid.Contains(jenis))
            return BadRequest(new { message = "Jenis bangunan tidak dikenal. Pilih Overflow, Pintu Air, Gorong-gorong, atau Sipon." });

        var building = new WadBuilding
        {
            KodeAset = kode,
            Wilayah = input.Wilayah!.Trim(),
            Kanal = input.Kanal?.Trim() ?? "",
            NamaBangunan = input.NamaBangunan!.Trim(),
            UkuranDimensi = TrimTo(input.UkuranDimensi, 80),
            JumlahPapan = input.JumlahPapan,
            JenisBangunan = jenis,
            RefTmakLokasi = TrimTo(input.RefTmakLokasi, 150),
            RefTpmatLokasi = TrimTo(input.RefTpmatLokasi, 150),
            Aktif = input.Aktif ?? true,
            SortOrder = input.SortOrder ?? 0,
        };

        db.WadBuildings.Add(building);
        await db.SaveChangesAsync(ct);
        return Ok(new { id = building.Id, kodeAset = building.KodeAset });
    }

    [HttpPut("master/bangunan/{id:long}")]
    public async Task<IActionResult> UpdateBangunan(long id, WadBuildingInput input, CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Update)) return Forbid();

        var building = await db.WadBuildings.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (building == null) return NotFound(new { message = "Bangunan air tidak ditemukan." });

        var kode = input.KodeAset?.Trim();
        if (!string.IsNullOrWhiteSpace(kode) && !string.Equals(kode, building.KodeAset, StringComparison.Ordinal))
            return BadRequest(new { message = "Kode aset tidak dapat diubah karena menjadi rujukan catatan dan relasi bangunan." });

        var wilayah = input.Wilayah == null ? building.Wilayah : input.Wilayah.Trim();
        var nama = input.NamaBangunan == null ? building.NamaBangunan : input.NamaBangunan.Trim();
        if (string.IsNullOrWhiteSpace(wilayah)) return BadRequest(new { message = "Wilayah wajib diisi." });
        if (string.IsNullOrWhiteSpace(nama)) return BadRequest(new { message = "Nama bangunan wajib diisi." });
        if (ValidasiBangunanInput(input, building.KodeAset) is { } pesanBangunan)
            return BadRequest(new { message = pesanBangunan });

        var jenis = string.IsNullOrWhiteSpace(input.JenisBangunan)
            ? building.JenisBangunan
            : NormalizeJenisBangunan(input.JenisBangunan)!;
        if (!string.Equals(jenis, building.JenisBangunan, StringComparison.Ordinal) && !JenisBangunanValid.Contains(jenis))
            return BadRequest(new { message = "Jenis bangunan tidak dikenal. Pilih Overflow, Pintu Air, Gorong-gorong, atau Sipon." });

        building.Wilayah = wilayah;
        building.Kanal = input.Kanal?.Trim() ?? building.Kanal;
        building.NamaBangunan = nama;
        building.UkuranDimensi = TrimTo(input.UkuranDimensi, 80);
        building.JumlahPapan = input.JumlahPapan;
        building.JenisBangunan = jenis;
        building.RefTmakLokasi = TrimTo(input.RefTmakLokasi, 150);
        building.RefTpmatLokasi = TrimTo(input.RefTpmatLokasi, 150);
        building.Aktif = input.Aktif ?? building.Aktif;
        building.SortOrder = input.SortOrder ?? building.SortOrder;
        building.UpdatedAt = DateTime.UtcNow;

        await db.SaveChangesAsync(ct);
        return Ok(new { id = building.Id, kodeAset = building.KodeAset });
    }

    [HttpDelete("master/bangunan/{id:long}")]
    public async Task<IActionResult> DeactivateBangunan(long id, CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Delete)) return Forbid();

        var building = await db.WadBuildings.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (building == null) return NotFound(new { message = "Bangunan air tidak ditemukan." });

        // Log historis bergantung pada baris ini lewat ON DELETE CASCADE, jadi bangunan
        // dinonaktifkan, bukan dihapus.
        building.Aktif = false;
        building.UpdatedAt = DateTime.UtcNow;
        await db.SaveChangesAsync(ct);
        return Ok(new { id, aktif = false });
    }

    /* =========================================================
       HELPER
    ========================================================= */

    private Task<bool> HasPermission(string menuCode, MenuPermission permission) =>
        permissions.HasPermissionAsync(User, menuCode, permission);

    private static readonly HashSet<string> JenisBangunanValid = new(StringComparer.Ordinal)
    {
        "OVERFLOW",
        "PINTU_AIR",
        "GORONG_GORONG",
        "SIPON",
    };

    private static string? NormalizeJenisBangunan(string? value)
    {
        var trimmed = value?.Trim();
        if (string.IsNullOrEmpty(trimmed)) return null;
        return trimmed.ToUpperInvariant().Replace(' ', '_').Replace('-', '_');
    }

    private static string? ValidasiPanjang(string? value, int max, string label)
    {
        var trimmed = value?.Trim();
        if (trimmed != null && trimmed.Length > max)
            return $"{label} maksimal {max} karakter.";
        return null;
    }

    private static string? ValidasiMasterPatok(WadSubsidenStakeInput input)
    {
        var kode = input.KodePatok?.Trim();
        if (string.IsNullOrWhiteSpace(kode)) return "Kode patok wajib diisi.";
        if (kode.Length > 60) return "Kode patok maksimal 60 karakter.";
        var wilayah = input.Wilayah?.Trim();
        if (string.IsNullOrWhiteSpace(wilayah)) return "Wilayah wajib diisi.";
        if (wilayah.Length > 40) return "Wilayah maksimal 40 karakter.";
        if (ValidasiPanjang(input.Blok, 60, "Blok") is { } pesanBlok) return pesanBlok;
        if (ValidasiPanjang(input.LintangRaw, 40, "Koordinat lintang") is { } pesanLintangRaw) return pesanLintangRaw;
        if (ValidasiPanjang(input.BujurRaw, 40, "Koordinat bujur") is { } pesanBujurRaw) return pesanBujurRaw;
        if (ValidasiPanjang(input.KedalamanGambut, 30, "Kedalaman gambut") is { } pesanKedalaman) return pesanKedalaman;
        if (input.Lintang is < -90 or > 90) return "Lintang harus antara -90 dan 90.";
        if (input.Bujur is < -180 or > 180) return "Bujur harus antara -180 dan 180.";
        if (input.TahunTanam is < 1900 or > 2100) return "Tahun tanam harus antara 1900 dan 2100.";
        return null;
    }

    private static string? ValidasiBangunanInput(WadBuildingInput input, string kodeAset)
    {
        if (ValidasiPanjang(kodeAset, 40, "Kode aset") is { } pesanKode) return pesanKode;
        if (ValidasiPanjang(input.Wilayah, 40, "Wilayah") is { } pesanWilayah) return pesanWilayah;
        if (ValidasiPanjang(input.Kanal, 150, "Kanal") is { } pesanKanal) return pesanKanal;
        if (ValidasiPanjang(input.NamaBangunan, 200, "Nama bangunan") is { } pesanNama) return pesanNama;
        if (ValidasiPanjang(input.UkuranDimensi, 80, "Ukuran dimensi") is { } pesanUkuran) return pesanUkuran;
        if (ValidasiPanjang(input.JenisBangunan, 40, "Jenis bangunan") is { } pesanJenis) return pesanJenis;
        if (ValidasiPanjang(input.RefTmakLokasi, 150, "Referensi TMAK") is { } pesanTmak) return pesanTmak;
        if (ValidasiPanjang(input.RefTpmatLokasi, 150, "Referensi TPMAT") is { } pesanTpmat) return pesanTpmat;
        if (input.JumlahPapan is < 0 or > 99) return "Jumlah papan harus antara 0 dan 99.";
        if (input.SortOrder is < 0 or > 9999) return "Urutan tampil harus antara 0 dan 9999.";
        return null;
    }

    private static WadSubsidenStakeDto BangunStakeSubsiden(
        long? id,
        bool? aktif,
        string kodePatok,
        string wilayah,
        string blok,
        string? lintangRaw,
        decimal? lintang,
        string? bujurRaw,
        decimal? bujur,
        int? tahunTanam,
        string? kedalamanGambut,
        IReadOnlyList<WadSubsidenObservation> observations,
        IReadOnlyDictionary<(string KodePatok, string Periode), long?> photoBySlot)
    {
        var values = new List<WadSubsidenValueDto>(observations.Count);
        decimal? previous = null;
        foreach (var observation in observations)
        {
            var delta = previous == null ? (decimal?)null : observation.NilaiCm - previous.Value;
            photoBySlot.TryGetValue((observation.KodePatok, observation.Periode), out var fotoId);
            values.Add(new WadSubsidenValueDto(
                observation.Periode,
                observation.NilaiCm,
                delta,
                fotoId,
                observation.Id,
                observation.PeriodeLabel));
            previous = observation.NilaiCm;
        }

        return new WadSubsidenStakeDto(
            kodePatok, wilayah, blok, lintangRaw, lintang, bujurRaw, bujur,
            tahunTanam, kedalamanGambut,
            observations.Count == 0 ? null : observations[^1].NilaiCm,
            values, id, aktif);
    }

    private static void SalinMasterPatok(WadSubsidenStake stake, WadSubsidenObservation observation)
    {
        observation.Wilayah = stake.Wilayah;
        observation.Blok = stake.Blok;
        observation.LintangRaw = stake.LintangRaw;
        observation.Lintang = stake.Lintang;
        observation.BujurRaw = stake.BujurRaw;
        observation.Bujur = stake.Bujur;
        observation.TahunTanam = stake.TahunTanam;
        observation.KedalamanGambut = stake.KedalamanGambut;
    }

    private static bool TryParsePeriode(string? value, out string periode, out string label)
    {
        periode = value?.Trim() ?? "";
        label = "";
        if (!DateTime.TryParseExact(periode, "yyyy-MM", CultureInfo.InvariantCulture, DateTimeStyles.None, out var parsed))
            return false;
        label = $"{NamaBulan[parsed.Month - 1]} {parsed.Year}";
        return true;
    }

    private static DateOnly? ParseDate(string? value) =>
        DateOnly.TryParseExact(value?.Trim(), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var parsed)
            ? parsed
            : null;

    // Minggu blangko = "M" + nomor minggu ISO dua digit (M44 = 26 Okt-1 Nov 2026).
    private static string MingguOf(DateOnly day) =>
        $"M{ISOWeek.GetWeekOfYear(day.ToDateTime(TimeOnly.MinValue)):00}";

    // Nama wilayah mengandung spasi; disanitasi supaya nama file unduhan tetap rapi.
    private static string NamaFile(string nilai)
    {
        var huruf = new string(nilai.Select(karakter => char.IsLetterOrDigit(karakter) ? karakter : '-').ToArray());
        while (huruf.Contains("--", StringComparison.Ordinal)) huruf = huruf.Replace("--", "-");
        return huruf.Trim('-');
    }

    private static string? TrimTo(string? value, int max)
    {
        var trimmed = value?.Trim();
        if (string.IsNullOrEmpty(trimmed)) return null;
        return trimmed.Length <= max ? trimmed : trimmed[..max];
    }

    private static string? NormalizeStatus(string? value)
    {
        var normalized = value?.Trim().ToLowerInvariant();
        return normalized switch
        {
            "buka" => "Buka",
            "tutup" => "Tutup",
            _ => null,
        };
    }
}
