using System.Data;
using System.Data.Common;
using System.Diagnostics;
using System.Globalization;
using AuthUtility.Application.Interfaces;
using AuthUtility.Api.IoT;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace AuthUtility.Api.Controllers;

// Diagnostic endpoint untuk cek konfigurasi MQTT Bridge dan LegacyLoggerMap.
// Endpoint ini read-only dan tidak mengubah data.
[ApiController]
[Route("api/iot/diagnostic")]
[Authorize]
public class IotDiagnosticController(
    MyKTTATestDbContext db,
    IOptions<IotMqttOptions> mqttOptions,
    IOptions<IotWebhookOptions> webhookOptions,
    MqttBridgeService mqttBridge,
    IotWorkerHeartbeatRegistry workerHeartbeat,
    IngestDeadLetterQueue deadLetter,
    IPermissionService permissions,
    ILogger<IotDiagnosticController> logger
) : ControllerBase
{
    private static readonly string[] AdminMenuCodes =
    {
        "DASHBOARD_IOT",
        "INTEGRASI_SINKRONISASI",
        "WAD_ECS_DEVICE_MANAGEMENT"
    };

    private async Task<bool> HasAccess()
    {
        foreach (var code in AdminMenuCodes)
        {
            if (await permissions.HasPermissionAsync(User, code, MenuPermission.Read)) return true;
        }
        return await permissions.IsSuperAdminAsync(User);
    }

    // GET api/iot/diagnostic/worker
    // Ringkasan heartbeat proses latar IoT (jembatan MQTT, langganan topik,
    // sweep status, retensi telemetri) untuk panel Worker & Heartbeat.
    [HttpGet("worker")]
    public async Task<IActionResult> GetWorkerHeartbeat()
    {
        if (!await HasAccess()) return Forbid();

        var now = DateTimeOffset.UtcNow;
        var workers = workerHeartbeat.Snapshot();

        DateTimeOffset? startedAt = null;
        long? uptimeSeconds = null;
        try
        {
            startedAt = new DateTimeOffset(Process.GetCurrentProcess().StartTime.ToUniversalTime());
            uptimeSeconds = Math.Max(0L, (long)(now - startedAt.Value).TotalSeconds);
        }
        catch (Exception ex)
        {
            logger.LogDebug(ex, "Waktu mulai proses API tidak dapat dibaca.");
        }

        return Ok(new
        {
            serverTime = now,
            startedAt,
            uptimeSeconds,
            state = IotWorkerHeartbeatRegistry.OverallState(workers),
            workers,
            deadLetter = new
            {
                written = deadLetter.TotalWritten,
                dropped = deadLetter.TotalDropped,
            },
        });
    }

    // GET api/iot/diagnostic/mqtt-bridge
    // Cek status MQTT Bridge dan konfigurasi LegacyLoggerMap
    [HttpGet("mqtt-bridge")]
    public async Task<IActionResult> GetMqttBridgeStatus()
    {
        if (!await HasAccess()) return Forbid();

        var options = mqttOptions.Value;
        var webhook = webhookOptions.Value;

        return Ok(new
        {
            bridge = new
            {
                isConnected = mqttBridge.IsConnected,
                brokerUrl = options.BrokerUrl,
                username = options.Username,
                topicPrefix = options.TopicPrefix,
                enabled = options.Enabled,
            },
            webhook = new
            {
                configured = webhook.Enabled,
            },
            legacyLoggerMap = options.LegacyLoggerMap,
            legacyLoggerMapCount = options.LegacyLoggerMap.Count,
            vendorTopics = options.VendorTopics,
            vendorTopicCount = options.VendorTopics.Count,
            // Peta kosong bukan kerusakan: perangkat mengirim telemetri lewat HTTP, jadi
            // jalur MQTT -> tabel raw hanya cadangan. Dulu pesan ini menyebut MyKTTATest
            // (SQL Server) padahal penerusannya menulis ke TrnLoggerRawHdr di PostgreSQL.
            message = options.LegacyLoggerMap.Count == 0
                ? "Penerusan telemetri lewat kanal MQTT belum dipetakan; perangkat mengirim data melalui HTTP sehingga tidak ada bacaan yang hilang."
                : $"{options.LegacyLoggerMap.Count} perangkat dipetakan ke logger untuk penerusan telemetri lewat kanal MQTT."
        });
    }

    // GET api/iot/diagnostic/data-ingestion
    // Cek apakah data benar-benar masuk ke tabel raw PostgreSQL (7 hari terakhir).
    // Dulu dibatasi 5 kode parameter sehingga stasiun LPA/AWQ tidak terlihat sama
    // sekali walaupun logger-nya online, dan angka "data mentah 7 hari" di halaman
    // Integrasi tampak bertentangan dengan status kirim.
    [HttpGet("data-ingestion")]
    public async Task<IActionResult> GetDataIngestionStats()
    {
        if (!await HasAccess()) return Forbid();

        try
        {
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open) await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandTimeout = 30;
            command.CommandText = @"
                SELECT
                    L.""LoggerCode"",
                    P.""ParameterCode"",
                    COUNT(*) AS ""JumlahRaw"",
                    MIN(H.""TanggalSensor"") AS ""Pertama"",
                    MAX(H.""TanggalSensor"") AS ""Terakhir""
                FROM ""TrnLoggerRawHdr"" H
                INNER JOIN ""TrnLoggerRawDtl"" D ON D.""RawID"" = H.""RawID""
                INNER JOIN ""MstSensorParameter"" P ON P.""SensorParameterID"" = D.""SensorParameterID""
                INNER JOIN ""MstSensor"" S ON S.""SensorID"" = P.""SensorID""
                INNER JOIN ""MstLogger"" L ON L.""LoggerID"" = S.""LoggerID""
                WHERE H.""TanggalSensor"" >= now() - INTERVAL '7 days'
                GROUP BY L.""LoggerCode"", P.""ParameterCode""
                ORDER BY L.""LoggerCode"", P.""ParameterCode"";
            ";

            var stats = new List<object>();
            int totalRecords = 0;
            await using var reader = await command.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                var count = reader.GetInt32(2);
                totalRecords += count;
                stats.Add(new
                {
                    loggerCode = reader.GetString(0),
                    parameterCode = reader.GetString(1),
                    jumlahRaw = count,
                    pertama = reader.IsDBNull(3) ? (DateTime?)null : reader.GetDateTime(3),
                    terakhir = reader.IsDBNull(4) ? (DateTime?)null : reader.GetDateTime(4),
                });
            }

            return Ok(new
            {
                period = "7 hari terakhir",
                totalRecords,
                stats,
                message = stats.Count == 0
                    ? "Belum ada data mentah yang tercatat dalam 7 hari terakhir."
                    : $"Ada {stats.Count} kombinasi logger dan parameter dengan data mentah."
            });
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Gagal membaca statistik data ingestion");
            return StatusCode(503, new { message = "Gagal membaca statistik dari basis data." });
        }
    }

    // GET api/iot/diagnostic/parameter-check
    // Cek apakah parameter TEMPERATURE dan HUMIDITY sudah ada di MstSensorParameter
    [HttpGet("parameter-check")]
    public async Task<IActionResult> GetParameterCheck()
    {
        if (!await HasAccess()) return Forbid();

        try
        {
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open) await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandTimeout = 30;
            command.CommandText = @"
                SELECT 
                    L.""LoggerID"",
                    L.""LoggerCode"",
                    L.""NamaLogger"",
                    S.""SensorID"",
                    S.""SensorCode"",
                    P.""SensorParameterID"",
                    P.""ParameterCode"",
                    P.""NamaParameter"",
                    P.""OutputUnit"" AS ""Satuan"",
                    P.""Aktif"" AS ""ParameterAktif""
                FROM ""MstLogger"" L
                LEFT JOIN ""MstSensor"" S ON S.""LoggerID"" = L.""LoggerID""
                LEFT JOIN ""MstSensorParameter"" P ON P.""SensorID"" = S.""SensorID""
                WHERE L.""Aktif"" = TRUE
                  AND (P.""ParameterCode"" IS NULL OR UPPER(P.""ParameterCode"") IN ('TEMPERATURE', 'HUMIDITY'))
                ORDER BY L.""LoggerCode"", P.""ParameterCode"";
            ";

            var parameters = new List<ParameterProbe>();
            await using var reader = await command.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                parameters.Add(new ParameterProbe(
                    LoggerId: reader.GetInt32(0),
                    LoggerCode: reader.GetString(1),
                    NamaLogger: reader.IsDBNull(2) ? null : reader.GetString(2),
                    SensorId: reader.IsDBNull(3) ? null : reader.GetInt32(3),
                    SensorCode: reader.IsDBNull(4) ? null : reader.GetString(4),
                    SensorParameterId: reader.IsDBNull(5) ? null : reader.GetInt32(5),
                    ParameterCode: reader.IsDBNull(6) ? null : reader.GetString(6),
                    NamaParameter: reader.IsDBNull(7) ? null : reader.GetString(7),
                    Satuan: reader.IsDBNull(8) ? null : reader.GetString(8),
                    Aktif: reader.IsDBNull(9) ? null : reader.GetBoolean(9)));
            }

            var loggersWithTemp = parameters.Count(p => p.ParameterCode == "TEMPERATURE");
            var loggersWithHum = parameters.Count(p => p.ParameterCode == "HUMIDITY");
            var loggersWithoutTempHum = parameters.Count(p => p.ParameterCode == null);

            return Ok(new
            {
                totalLoggers = parameters.Select(p => p.LoggerCode).Distinct().Count(),
                loggersWithTemperature = loggersWithTemp,
                loggersWithHumidity = loggersWithHum,
                loggersMissingParameters = loggersWithoutTempHum,
                parameters,
                message = loggersWithoutTempHum > 0
                    ? $"WARNING: {loggersWithoutTempHum} logger belum punya parameter TEMPERATURE/HUMIDITY."
                    : "OK: Semua logger sudah punya parameter TEMPERATURE dan HUMIDITY."
            });
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Gagal membaca parameter check");
            return StatusCode(503, new { message = "Gagal membaca statistik dari basis data." });
        }
    }

    // GET api/iot/diagnostic/calibration-check
    // Cek apakah kalibrasi aktif untuk TEMPERATURE dan HUMIDITY
    [HttpGet("calibration-check")]
    public async Task<IActionResult> GetCalibrationCheck()
    {
        if (!await HasAccess()) return Forbid();

        try
        {
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open) await connection.OpenAsync();

            await using var command = connection.CreateCommand();
            command.CommandTimeout = 30;
            command.CommandText = @"
                SELECT 
                    L.""LoggerCode"",
                    P.""ParameterCode"",
                    K.""KalibrasiID"",
                    K.""Versi"",
                    K.""BerlakuMulai"",
                    K.""BerlakuSampai"",
                    K.""Aktif"" AS ""KalibrasiAktif"",
                    KP.""NamaParameter"" AS ""NilaiNama"",
                    KP.""NilaiParameter""
                FROM ""MstLogger"" L
                INNER JOIN ""MstSensor"" S ON S.""LoggerID"" = L.""LoggerID""
                INNER JOIN ""MstSensorParameter"" P ON P.""SensorID"" = S.""SensorID""
                LEFT JOIN ""MstKalibrasi"" K ON K.""SensorParameterID"" = P.""SensorParameterID""
                    AND K.""Aktif"" = TRUE
                    AND K.""BerlakuMulai"" <= now()
                    AND (K.""BerlakuSampai"" IS NULL OR K.""BerlakuSampai"" >= now())
                LEFT JOIN ""MstKalibrasiParameter"" KP ON KP.""KalibrasiID"" = K.""KalibrasiID""
                WHERE L.""Aktif"" = TRUE
                  AND S.""Aktif"" = TRUE
                  AND P.""Aktif"" = TRUE
                  AND UPPER(P.""ParameterCode"") IN ('TEMPERATURE', 'HUMIDITY')
                ORDER BY L.""LoggerCode"", P.""ParameterCode"", K.""BerlakuMulai"" DESC;
            ";

            var calibrations = new List<CalibrationProbe>();
            await using var reader = await command.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                calibrations.Add(new CalibrationProbe(
                    LoggerCode: reader.GetString(0),
                    ParameterCode: reader.GetString(1),
                    KalibrasiId: reader.IsDBNull(2) ? null : reader.GetInt64(2),
                    Versi: reader.IsDBNull(3) ? null : reader.GetInt32(3),
                    BerlakuMulai: reader.IsDBNull(4) ? null : reader.GetDateTime(4),
                    BerlakuSampai: reader.IsDBNull(5) ? null : reader.GetDateTime(5),
                    Aktif: reader.IsDBNull(6) ? null : reader.GetBoolean(6),
                    NilaiNama: reader.IsDBNull(7) ? null : reader.GetString(7),
                    NilaiParameter: reader.IsDBNull(8) ? null : reader.GetDecimal(8)));
            }

            var withCalibration = calibrations.Count(c => c.KalibrasiId != null);
            var withoutCalibration = calibrations.Count(c => c.KalibrasiId == null);

            return Ok(new
            {
                totalParameters = calibrations.Select(c => (c.LoggerCode, c.ParameterCode)).Distinct().Count(),
                withCalibration,
                withoutCalibration,
                calibrations,
                message = withoutCalibration > 0
                    ? $"WARNING: {withoutCalibration} parameter belum punya kalibrasi aktif."
                    : "OK: Semua parameter sudah punya kalibrasi aktif."
            });
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Gagal membaca calibration check");
            return StatusCode(503, new { message = "Gagal membaca statistik dari basis data." });
        }
    }

    private sealed record ParameterProbe(
        int LoggerId,
        string LoggerCode,
        string? NamaLogger,
        int? SensorId,
        string? SensorCode,
        int? SensorParameterId,
        string? ParameterCode,
        string? NamaParameter,
        string? Satuan,
        bool? Aktif);

    private sealed record CalibrationProbe(
        string LoggerCode,
        string ParameterCode,
        long? KalibrasiId,
        int? Versi,
        DateTime? BerlakuMulai,
        DateTime? BerlakuSampai,
        bool? Aktif,
        string? NilaiNama,
        decimal? NilaiParameter);
}
