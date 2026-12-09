using System.Security.Claims;
using System.Text.Json;
using AuthUtility.Api.Wad;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

// Data operasional WAD: hasil impor "1. Helpdesk ASD" + join view sensor eksisting.
[ApiController]
[Route("api/wad")]
[Authorize]
public class WadOperationsController(
    AppDbContext db,
    MyKTTATestDbContext iotDb,
    IPermissionService permissions,
    IConfiguration configuration,
    IWebHostEnvironment environment,
    ILogger<WadOperationsController> logger
) : ControllerBase
{
    private const string PengamatanMenu = "WAD_ECS_PENGAMATAN_AIR";
    private const string SubsidenMenu = "WAD_ECS_SUBSIDEN_GAMBUT";
    private const string LahanMenu = "WAD_ECS_LAHAN_TERGENANG";
    private static readonly DateOnly SeriesStart = new(2025, 12, 29);

    private int CurrentUserId => int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!);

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

    [HttpGet("pengamatan-air/{kodeAset}/riwayat")]
    public async Task<IActionResult> GetPengamatanAirHistory(string kodeAset, CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Read)) return Forbid();

        var building = await db.WadBuildings.AsNoTracking()
            .FirstOrDefaultAsync(x => x.KodeAset == kodeAset, ct);
        if (building == null) return NotFound(new { message = "Bangunan air tidak ditemukan." });

        var logs = await db.WadOverflowLogs.AsNoTracking()
            .Where(x => x.KodeAset == building.KodeAset)
            .OrderBy(x => x.TanggalLog)
            .ThenBy(x => x.Id)
            .ToListAsync(ct);
        var logIds = logs.Select(x => x.Id).ToList();
        var photos = await db.WadOverflowLogPhotos.AsNoTracking()
            .Where(x => logIds.Contains(x.LogId))
            .OrderBy(x => x.Id)
            .Select(x => new { x.LogId, x.Id })
            .ToListAsync(ct);
        var firstPhoto = photos
            .GroupBy(x => x.LogId)
            .ToDictionary(group => group.Key, group => (long?)group.First().Id);

        var items = logs.Select(log => new WadOverflowLogDto(
            log.Id,
            log.Minggu,
            log.TanggalLog.ToString("yyyy-MM-dd"),
            log.StatusOperasi,
            log.DetailBukaan,
            log.KondisiFisik,
            log.PetugasNama,
            log.PemeriksaNama,
            firstPhoto.GetValueOrDefault(log.Id),
            log.CreatedAt)).ToList();

        return Ok(new WadAirHistoryDto(
            building.KodeAset,
            building.Wilayah,
            building.Kanal,
            building.NamaBangunan,
            building.UkuranDimensi,
            building.JumlahPapan,
            items));
    }

    [HttpPost("pengamatan-air/log")]
    [RequestSizeLimit(6 * 1024 * 1024)]
    public async Task<IActionResult> CreatePengamatanAirLog(
        [FromForm] string kodeAset,
        [FromForm] DateOnly tanggal,
        [FromForm] string statusOperasi,
        [FromForm] string? detailBukaan,
        [FromForm] string? kondisiFisik,
        [FromForm] string? petugasNama,
        [FromForm] string? pemeriksaNama,
        [FromForm] Guid requestId,
        IFormFile? foto,
        CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Create)) return Forbid();
        if (requestId == Guid.Empty) return BadRequest(new { message = "RequestId wajib diisi untuk mencegah laporan ganda." });

        var building = await db.WadBuildings.FirstOrDefaultAsync(x => x.KodeAset == kodeAset.Trim() && x.Aktif, ct);
        if (building == null) return BadRequest(new { message = "Bangunan air tidak ditemukan atau tidak aktif." });

        var normalizedStatus = NormalizeStatus(statusOperasi);
        if (normalizedStatus == null) return BadRequest(new { message = "Status operasi harus Buka atau Tutup." });
        if (detailBukaan?.Trim().Length > 250) return BadRequest(new { message = "Detail bukaan maksimal 250 karakter." });
        if (kondisiFisik?.Trim().Length > 250) return BadRequest(new { message = "Kondisi fisik maksimal 250 karakter." });
        if (tanggal == default) return BadRequest(new { message = "Tanggal log wajib diisi." });

        var existing = await db.WadOverflowLogs.AsNoTracking()
            .FirstOrDefaultAsync(x => x.RequestId == requestId, ct);
        if (existing != null)
            return Ok(ToLogDto(existing));

        var duplicate = await db.WadOverflowLogs.AsNoTracking()
            .FirstOrDefaultAsync(x => x.KodeAset == building.KodeAset && x.TanggalLog == tanggal, ct);
        if (duplicate != null)
            return Conflict(new { message = $"Log tanggal {tanggal:yyyy-MM-dd} untuk {building.NamaBangunan} sudah ada." });

        if (foto != null)
        {
            var signature = new byte[12];
            await using var input = foto.OpenReadStream();
            var count = await input.ReadAtLeastAsync(signature, signature.Length, throwOnEndOfStream: false, cancellationToken: ct);
            var error = WadPhotoPolicy.Validate(foto.FileName, foto.ContentType, foto.Length, signature.AsSpan(0, count));
            if (error != null) return BadRequest(new { message = error });
            using var imageStream = foto.OpenReadStream();
            var imageError = WadPhotoPolicy.ValidateImage(imageStream);
            if (imageError != null) return BadRequest(new { message = imageError });
        }

        var user = await db.Users.AsNoTracking()
            .Where(x => x.Id == CurrentUserId)
            .Select(x => x.Name)
            .FirstOrDefaultAsync(ct);

        var log = new WadOverflowLog
        {
            KodeAset = building.KodeAset,
            Minggu = WeekCode(tanggal),
            TanggalLog = tanggal,
            StatusOperasi = normalizedStatus,
            DetailBukaan = string.IsNullOrWhiteSpace(detailBukaan) ? null : detailBukaan.Trim(),
            KondisiFisik = string.IsNullOrWhiteSpace(kondisiFisik) ? null : kondisiFisik.Trim(),
            PetugasNama = string.IsNullOrWhiteSpace(petugasNama) ? user : petugasNama.Trim(),
            PemeriksaNama = string.IsNullOrWhiteSpace(pemeriksaNama) ? null : pemeriksaNama.Trim(),
            RequestId = requestId,
            CreatedAt = DateTime.UtcNow,
        };

        await using var transaction = await db.Database.BeginTransactionAsync(ct);
        string? filePath = null;
        var committed = false;
        try
        {
            db.WadOverflowLogs.Add(log);
            await db.SaveChangesAsync(ct);

            if (foto != null)
            {
                var root = WadPhotoPolicy.Root(configuration, environment);
                var relativePath = WadPhotoPolicy.RelativePath("overflow", log.Id, Path.GetExtension(foto.FileName));
                filePath = WadPhotoPolicy.ResolvePath(root, relativePath);
                if (filePath == null) return BadRequest(new { message = "Nama berkas foto tidak valid." });

                Directory.CreateDirectory(Path.GetDirectoryName(filePath)!);
                await using (var output = new FileStream(filePath, FileMode.CreateNew, FileAccess.Write, FileShare.None))
                    await foto.CopyToAsync(output, ct);

                db.WadOverflowLogPhotos.Add(new WadOverflowLogPhoto
                {
                    LogId = log.Id,
                    FileUrl = relativePath,
                    CreatedAt = DateTime.UtcNow,
                });
                await db.SaveChangesAsync(ct);
            }

            building.KondisiTerakhir = log.KondisiFisik;
            building.UpdatedAt = DateTime.UtcNow;
            await db.SaveChangesAsync(ct);

            committed = true;
            await transaction.CommitAsync(ct);
        }
        catch (DbUpdateException error) when (IsUniqueViolation(error))
        {
            if (!committed && filePath != null && System.IO.File.Exists(filePath)) System.IO.File.Delete(filePath);
            return Conflict(new { message = "Log atau foto dengan referensi yang sama sudah tersimpan." });
        }
        catch
        {
            if (!committed && filePath != null && System.IO.File.Exists(filePath)) System.IO.File.Delete(filePath);
            throw;
        }

        var photo = await db.WadOverflowLogPhotos.AsNoTracking()
            .Where(x => x.LogId == log.Id)
            .OrderBy(x => x.Id)
            .Select(x => (long?)x.Id)
            .FirstOrDefaultAsync(ct);
        return Ok(ToLogDto(log) with { FotoId = photo });
    }

    [HttpGet("pengamatan-air/foto/{photoId:long}")]
    public async Task<IActionResult> GetPengamatanAirPhoto(long photoId, CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Read)) return Forbid();

        var photo = await db.WadOverflowLogPhotos.AsNoTracking()
            .FirstOrDefaultAsync(x => x.Id == photoId, ct);
        if (photo == null) return NotFound();

        var path = WadPhotoPolicy.ResolvePath(WadPhotoPolicy.Root(configuration, environment), photo.FileUrl);
        var contentType = path == null ? null : WadPhotoPolicy.ContentType(path);
        if (path == null || contentType == null || !System.IO.File.Exists(path)) return NotFound();

        Response.Headers.CacheControl = "private, no-store";
        Response.Headers["X-Content-Type-Options"] = "nosniff";
        return PhysicalFile(path, contentType, enableRangeProcessing: true);
    }

    [HttpPost("pengamatan-air/import")]
    [RequestSizeLimit(50 * 1024 * 1024)]
    public async Task<IActionResult> ImportPengamatanAirPreview(IFormFile file, CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Create)) return Forbid();
        if (file == null || file.Length == 0) return BadRequest(new { message = "File kosong." });
        if (!file.FileName.EndsWith(".xlsx", StringComparison.OrdinalIgnoreCase))
            return BadRequest(new { message = "Hanya file .xlsx yang diterima." });

        WadOverflowExcelParser.ParseResult result;
        await using (var stream = file.OpenReadStream())
        {
            try
            {
                result = WadOverflowExcelParser.Parse(stream);
            }
            catch (Exception ex)
            {
                logger.LogWarning(ex, "Gagal parse file overflow {FileName}", file.FileName);
                return BadRequest(new { message = "File tidak dapat dibaca. Pastikan format Excel sesuai template." });
            }
        }

        var existingKodeAset = await db.WadBuildings.AsNoTracking()
            .Select(x => x.KodeAset)
            .ToListAsync(ct);
        var existingSet = new HashSet<string>(existingKodeAset, StringComparer.OrdinalIgnoreCase);

        var preview = result.Buildings.Select(b => new WadImportBuildingPreview(
            b.KodeAset,
            b.Kanal,
            b.NamaBangunan,
            b.UkuranDimensi,
            b.Wilayah,
            existingSet.Contains(b.KodeAset),
            b.Logs.Count,
            b.Logs.Select(l => new WadImportLogPreview(
                l.TanggalLog.ToString("yyyy-MM-dd"),
                l.StatusOperasi,
                l.DetailBukaan,
                l.KondisiFisik,
                l.Keterangan)).ToList())).ToList();

        return Ok(new WadImportPreviewResponse(
            file.FileName,
            preview.Count,
            preview.Sum(b => b.TotalLogs),
            result.Warnings,
            preview));
    }

    [HttpPost("pengamatan-air/import/confirm")]
    public async Task<IActionResult> ImportPengamatanAirConfirm(
        [FromBody] WadImportConfirmRequest request,
        CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Create)) return Forbid();
        if (request.Buildings == null || request.Buildings.Count == 0)
            return BadRequest(new { message = "Tidak ada data untuk diimpor." });

        var imported = 0;
        var updated = 0;

        foreach (var building in request.Buildings)
        {
            if (string.IsNullOrWhiteSpace(building.KodeAset)) continue;

            var existing = await db.WadBuildings
                .FirstOrDefaultAsync(x => x.KodeAset == building.KodeAset.Trim(), ct);

            if (existing == null)
            {
                existing = new WadBuilding
                {
                    KodeAset = building.KodeAset.Trim(),
                    Kanal = building.Kanal?.Trim() ?? "",
                    NamaBangunan = building.NamaBangunan?.Trim() ?? "",
                    UkuranDimensi = building.UkuranDimensi?.Trim(),
                    Wilayah = building.Wilayah?.Trim() ?? "",
                    JenisBangunan = "OVERFLOW",
                    Aktif = true,
                    SortOrder = int.TryParse(building.KodeAset.Trim().Replace("M", ""), out var sort) ? sort : 0,
                };
                db.WadBuildings.Add(existing);
                await db.SaveChangesAsync(ct);
            }
            else
            {
                if (!string.IsNullOrWhiteSpace(building.Kanal)) existing.Kanal = building.Kanal.Trim();
                if (!string.IsNullOrWhiteSpace(building.NamaBangunan)) existing.NamaBangunan = building.NamaBangunan.Trim();
                if (building.UkuranDimensi != null) existing.UkuranDimensi = building.UkuranDimensi.Trim();
                if (!string.IsNullOrWhiteSpace(building.Wilayah)) existing.Wilayah = building.Wilayah.Trim();
                existing.UpdatedAt = DateTime.UtcNow;
            }

            if (building.Logs == null || building.Logs.Count == 0) continue;

            foreach (var log in building.Logs)
            {
                if (!DateOnly.TryParse(log.TanggalLog, out var tanggal)) continue;

                var existingLog = await db.WadOverflowLogs
                    .FirstOrDefaultAsync(x => x.KodeAset == existing.KodeAset && x.TanggalLog == tanggal, ct);

                if (existingLog != null)
                {
                    existingLog.StatusOperasi = log.StatusOperasi?.Trim() ?? existingLog.StatusOperasi;
                    existingLog.DetailBukaan = log.DetailBukaan?.Trim();
                    existingLog.KondisiFisik = log.KondisiFisik?.Trim();
                    updated++;
                }
                else
                {
                    db.WadOverflowLogs.Add(new WadOverflowLog
                    {
                        KodeAset = existing.KodeAset,
                        Minggu = WeekCode(tanggal),
                        TanggalLog = tanggal,
                        StatusOperasi = log.StatusOperasi?.Trim() ?? "",
                        DetailBukaan = log.DetailBukaan?.Trim(),
                        KondisiFisik = log.KondisiFisik?.Trim(),
                        RequestId = Guid.NewGuid(),
                    });
                    imported++;
                }
            }

            var latestLog = await db.WadOverflowLogs
                .Where(x => x.KodeAset == existing.KodeAset)
                .OrderByDescending(x => x.TanggalLog)
                .FirstOrDefaultAsync(ct);
            if (latestLog != null)
            {
                existing.KondisiTerakhir = latestLog.KondisiFisik;
                existing.UpdatedAt = DateTime.UtcNow;
            }
        }

        await db.SaveChangesAsync(ct);
        return Ok(new { imported, updated, totalBuildings = request.Buildings.Count });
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

    [HttpGet("subsiden/foto/{photoId:long}")]
    public async Task<IActionResult> GetSubsidenPhoto(long photoId, CancellationToken ct)
    {
        if (!await HasPermission(SubsidenMenu, MenuPermission.Read)) return Forbid();

        var photo = await db.WadSubsidenPhotos.AsNoTracking()
            .FirstOrDefaultAsync(x => x.Id == photoId, ct);
        if (photo == null) return NotFound();

        var path = WadPhotoPolicy.ResolvePath(WadPhotoPolicy.Root(configuration, environment), photo.FileUrl);
        var contentType = path == null ? null : WadPhotoPolicy.ContentType(path);
        if (path == null || contentType == null || !System.IO.File.Exists(path)) return NotFound();

        Response.Headers.CacheControl = "private, no-store";
        Response.Headers["X-Content-Type-Options"] = "nosniff";
        return PhysicalFile(path, contentType, enableRangeProcessing: true);
    }

    /* =========================================================
       BLANGKO SIPON & LAHAN TERGENANG
    ========================================================= */

    [HttpGet("sipon")]
    public async Task<IActionResult> GetSipon(CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Read)) return Forbid();

        var records = await db.WadSiponInspections.AsNoTracking()
            .OrderByDescending(x => x.Tanggal)
            .ThenByDescending(x => x.Id)
            .ToListAsync(ct);
        var items = records.Select(ToSiponDto).ToList();

        var template = new WadSiponTemplateDto(
            new[] { "Persil", "Lintang", "Bujur", "Tanggal", "Kondisi", "TMA Inlet (cm)", "TMA Outlet (cm)", "Tanggul Inlet", "Tanggul Outlet", "Komponen", "Keterangan" },
            new[] { "B", "KB", "RB" },
            new[]
            {
                new WadSiponChecklistItem(1, "Pintu air / bangunan sipon"),
                new WadSiponChecklistItem(2, "Dinding dan lantai"),
                new WadSiponChecklistItem(3, "Tanggul inlet"),
                new WadSiponChecklistItem(4, "Tanggul outlet"),
            });
        return Ok(new WadSiponResponse(template, items));
    }

    [HttpPost("sipon")]
    public async Task<IActionResult> CreateSipon([FromBody] WadSiponInput input, CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Create)) return Forbid();

        var persil = await ResolvePersilAsync(input.Persil, input.PersilMasterId, ct);
        if (persil.Error != null) return BadRequest(new { message = persil.Error });
        if (input.Tanggal == default) return BadRequest(new { message = "Tanggal wajib diisi." });
        var coordError = ValidateCoordinates(input.Lintang, input.Bujur);
        if (coordError != null) return BadRequest(new { message = coordError });
        var kondisi = NormalizeChoice(input.Kondisi, "B", "KB", "RB");
        if (kondisi == null) return BadRequest(new { message = "Kondisi harus B, KB, atau RB." });

        var record = new WadSiponInspection
        {
            Persil = persil.Kode,
            PersilMasterId = persil.MasterId,
            Lintang = input.Lintang,
            Bujur = input.Bujur,
            Tanggal = input.Tanggal,
            Kondisi = kondisi,
            TmaInletCm = input.TmaInletCm,
            TmaOutletCm = input.TmaOutletCm,
            TanggulInlet = NormalizeChoice(input.TanggulInlet, "B", "KB", "RB"),
            TanggulOutlet = NormalizeChoice(input.TanggulOutlet, "B", "KB", "RB"),
            Komponen = JsonSerializer.Serialize(input.Komponen ?? Array.Empty<string>()),
            Keterangan = string.IsNullOrWhiteSpace(input.Keterangan) ? null : input.Keterangan.Trim(),
            CreatedBy = await CurrentUserName(ct),
            CreatedAt = DateTime.UtcNow,
        };
        db.WadSiponInspections.Add(record);
        await db.SaveChangesAsync(ct);
        return Ok(ToSiponDto(record));
    }

    [HttpGet("sipon/{id:long}")]
    public async Task<IActionResult> GetSiponDetail(long id, CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Read)) return Forbid();

        var record = await db.WadSiponInspections.AsNoTracking().FirstOrDefaultAsync(x => x.Id == id, ct);
        return record == null
            ? NotFound(new { message = "Catatan sipon tidak ditemukan." })
            : Ok(ToSiponDto(record));
    }

    [HttpPut("sipon/{id:long}")]
    public async Task<IActionResult> UpdateSipon(long id, [FromBody] WadSiponInput input, CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Update)) return Forbid();

        var record = await db.WadSiponInspections.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (record == null) return NotFound(new { message = "Catatan sipon tidak ditemukan." });

        var persil = await ResolvePersilForUpdateAsync(input.Persil, input.PersilMasterId, record.Persil, record.PersilMasterId, ct);
        if (persil.Error != null) return BadRequest(new { message = persil.Error });
        if (input.Tanggal == default) return BadRequest(new { message = "Tanggal wajib diisi." });
        var keepLegacyZero = input.Lintang == record.Lintang && input.Bujur == record.Bujur;
        var coordError = ValidateCoordinates(input.Lintang, input.Bujur, keepLegacyZero);
        if (coordError != null) return BadRequest(new { message = coordError });
        var kondisi = NormalizeChoice(input.Kondisi, "B", "KB", "RB");
        if (kondisi == null) return BadRequest(new { message = "Kondisi harus B, KB, atau RB." });

        record.Persil = persil.Kode;
        record.PersilMasterId = persil.MasterId;
        record.Lintang = input.Lintang;
        record.Bujur = input.Bujur;
        record.Tanggal = input.Tanggal;
        record.Kondisi = kondisi;
        record.TmaInletCm = input.TmaInletCm;
        record.TmaOutletCm = input.TmaOutletCm;
        record.TanggulInlet = NormalizeChoice(input.TanggulInlet, "B", "KB", "RB");
        record.TanggulOutlet = NormalizeChoice(input.TanggulOutlet, "B", "KB", "RB");
        record.Komponen = JsonSerializer.Serialize(input.Komponen ?? Array.Empty<string>());
        record.Keterangan = string.IsNullOrWhiteSpace(input.Keterangan) ? null : input.Keterangan.Trim();

        await db.SaveChangesAsync(ct);
        return Ok(ToSiponDto(record));
    }

    [HttpDelete("sipon/{id:long}")]
    public async Task<IActionResult> DeleteSipon(long id, CancellationToken ct)
    {
        if (!await HasPermission(PengamatanMenu, MenuPermission.Delete)) return Forbid();

        var record = await db.WadSiponInspections.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (record == null) return NotFound(new { message = "Catatan sipon tidak ditemukan." });

        db.WadSiponInspections.Remove(record);
        await db.SaveChangesAsync(ct);
        return NoContent();
    }

    [HttpGet("lahan-tergenang")]
    public async Task<IActionResult> GetLahanTergenang(CancellationToken ct)
    {
        if (!await HasPermission(LahanMenu, MenuPermission.Read)) return Forbid();

        var records = await db.WadFloodedLandObservations.AsNoTracking()
            .OrderByDescending(x => x.Tanggal)
            .ThenByDescending(x => x.Id)
            .ToListAsync(ct);
        var items = records.Select(ToLahanDto).ToList();

        var template = new WadLahanTemplateDto(
            new[] { "Persil", "Lintang", "Bujur", "Tanggal", "Kondisi", "TMAT (cm)", "Luas (Ha)", "Akses Jalan", "Tanggul", "Keterangan" },
            new[] { "LP", "T" },
            new[] { "B", "S" },
            new[] { "B", "J" });
        return Ok(new WadLahanResponse(template, items));
    }

    [HttpPost("lahan-tergenang")]
    public async Task<IActionResult> CreateLahanTergenang([FromBody] WadLahanInput input, CancellationToken ct)
    {
        if (!await HasPermission(LahanMenu, MenuPermission.Create)) return Forbid();

        var persil = await ResolvePersilAsync(input.Persil, input.PersilMasterId, ct);
        if (persil.Error != null) return BadRequest(new { message = persil.Error });
        if (input.Tanggal == default) return BadRequest(new { message = "Tanggal wajib diisi." });
        var coordError = ValidateCoordinates(input.Lintang, input.Bujur);
        if (coordError != null) return BadRequest(new { message = coordError });
        var kondisi = NormalizeChoice(input.Kondisi, "LP", "T");
        if (kondisi == null) return BadRequest(new { message = "Kondisi harus LP atau T." });

        var record = new WadFloodedLandObservation
        {
            Persil = persil.Kode,
            PersilMasterId = persil.MasterId,
            Lintang = input.Lintang,
            Bujur = input.Bujur,
            Tanggal = input.Tanggal,
            Kondisi = kondisi,
            TmatCm = input.TmatCm,
            LuasHa = input.LuasHa,
            AksesJalan = NormalizeChoice(input.AksesJalan, "B", "S"),
            Tanggul = NormalizeChoice(input.Tanggul, "B", "J"),
            Keterangan = string.IsNullOrWhiteSpace(input.Keterangan) ? null : input.Keterangan.Trim(),
            CreatedBy = await CurrentUserName(ct),
            CreatedAt = DateTime.UtcNow,
        };
        db.WadFloodedLandObservations.Add(record);
        await db.SaveChangesAsync(ct);
        return Ok(ToLahanDto(record));
    }

    [HttpGet("lahan-tergenang/{id:long}")]
    public async Task<IActionResult> GetLahanTergenangDetail(long id, CancellationToken ct)
    {
        if (!await HasPermission(LahanMenu, MenuPermission.Read)) return Forbid();

        var record = await db.WadFloodedLandObservations.AsNoTracking().FirstOrDefaultAsync(x => x.Id == id, ct);
        return record == null
            ? NotFound(new { message = "Observasi lahan tergenang tidak ditemukan." })
            : Ok(ToLahanDto(record));
    }

    [HttpPut("lahan-tergenang/{id:long}")]
    public async Task<IActionResult> UpdateLahanTergenang(long id, [FromBody] WadLahanInput input, CancellationToken ct)
    {
        if (!await HasPermission(LahanMenu, MenuPermission.Update)) return Forbid();

        var record = await db.WadFloodedLandObservations.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (record == null) return NotFound(new { message = "Observasi lahan tergenang tidak ditemukan." });

        var persil = await ResolvePersilForUpdateAsync(input.Persil, input.PersilMasterId, record.Persil, record.PersilMasterId, ct);
        if (persil.Error != null) return BadRequest(new { message = persil.Error });
        if (input.Tanggal == default) return BadRequest(new { message = "Tanggal wajib diisi." });
        var keepLegacyZero = input.Lintang == record.Lintang && input.Bujur == record.Bujur;
        var coordError = ValidateCoordinates(input.Lintang, input.Bujur, keepLegacyZero);
        if (coordError != null) return BadRequest(new { message = coordError });
        var kondisi = NormalizeChoice(input.Kondisi, "LP", "T");
        if (kondisi == null) return BadRequest(new { message = "Kondisi harus LP atau T." });

        record.Persil = persil.Kode;
        record.PersilMasterId = persil.MasterId;
        record.Lintang = input.Lintang;
        record.Bujur = input.Bujur;
        record.Tanggal = input.Tanggal;
        record.Kondisi = kondisi;
        record.TmatCm = input.TmatCm;
        record.LuasHa = input.LuasHa;
        record.AksesJalan = NormalizeChoice(input.AksesJalan, "B", "S");
        record.Tanggul = NormalizeChoice(input.Tanggul, "B", "J");
        record.Keterangan = string.IsNullOrWhiteSpace(input.Keterangan) ? null : input.Keterangan.Trim();

        await db.SaveChangesAsync(ct);
        return Ok(ToLahanDto(record));
    }

    [HttpDelete("lahan-tergenang/{id:long}")]
    public async Task<IActionResult> DeleteLahanTergenang(long id, CancellationToken ct)
    {
        if (!await HasPermission(LahanMenu, MenuPermission.Delete)) return Forbid();

        var record = await db.WadFloodedLandObservations.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (record == null) return NotFound(new { message = "Observasi lahan tergenang tidak ditemukan." });

        db.WadFloodedLandObservations.Remove(record);
        await db.SaveChangesAsync(ct);
        return NoContent();
    }

    /* =========================================================
       HELPER
    ========================================================= */

    private Task<bool> HasPermission(string menuCode, MenuPermission permission) =>
        permissions.HasPermissionAsync(User, menuCode, permission);

    private async Task<string> CurrentUserName(CancellationToken ct) =>
        await db.Users.AsNoTracking()
            .Where(x => x.Id == CurrentUserId)
            .Select(x => x.Name)
            .FirstOrDefaultAsync(ct)
        ?? User.Identity?.Name
        ?? "Sistem";

    // Identitas persil: utamakan PersilMasterId (kontrak baru). Permintaan lama yang hanya
    // mengirim teks tetap diterima bila cocok tepat satu baris aktif; kode/ nama yang cocok
    // ke beberapa sumber ditolak agar sumber tidak dipilih diam-diam.
    // Selama master belum pernah disinkronkan (kosong), validasi dilewati agar entri lama tidak macet.
    private sealed record PersilResolution(long? MasterId, string Kode, string? Error);

    // Pada edit, teks persil yang tidak berubah mempertahankan referensi lama apa adanya,
    // termasuk baris lama dengan PersilMasterId NULL. Referensi hanya berubah bila pengguna
    // memilih kandidat lain secara eksplisit atau mengubah teks persil.
    private async Task<PersilResolution> ResolvePersilForUpdateAsync(
        string? persil, long? persilMasterId, string existingKode, long? existingMasterId, CancellationToken ct)
    {
        var text = persil?.Trim() ?? "";
        if (string.Equals(text, existingKode, StringComparison.OrdinalIgnoreCase)
            && (persilMasterId is null || persilMasterId == existingMasterId))
            return new(existingMasterId, existingKode, null);

        return await ResolvePersilAsync(persil, persilMasterId, ct);
    }

    private async Task<PersilResolution> ResolvePersilAsync(string? persil, long? persilMasterId, CancellationToken ct)
    {
        var text = persil?.Trim() ?? "";

        if (persilMasterId is <= 0)
            return new(null, text, "PersilMasterId tidak valid.");

        if (persilMasterId is not null)
        {
            var row = await db.PersilMasters.AsNoTracking()
                .Where(x => x.Id == persilMasterId && x.Aktif)
                .Select(x => new { x.Id, x.KodePersil })
                .FirstOrDefaultAsync(ct);
            if (row == null)
                return new(null, text, "Persil yang dipilih tidak ditemukan atau tidak aktif.");
            if (text.Length > 0 && !string.Equals(text, row.KodePersil, StringComparison.OrdinalIgnoreCase))
                return new(null, text, "Kode persil tidak cocok dengan ID yang dipilih.");
            return new(row.Id, row.KodePersil, null);
        }

        if (text.Length == 0)
            return new(null, text, "Persil wajib diisi.");

        if (!await db.PersilMasters.AnyAsync(x => x.Aktif, ct))
            return new(null, text, null);

        var code = text.ToLowerInvariant();
        var matches = await db.PersilMasters.AsNoTracking()
            .Where(x => x.Aktif
                && (x.KodePersil.ToLower() == code
                    || (x.PersilId != null && x.PersilId.ToLower() == code)
                    || (x.NamaPersil != null && x.NamaPersil.ToLower() == code)))
            .Select(x => new { x.Id, x.KodePersil, x.Sumber })
            .Take(6)
            .ToListAsync(ct);

        if (matches.Count == 0)
            return new(null, text, $"Persil '{text}' tidak ada di master persil.");
        if (matches.Count > 1)
        {
            var sumber = string.Join(", ", matches.Select(m => m.Sumber).Distinct(StringComparer.OrdinalIgnoreCase));
            return new(null, text,
                $"Persil '{text}' cocok ke lebih dari satu baris master (sumber: {sumber}). Pilih persil dari daftar agar sumbernya jelas.");
        }
        return new(matches[0].Id, text, null);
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

    private static string? NormalizeChoice(string? value, params string[] allowed)
    {
        if (string.IsNullOrWhiteSpace(value)) return null;
        var normalized = value.Trim().ToUpperInvariant();
        return allowed.Contains(normalized, StringComparer.Ordinal) ? normalized : null;
    }

    // Koordinat opsional: kosong keduanya = entri manual. Bila salah satu diisi,
    // keduanya wajib lengkap dan dalam rentang derajat global. Transaksi baru menolak
    // 0,0 karena berarti koordinat tidak tersedia dan tidak boleh dipakai memetakan;
    // baris lama yang sudah 0,0 tetap boleh disimpan tanpa perubahan koordinat.
    private static string? ValidateCoordinates(decimal? lintang, decimal? bujur, bool keepLegacyZero = false)
    {
        if (lintang is null && bujur is null) return null;
        if (lintang is null || bujur is null)
            return "Lintang dan Bujur harus diisi berpasangan (atau kosongkan keduanya).";
        if (lintang is < -90 or > 90)
            return "Lintang harus berada di antara -90 dan 90.";
        if (bujur is < -180 or > 180)
            return "Bujur harus berada di antara -180 dan 180.";
        if (!keepLegacyZero && lintang == 0 && bujur == 0)
            return "Koordinat 0,0 dianggap tidak tersedia. Isi lintang dan bujur yang valid, atau kosongkan keduanya.";
        return null;
    }

    // M01 dimulai 29 Desember 2025 mengikuti seri mingguan sumber.
    private static string WeekCode(DateOnly date)
    {
        var week = ((date.DayNumber - SeriesStart.DayNumber) / 7) + 1;
        return $"M{Math.Max(week, 1):00}";
    }

    private static bool IsUniqueViolation(DbUpdateException error) =>
        error.InnerException is Npgsql.PostgresException { SqlState: "23505" };

    private static WadOverflowLogDto ToLogDto(WadOverflowLog log) => new(
        log.Id,
        log.Minggu,
        log.TanggalLog.ToString("yyyy-MM-dd"),
        log.StatusOperasi,
        log.DetailBukaan,
        log.KondisiFisik,
        log.PetugasNama,
        log.PemeriksaNama,
        null,
        log.CreatedAt);

    private static WadSiponRecordDto ToSiponDto(WadSiponInspection record) => new(
        record.Id,
        record.Persil,
        record.Lintang,
        record.Bujur,
        record.Tanggal.ToString("yyyy-MM-dd"),
        record.Kondisi,
        record.TmaInletCm,
        record.TmaOutletCm,
        record.TanggulInlet,
        record.TanggulOutlet,
        record.Komponen,
        record.Keterangan,
        record.CreatedBy,
        record.CreatedAt,
        record.PersilMasterId);

    private static WadLahanRecordDto ToLahanDto(WadFloodedLandObservation record) => new(
        record.Id,
        record.Persil,
        record.Lintang,
        record.Bujur,
        record.Tanggal.ToString("yyyy-MM-dd"),
        record.Kondisi,
        record.TmatCm,
        record.LuasHa,
        record.AksesJalan,
        record.Tanggul,
        record.Keterangan,
        record.CreatedBy,
        record.CreatedAt,
        record.PersilMasterId);

    /* =========================================================
       MASTER DATA: BANGUNAN AIR
    ========================================================= */

    private const string MasterMenu = "WAD_ECS_MASTER";

    [HttpGet("master/bangunan")]
    public async Task<IActionResult> GetBuildings(
        [FromQuery] string? wilayah,
        [FromQuery] string? search,
        [FromQuery] bool? aktif,
        CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Read)) return Forbid();

        var query = db.WadBuildings.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(wilayah)) query = query.Where(x => x.Wilayah == wilayah.Trim());
        if (aktif.HasValue) query = query.Where(x => x.Aktif == aktif.Value);
        if (!string.IsNullOrWhiteSpace(search))
        {
            var q = search.Trim().ToLower();
            query = query.Where(x =>
                x.KodeAset.ToLower().Contains(q) ||
                x.NamaBangunan.ToLower().Contains(q) ||
                x.Kanal.ToLower().Contains(q));
        }

        var items = await query
            .OrderBy(x => x.SortOrder)
            .ThenBy(x => x.KodeAset)
            .Select(x => new WadBuildingDto(
                x.Id, x.KodeAset, x.Wilayah, x.Kanal, x.NamaBangunan,
                x.UkuranDimensi, x.JumlahPapan, x.JenisBangunan,
                x.Aktif, x.KondisiTerakhir, x.SortOrder))
            .ToListAsync(ct);

        return Ok(new WadBuildingList(items, items.Count));
    }

    [HttpPost("master/bangunan")]
    public async Task<IActionResult> CreateBuilding([FromBody] WadBuildingInput input, CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Create)) return Forbid();

        if (string.IsNullOrWhiteSpace(input.KodeAset)) return BadRequest(new { message = "Kode aset wajib diisi." });
        var exists = await db.WadBuildings.AnyAsync(x => x.KodeAset == input.KodeAset.Trim(), ct);
        if (exists) return Conflict(new { message = "Kode aset sudah ada." });

        var building = new WadBuilding
        {
            KodeAset = input.KodeAset.Trim(),
            Wilayah = input.Wilayah.Trim(),
            Kanal = input.Kanal.Trim(),
            NamaBangunan = input.NamaBangunan.Trim(),
            UkuranDimensi = input.UkuranDimensi?.Trim(),
            JumlahPapan = input.JumlahPapan,
            JenisBangunan = input.JenisBangunan.Trim(),
            Aktif = input.Aktif,
            SortOrder = input.SortOrder,
        };
        db.WadBuildings.Add(building);
        await db.SaveChangesAsync(ct);

        return Ok(new WadBuildingDto(
            building.Id, building.KodeAset, building.Wilayah, building.Kanal, building.NamaBangunan,
            building.UkuranDimensi, building.JumlahPapan, building.JenisBangunan,
            building.Aktif, building.KondisiTerakhir, building.SortOrder));
    }

    [HttpPut("master/bangunan/{id:long}")]
    public async Task<IActionResult> UpdateBuilding(long id, [FromBody] WadBuildingInput input, CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Update)) return Forbid();

        var building = await db.WadBuildings.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (building == null) return NotFound(new { message = "Bangunan tidak ditemukan." });

        var duplicate = await db.WadBuildings.AnyAsync(x => x.Id != id && x.KodeAset == input.KodeAset.Trim(), ct);
        if (duplicate) return Conflict(new { message = "Kode aset sudah digunakan bangunan lain." });

        building.KodeAset = input.KodeAset.Trim();
        building.Wilayah = input.Wilayah.Trim();
        building.Kanal = input.Kanal.Trim();
        building.NamaBangunan = input.NamaBangunan.Trim();
        building.UkuranDimensi = input.UkuranDimensi?.Trim();
        building.JumlahPapan = input.JumlahPapan;
        building.JenisBangunan = input.JenisBangunan.Trim();
        building.Aktif = input.Aktif;
        building.SortOrder = input.SortOrder;
        building.UpdatedAt = DateTime.UtcNow;

        await db.SaveChangesAsync(ct);

        return Ok(new WadBuildingDto(
            building.Id, building.KodeAset, building.Wilayah, building.Kanal, building.NamaBangunan,
            building.UkuranDimensi, building.JumlahPapan, building.JenisBangunan,
            building.Aktif, building.KondisiTerakhir, building.SortOrder));
    }

    [HttpDelete("master/bangunan/{id:long}")]
    public async Task<IActionResult> DeleteBuilding(long id, CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Update)) return Forbid();

        var building = await db.WadBuildings.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (building == null) return NotFound(new { message = "Bangunan tidak ditemukan." });

        building.Aktif = false;
        building.UpdatedAt = DateTime.UtcNow;
        await db.SaveChangesAsync(ct);

        return Ok(new { message = "Bangunan dinonaktifkan." });
    }

    /* =========================================================
       MASTER DATA: PATOK SUBSIDEN
    ========================================================= */

    [HttpGet("master/patok-subsiden")]
    public async Task<IActionResult> GetSubsidenStakes(
        [FromQuery] string? wilayah,
        [FromQuery] string? search,
        [FromQuery] bool? aktif,
        CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Read)) return Forbid();

        var query = db.WadSubsidenStakes.AsNoTracking();
        if (!string.IsNullOrWhiteSpace(wilayah)) query = query.Where(x => x.Wilayah == wilayah.Trim());
        if (aktif.HasValue) query = query.Where(x => x.Aktif == aktif.Value);
        if (!string.IsNullOrWhiteSpace(search))
        {
            var q = search.Trim().ToLower();
            query = query.Where(x =>
                x.KodePatok.ToLower().Contains(q) ||
                x.Blok.ToLower().Contains(q));
        }

        var items = await query
            .OrderBy(x => x.KodePatok)
            .Select(x => new WadSubsidenStakeMasterDto(
                x.Id, x.KodePatok, x.Wilayah, x.Blok,
                x.LintangRaw, x.Lintang, x.BujurRaw, x.Bujur,
                x.TahunTanam, x.KedalamanGambut, x.Aktif))
            .ToListAsync(ct);

        return Ok(new WadSubsidenStakeMasterList(items, items.Count));
    }

    [HttpPost("master/patok-subsiden")]
    public async Task<IActionResult> CreateSubsidenStake([FromBody] WadSubsidenStakeMasterInput input, CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Create)) return Forbid();

        if (string.IsNullOrWhiteSpace(input.KodePatok)) return BadRequest(new { message = "Kode patok wajib diisi." });
        var exists = await db.WadSubsidenStakes.AnyAsync(x => x.KodePatok == input.KodePatok.Trim(), ct);
        if (exists) return Conflict(new { message = "Kode patok sudah ada." });

        var stake = new WadSubsidenStake
        {
            KodePatok = input.KodePatok.Trim(),
            Wilayah = input.Wilayah.Trim(),
            Blok = input.Blok.Trim(),
            LintangRaw = input.LintangRaw?.Trim(),
            Lintang = input.Lintang,
            BujurRaw = input.BujurRaw?.Trim(),
            Bujur = input.Bujur,
            TahunTanam = input.TahunTanam,
            KedalamanGambut = input.KedalamanGambut?.Trim(),
            Aktif = input.Aktif,
        };
        db.WadSubsidenStakes.Add(stake);
        await db.SaveChangesAsync(ct);

        return Ok(new WadSubsidenStakeMasterDto(
            stake.Id, stake.KodePatok, stake.Wilayah, stake.Blok,
            stake.LintangRaw, stake.Lintang, stake.BujurRaw, stake.Bujur,
            stake.TahunTanam, stake.KedalamanGambut, stake.Aktif));
    }

    [HttpPut("master/patok-subsiden/{id:long}")]
    public async Task<IActionResult> UpdateSubsidenStake(long id, [FromBody] WadSubsidenStakeMasterInput input, CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Update)) return Forbid();

        var stake = await db.WadSubsidenStakes.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (stake == null) return NotFound(new { message = "Patok tidak ditemukan." });

        var duplicate = await db.WadSubsidenStakes.AnyAsync(x => x.Id != id && x.KodePatok == input.KodePatok.Trim(), ct);
        if (duplicate) return Conflict(new { message = "Kode patok sudah digunakan patok lain." });

        stake.KodePatok = input.KodePatok.Trim();
        stake.Wilayah = input.Wilayah.Trim();
        stake.Blok = input.Blok.Trim();
        stake.LintangRaw = input.LintangRaw?.Trim();
        stake.Lintang = input.Lintang;
        stake.BujurRaw = input.BujurRaw?.Trim();
        stake.Bujur = input.Bujur;
        stake.TahunTanam = input.TahunTanam;
        stake.KedalamanGambut = input.KedalamanGambut?.Trim();
        stake.Aktif = input.Aktif;
        stake.UpdatedAt = DateTime.UtcNow;

        await db.SaveChangesAsync(ct);

        return Ok(new WadSubsidenStakeMasterDto(
            stake.Id, stake.KodePatok, stake.Wilayah, stake.Blok,
            stake.LintangRaw, stake.Lintang, stake.BujurRaw, stake.Bujur,
            stake.TahunTanam, stake.KedalamanGambut, stake.Aktif));
    }

    [HttpDelete("master/patok-subsiden/{id:long}")]
    public async Task<IActionResult> DeleteSubsidenStake(long id, CancellationToken ct)
    {
        if (!await HasPermission(MasterMenu, MenuPermission.Update)) return Forbid();

        var stake = await db.WadSubsidenStakes.FirstOrDefaultAsync(x => x.Id == id, ct);
        if (stake == null) return NotFound(new { message = "Patok tidak ditemukan." });

        stake.Aktif = false;
        stake.UpdatedAt = DateTime.UtcNow;
        await db.SaveChangesAsync(ct);

        return Ok(new { message = "Patok dinonaktifkan." });
    }
}

public sealed record WadSiponInput(
    string? Persil,
    decimal? Lintang,
    decimal? Bujur,
    DateOnly Tanggal,
    string? Kondisi,
    decimal? TmaInletCm,
    decimal? TmaOutletCm,
    string? TanggulInlet,
    string? TanggulOutlet,
    string[]? Komponen,
    string? Keterangan,
    long? PersilMasterId = null);

public sealed record WadLahanInput(
    string? Persil,
    decimal? Lintang,
    decimal? Bujur,
    DateOnly Tanggal,
    string? Kondisi,
    decimal? TmatCm,
    decimal? LuasHa,
    string? AksesJalan,
    string? Tanggul,
    string? Keterangan,
    long? PersilMasterId = null);
