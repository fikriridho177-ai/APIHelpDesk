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
    // Dibatasi 5 kode parameter sehingga stasiun LPA/AWQ tidak terlihat sama sekali
    // walau logger-nya online, lalu diperinci per logger-parameter sampai 71 baris
    // yang sulit dibaca. Sekarang dihitung dari payload (satu baris = satu header
    // TrnLoggerRawHdr): "stats" per hari untuk garis besar, "byLogger" per logger dengan
    // kolom per hari sehingga terlihat logger mana yang berhenti mengirim di hari tertentu.
    [HttpGet("data-ingestion")]
    public async Task<IActionResult> GetDataIngestionStats()
    {
        if (!await HasAccess()) return Forbid();

        try
        {
            var now = DateTimeOffset.UtcNow;
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open) await connection.OpenAsync();

            var hari = new List<object>();
            var dayKeys = new List<string>();
            await using (var command = connection.CreateCommand())
            {
                command.CommandTimeout = 30;
                command.CommandText = @"
                    SELECT
                        to_char(date_trunc('day', H.""TanggalSensor"" AT TIME ZONE 'Asia/Jakarta')::date, 'YYYY-MM-DD') AS ""Tanggal"",
                        COUNT(DISTINCT H.""RawID"") AS ""JumlahPaket"",
                        COUNT(D.""RawDtlID"") AS ""JumlahBaris"",
                        COUNT(DISTINCT H.""LoggerID"") AS ""LoggerAktif"",
                        date_trunc('second', MAX(H.""ReceivedAt"")) AS ""TerakhirDiterima""
                    FROM ""TrnLoggerRawHdr"" H
                    LEFT JOIN ""TrnLoggerRawDtl"" D ON D.""RawID"" = H.""RawID""
                    WHERE H.""TanggalSensor"" >= now() - INTERVAL '7 days'
                    GROUP BY 1
                    ORDER BY 1 DESC;
                ";

                await using var reader = await command.ExecuteReaderAsync();
                while (await reader.ReadAsync())
                {
                    var tanggalHari = reader.GetString(0);
                    dayKeys.Add(tanggalHari);
                    hari.Add(new
                    {
                        tanggal = tanggalHari,
                        jumlahPaket = Convert.ToInt32(reader.GetValue(1)),
                        jumlahBaris = Convert.ToInt32(reader.GetValue(2)),
                        loggerAktif = Convert.ToInt32(reader.GetValue(3)),
                        terakhirDiterima = reader.IsDBNull(4) ? (DateTime?)null : reader.GetDateTime(4),
                    });
                }
            }

            // Rincian per logger × per hari. Satu baris = satu logger, kolomnya hari, jadi
            // langsung terlihat logger mana yang berhenti mengirim pada hari tertentu.
            // IntervalMenit ikut dibaca karena target kiriman harian berasal dari sana.
            var byLogger = new List<IngestionLoggerProbe>();
            await using (var command = connection.CreateCommand())
            {
                command.CommandTimeout = 30;
                command.CommandText = @"
                    SELECT
                        H.""LoggerID"",
                        L.""LoggerCode"",
                        L.""NamaLogger"",
                        L.""SourceType"",
                        L.""IntervalMenit"",
                        to_char(date_trunc('day', H.""TanggalSensor"" AT TIME ZONE 'Asia/Jakarta')::date, 'YYYY-MM-DD') AS ""Tanggal"",
                        COUNT(DISTINCT H.""RawID"") AS ""JumlahPaket"",
                        COUNT(D.""RawDtlID"") AS ""JumlahBaris"",
                        date_trunc('second', MAX(H.""ReceivedAt"")) AS ""TerakhirDiterima""
                    FROM ""TrnLoggerRawHdr"" H
                    LEFT JOIN ""TrnLoggerRawDtl"" D ON D.""RawID"" = H.""RawID""
                    LEFT JOIN ""MstLogger"" L ON L.""LoggerID"" = H.""LoggerID""
                    WHERE H.""TanggalSensor"" >= now() - INTERVAL '7 days'
                    GROUP BY H.""LoggerID"", L.""LoggerCode"", L.""NamaLogger"", L.""SourceType"", L.""IntervalMenit"", 6
                    ORDER BY L.""LoggerCode"", 6 DESC;
                ";

                await using var reader = await command.ExecuteReaderAsync();
                while (await reader.ReadAsync())
                {
                    byLogger.Add(new IngestionLoggerProbe(
                        LoggerId: reader.GetInt32(0),
                        LoggerCode: reader.IsDBNull(1) ? null : reader.GetString(1),
                        NamaLogger: reader.IsDBNull(2) ? null : reader.GetString(2),
                        SourceType: reader.IsDBNull(3) ? null : reader.GetString(3),
                        IntervalMenit: reader.IsDBNull(4) ? null : reader.GetInt32(4),
                        Tanggal: reader.GetString(5),
                        JumlahPaket: Convert.ToInt32(reader.GetValue(6)),
                        JumlahBaris: Convert.ToInt32(reader.GetValue(7)),
                        TerakhirDiterima: reader.IsDBNull(8) ? null : reader.GetDateTime(8)));
                }
            }

            int loggerCount = 0;
            int parameterCount = 0;
            int totalPaket = 0;
            int totalBaris = 0;
            await using (var command = connection.CreateCommand())
            {
                command.CommandTimeout = 30;
                command.CommandText = @"
                    SELECT
                        COUNT(DISTINCT H.""LoggerID""),
                        COUNT(DISTINCT P.""ParameterCode""),
                        COUNT(DISTINCT H.""RawID""),
                        COUNT(D.""RawDtlID"")
                    FROM ""TrnLoggerRawHdr"" H
                    LEFT JOIN ""TrnLoggerRawDtl"" D ON D.""RawID"" = H.""RawID""
                    LEFT JOIN ""MstSensorParameter"" P ON P.""SensorParameterID"" = D.""SensorParameterID""
                    WHERE H.""TanggalSensor"" >= now() - INTERVAL '7 days';
                ";

                await using var reader = await command.ExecuteReaderAsync();
                if (await reader.ReadAsync())
                {
                    loggerCount = Convert.ToInt32(reader.GetValue(0));
                    parameterCount = Convert.ToInt32(reader.GetValue(1));
                    totalPaket = Convert.ToInt32(reader.GetValue(2));
                    totalBaris = Convert.ToInt32(reader.GetValue(3));
                }
            }

            // Dirangkum per logger; hari tanpa bacaan tidak dikirim supaya frontend mengisi sel-nya
            // dengan "—" dan celah itu tetap terlihat sebagai kekosongan, bukan sebagai nol.
            var windowStart = now.AddDays(-7);
            var loggers = byLogger
                .GroupBy(r => new { r.LoggerId, r.LoggerCode, r.NamaLogger, r.SourceType, r.IntervalMenit })
                .Select(g => new
                {
                    loggerId = g.Key.LoggerId,
                    loggerCode = g.Key.LoggerCode,
                    namaLogger = g.Key.NamaLogger,
                    sourceType = g.Key.SourceType,
                    intervalMenit = g.Key.IntervalMenit,
                    targetHarian = g.Key.IntervalMenit is > 0 ? 1440 / g.Key.IntervalMenit.Value : (int?)null,
                    totalPaket = g.Sum(r => r.JumlahPaket),
                    totalBaris = g.Sum(r => r.JumlahBaris),
                    hariKirim = g.Select(r => r.Tanggal).Distinct().Count(),
                    terakhirDiterima = g.Max(r => r.TerakhirDiterima),
                    // Semua kolom hari dikirim, termasuk yang kosong, supaya "tidak mengirim sama
                    // sekali" terlihat sebagai sel merah, bukan sebagai kolom yang hilang.
                    hari = dayKeys
                        .Select(tanggal =>
                        {
                            var row = g.FirstOrDefault(r => r.Tanggal == tanggal);
                            return new
                            {
                                tanggal,
                                jumlahPaket = row?.JumlahPaket ?? 0,
                                jumlahBaris = row?.JumlahBaris ?? 0,
                                targetPaket = DailyTarget(tanggal, g.Key.IntervalMenit, windowStart, now),
                            };
                        })
                        .ToList(),
                })
                .OrderBy(x => x.loggerCode ?? x.namaLogger ?? string.Empty, StringComparer.OrdinalIgnoreCase)
                .ToList();

            return Ok(new
            {
                period = "7 hari terakhir",
                totalPaket,
                totalRecords = totalBaris,
                loggerCount,
                parameterCount,
                stats = hari,
                byLogger = loggers,
                message = hari.Count == 0
                    ? "Belum ada paket data yang masuk dalam 7 hari terakhir."
                    : $"{hari.Count} hari penerimaan · {totalPaket.ToString("#,##0", CultureInfo.GetCultureInfo("id-ID"))} paket masuk · {totalBaris.ToString("#,##0", CultureInfo.GetCultureInfo("id-ID"))} baris bacaan dari {loggerCount} logger."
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

    // Target = jumlah slot kirim yang seharusnya sudah jatuh tempo pada hari itu. Hari pertama
    // dan terakhir jendela 7 hari hanya dihitung sebagian, jadi angkanya diproporsikan; tanpa ini
    // hari berjalan selalu tampak "kurang" dan tidak ada yang percaya warna merahnya.
    private static int? DailyTarget(string tanggal, int? intervalMenit, DateTimeOffset windowStart, DateTimeOffset now)
    {
        if (intervalMenit is not > 0) return null;
        if (!DateOnly.TryParseExact(tanggal, "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out var day))
        {
            return null;
        }

        var dayStart = new DateTimeOffset(day.Year, day.Month, day.Day, 0, 0, 0, TimeSpan.FromHours(7));
        var dayEnd = dayStart.AddDays(1);
        var start = dayStart > windowStart ? dayStart : windowStart;
        var end = dayEnd < now ? dayEnd : now;
        var minutes = (end - start).TotalMinutes;
        return minutes <= 0 ? 0 : (int)Math.Floor(minutes / intervalMenit.Value);
    }

    private sealed record IngestionLoggerProbe(
        int LoggerId,
        string? LoggerCode,
        string? NamaLogger,
        string? SourceType,
        int? IntervalMenit,
        string Tanggal,
        int JumlahPaket,
        int JumlahBaris,
        DateTime? TerakhirDiterima);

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
