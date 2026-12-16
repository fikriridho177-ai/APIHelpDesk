using AuthUtility.Api.Wad;
using AuthUtility.Application.Interfaces;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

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
                photoId);
        }).ToList();

        if (!string.IsNullOrWhiteSpace(statusOperasi))
        {
            var normalized = NormalizeStatus(statusOperasi);
            items = items.Where(x => string.Equals(x.StatusOperasi, normalized, StringComparison.OrdinalIgnoreCase)).ToList();
        }
        if (perluPerhatian == true)
            items = items.Where(x => x.PerluPerhatian).ToList();

        var latestDate = latestLogs.Count == 0 ? null : latestLogs.Max(x => x.TanggalLog).ToString("yyyy-MM-dd");
        return Ok(new WadAirListDto(items.Count, latestDate, items, warnings));
    }

    /* =========================================================
       SUBSIDEN GAMBUT
    ========================================================= */

    [HttpGet("subsiden")]
    public async Task<IActionResult> GetSubsiden(CancellationToken ct)
    {
        if (!await HasPermission(SubsidenMenu, MenuPermission.Read)) return Forbid();

        var observations = await db.WadSubsidenObservations.AsNoTracking()
            .OrderBy(x => x.Periode)
            .ThenBy(x => x.KodePatok)
            .ToListAsync(ct);

        var photos = await db.WadSubsidenPhotos.AsNoTracking()
            .OrderBy(x => x.SortOrder)
            .ThenBy(x => x.Id)
            .Select(x => new { x.KodePatok, x.Periode, x.Id })
            .ToListAsync(ct);
        var photoBySlot = photos
            .GroupBy(x => (x.KodePatok, x.Periode))
            .ToDictionary(group => group.Key, group => (long?)group.First().Id);

        var periods = observations
            .GroupBy(x => new { x.Periode, x.PeriodeLabel })
            .OrderBy(group => group.Key.Periode)
            .Select(group => new WadSubsidenPeriodDto(group.Key.Periode, group.Key.PeriodeLabel))
            .ToList();

        var stakes = observations
            .GroupBy(x => x.KodePatok)
            .Select(group =>
            {
                var ordered = group.OrderBy(x => x.Periode).ToList();
                var first = ordered[0];
                var values = new List<WadSubsidenValueDto>(ordered.Count);
                decimal? previous = null;
                foreach (var observation in ordered)
                {
                    var delta = previous == null ? (decimal?)null : observation.NilaiCm - previous.Value;
                    photoBySlot.TryGetValue((observation.KodePatok, observation.Periode), out var fotoId);
                    values.Add(new WadSubsidenValueDto(observation.Periode, observation.NilaiCm, delta, fotoId));
                    previous = observation.NilaiCm;
                }

                return new WadSubsidenStakeDto(
                    group.Key,
                    first.Wilayah,
                    first.Blok,
                    first.LintangRaw,
                    first.Lintang,
                    first.BujurRaw,
                    first.Bujur,
                    first.TahunTanam,
                    first.KedalamanGambut,
                    ordered[^1].NilaiCm,
                    values);
            })
            .OrderBy(x => x.KodePatok)
            .ToList();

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

        return Ok(new WadSubsidenResponse(periods, stakes, averages, "September_Subsiden 2026.xlsx"));
    }

    /* =========================================================
       HELPER
    ========================================================= */

    private Task<bool> HasPermission(string menuCode, MenuPermission permission) =>
        permissions.HasPermissionAsync(User, menuCode, permission);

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
