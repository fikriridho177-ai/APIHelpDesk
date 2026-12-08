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
    private const string XlsxMime = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
    private const string CurahHujanMenu = "WAD_ECS_CURAH_HUJAN";
    private const string TmakMenu = "WAD_ECS_TMAK";
    private const string TmatMenu = "WAD_ECS_PENGAMATAN_AIR";

    // GET api/wad/blangko/curah-hujan?bulan=2026-11
    // Satu berkas berisi empat sheet W1–W4 sesuai blangko Job.
    [HttpGet("curah-hujan")]
    public async Task<IActionResult> GetCurahHujan(string? bulan, CancellationToken ct)
    {
        if (!await permissions.HasPermissionAsync(User, CurahHujanMenu, MenuPermission.Read))
            return Forbid();

        if (!TryParseMonth(bulan, out var start))
            return BadRequest(new { message = "Bulan pengamatan tidak valid. Gunakan format YYYY-MM." });

        try
        {
            var gauges = await WadHydrologyReader.ReadRainGauges(db, ct);
            var rows = await WadHydrologyReader.ReadRainMonth(db, start, start.AddMonths(1), ct);
            var template = OpenTemplate(CurahHujanResource);
            var bytes = WadBlangkoService.BuildCurahHujan(
                template,
                gauges,
                rows.Select(row => new WadBlangkoService.RainRow(row.Pos, row.Tanggal, row.Pagi, row.Sore)).ToList(),
                start.Year,
                start.Month);

            return File(bytes, XlsxMime, WadBlangkoService.FileName(start.Year, start.Month));
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca data curah hujan untuk blangko");
            return StatusCode(StatusCodes.Status503ServiceUnavailable,
                new { message = "Gagal membaca data curah hujan dari database. Coba lagi beberapa saat." });
        }
    }

    // GET api/wad/blangko/tmak?bulan=2026-11
    // Blangko TMAK per wilayah (W1–W4, KIN), empat pengamatan mingguan.
    [HttpGet("tmak")]
    public async Task<IActionResult> GetTmak(string? bulan, CancellationToken ct)
    {
        if (!await permissions.HasPermissionAsync(User, TmakMenu, MenuPermission.Read))
            return Forbid();

        if (!TryParseMonth(bulan, out var start))
            return BadRequest(new { message = "Bulan pengamatan tidak valid. Gunakan format YYYY-MM." });

        try
        {
            var rows = await WadHydrologyReader.ReadTmakMonth(db, start, start.AddMonths(1), ct);
            var bytes = WadBlangkoService.BuildTmak(
                OpenTemplate(TmakResource),
                rows.Select(row => new WadBlangkoService.TmakRow(row.Pos, row.Tanggal, row.Nilai)).ToList(),
                start.Year,
                start.Month);

            return File(bytes, XlsxMime, WadBlangkoService.FileName("TMAK", start.Year, start.Month));
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca data TMAK untuk blangko");
            return StatusCode(StatusCodes.Status503ServiceUnavailable,
                new { message = "Gagal membaca data TMAK dari database. Coba lagi beberapa saat." });
        }
    }

    // GET api/wad/blangko/tmat?bulan=2026-11
    // Blangko TMAT per wilayah (W1–W4, KIN), periode I dan II.
    [HttpGet("tmat")]
    public async Task<IActionResult> GetTmat(string? bulan, CancellationToken ct)
    {
        if (!await permissions.HasPermissionAsync(User, TmatMenu, MenuPermission.Read))
            return Forbid();

        if (!TryParseMonth(bulan, out var start))
            return BadRequest(new { message = "Bulan pengamatan tidak valid. Gunakan format YYYY-MM." });

        try
        {
            var rows = await WadHydrologyReader.ReadTmatMonth(db, start, start.AddMonths(1), ct);
            var bytes = WadBlangkoService.BuildTmat(
                OpenTemplate(TmatResource),
                rows.Select(row => new WadBlangkoService.TmatRow(row.Pos, row.Wilayah, row.Tanggal, row.Nilai)).ToList(),
                start.Year,
                start.Month);

            return File(bytes, XlsxMime, WadBlangkoService.FileName("TMAT", start.Year, start.Month));
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca data TMAT untuk blangko");
            return StatusCode(StatusCodes.Status503ServiceUnavailable,
                new { message = "Gagal membaca data TMAT dari database. Coba lagi beberapa saat." });
        }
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
