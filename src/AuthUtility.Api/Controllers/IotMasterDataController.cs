using System.Data;
using System.Data.Common;
using AuthUtility.Application.Interfaces;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

// Master data read-only untuk halaman Master Data Perangkat: logger, sensor,
// dan parameter dari tabel Mst* (bukan dari data telemetri). Dengan demikian
// sensor/parameter yang belum pernah mengirim data tetap terlihat.
[ApiController]
[Route("api/iot/master-data")]
[Authorize]
public class IotMasterDataController(
    MyKTTATestDbContext db,
    IPermissionService permissions,
    ILogger<IotMasterDataController> logger
) : ControllerBase
{
    private static readonly string[] ReadMenuCodes = { "MASTER_DATA_IOT", "DASHBOARD_IOT" };

    private async Task<bool> HasAccess()
    {
        foreach (var code in ReadMenuCodes)
        {
            if (await permissions.HasPermissionAsync(User, code, MenuPermission.Read)) return true;
        }
        return false;
    }

    [HttpGet]
    public async Task<IActionResult> GetMasterData(CancellationToken ct)
    {
        if (!await HasAccess()) return Forbid();

        const string sql = """
            SELECT
                L."LoggerID", L."LoggerCode", L."NamaLogger",
                L."SourceType", L."Lokasi", L."Latitude", L."Longitude",
                L."Controller", L."Communication", L."IntervalMenit", L."Aktif",
                S."SensorID", S."SensorCode", S."NamaSensor",
                S."Aktif" AS "SensorAktif",
                P."SensorParameterID", P."ParameterCode", P."NamaParameter",
                P."JenisParameter", P."RawUnit", P."OutputUnit",
                P."Aktif" AS "ParameterAktif"
            FROM "MstLogger" L
            LEFT JOIN "MstSensor" S ON S."LoggerID" = L."LoggerID"
            LEFT JOIN "MstSensorParameter" P ON P."SensorID" = S."SensorID"
            ORDER BY L."Aktif" DESC, L."LoggerCode", S."SensorCode", P."ParameterCode";
            """;

        try
        {
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open) await connection.OpenAsync(ct);

            await using var command = connection.CreateCommand();
            command.CommandText = sql;
            command.CommandTimeout = 60;

            await using var reader = await command.ExecuteReaderAsync(ct);
            var loggers = new List<MasterLogger>();
            MasterLogger? currentLogger = null;
            MasterSensor? currentSensor = null;

            while (await reader.ReadAsync(ct))
            {
                var loggerId = reader.GetInt32(0);
                if (currentLogger is null || currentLogger.LoggerId != loggerId)
                {
                    currentLogger = new MasterLogger
                    {
                        LoggerId = loggerId,
                        LoggerCode = Str(reader, 1),
                        NamaLogger = Str(reader, 2),
                        SourceType = Str(reader, 3),
                        Lokasi = Str(reader, 4),
                        Latitude = Number(reader, 5),
                        Longitude = Number(reader, 6),
                        Controller = Str(reader, 7),
                        Communication = Str(reader, 8),
                        IntervalMenit = reader.IsDBNull(9) ? null : reader.GetInt32(9),
                        Aktif = !reader.IsDBNull(10) && reader.GetBoolean(10),
                    };
                    loggers.Add(currentLogger);
                    currentSensor = null;
                }

                if (reader.IsDBNull(11)) continue;
                var sensorId = reader.GetInt32(11);
                if (currentSensor is null || currentSensor.SensorId != sensorId)
                {
                    currentSensor = new MasterSensor
                    {
                        SensorId = sensorId,
                        SensorCode = Str(reader, 12),
                        NamaSensor = Str(reader, 13),
                        Aktif = !reader.IsDBNull(14) && reader.GetBoolean(14),
                    };
                    currentLogger.Sensors.Add(currentSensor);
                }

                if (reader.IsDBNull(15)) continue;
                currentSensor.Parameters.Add(new MasterParameter
                {
                    SensorParameterId = reader.GetInt32(15),
                    ParameterCode = Str(reader, 16),
                    NamaParameter = Str(reader, 17),
                    JenisParameter = Str(reader, 18),
                    RawUnit = Str(reader, 19),
                    OutputUnit = Str(reader, 20),
                    Aktif = !reader.IsDBNull(21) && reader.GetBoolean(21),
                });
            }

            return Ok(new { total = loggers.Count, devices = loggers });
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca master data perangkat IoT");
            return StatusCode(StatusCodes.Status503ServiceUnavailable, new
            {
                message = "Gagal membaca master data perangkat di database MyKTTATest."
            });
        }
    }

    private static string? Str(DbDataReader reader, int index)
    {
        if (reader.IsDBNull(index)) return null;
        var value = reader.GetValue(index)?.ToString();
        return string.IsNullOrWhiteSpace(value) ? null : value.Trim();
    }

    private static double? Number(DbDataReader reader, int index) =>
        reader.IsDBNull(index) ? null : Convert.ToDouble(reader.GetValue(index));

    private sealed class MasterLogger
    {
        public int LoggerId { get; init; }
        public string? LoggerCode { get; init; }
        public string? NamaLogger { get; init; }
        public string? SourceType { get; init; }
        public string? Lokasi { get; init; }
        public double? Latitude { get; init; }
        public double? Longitude { get; init; }
        public string? Controller { get; init; }
        public string? Communication { get; init; }
        public int? IntervalMenit { get; init; }
        public bool Aktif { get; init; }
        public List<MasterSensor> Sensors { get; } = [];
    }

    private sealed class MasterSensor
    {
        public int SensorId { get; init; }
        public string? SensorCode { get; init; }
        public string? NamaSensor { get; init; }
        public bool Aktif { get; init; }
        public List<MasterParameter> Parameters { get; } = [];
    }

    private sealed class MasterParameter
    {
        public int SensorParameterId { get; init; }
        public string? ParameterCode { get; init; }
        public string? NamaParameter { get; init; }
        public string? JenisParameter { get; init; }
        public string? RawUnit { get; init; }
        public string? OutputUnit { get; init; }
        public bool Aktif { get; init; }
    }
}
