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
    private const string XlsxMime = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";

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

        var photoLogIds = await db.WadOverflowLogPhotos.AsNoTracking()
            .Where(x => logs.Select(l => l.Id).Contains(x.LogId))
            .Select(x => x.LogId)
            .Distinct()
            .ToListAsync(ct);
        var withPhoto = photoLogIds.ToHashSet();
        var firstPhotoByLog = logs
            .Where(x => withPhoto.Contains(x.Id))
            .GroupBy(x => x.Id)
            .ToDictionary(g => g.Key, g => (long?)g.Key);

        var perWeek = logs
            .GroupBy(x => x.KodeAset)
            .ToDictionary(
                g => g.Key,
                g => (Buka: g.Count(x => x.StatusOperasi == "Buka"), Tutup: g.Count(x => x.StatusOperasi == "Tutup")));
        var bySlot = logs.ToDictionary(x => (x.KodeAset, x.TanggalLog));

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

        var codeSet = codes.ToHashSet();
        var luarDaftar = logs
            .Where(x => !codeSet.Contains(x.KodeAset))
            .Select(x => x.KodeAset)
            .Distinct()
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
        if (!await HasPermission(PengamatanMenu, MenuPermission.Create)
            && !await HasPermission(PengamatanMenu, MenuPermission.Update)) return Forbid();

        if (string.IsNullOrWhiteSpace(input.KodeAset))
            return BadRequest(new { message = "Bangunan air belum dipilih." });

        var tanggal = ParseDate(input.Tanggal);
        if (tanggal == null)
            return BadRequest(new { message = "Tanggal belum terbaca. Pakai format yyyy-MM-dd." });

        var status = NormalizeStatus(input.StatusOperasi);
        if (status == null && !string.IsNullOrWhiteSpace(input.StatusOperasi))
            return BadRequest(new { message = "Kondisi hanya boleh Buka atau Tutup." });

        var building = await db.WadBuildings.FirstOrDefaultAsync(
            x => x.KodeAset == input.KodeAset.Trim(), ct);
        if (building == null)
            return BadRequest(new { message = $"Bangunan air {input.KodeAset} tidak ada di daftar." });

        var existing = await db.WadOverflowLogs.FirstOrDefaultAsync(
            x => x.KodeAset == building.KodeAset && x.TanggalLog == tanggal.Value, ct);

        if (existing == null)
        {
            if (status == null)
                return BadRequest(new { message = "Kondisi Buka atau Tutup belum dipilih. Catatan baru harus punya kondisi." });

            existing = new WadOverflowLog
            {
                KodeAset = building.KodeAset,
                TanggalLog = tanggal.Value,
                StatusOperasi = status,
                RequestId = input.RequestId ?? Guid.NewGuid(),
            };
            db.WadOverflowLogs.Add(existing);
        }
        else if (status != null)
        {
            existing.StatusOperasi = status;
        }

        existing.Minggu = MingguOf(tanggal.Value);
        existing.DetailBukaan = TrimTo(input.DetailBukaan, 250);
        existing.KondisiFisik = TrimTo(input.KondisiFisik, 250);
        existing.MukaAirCm = input.MukaAirCm;
        existing.TinggiLuapanCm = input.TinggiLuapanCm;
        existing.PetugasNama = TrimTo(input.PetugasNama, 150);
        existing.PemeriksaNama = TrimTo(input.PemeriksaNama, 150);
        existing.PenandatanganWad = TrimTo(input.PenandatanganWad, 300);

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

        db.WadOverflowLogs.Remove(log);
        await db.SaveChangesAsync(ct);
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
        if (await db.WadBuildings.AnyAsync(x => x.KodeAset == kode, ct))
            return Conflict(new { message = $"Kode {kode} sudah dipakai bangunan lain." });

        var building = new WadBuilding
        {
            KodeAset = kode,
            Wilayah = input.Wilayah!.Trim(),
            Kanal = input.Kanal?.Trim() ?? "",
            NamaBangunan = input.NamaBangunan!.Trim(),
            UkuranDimensi = TrimTo(input.UkuranDimensi, 80),
            JumlahPapan = input.JumlahPapan,
            JenisBangunan = string.IsNullOrWhiteSpace(input.JenisBangunan)
                ? "OVERFLOW"
                : input.JenisBangunan.Trim().ToUpperInvariant(),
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
        if (!string.IsNullOrWhiteSpace(kode) && kode != building.KodeAset
            && await db.WadBuildings.AnyAsync(x => x.KodeAset == kode, ct))
            return Conflict(new { message = $"Kode {kode} sudah dipakai bangunan lain." });

        if (!string.IsNullOrWhiteSpace(kode)) building.KodeAset = kode!;
        building.Wilayah = input.Wilayah?.Trim() ?? building.Wilayah;
        building.Kanal = input.Kanal?.Trim() ?? building.Kanal;
        building.NamaBangunan = input.NamaBangunan?.Trim() ?? building.NamaBangunan;
        building.UkuranDimensi = TrimTo(input.UkuranDimensi, 80);
        building.JumlahPapan = input.JumlahPapan;
        if (!string.IsNullOrWhiteSpace(input.JenisBangunan))
            building.JenisBangunan = input.JenisBangunan.Trim().ToUpperInvariant();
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

    private static DateOnly? ParseDate(string? value) =>
        DateOnly.TryParse(value, out var parsed) ? parsed : null;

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
