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
            message = options.LegacyLoggerMap.Count == 0
                ? "WARNING: LegacyLoggerMap kosong. Data device tidak akan diteruskan ke MyKTTATest."
                : $"OK: {options.LegacyLoggerMap.Count} device mapped ke logger."
        });
    }

    // GET api/iot/diagnostic/data-ingestion
    // Cek apakah data benar-benar masuk ke MyKTTATest (7 hari terakhir)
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
                  AND UPPER(P.""ParameterCode"") IN ('TMAK_DISTANCE', 'TEMPERATURE', 'HUMIDITY', 'RAIN_TIP', 'SOIL_MOISTURE')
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
                    ? "Tidak ada data raw di MyKTTATest. Cek LegacyLoggerMap dan MQTT Bridge."
                    : $"Ada {stats.Count} parameter dengan data raw."
            });
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Gagal membaca statistik data ingestion");
            return StatusCode(503, new { message = "Gagal mengakses database MyKTTATest." });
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

            var parameters = new List<object>();
            await using var reader = await command.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                parameters.Add(new
                {
                    loggerId = reader.GetInt32(0),
                    loggerCode = reader.GetString(1),
                    namaLogger = reader.IsDBNull(2) ? null : reader.GetString(2),
                    sensorId = reader.IsDBNull(3) ? (int?)null : reader.GetInt32(3),
                    sensorCode = reader.IsDBNull(4) ? null : reader.GetString(4),
                    sensorParameterId = reader.IsDBNull(5) ? (int?)null : reader.GetInt32(5),
                    parameterCode = reader.IsDBNull(6) ? null : reader.GetString(6),
                    namaParameter = reader.IsDBNull(7) ? null : reader.GetString(7),
                    satuan = reader.IsDBNull(8) ? null : reader.GetString(8),
                    aktif = reader.IsDBNull(9) ? (bool?)null : reader.GetBoolean(9),
                });
            }

            var loggersWithTemp = parameters.Count(p => (string)typeof(object).GetProperty("parameterCode")?.GetValue(p) == "TEMPERATURE");
            var loggersWithHum = parameters.Count(p => (string)typeof(object).GetProperty("parameterCode")?.GetValue(p) == "HUMIDITY");
            var loggersWithoutTempHum = parameters.Count(p => (string)typeof(object).GetProperty("parameterCode")?.GetValue(p) == null);

            return Ok(new
            {
                totalLoggers = parameters.Select(p => (string)typeof(object).GetProperty("loggerCode")?.GetValue(p)).Distinct().Count(),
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
            return StatusCode(503, new { message = "Gagal mengakses database MyKTTATest." });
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

            var calibrations = new List<object>();
            await using var reader = await command.ExecuteReaderAsync();
            while (await reader.ReadAsync())
            {
                calibrations.Add(new
                {
                    loggerCode = reader.GetString(0),
                    parameterCode = reader.GetString(1),
                    kalibrasiId = reader.IsDBNull(2) ? (long?)null : reader.GetInt64(2),
                    versi = reader.IsDBNull(3) ? (int?)null : reader.GetInt32(3),
                    berlakuMulai = reader.IsDBNull(4) ? (DateTime?)null : reader.GetDateTime(4),
                    berlakuSampai = reader.IsDBNull(5) ? (DateTime?)null : reader.GetDateTime(5),
                    aktif = reader.IsDBNull(6) ? (bool?)null : reader.GetBoolean(6),
                    nilaiNama = reader.IsDBNull(7) ? null : reader.GetString(7),
                    nilaiParameter = reader.IsDBNull(8) ? (decimal?)null : reader.GetDecimal(8),
                });
            }

            var withCalibration = calibrations.Count(c => (long?)typeof(object).GetProperty("kalibrasiId")?.GetValue(c) != null);
            var withoutCalibration = calibrations.Count(c => (long?)typeof(object).GetProperty("kalibrasiId")?.GetValue(c) == null);

            return Ok(new
            {
                totalParameters = calibrations.Select(c => new { logger = (string)typeof(object).GetProperty("loggerCode")?.GetValue(c), param = (string)typeof(object).GetProperty("parameterCode")?.GetValue(c) }).Distinct().Count(),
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
            return StatusCode(503, new { message = "Gagal mengakses database MyKTTATest." });
        }
    }
}
