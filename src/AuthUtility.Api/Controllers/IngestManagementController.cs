using System.Data.Common;
using AuthUtility.Application.Interfaces;
using AuthUtility.Api.IoT;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

[ApiController]
[Route("api/iot/ingest")]
[Authorize]
public class IngestManagementController(
    IngestDeadLetterQueue deadLetter,
    MyKTTATestDbContext db,
    IPermissionService permissions,
    ILogger<IngestManagementController> logger
) : ControllerBase
{
    private static readonly string[] AdminMenuCodes = { "DASHBOARD_IOT", "WAD_ECS_DEVICE_MANAGEMENT" };

    private async Task<bool> HasAccess()
    {
        foreach (var code in AdminMenuCodes)
        {
            if (await permissions.HasPermissionAsync(User, code, MenuPermission.Read)) return true;
        }
        return await permissions.IsSuperAdminAsync(User);
    }

    [HttpGet("dead-letter")]
    public async Task<IActionResult> GetDeadLetter(
        [FromQuery] int limit = 100,
        CancellationToken ct = default)
    {
        if (!await HasAccess()) return Forbid();

        var entries = await deadLetter.PeekAsync(Math.Min(limit, 500), ct);
        var pending = await deadLetter.GetPendingCountAsync(ct);

        return Ok(new
        {
            pending,
            totalWritten = deadLetter.TotalWritten,
            totalDropped = deadLetter.TotalDropped,
            entries
        });
    }

    [HttpPost("dead-letter/replay")]
    public async Task<IActionResult> ReplayDeadLetter(
        [FromQuery] int maxEntries = 1000,
        CancellationToken ct = default)
    {
        if (!await HasAccess()) return Forbid();

        var replayed = await deadLetter.ReplayAsync(
            async (entry, token) =>
            {
                try
                {
                    var request = System.Text.Json.JsonSerializer.Deserialize<LegacySaveRequest>(
                        entry.Payload,
                        new System.Text.Json.JsonSerializerOptions { PropertyNameCaseInsensitive = true });

                    if (request is null
                        || string.IsNullOrWhiteSpace(request.Logger?.Code)
                        || string.IsNullOrWhiteSpace(request.Ts)
                        || request.Data is null || request.Data.Count == 0)
                        return false;

                    if (!LegacyLoggerDataStore.TryParseSensorTime(request.Ts, out var sensorTime))
                        return false;

                    // Dead-letter lama boleh diputar ulang walau tertinggal, tetapi tidak
                    // boleh menulis TanggalSensor yang masih di depan jam server.
                    if (LegacyLoggerDataStore.IsSensorTimeTooFarFuture(
                            sensorTime, LegacyLoggerDataStore.NowWib()))
                        return false;

                    using var scope = HttpContext.RequestServices
                        .GetRequiredService<IServiceScopeFactory>()
                        .CreateScope();
                    var store = scope.ServiceProvider.GetRequiredService<LegacyLoggerDataStore>();
                    var outcome = await store.SaveAsync(request, sensorTime, entry.Payload, token);
                    return outcome is not null;
                }
                catch (Exception ex)
                {
                    logger.LogWarning(ex, "Replay dead-letter gagal untuk logger {LoggerCode}.", entry.LoggerCode);
                    return false;
                }
            },
            Math.Min(maxEntries, 10000),
            ct);

        return Ok(new { replayed });
    }

    [HttpGet("health")]
    public async Task<IActionResult> GetIngestHealth(CancellationToken ct = default)
    {
        if (!await HasAccess()) return Forbid();

        await using var connection = db.Database.GetDbConnection();
        if (connection.State != System.Data.ConnectionState.Open)
            await connection.OpenAsync(ct);

        await using var cmd = connection.CreateCommand();
        cmd.CommandText = """
            SELECT l."LoggerCode", l."LoggerID",
                   MAX(h."ReceivedAt") AS "LastReceivedAt",
                   MAX(h."TanggalSensor") AS "LastSensorDate",
                   COUNT(*) AS "TotalRows"
            FROM "TrnLoggerRawHdr" h
            JOIN "MstLogger" l ON l."LoggerID" = h."LoggerID"
            GROUP BY l."LoggerCode", l."LoggerID"
            ORDER BY l."LoggerID"
            """;

        var loggers = new List<object>();
        await using var reader = await cmd.ExecuteReaderAsync(ct);
        while (await reader.ReadAsync(ct))
        {
            var lastReceived = reader.IsDBNull(2) ? (DateTime?)null : reader.GetDateTime(2);
            var lastSensor = reader.IsDBNull(3) ? (DateTime?)null : reader.GetDateTime(3);
            var age = lastReceived.HasValue
                ? (DateTime.UtcNow - lastReceived.Value.ToUniversalTime()).TotalMinutes
                : (double?)null;

            loggers.Add(new
            {
                loggerCode = reader.GetString(0),
                loggerId = reader.GetInt32(1),
                lastReceivedAt = lastReceived?.ToString("yyyy-MM-dd HH:mm:ss"),
                lastSensorDate = lastSensor?.ToString("yyyy-MM-dd HH:mm:ss"),
                totalRows = reader.GetInt64(4),
                ageMinutes = age.HasValue ? Math.Round(age.Value, 1) : (double?)null,
                status = age switch
                {
                    null => "unknown",
                    < 10 => "healthy",
                    < 60 => "stale",
                    _ => "critical"
                }
            });
        }

        var pendingDeadLetters = await deadLetter.GetPendingCountAsync(ct);

        return Ok(new
        {
            loggers,
            deadLetter = new
            {
                pending = pendingDeadLetters,
                totalWritten = deadLetter.TotalWritten,
                totalDropped = deadLetter.TotalDropped
            },
            checkedAt = DateTime.UtcNow.AddHours(7).ToString("yyyy-MM-dd HH:mm:ss")
        });
    }
}
