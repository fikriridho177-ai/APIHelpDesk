using System.Data.Common;
using System.Globalization;
using AuthUtility.Api.Wad;
using AuthUtility.Application.DTOs.Security;
using AuthUtility.Application.Interfaces;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace AuthUtility.Api.Controllers;

// Unduhan blangko resmi WAD (template Job) yang diisi dari data pengamatan.
// Template disimpan sebagai EmbeddedResource; hanya sel input yang diubah sehingga
// formula, tanda tangan, gambar, dan tata letak cetak tetap seperti aslinya.
[ApiController]
[Route("api/wad/blangko")]
[Authorize]
public class WadBlangkoController(
    MyKTTATestDbContext db,
    IPermissionService permissions,
    ILogger<WadBlangkoController> logger
) : ControllerBase
{
    private const string CurahHujanResource = "Wad.BlangkoCurahHujan.xlsx";
    private const string TmakResource = "Wad.BlangkoTmak.xlsx";
    private const string TmatResource = "Wad.BlangkoTmat.xlsx";
    private const string RekapResource = "Wad.RekapTahunan.xlsx";
    private const string XlsxMime = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
    private const string CurahHujanMenu = "WAD_ECS_CURAH_HUJAN";
    private const string TmakMenu = "WAD_ECS_TMAK";
    private const string TmatMenu = "WAD_ECS_PENGAMATAN_AIR";

    // GET api/wad/blangko/titik?parameter=curah-hujan&bulan=2026-11&periode=mingguan&tanggal=2026-11-03
    // Daftar titik pengamatan yang bisa dipilih untuk mengisi blangko, beserta
    // jumlah data pada rentang yang diminta (bulanan atau irisan harian/mingguan).
    [HttpGet("titik")]
    public async Task<IActionResult> GetTitik(
        string? parameter,
        string? bulan,
        string? periode,
        string? tanggal,
        CancellationToken ct)
    {
        var kind = (parameter ?? "").Trim().ToLowerInvariant();
        var menu = kind switch
        {
            "curah-hujan" => CurahHujanMenu,
            "tmak" => TmakMenu,
            "tmat" => TmatMenu,
            _ => null,
        };
        if (menu == null) return BadRequest(new { message = "Parameter blangko tidak dikenal." });
        if (!await permissions.HasPermissionAsync(User, menu, MenuPermission.Read)) return Forbid();
        if (!TryParseSlice(periode, bulan, tanggal, out var slice, out var sliceError))
            return BadRequest(new { message = sliceError });

        var start = slice.Start;
        try
        {
            var end = start.AddMonths(1);
            List<object> items;
            switch (kind)
            {
                case "curah-hujan":
                    var gauges = await WadHydrologyReader.ReadRainGauges(db, ct);
                    var rain = (await WadHydrologyReader.ReadRainMonth(db, start, end, ct))
                        .Where(row => slice.Contains(row.Tanggal))
                        .ToList();
                    var rainGroups = rain.GroupBy(row => row.Pos, StringComparer.OrdinalIgnoreCase)
                        .ToDictionary(group => group.Key, group => group.ToList(), StringComparer.OrdinalIgnoreCase);
                    items = gauges.Select(pos =>
                    {
                        rainGroups.TryGetValue(pos, out var rows);
                        var wilayah = RegionOf(pos);
                        return (object)new
                        {
                            kode = pos,
                            wilayah,
                            observasi = rows?.Count ?? 0,
                            terakhir = rows?.Count > 0 ? rows.Max(row => row.Tanggal).ToString("yyyy-MM-dd") : null,
                        };
                    }).ToList();
                    break;

                case "tmak":
                    var tmaks = await WadHydrologyReader.ReadTmakCodes(db, ct);
                    var tmakRows = (await WadHydrologyReader.ReadTmakMonth(db, start, end, ct))
                        .Where(row => slice.Contains(row.Tanggal))
                        .ToList();
                    var tmakGroups = tmakRows.GroupBy(row => row.Pos, StringComparer.OrdinalIgnoreCase)
                        .ToDictionary(group => group.Key, group => group.ToList(), StringComparer.OrdinalIgnoreCase);
                    items = tmaks.Select(pos =>
                    {
                        tmakGroups.TryGetValue(pos, out var rows);
                        return (object)new
                        {
                            kode = pos,
                            wilayah = RegionOf(pos),
                            observasi = rows?.Count ?? 0,
                            terakhir = rows?.Count > 0 ? rows.Max(row => row.Tanggal).ToString("yyyy-MM-dd") : null,
                        };
                    }).ToList();
                    break;

                default:
                    var tmats = await WadHydrologyReader.ReadTmatCodes(db, ct);
                    var tmatRows = (await WadHydrologyReader.ReadTmatMonth(db, start, end, ct))
                        .Where(row => slice.Contains(row.Tanggal))
                        .ToList();
                    var tmatGroups = tmatRows.GroupBy(row => row.Pos, StringComparer.OrdinalIgnoreCase)
                        .ToDictionary(group => group.Key, group => group.ToList(), StringComparer.OrdinalIgnoreCase);
                    items = tmats.Select(point =>
                    {
                        tmatGroups.TryGetValue(point.Pos, out var rows);
                        return (object)new
                        {
                            kode = point.Pos,
                            wilayah = string.IsNullOrWhiteSpace(point.Wilayah) ? RegionOf(point.Pos) : point.Wilayah,
                            observasi = rows?.Count ?? 0,
                            terakhir = rows?.Count > 0 ? rows.Max(row => row.Tanggal).ToString("yyyy-MM-dd") : null,
                        };
                    }).ToList();
                    break;
            }

            return Ok(new
            {
                parameter = kind,
                bulan = start.ToString("yyyy-MM"),
                periode = slice.ModeName,
                label = slice.Label,
                total = items.Count,
                items,
            });
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca daftar titik blangko {Parameter}", kind);
            return StatusCode(StatusCodes.Status503ServiceUnavailable,
                new { message = "Gagal membaca daftar titik pengamatan dari database. Coba lagi beberapa saat." });
        }
    }

    // GET api/wad/blangko/curah-hujan?bulan=2026-11&titik=W1-07-15&periode=harian&tanggal=2026-11-04
    // Tanpa titik: seluruh titik per wilayah. Dengan titik: hanya sheet wilayah
    // titik tersebut yang diisi, sheet lain tetap sebagai template kosong.
    // Rentang harian/mingguan mengisi irisan tanggal pada blangko bulanan resmi.
    [HttpGet("curah-hujan")]
    public async Task<IActionResult> GetCurahHujan(
        string? bulan,
        string? titik,
        string? periode,
        string? tanggal,
        CancellationToken ct)
    {
        if (!await permissions.HasPermissionAsync(User, CurahHujanMenu, MenuPermission.Read))
            return Forbid();

        if (!TryParseSlice(periode, bulan, tanggal, out var slice, out var sliceError))
            return BadRequest(new { message = sliceError });
        var scope = (titik ?? "").Trim();
        if (scope.Length > 40)
            return BadRequest(new { message = "Kode titik pengamatan maksimal 40 karakter." });

        try
        {
            var gauges = await WadHydrologyReader.ReadRainGauges(db, ct);
            var rows = (await WadHydrologyReader.ReadRainMonth(db, slice.Start, slice.Start.AddMonths(1), ct))
                .Where(row => slice.Contains(row.Tanggal))
                .ToList();
            if (scope.Length > 0)
            {
                if (!gauges.Contains(scope, StringComparer.OrdinalIgnoreCase))
                    return NotFound(new { message = $"Titik curah hujan '{scope}' tidak ditemukan pada data pengamatan." });
                rows = rows.Where(row => string.Equals(row.Pos, scope, StringComparison.OrdinalIgnoreCase)).ToList();
            }
            if (scope.Length > 0 && rows.Count == 0)
                return NotFound(TidakAdaData("curah hujan", scope, slice.Label));

            var template = OpenTemplate(CurahHujanResource);
            var bytes = WadBlangkoService.BuildCurahHujan(
                template,
                scope.Length > 0 ? new[] { scope } : gauges,
                rows.Select(row => new WadBlangkoService.RainRow(row.Pos, row.Tanggal, row.Pagi, row.Sore)).ToList(),
                slice.Start.Year,
                slice.Start.Month);

            var fileName = slice.Mode == Rentang.Bulanan
                ? WadBlangkoService.FileName(slice.Start.Year, slice.Start.Month, scope.Length > 0 ? scope : null)
                : WadBlangkoService.FileName("Curah Hujan", slice.Label, scope.Length > 0 ? scope : null);
            return File(bytes, XlsxMime, fileName);
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca data curah hujan untuk blangko");
            return StatusCode(StatusCodes.Status503ServiceUnavailable,
                new { message = "Gagal membaca data curah hujan dari database. Coba lagi beberapa saat." });
        }
    }

    // GET api/wad/blangko/tmak?bulan=2026-11&titik=...&periode=mingguan&tanggal=2026-11-03
    // Blangko TMAK per wilayah (W1–W4, KIN), empat pengamatan mingguan.
    // Rentang mingguan hanya mengisi kolom minggu yang dipilih.
    [HttpGet("tmak")]
    public async Task<IActionResult> GetTmak(
        string? bulan,
        string? titik,
        string? periode,
        string? tanggal,
        CancellationToken ct)
    {
        if (!await permissions.HasPermissionAsync(User, TmakMenu, MenuPermission.Read))
            return Forbid();

        if (!TryParseSlice(periode, bulan, tanggal, out var slice, out var sliceError))
            return BadRequest(new { message = sliceError });
        var scope = (titik ?? "").Trim();
        if (scope.Length > 40)
            return BadRequest(new { message = "Kode titik pengamatan maksimal 40 karakter." });

        try
        {
            var rows = (await WadHydrologyReader.ReadTmakMonth(db, slice.Start, slice.Start.AddMonths(1), ct))
                .Where(row => slice.Contains(row.Tanggal))
                .ToList();
            if (scope.Length > 0)
                rows = rows.Where(row => string.Equals(row.Pos, scope, StringComparison.OrdinalIgnoreCase)).ToList();
            if (scope.Length > 0 && rows.Count == 0)
                return NotFound(TidakAdaData("TMAK", scope, slice.Label));

            var bytes = WadBlangkoService.BuildTmak(
                OpenTemplate(TmakResource),
                rows.Select(row => new WadBlangkoService.TmakRow(row.Pos, row.Tanggal, row.Nilai)).ToList(),
                slice.Start.Year,
                slice.Start.Month);

            var fileName = slice.Mode == Rentang.Bulanan
                ? WadBlangkoService.FileName("TMAK", slice.Start.Year, slice.Start.Month, scope.Length > 0 ? scope : null)
                : WadBlangkoService.FileName("TMAK", slice.Label, scope.Length > 0 ? scope : null);
            return File(bytes, XlsxMime, fileName);
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca data TMAK untuk blangko");
            return StatusCode(StatusCodes.Status503ServiceUnavailable,
                new { message = "Gagal membaca data TMAK dari database. Coba lagi beberapa saat." });
        }
    }

    // GET api/wad/blangko/tmat?bulan=2026-11&titik=...&periode=mingguan&tanggal=2026-11-20
    // Blangko TMAT per wilayah (W1–W4, KIN), periode I dan II.
    // Rentang mingguan hanya mengisi periode yang memuat tanggal tersebut.
    [HttpGet("tmat")]
    public async Task<IActionResult> GetTmat(
        string? bulan,
        string? titik,
        string? periode,
        string? tanggal,
        CancellationToken ct)
    {
        if (!await permissions.HasPermissionAsync(User, TmatMenu, MenuPermission.Read))
            return Forbid();

        if (!TryParseSlice(periode, bulan, tanggal, out var slice, out var sliceError))
            return BadRequest(new { message = sliceError });
        var scope = (titik ?? "").Trim();
        if (scope.Length > 40)
            return BadRequest(new { message = "Kode titik pengamatan maksimal 40 karakter." });

        try
        {
            var rows = (await WadHydrologyReader.ReadTmatMonth(db, slice.Start, slice.Start.AddMonths(1), ct))
                .Where(row => slice.Contains(row.Tanggal))
                .ToList();
            if (scope.Length > 0)
                rows = rows.Where(row => string.Equals(row.Pos, scope, StringComparison.OrdinalIgnoreCase)).ToList();
            if (scope.Length > 0 && rows.Count == 0)
                return NotFound(TidakAdaData("TMAT", scope, slice.Label));

            var bytes = WadBlangkoService.BuildTmat(
                OpenTemplate(TmatResource),
                rows.Select(row => new WadBlangkoService.TmatRow(row.Pos, row.Wilayah, row.Tanggal, row.Nilai)).ToList(),
                slice.Start.Year,
                slice.Start.Month);

            var fileName = slice.Mode == Rentang.Bulanan
                ? WadBlangkoService.FileName("TMAT", slice.Start.Year, slice.Start.Month, scope.Length > 0 ? scope : null)
                : WadBlangkoService.FileName("TMAT", slice.Label, scope.Length > 0 ? scope : null);
            return File(bytes, XlsxMime, fileName);
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca data TMAT untuk blangko");
            return StatusCode(StatusCodes.Status503ServiceUnavailable,
                new { message = "Gagal membaca data TMAT dari database. Coba lagi beberapa saat." });
        }
    }

    // GET api/wad/blangko/tahunan?tahun=2026
    // Rekap gabungan resmi: Curah Hujan bulanan, TMAK per periode, dan TMAT
    // manual per periode dalam satu berkas Excel.
    [HttpGet("tahunan")]
    public async Task<IActionResult> GetTahunan(int? tahun, CancellationToken ct)
    {
        if (!await permissions.HasPermissionAsync(User, CurahHujanMenu, MenuPermission.Read)
            || !await permissions.HasPermissionAsync(User, TmakMenu, MenuPermission.Read)
            || !await permissions.HasPermissionAsync(User, TmatMenu, MenuPermission.Read))
            return Forbid();

        var year = tahun ?? DateTime.UtcNow.AddHours(7).Year;
        if (year is < 2000 or > 2100)
            return BadRequest(new { message = "Tahun rekap tidak valid." });

        var start = new DateTime(year, 1, 1);
        try
        {
            var gauges = await WadHydrologyReader.ReadRainGauges(db, ct);
            var rain = await WadHydrologyReader.ReadRainMonth(db, start, start.AddYears(1), ct);
            var tmak = await WadHydrologyReader.ReadTmakMonth(db, start, start.AddYears(1), ct);
            var tmat = await WadHydrologyReader.ReadTmatMonth(db, start, start.AddYears(1), ct);
            if (rain.Count == 0 && tmak.Count == 0 && tmat.Count == 0)
                return NotFound(new
                {
                    message = $"Belum ada data pengamatan apa pun pada tahun {year}. Pilih tahun lain.",
                });

            var bytes = WadBlangkoService.BuildRekapTahunan(
                OpenTemplate(RekapResource),
                year,
                gauges,
                rain.Select(row => new WadBlangkoService.RainRow(row.Pos, row.Tanggal, row.Pagi, row.Sore)).ToList(),
                tmak.Select(row => new WadBlangkoService.TmakRow(row.Pos, row.Tanggal, row.Nilai)).ToList(),
                tmat.Select(row => new WadBlangkoService.TmatRow(row.Pos, row.Wilayah, row.Tanggal, row.Nilai)).ToList());

            return File(bytes, XlsxMime, WadBlangkoService.FileNameAnnual(year));
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca data pengamatan untuk rekap tahunan {Tahun}", year);
            return StatusCode(StatusCodes.Status503ServiceUnavailable,
                new { message = "Gagal membaca data pengamatan dari database. Coba lagi beberapa saat." });
        }
    }

    private static object TidakAdaData(string label, string titik, string periodLabel) => new
    {
        message = $"Belum ada data pengamatan {label} untuk titik {titik} pada {periodLabel}. " +
                  "Pilih periode atau titik lain.",
    };

    private enum Rentang { Harian, Mingguan, Bulanan }

    private sealed record PeriodeSlice(DateTime Start, Rentang Mode, DateTime? Tanggal, string Label)
    {
        public string ModeName => Mode switch
        {
            Rentang.Harian => "harian",
            Rentang.Mingguan => "mingguan",
            _ => "bulanan",
        };

        public bool Contains(DateTime value) => Mode switch
        {
            Rentang.Harian => Tanggal != null && value.Date == Tanggal.Value.Date,
            Rentang.Mingguan => Tanggal != null && WeekIndex(value.Day) == WeekIndex(Tanggal.Value.Day),
            _ => true,
        };
    }

    private static bool TryParseSlice(
        string? periode,
        string? bulan,
        string? tanggal,
        out PeriodeSlice slice,
        out string error)
    {
        var mode = (periode ?? "").Trim().ToLowerInvariant();
        if (mode.Length == 0 || mode == "bulanan")
        {
            if (!TryParseMonth(bulan, out var start))
            {
                slice = null!;
                error = "Bulan pengamatan tidak valid. Gunakan format YYYY-MM.";
                return false;
            }
            slice = new PeriodeSlice(
                start, Rentang.Bulanan, null,
                $"{WadBlangkoService.MonthLabel(start.Month)} {start.Year}");
            error = "";
            return true;
        }

        if (mode is not ("harian" or "mingguan"))
        {
            slice = null!;
            error = "Rentang blangko tidak dikenal. Gunakan harian, mingguan, atau bulanan.";
            return false;
        }

        if (string.IsNullOrWhiteSpace(tanggal)
            || !DateTime.TryParseExact(tanggal.Trim(), "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var day)
            || day.Year is < 2000 or > 2100)
        {
            slice = null!;
            error = "Tanggal pengamatan wajib diisi dengan format YYYY-MM-DD untuk rentang harian atau mingguan.";
            return false;
        }

        var first = new DateTime(day.Year, day.Month, 1);
        slice = mode == "harian"
            ? new PeriodeSlice(first, Rentang.Harian, day,
                $"{day.Day:00} {WadBlangkoService.MonthLabel(day.Month)} {day.Year}")
            : new PeriodeSlice(first, Rentang.Mingguan, day,
                $"Minggu {WeekIndex(day.Day)} {WadBlangkoService.MonthLabel(day.Month)} {day.Year}");
        error = "";
        return true;
    }

    private static int WeekIndex(int day) => day switch
    {
        <= 7 => 1,
        <= 15 => 2,
        <= 22 => 3,
        _ => 4,
    };

    private static string RegionOf(string pos)
    {
        if (pos.StartsWith("W1-", StringComparison.OrdinalIgnoreCase)) return "Wilayah 1";
        if (pos.StartsWith("W2-", StringComparison.OrdinalIgnoreCase)) return "Wilayah 2";
        if (pos.StartsWith("W3-", StringComparison.OrdinalIgnoreCase)) return "Wilayah 3";
        if (pos.StartsWith("W4-", StringComparison.OrdinalIgnoreCase)) return "Wilayah 4";
        if (pos.StartsWith("KI", StringComparison.OrdinalIgnoreCase)) return "KIN";
        return "";
    }

    private static Stream OpenTemplate(string resourceName)
    {
        var stream = typeof(WadBlangkoService).Assembly.GetManifestResourceStream(resourceName);
        if (stream == null)
            throw new InvalidOperationException($"Template blangko '{resourceName}' tidak ditemukan pada assembly.");
        return stream;
    }

    private static bool TryParseMonth(string? value, out DateTime start)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            start = new DateTime(DateTime.UtcNow.AddHours(7).Year, DateTime.UtcNow.AddHours(7).Month, 1);
            return true;
        }
        return DateTime.TryParseExact(value.Trim(), "yyyy-MM", CultureInfo.InvariantCulture, DateTimeStyles.None, out start)
            && start.Year is >= 2000 and <= 2100;
    }
}
