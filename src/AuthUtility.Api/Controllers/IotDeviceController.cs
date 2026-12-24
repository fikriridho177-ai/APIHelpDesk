
using System.Data;
using System.Data.Common;
using System.Globalization;
using System.Text.Json.Serialization;
using AuthUtility.Application.Interfaces;
using AuthUtility.Api.IoT;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

[ApiController]
[Route("api/iot/devices")]
[Authorize]
public class IotDeviceController(
    MyKTTATestDbContext db,
    IPermissionService permissions,
    ILogger<IotDeviceController> logger
) : ControllerBase
{
    // IoT Management adalah area admin read-only, sedangkan menu WAD juga
    // membutuhkan data logger dan histori melalui endpoint yang sama.
    private static readonly string[] ReadMenuCodes =
    {
        "DASHBOARD_IOT",
        "KUALITAS_DATA_PERINGATAN",
        "INTEGRASI_SINKRONISASI",
        "MASTER_DATA_IOT",
        "WAD_ECS_DASHBOARD",
        "WAD_ECS_STASIUN",
        "WAD_ECS_MONITOR_CH",
        "WAD_ECS_DATA_HISTORIS",
        "WAD_ECS_KALENDER_CH",
        "WAD_ECS_PETA",
        "WAD_ECS_CURAH_HUJAN",
        "WAD_ECS_TMAK",
        "WAD_ECS_KELEMBAPAN",
        "WAD_ECS_PENGAMATAN_AIR",
        "WAD_ECS_SUBSIDEN_GAMBUT",
        "WAD_ECS_LAHAN_TERGENANG",
        "WAD_ECS_PROJEK",
        "WAD_ECS_PERANGKAT",
        "WAD_ECS_DEVICE_MANAGEMENT",
    };

    private async Task<bool> HasAccess()
    {
        foreach (var code in ReadMenuCodes)
        {
            if (await permissions.HasPermissionAsync(User, code, MenuPermission.Read)) return true;
        }

        return false;
    }

    // =====================================================
    // GET /api/iot/devices?sourceType=Internal|LPA|Sinaubumi
    // =====================================================
    [HttpGet]
    public async Task<IActionResult> GetDevices(
        [FromQuery] string? sourceType = null)
    {
        if (!await HasAccess()) return Forbid();

        sourceType = sourceType?.Trim();

        if (!string.IsNullOrWhiteSpace(sourceType) && !IotSourceTypes.IsKnown(sourceType))
        {
            return BadRequest(new
            {
                message = $"sourceType harus {IotSourceTypes.Usage}."
            });
        }

        var sourceFilter = string.IsNullOrWhiteSpace(sourceType)
            ? "TRUE"
            : IotSourceTypes.BuildPredicate("\"SourceType\"", sourceType!);

        var sql = $"""
            SELECT
                "LoggerID", "LoggerCode", "NamaLogger",
                "SourceType", "Lokasi", "Latitude", "Longitude",
                "Controller", "Communication", "IntervalMenit", "Aktif"
            FROM "MstLogger"
            WHERE {sourceFilter}
            ORDER BY "SourceType", "NamaLogger";
            """;

        try
        {
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open)
                await connection.OpenAsync(HttpContext.RequestAborted);

            await using var cmd = connection.CreateCommand();
            cmd.CommandText = sql;
            cmd.CommandTimeout = 30;

            await using var reader =
                await cmd.ExecuteReaderAsync(HttpContext.RequestAborted);

            var devices = new List<object>();

            while (await reader.ReadAsync(HttpContext.RequestAborted))
            {
                devices.Add(new
                {
                    loggerId = reader.GetInt32(0),
                    loggerCode = Str(reader, 1),
                    namaLogger = Str(reader, 2),
                    sourceType = Str(reader, 3),
                    lokasi = Str(reader, 4),
                    latitude = Number(reader, 5),
                    longitude = Number(reader, 6),
                    controller = Str(reader, 7),
                    communication = Str(reader, 8),
                    intervalMenit = reader.IsDBNull(9)
                        ? (int?)null : reader.GetInt32(9),
                    aktif = !reader.IsDBNull(10)
                        && reader.GetBoolean(10)
                });
            }

            return Ok(new { total = devices.Count, data = devices });
        }
        catch (DbException ex)
        {
            logger.LogError(ex, "Gagal mengambil perangkat IoT");
            return StatusCode(503, new
            {
                message = "Gagal membaca database IoT."
            });
        }
    }

    // =====================================================
    // GET /api/iot/devices/3/latest
    // GET /api/iot/devices/3/latest?format=detail
    // =====================================================
    [HttpGet("{loggerId:int}/latest")]
    public Task<IActionResult> GetLatest(
        int loggerId,
        [FromQuery] string format = "compact")
    {
        return GetPayloads(loggerId, 1, format, true);
    }

    // =====================================================
    // GET /api/iot/devices/3/history?take=20
    // GET /api/iot/devices/3/history?take=20&format=detail
    // GET /api/iot/devices/3/history?take=200&format=detail&from=yyyy-MM-ddTHH:mm&to=yyyy-MM-ddTHH:mm
    // GET /api/iot/devices/3/history?take=200&offset=200&format=detail
    // GET /api/iot/devices/3/history?period=day|week|month|year
    // GET /api/iot/devices/3/history?period=day|week|month|year&anchorDate=yyyy-MM-dd
    // GET /api/iot/devices/3/history?period=week&from=yyyy-MM-ddTHH:mm&to=yyyy-MM-ddTHH:mm
    // GET /api/iot/devices/3/history?period=month&aggregationMode=sum
    // =====================================================
    [HttpGet("{loggerId:int}/history")]
    public async Task<IActionResult> GetHistory(
        int loggerId,
        [FromQuery] int take = 20,
        [FromQuery] int offset = 0,
        [FromQuery] string format = "compact",
        [FromQuery] string? period = null,
        [FromQuery] string? anchorDate = null,
        [FromQuery(Name = "from")] string? fromValue = null,
        [FromQuery(Name = "to")] string? toValue = null,
        [FromQuery] string? aggregationMode = null)
    {
        if (!string.IsNullOrWhiteSpace(period))
        {
            if (!IotHistoryPeriodDefinition.TryCreate(
                    period,
                    out var periodDefinition))
            {
                return BadRequest(new
                {
                    message = "period harus day, week, month, atau year."
                });
            }

            if (!IotHistoryAggregationMode.TryParse(
                    aggregationMode,
                    out var requestedAggregationMode))
            {
                return BadRequest(new
                {
                    message = "aggregationMode harus average atau sum."
                });
            }

            DateOnly? parsedAnchorDate = null;
            if (anchorDate is not null)
            {
                if (!IotHistoryPeriodDefinition.TryParseAnchorDate(
                        anchorDate,
                        out var requestedAnchorDate))
                {
                    return BadRequest(new
                    {
                        message = "anchorDate harus berformat yyyy-MM-dd."
                    });
                }

                parsedAnchorDate = requestedAnchorDate;
            }

            var rangeError = TryParseWibRange(
                fromValue,
                toValue,
                out var parsedFrom,
                out var parsedTo);
            if (rangeError is not null)
                return rangeError;

            if (parsedFrom is not null && parsedAnchorDate.HasValue)
            {
                return BadRequest(new
                {
                    message = "Gunakan anchorDate atau from dan to."
                });
            }

            return await GetPeriodHistory(
                loggerId,
                periodDefinition,
                parsedAnchorDate,
                parsedFrom,
                parsedTo,
                requestedAggregationMode);
        }

        var rawRangeError = TryParseWibRange(
            fromValue,
            toValue,
            out var rawFrom,
            out var rawTo,
            allowUpperBoundOnly: true);
        if (rawRangeError is not null)
            return rawRangeError;

        return await GetPayloads(loggerId, take, format, false, rawFrom, rawTo, offset);
    }

    /// <summary>
    /// from/to waktu dinding WIB (yyyy-MM-ddTHH:mm). Mengembalikan BadRequest
    /// bila invalid, null bila lolos atau rentang tidak diisi.
    /// </summary>
    private IActionResult? TryParseWibRange(
        string? fromValue,
        string? toValue,
        out DateTime? parsedFrom,
        out DateTime? parsedTo,
        bool allowUpperBoundOnly = false)
    {
        parsedFrom = null;
        parsedTo = null;

        var hasFrom = fromValue is not null;
        var hasTo = toValue is not null;

        if (!hasFrom && !hasTo)
            return null;

        if (hasFrom != hasTo && !(allowUpperBoundOnly && !hasFrom && hasTo))
            return BadRequest(new { message = "from dan to harus diisi bersama." });

        var requestedFrom = default(DateTime);
        if (hasFrom && !IotHistoryPeriodDefinition.TryParseRangeDateTime(
                fromValue,
                out requestedFrom))
        {
            return BadRequest(new
            {
                message = "from dan to harus berformat yyyy-MM-ddTHH:mm."
            });
        }

        if (!IotHistoryPeriodDefinition.TryParseRangeDateTime(
                toValue,
                out var requestedTo))
        {
            return BadRequest(new
            {
                message = "from dan to harus berformat yyyy-MM-ddTHH:mm."
            });
        }

        if (hasFrom && requestedFrom >= requestedTo)
        {
            return BadRequest(new { message = "from harus lebih kecil dari to." });
        }

        parsedFrom = hasFrom ? requestedFrom : null;
        parsedTo = requestedTo;

        return null;
    }

    // =====================================================
    // GET /api/iot/devices/3/history/report?period=day|week|month|year&anchorDate=yyyy-MM-dd&session=all|pagi|sore
    // GET /api/iot/devices/3/history/report?period=day&bucket=hour|30min|5min
    // Tabel + grafik laporan: bucket kalender WIB, sesi Pagi 00.00-11.59 dan Sore 12.00-23.59.
    // =====================================================
    [HttpGet("{loggerId:int}/history/report")]
    public async Task<IActionResult> GetHistoryReport(
        int loggerId,
        [FromQuery] string? period = null,
        [FromQuery] string? anchorDate = null,
        [FromQuery] string? session = null,
        [FromQuery] string? bucket = null)
    {
        if (!IotHistoryReportPeriod.TryCreate(period ?? "day", out var reportPeriod))
        {
            return BadRequest(new
            {
                message = "period harus day, week, month, atau year."
            });
        }

        if (!IotHistoryReportPeriod.TryParseBucket(bucket, out var bucketUnit))
        {
            return BadRequest(new
            {
                message = "bucket harus hour, 30min, atau 5min."
            });
        }

        var anchor = DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7));
        if (anchorDate is not null)
        {
            if (!IotHistoryPeriodDefinition.TryParseAnchorDate(anchorDate, out anchor))
            {
                return BadRequest(new
                {
                    message = "anchorDate harus berformat yyyy-MM-dd."
                });
            }

            if (anchor.Year is < 1900 or > 9998)
            {
                return BadRequest(new
                {
                    message = "anchorDate di luar rentang yang didukung."
                });
            }
        }

        if (!IotHistoryReport.TryParseSession(session, out var sessionCode))
        {
            return BadRequest(new
            {
                message = "session harus all, pagi, atau sore."
            });
        }

        if (!await HasAccess()) return Forbid();

        if (loggerId <= 0)
            return BadRequest(new { message = "loggerId tidak valid." });

        var window = reportPeriod.Resolve(anchor, bucketUnit);

        try
        {
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open)
                await connection.OpenAsync(HttpContext.RequestAborted);

            await using var command = connection.CreateCommand();
            command.CommandText = IotHistoryReport.Sql(window.BucketUnit);
            command.CommandTimeout = 120;
            AddParam(command, "@loggerId", loggerId, DbType.Int32);
            AddParam(command, "@from", IotHistoryPivot.ToWibInstant(window.FromWib), DbType.DateTime);
            AddParam(command, "@to", IotHistoryPivot.ToWibInstant(window.ToWib), DbType.DateTime);
            AddParam(command, "@session", sessionCode, DbType.String);

            await using var reader = await command.ExecuteReaderAsync(HttpContext.RequestAborted);
            return Ok(await IotHistoryReport.Read(
                reader,
                loggerId,
                window,
                sessionCode,
                HttpContext.RequestAborted));
        }
        catch (DbException error)
        {
            logger.LogError(
                error,
                "Gagal membaca laporan history IoT LoggerID {LoggerId} periode {Period}",
                loggerId,
                reportPeriod.Code);
            return StatusCode(503, new { message = "Laporan riwayat sensor gagal dimuat." });
        }
    }

    [HttpGet("{loggerId:int}/history/pivot")]
    public async Task<IActionResult> GetPivotHistory(
        int loggerId, string period = "day", string? anchorDate = null,
        string aggregation = "sample", string aggregationMode = "average",
        int page = 1, int pageSize = 25, string sort = "desc", long? snapshotRawId = null,
        string? from = null, string? to = null)
    {
        if (!await HasAccess()) return Forbid();
        if (loggerId <= 0 || page < 1 || pageSize is < 1 or > 500 || snapshotRawId < 0 ||
            sort is not ("asc" or "desc") || aggregation is not ("sample" or "hour" or "day" or "month") ||
            !IotHistoryAggregationMode.TryParse(aggregationMode, out var mode) ||
            !IotHistoryPeriodDefinition.TryCreate(period, out var definition))
            return BadRequest(new { message = "Parameter rentang, interval, pengurutan, atau halaman tidak valid." });
        var anchor = DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7));
        if (anchorDate != null && !IotHistoryPeriodDefinition.TryParseAnchorDate(anchorDate, out anchor))
            return BadRequest(new { message = "Tanggal acuan harus berformat yyyy-MM-dd (WIB)." });
        if (anchor.Year < 1900 || anchor.Year > 9998)
            return BadRequest(new { message = "Tanggal acuan di luar rentang yang didukung." });

        var hasFrom = !string.IsNullOrWhiteSpace(from);
        var hasTo = !string.IsNullOrWhiteSpace(to);
        DateOnly rangeFrom = default, rangeTo = default;
        if (hasFrom || hasTo)
        {
            if (!IotHistoryPeriodDefinition.TryParseAnchorDate(from, out rangeFrom) ||
                !IotHistoryPeriodDefinition.TryParseAnchorDate(to, out rangeTo) ||
                rangeFrom.Year is < 1900 or > 9998 || rangeTo.Year is < 1900 or > 9998)
                return BadRequest(new { message = "Rentang kustom harus berformat yyyy-MM-dd (WIB)." });
            if (rangeFrom > rangeTo)
                return BadRequest(new { message = "Tanggal mulai tidak boleh melewati tanggal akhir." });
        }

        // Tanggal kustom memakai kalender WIB inklusif; akhir hari menjadi awal hari berikutnya.
        var window = hasFrom || hasTo
            ? definition.Resolve(DateTime.UtcNow.AddHours(7), anchor,
                rangeFrom.ToDateTime(TimeOnly.MinValue),
                rangeTo.AddDays(1).ToDateTime(TimeOnly.MinValue))
            : definition.Resolve(DateTime.UtcNow.AddHours(7), anchor);
        try
        {
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open) await connection.OpenAsync(HttpContext.RequestAborted);
            await using var command = connection.CreateCommand();
            command.CommandText = IotHistoryPivot.Sql(sort == "asc");
            command.CommandTimeout = 120;
            AddParam(command, "@loggerId", loggerId, DbType.Int32);
            AddParam(command, "@from", IotHistoryPivot.ToWibInstant(window.From), DbType.DateTime);
            AddParam(command, "@to", IotHistoryPivot.ToWibInstant(window.To), DbType.DateTime);
            AddParam(command, "@aggregation", aggregation, DbType.String);
            AddParam(command, "@aggregationMode", mode.Code, DbType.String);
            AddParam(command, "@offset", ((long)page - 1) * pageSize, DbType.Int64);
            AddParam(command, "@pageSize", pageSize, DbType.Int32);
            AddParam(command, "@snapshotRawId", snapshotRawId, DbType.Int64);
            await using var reader = await command.ExecuteReaderAsync(HttpContext.RequestAborted);
            return Ok(await IotHistoryPivot.Read(reader, loggerId, page, pageSize, aggregation, HttpContext.RequestAborted));
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca pivot history LoggerID {LoggerId}", loggerId);
            return StatusCode(503, new { message = "Riwayat pivot sensor gagal dimuat." });
        }
    }

    // =====================================================
    // GET /api/iot/devices/3/parameters
    // Metadata parameter untuk UI.
    // =====================================================
    [HttpGet("{loggerId:int}/parameters")]
    public async Task<IActionResult> GetParameters(int loggerId)
    {
        if (!await HasAccess()) return Forbid();

        if (loggerId <= 0)
            return BadRequest(new { message = "loggerId tidak valid." });

        const string sql = """
            SELECT DISTINCT
                P."SensorParameterID",
                S."SensorCode",
                P."ParameterCode",
                P."NamaParameter",
                P."OutputUnit" AS "Satuan",
                C."CategoryCode",
                C."CategoryName",
                C."DisplayOrder"
            FROM "TrnLoggerRawDtl" AS D
            INNER JOIN "TrnLoggerRawHdr" AS H
                ON H."RawID" = D."RawID"
            INNER JOIN "MstSensorParameter" AS P
                ON P."SensorParameterID" = D."SensorParameterID"
            INNER JOIN "MstSensor" AS S
                ON S."SensorID" = P."SensorID"
            LEFT JOIN "MstParameterCategory" AS C
                ON C."ParameterCategoryID" = P."ParameterCategoryID"
            WHERE H."LoggerID" = @loggerId
            ORDER BY "SensorCode", "ParameterCode", "SensorParameterID";
            """;

        try
        {
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open)
                await connection.OpenAsync(HttpContext.RequestAborted);

            await using var cmd = connection.CreateCommand();
            cmd.CommandText = sql;
            cmd.CommandTimeout = 30;
            AddParam(cmd, "@loggerId", loggerId, DbType.Int32);

            await using var reader =
                await cmd.ExecuteReaderAsync(HttpContext.RequestAborted);

            var parameters = new List<object>();
            var seen = new HashSet<int>();

            while (await reader.ReadAsync(HttpContext.RequestAborted))
            {
                int id = reader.GetInt32(0);
                if (!seen.Add(id)) continue;

                parameters.Add(new
                {
                    sensorParameterId = id,
                    sensorCode = Str(reader, 1),
                    parameterCode = Str(reader, 2),
                    namaParameter = Str(reader, 3),
                    satuan = Str(reader, 4),
                    categoryCode = Str(reader, 5),
                    categoryName = Str(reader, 6),
                    categoryOrder = reader.IsDBNull(7) ? (int?)null : reader.GetInt32(7)
                });
            }

            return Ok(new { loggerId, parameters });
        }
        catch (DbException ex)
        {
            logger.LogError(ex,
                "Gagal membaca metadata LoggerID {LoggerId}", loggerId);
            return StatusCode(503, new
            {
                message = "Gagal membaca metadata sensor."
            });
        }
    }

    // =====================================================
    // PEMBACAAN PAYLOAD: SATU RawID = SATU OBJEK
    // =====================================================
    private async Task<IActionResult> GetPayloads(
        int loggerId,
        int take,
        string? format,
        bool latest,
        DateTime? from = null,
        DateTime? to = null,
        int offset = 0)
    {
        if (!await HasAccess()) return Forbid();

        if (loggerId <= 0 || take < 1 || take > 500 || offset < 0)
        {
            return BadRequest(new
            {
                message = "loggerId tidak valid, take di luar 1-500, atau offset negatif."
            });
        }

        format = format?.Trim().ToLowerInvariant();

        if (string.IsNullOrEmpty(format))
            format = "compact";

        if (format != "compact" && format != "detail")
        {
            return BadRequest(new
            {
                message = "format harus compact atau detail."
            });
        }

        var rangeSql = string.Concat(
            from.HasValue ? "\n                AND H.\"TanggalSensor\" >= @from" : string.Empty,
            to.HasValue ? "\n                AND H.\"TanggalSensor\" < @to" : string.Empty);

        var sql = $"""
            WITH Headers AS
            (
                SELECT
                    H."RawID",
                    H."LoggerID",
                    H."TanggalSensor",
                    H."ReceivedAt",
                    H."PayloadRaw",
                    L."LoggerCode",
                    L."SourceType"
                FROM "TrnLoggerRawHdr" AS H
                INNER JOIN "MstLogger" AS L
                    ON H."LoggerID" = L."LoggerID"
                WHERE H."LoggerID" = @loggerId{rangeSql}
                ORDER BY H."TanggalSensor" DESC, H."RawID" DESC
                LIMIT @take OFFSET @offset
            )
            SELECT
                H."RawID",
                H."LoggerID",
                H."LoggerCode",
                H."SourceType",
                H."TanggalSensor",
                H."ReceivedAt",

                D."RawDtlID",
                D."SensorParameterID",
                P."ParameterCode",
                P."NamaParameter",

                D."RawValue",
                D."RawText",
                D."StatusData",

                V."NilaiKalibrasi",
                V."Satuan",
                V."StatusKalibrasi",

                H."PayloadRaw"
            FROM Headers AS H
            LEFT JOIN "TrnLoggerRawDtl" AS D
                ON H."RawID" = D."RawID"
            LEFT JOIN "MstSensorParameter" AS P
                ON D."SensorParameterID" = P."SensorParameterID"
            LEFT JOIN "vw_WadLoggerKalibrasi" AS V
                ON V."RawDtlID" = D."RawDtlID"

            ORDER BY
                H."TanggalSensor" DESC,
                H."RawID" DESC,
                D."RawDtlID";
            """;

        try
        {
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open)
                await connection.OpenAsync(HttpContext.RequestAborted);

            await using var cmd = connection.CreateCommand();
            cmd.CommandText = sql;
            cmd.CommandTimeout = 60;

            AddParam(cmd, "@loggerId", loggerId, DbType.Int32);
            AddParam(cmd, "@take", take, DbType.Int32);
            AddParam(cmd, "@offset", offset, DbType.Int32);
            if (from.HasValue)
                AddParam(cmd, "@from", IotHistoryPivot.ToWibInstant(from.Value), DbType.DateTime);
            if (to.HasValue)
                AddParam(cmd, "@to", IotHistoryPivot.ToWibInstant(to.Value), DbType.DateTime);

            var payloads = await ReadPayloads(cmd);

            if (payloads.Count == 0)
            {
                // Riwayat paket adalah daftar: rentang yang kosong berarti 200 dengan data kosong.
                // Hanya /latest (satu objek) yang masih layak dianggap tidak ditemukan.
                if (latest)
                    return NotFound(new
                    {
                        message = "Belum ada paket tersimpan untuk logger ini."
                    });

                return Ok(new
                {
                    loggerId,
                    total = 0,
                    data = Array.Empty<object>()
                });
            }

            var results = payloads
                .Select(p => format == "detail"
                    ? (object)ToDetail(p)
                    : ToCompact(p))
                .ToList();

            if (latest)
                return Ok(results[0]);

            return Ok(new
            {
                loggerId,
                total = results.Count,
                data = results
            });
        }
        catch (DbException ex)
        {
            logger.LogError(ex,
                "Gagal membaca payload IoT LoggerID {LoggerId}",
                loggerId);

            return StatusCode(503, new
            {
                message = "Gagal membaca payload sensor IoT."
            });
        }
    }

    private async Task<IActionResult> GetPeriodHistory(
        int loggerId,
        IotHistoryPeriodDefinition period,
        DateOnly? anchorDate,
        DateTime? rangeFrom,
        DateTime? rangeTo,
        IotHistoryAggregationMode aggregationMode)
    {
        if (!await HasAccess()) return Forbid();

        if (loggerId <= 0)
            return BadRequest(new { message = "loggerId tidak valid." });

        // Jam acuan harus waktu dinding WIB; DateTime.Now mengikuti zona server.
        var window = period.Resolve(
            DateTime.UtcNow.AddHours(7),
            anchorDate,
            rangeFrom,
            rangeTo);

        const string sql = """
            SELECT
                H."RawID",
                H."LoggerID",
                L."LoggerCode",
                L."SourceType",
                H."TanggalSensor",
                H."ReceivedAt",

                D."RawDtlID",
                D."SensorParameterID",
                P."ParameterCode",
                P."NamaParameter",

                D."RawValue",
                D."RawText",
                D."StatusData",

                V."NilaiKalibrasi",
                V."Satuan",
                V."StatusKalibrasi"
            FROM "TrnLoggerRawHdr" AS H
            INNER JOIN "MstLogger" AS L
                ON H."LoggerID" = L."LoggerID"
            LEFT JOIN "TrnLoggerRawDtl" AS D
                ON H."RawID" = D."RawID"
            LEFT JOIN "MstSensorParameter" AS P
                ON D."SensorParameterID" = P."SensorParameterID"
            LEFT JOIN "vw_WadLoggerKalibrasi" AS V
                ON V."RawDtlID" = D."RawDtlID"
            WHERE H."LoggerID" = @loggerId
              AND H."TanggalSensor" >= @from
              AND H."TanggalSensor" < @to
            ORDER BY H."TanggalSensor", H."RawID", D."RawDtlID";
            """;

        try
        {
            var connection = db.Database.GetDbConnection();
            if (connection.State != ConnectionState.Open)
                await connection.OpenAsync(HttpContext.RequestAborted);

            await using var cmd = connection.CreateCommand();
            cmd.CommandText = sql;
            cmd.CommandTimeout = 120;
            AddParam(cmd, "@loggerId", loggerId, DbType.Int32);
            AddParam(cmd, "@from", IotHistoryPivot.ToWibInstant(window.From), DbType.DateTime);
            AddParam(cmd, "@to", IotHistoryPivot.ToWibInstant(window.To), DbType.DateTime);

            var payloads = await ReadPayloads(cmd);
            var points = payloads
                .Select(payload => ToCompact(payload))
                .Select(payload => new IotHistoryPoint(
                    payload.RawId,
                    payload.LoggerId,
                    payload.Ts,
                    payload.ReceivedAt,
                    payload.Data))
                .ToArray();

            var data = IotHistoryAggregator
                .Aggregate(points, period, aggregationMode)
                .Select(point => new CompactPayloadDto
                {
                    RawId = point.RawId,
                    LoggerId = point.LoggerId,
                    Ts = point.Ts,
                    ReceivedAt = point.ReceivedAt,
                    Data = point.Data.ToDictionary(
                        entry => entry.Key,
                        entry => entry.Value,
                        StringComparer.OrdinalIgnoreCase)
                })
                .ToList();

            return Ok(new
            {
                loggerId,
                period = period.Code,
                aggregation = period.AggregationCode,
                aggregationMode = aggregationMode.Code,
                from = window.From,
                to = window.To,
                total = data.Count,
                rawTotal = payloads.Count,
                data
            });
        }
        catch (DbException ex)
        {
            logger.LogError(ex,
                "Gagal membaca history IoT LoggerID {LoggerId} periode {Period}",
                loggerId,
                period.Code);

            return StatusCode(503, new
            {
                message = "Gagal membaca history sensor IoT."
            });
        }
    }

    private async Task<List<PayloadData>> ReadPayloads(DbCommand cmd)
    {
        await using var reader =
            await cmd.ExecuteReaderAsync(HttpContext.RequestAborted);

        var payloads = new List<PayloadData>();
        var payloadMap = new Dictionary<long, PayloadData>();

        // Hanya jalur riwayat paket yang mengirim PayloadRaw; pembaca ini dipakai
        // bersama oleh history periodik yang kolomnya lebih sedikit.
        var rawOrdinal = -1;
        for (var i = 0; i < reader.FieldCount; i++)
        {
            if (reader.GetName(i) == "PayloadRaw")
            {
                rawOrdinal = i;
                break;
            }
        }

        while (await reader.ReadAsync(HttpContext.RequestAborted))
        {
            long rawId = reader.GetInt64(0);

            if (!payloadMap.TryGetValue(rawId, out var payload))
            {
                payload = new PayloadData
                {
                    RawId = rawId,
                    LoggerId = reader.GetInt32(1),
                    LoggerCode = Str(reader, 2),
                    SourceType = Str(reader, 3),
                    TanggalSensor = Date(reader, 4),
                    ReceivedAt = Date(reader, 5),
                    PayloadRaw = rawOrdinal >= 0 ? Str(reader, rawOrdinal) : null
                };

                payloadMap.Add(rawId, payload);
                payloads.Add(payload);
            }

            if (reader.IsDBNull(6))
                continue;

            payload.Readings.Add(new SensorReadingDto
            {
                RawDtlId = reader.GetInt64(6),
                SensorParameterId = reader.GetInt32(7),
                ParameterCode = Str(reader, 8),
                NamaParameter = Str(reader, 9),
                RawValue = Dec(reader, 10),
                RawText = Str(reader, 11),
                StatusData = Str(reader, 12),
                NilaiHasil = Dec(reader, 13),
                Satuan = Str(reader, 14),
                StatusHasil = Str(reader, 15)
            });
        }

        return payloads;
    }

    // =====================================================
    // COMPACT: nilai hasil + error bila ada
    // =====================================================
    private static CompactPayloadDto ToCompact(PayloadData p)
    {
        var output = new CompactPayloadDto
        {
            RawId = p.RawId,
            LoggerId = p.LoggerId,
            Ts = p.TanggalSensor,
            ReceivedAt = p.ReceivedAt
        };

        // Deteksi benturan kode parameter di satu payload.
        var codeCounts = p.Readings
            .GroupBy(r => r.ParameterCode ?? "")
            .ToDictionary(g => g.Key, g => g.Count());

        foreach (var reading in p.Readings)
        {
            string code = string.IsNullOrWhiteSpace(reading.ParameterCode)
                ? "PARAMETER"
                : reading.ParameterCode;

            string key = codeCounts.GetValueOrDefault(
                reading.ParameterCode ?? "") > 1
                ? $"{code}#{reading.SensorParameterId}"
                : code;

            // Jika SensorParameterID juga berulang,
            // pertahankan tiap pembacaan memakai RawDtlID.
            if (output.Data.ContainsKey(key))
                key = $"{code}#{reading.SensorParameterId}#{reading.RawDtlId}";

            output.Data[key] = reading.NilaiHasil;

            string? error = null;

            if (reading.StatusData != "OK")
                error = reading.StatusData ?? "UNKNOWN_DATA_STATUS";
            else if (reading.NilaiHasil == null)
                error = "NO_RESULT";
            else if (reading.StatusHasil != "OK")
                error = reading.StatusHasil ?? "UNKNOWN_RESULT_STATUS";

            if (error != null)
            {
                output.Errors ??= new Dictionary<string, string>();
                output.Errors[key] = error;
            }
        }

        return output;
    }

    // =====================================================
    // DETAIL: semua atribut diagnostik
    // =====================================================
    private static DetailPayloadDto ToDetail(PayloadData p)
    {
        var output = new DetailPayloadDto
        {
            RawId = p.RawId,
            LoggerId = p.LoggerId,
            LoggerCode = p.LoggerCode,
            SourceType = p.SourceType,
            TanggalSensor = p.TanggalSensor,
            ReceivedAt = p.ReceivedAt,
            PayloadRaw = p.PayloadRaw
        };

        foreach (var reading in p.Readings)
        {
            string key = reading.SensorParameterId.ToString(
                CultureInfo.InvariantCulture);

            if (output.Sensors.ContainsKey(key))
                key = $"{key}#{reading.RawDtlId}";

            output.Sensors[key] = reading;
        }

        return output;
    }

    // =====================================================
    // HELPERS
    // =====================================================
    private static string? Str(DbDataReader r, int i) =>
        r.IsDBNull(i) ? null : r.GetString(i).Trim();

    private static decimal? Dec(DbDataReader r, int i) =>
        r.IsDBNull(i) ? null : r.GetDecimal(i);

    private static double? Number(DbDataReader r, int i)
    {
        if (r.IsDBNull(i))
            return null;

        var value = r.GetValue(i);
        if (value is double number)
            return number;
        if (value is float single)
            return single;
        if (value is decimal decimalNumber)
            return (double)decimalNumber;

        return double.TryParse(
            Convert.ToString(value, CultureInfo.InvariantCulture),
            NumberStyles.Float,
            CultureInfo.InvariantCulture,
            out var parsed)
            ? parsed
            : null;
    }

    private static DateTime? Date(DbDataReader r, int i) =>
        r.IsDBNull(i) ? null : r.GetDateTime(i);

    private static void AddParam(
        DbCommand cmd, string name, object? value, DbType type)
    {
        var param = cmd.CreateParameter();
        param.ParameterName = name;
        param.DbType = type;
        param.Value = value ?? DBNull.Value;
        cmd.Parameters.Add(param);
    }

    // =====================================================
    // INTERNAL DATA
    // =====================================================
    private sealed class PayloadData
    {
        public long RawId { get; set; }
        public int LoggerId { get; set; }
        public string? LoggerCode { get; set; }
        public string? SourceType { get; set; }
        public DateTime? TanggalSensor { get; set; }
        public DateTime? ReceivedAt { get; set; }
        public string? PayloadRaw { get; set; }

        public List<SensorReadingDto> Readings { get; } = new();
    }

    // =====================================================
    // RESPONSE DTO
    // =====================================================
    public sealed class CompactPayloadDto
    {
        public long RawId { get; set; }
        public int LoggerId { get; set; }
        public DateTime? Ts { get; set; }
        public DateTime? ReceivedAt { get; set; }

        public Dictionary<string, decimal?> Data { get; set; } = new();

        [JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)]
        public Dictionary<string, string>? Errors { get; set; }
    }

    public sealed class DetailPayloadDto
    {
        public long RawId { get; set; }
        public int LoggerId { get; set; }
        public string? LoggerCode { get; set; }
        public string? SourceType { get; set; }
        public DateTime? TanggalSensor { get; set; }
        public DateTime? ReceivedAt { get; set; }

        /// <summary>
        /// Isi persis "TrnLoggerRawHdr.PayloadRaw". Baris hasil migrasi lama ada yang
        /// kosong, jadi "sensors" tetap dipakai sebagai sumber cadangan.
        /// </summary>
        public string? PayloadRaw { get; set; }

        public Dictionary<string, SensorReadingDto> Sensors
            { get; set; } = new();
    }

    public sealed class SensorReadingDto
    {
        public long RawDtlId { get; set; }
        public int SensorParameterId { get; set; }
        public string? ParameterCode { get; set; }
        public string? NamaParameter { get; set; }
        public decimal? RawValue { get; set; }
        public string? RawText { get; set; }
        public string? StatusData { get; set; }
        public decimal? NilaiHasil { get; set; }
        public string? Satuan { get; set; }
        public string? StatusHasil { get; set; }
    }
}
