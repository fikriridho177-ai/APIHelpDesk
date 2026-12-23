using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using AuthUtility.Api.IoT;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace AuthUtility.Api.Controllers;

// Endpoint ingest untuk logger legacy: menerima payload yang sama dengan
// ECS_Logger::SaveData lalu menyimpannya ke database MyKTTATest.
// Autentikasi memakai header X-Ingest-Key, nilainya dari
// konfigurasi "LegacyIngest:ApiKey". Tanpa konfigurasi, endpoint menolak.
[ApiController]
[Route("api/iot/legacy")]
public class LegacyLoggerIngestController(
    LegacyLoggerDataStore store,
    IConfiguration configuration,
    IngestDeadLetterQueue deadLetter,
    ILogger<LegacyLoggerIngestController> logger
) : ControllerBase
{
    private static readonly JsonSerializerOptions JsonOptions = new()
    {
        PropertyNameCaseInsensitive = true
    };

    [HttpPost("logger-data")]
    [AllowAnonymous]
    public async Task<IActionResult> SaveLoggerData(CancellationToken ct)
    {
        var keyError = ValidateIngestKey();
        if (keyError is not null) return keyError;

        string body;
        using (var reader = new StreamReader(Request.Body, Encoding.UTF8))
        {
            body = await reader.ReadToEndAsync(ct);
        }

        if (string.IsNullOrWhiteSpace(body))
            return BadRequest(new { status = "failed", message = "Body request kosong atau tidak valid" });

        LegacySaveRequest? request;
        try
        {
            request = JsonSerializer.Deserialize<LegacySaveRequest>(body, JsonOptions);
        }
        catch (JsonException)
        {
            return BadRequest(new { status = "failed", message = "Body request bukan JSON yang valid" });
        }

        if (request is null)
            return BadRequest(new { status = "failed", message = "Body request kosong atau tidak valid" });

        var loggerCode = request.Logger?.Code?.Trim();
        if (string.IsNullOrEmpty(loggerCode))
            return BadRequest(new { status = "failed", message = "Field logger.code wajib diisi" });

        if (string.IsNullOrWhiteSpace(request.Ts))
            return BadRequest(new { status = "failed", message = "Field ts wajib diisi" });

        if (request.Data is null || request.Data.Count == 0)
            return BadRequest(new { status = "failed", message = "Field data sensor wajib diisi" });

        if (!LegacyLoggerDataStore.TryParseSensorTime(request.Ts, out var sensorTime))
            return BadRequest(new
            {
                status = "failed",
                message = "Field ts harus berformat YYYY-MM-DD HH:MM:SS"
            });

        if (LegacyLoggerDataStore.IsSensorTimeTooFarFuture(sensorTime, LegacyLoggerDataStore.NowWib()))
        {
            logger.LogWarning(
                "Ingest legacy {LoggerCode} ditolak: ts {TanggalSensor} lebih dari {Toleransi} jam di depan jam server.",
                loggerCode, sensorTime, LegacyLoggerDataStore.FutureSensorToleranceHours);

            return BadRequest(new
            {
                status = "failed",
                message = $"Field ts tidak boleh lebih dari {LegacyLoggerDataStore.FutureSensorToleranceHours} jam di atas waktu server. Periksa jam perangkat {loggerCode}.",
                TanggalSensor = sensorTime.ToString("yyyy-MM-dd HH:mm:ss", System.Globalization.CultureInfo.InvariantCulture)
            });
        }

        try
        {
            var outcome = await store.SaveAsync(request, sensorTime, body, ct);

            if (outcome is null)
                return NotFound(new
                {
                    status = "failed",
                    message = "Logger tidak ditemukan atau tidak aktif",
                    logger = loggerCode
                });

            return Ok(new
            {
                status = "success",
                action = outcome.Action,
                message = outcome.Action == "updated"
                    ? "Payload DataLogger berhasil diperbarui"
                    : "Payload DataLogger berhasil diproses",
                RawID = outcome.RawId,
                LoggerCode = loggerCode,
                TanggalSensor = sensorTime.ToString("yyyy-MM-dd HH:mm:ss", System.Globalization.CultureInfo.InvariantCulture),
                JumlahRaw = outcome.JumlahRaw,
                JumlahHasil = outcome.JumlahHasil,
                UnknownParameters = outcome.UnknownParameters
            });
        }
        catch (Exception ex)
        {
            deadLetter.Enqueue("http-ingest", loggerCode, null, body, ex.Message);
            return StatusCode(500, new { status = "error", message = ex.Message });
        }
    }

    private IActionResult? ValidateIngestKey()
    {
        var expected = configuration["LegacyIngest:ApiKey"];
        if (string.IsNullOrWhiteSpace(expected))
        {
            logger.LogError("LegacyIngest:ApiKey belum dikonfigurasi; ingest legacy ditolak.");
            return StatusCode(503, new
            {
                status = "failed",
                message = "Ingest legacy belum dikonfigurasi di server (LegacyIngest:ApiKey)."
            });
        }

        var provided = Request.Headers["X-Ingest-Key"].ToString();
        if (string.IsNullOrEmpty(provided))
            return Unauthorized(new { status = "failed", message = "Header X-Ingest-Key wajib diisi" });

        var expectedBytes = Encoding.UTF8.GetBytes(expected);
        var providedBytes = Encoding.UTF8.GetBytes(provided);

        var matches = expectedBytes.Length == providedBytes.Length
            && CryptographicOperations.FixedTimeEquals(expectedBytes, providedBytes);

        return matches
            ? null
            : Unauthorized(new { status = "failed", message = "X-Ingest-Key tidak valid" });
    }
}
