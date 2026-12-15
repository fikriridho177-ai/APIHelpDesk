using System.Data;
using System.Data.Common;
using System.Globalization;
using System.Security.Claims;
using AuthUtility.Application.Interfaces;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

// Kalibrasi logger WAD (MstKalibrasi + MstKalibrasiParameter di MyKTTATest).
// Nilai berlaku otomatis: vw_WadLoggerKalibrasi memilih baris kalibrasi menurut
// rentang BerlakuMulai..BerlakuSampai saat data dibaca, jadi perubahan di sini
// langsung terlihat di seluruh halaman WAD tanpa impor ulang data.
[ApiController]
[Route("api/wad/kalibrasi")]
[Authorize]
public class WadCalibrationController(
    MyKTTATestDbContext db,
    IPermissionService permissions,
    ILogger<WadCalibrationController> logger
) : ControllerBase
{
    public const string MenuCode = "WAD_ECS_KALIBRASI";

    private static readonly string[] ValueNames = { "SCALE", "OFFSET", "TIP_FACTOR" };

    public sealed record NilaiInput(string? Nama, decimal Nilai);
    public sealed record PeriodeInput(int? LoggerId, string? Bulan);
    public sealed record UpdateInput(string? Keterangan, List<NilaiInput>? Nilai);

    /* =========================================================
       GET api/wad/kalibrasi/logger
    ========================================================= */

    [HttpGet("logger")]
    public async Task<IActionResult> GetLoggers(CancellationToken ct)
    {
        if (!await HasPermission(MenuPermission.Read)) return Forbid();

        const string sql = """
            SELECT
                L."LoggerID", L."LoggerCode", L."NamaLogger", L."Lokasi",
                L."SourceType", L."IntervalMenit", L."Aktif",
                (SELECT COUNT(*)
                 FROM "MstSensor" S
                 INNER JOIN "MstSensorParameter" P ON P."SensorID" = S."SensorID"
                 WHERE S."LoggerID" = L."LoggerID" AND S."Aktif" = TRUE AND P."Aktif" = TRUE) AS "ParameterCount",
                (SELECT COUNT(*)
                 FROM "MstKalibrasi" K
                 INNER JOIN "MstSensorParameter" P2 ON P2."SensorParameterID" = K."SensorParameterID"
                 INNER JOIN "MstSensor" S2 ON S2."SensorID" = P2."SensorID"
                 WHERE S2."LoggerID" = L."LoggerID") AS "KalibrasiCount"
            FROM "MstLogger" L
            ORDER BY L."Aktif" DESC, L."NamaLogger";
            """;

        try
        {
            var connection = await OpenAsync(ct);
            await using var command = CreateCommand(connection, sql);

            var rows = new List<object>();
            await using var reader = await command.ExecuteReaderAsync(ct);
            while (await reader.ReadAsync(ct))
            {
                rows.Add(new
                {
                    loggerId = reader.GetInt32(0),
                    loggerCode = Str(reader, 1),
                    namaLogger = Str(reader, 2),
                    lokasi = Str(reader, 3),
                    sourceType = Str(reader, 4),
                    intervalMenit = reader.IsDBNull(5) ? (int?)null : reader.GetInt32(5),
                    aktif = !reader.IsDBNull(6) && reader.GetBoolean(6),
                    parameterCount = reader.GetInt32(7),
                    kalibrasiCount = reader.GetInt32(8),
                });
            }

            return Ok(new { total = rows.Count, data = rows });
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca daftar logger kalibrasi");
            return ServiceUnavailable();
        }
    }

    /* =========================================================
       GET api/wad/kalibrasi/logger/{loggerId}
       Parameter logger + seluruh periode kalibrasi beserta nilainya.
    ========================================================= */

    [HttpGet("logger/{loggerId:int}")]
    public async Task<IActionResult> GetLogger(int loggerId, CancellationToken ct)
    {
        if (!await HasPermission(MenuPermission.Read)) return Forbid();

        const string loggerSql = """
            SELECT "LoggerID", "LoggerCode", "NamaLogger", "Lokasi", "SourceType", "IntervalMenit", "Aktif"
            FROM "MstLogger"
            WHERE "LoggerID" = @loggerId;
            """;

        const string periodSql = """
            SELECT
                S."SensorID", S."SensorCode", S."NamaSensor",
                P."SensorParameterID", P."ParameterCode", P."NamaParameter", P."JenisParameter",
                P."RawUnit", P."OutputUnit", P."Aktif" AS "ParameterAktif",
                K."KalibrasiID", K."Versi", K."TipeKalibrasi", K."BerlakuMulai", K."BerlakuSampai",
                K."Aktif" AS "KalibrasiAktif", K."Keterangan", K."CreatedBy", K."CreatedDate",
                KP."NamaParameter" AS "NamaNilai", KP."NilaiParameter", KP."Satuan"
            FROM "MstSensor" S
            INNER JOIN "MstSensorParameter" P ON P."SensorID" = S."SensorID"
            LEFT JOIN "MstKalibrasi" K ON K."SensorParameterID" = P."SensorParameterID"
            LEFT JOIN "MstKalibrasiParameter" KP ON KP."KalibrasiID" = K."KalibrasiID"
            WHERE S."LoggerID" = @loggerId
            ORDER BY S."SensorID", P."SensorParameterID", K."BerlakuMulai" DESC, K."Versi" DESC, K."KalibrasiID", KP."NamaParameter";
            """;

        try
        {
            var connection = await OpenAsync(ct);

            object? loggerDto = null;
            await using (var command = CreateCommand(connection, loggerSql, ("@loggerId", loggerId, DbType.Int32)))
            await using (var reader = await command.ExecuteReaderAsync(ct))
            {
                if (await reader.ReadAsync(ct))
                {
                    loggerDto = new
                    {
                        loggerId = reader.GetInt32(0),
                        loggerCode = Str(reader, 1),
                        namaLogger = Str(reader, 2),
                        lokasi = Str(reader, 3),
                        sourceType = Str(reader, 4),
                        intervalMenit = reader.IsDBNull(5) ? (int?)null : reader.GetInt32(5),
                        aktif = !reader.IsDBNull(6) && reader.GetBoolean(6),
                    };
                }
            }

            if (loggerDto is null) return NotFound(new { message = "Logger tidak ditemukan." });

            var parameters = new List<ParameterBuilder>();
            ParameterBuilder? currentParameter = null;
            PeriodBuilder? currentPeriod = null;

            await using (var command = CreateCommand(connection, periodSql, ("@loggerId", loggerId, DbType.Int32)))
            await using (var reader = await command.ExecuteReaderAsync(ct))
            {
                while (await reader.ReadAsync(ct))
                {
                    var sensorParameterId = reader.GetInt32(3);
                    if (currentParameter is null || currentParameter.SensorParameterId != sensorParameterId)
                    {
                        currentParameter = new ParameterBuilder
                        {
                            SensorParameterId = sensorParameterId,
                            SensorId = reader.GetInt32(0),
                            SensorCode = Str(reader, 1),
                            SensorName = Str(reader, 2),
                            ParameterCode = Str(reader, 4),
                            NamaParameter = Str(reader, 5),
                            JenisParameter = Str(reader, 6),
                            RawUnit = Str(reader, 7),
                            OutputUnit = Str(reader, 8),
                            Aktif = !reader.IsDBNull(9) && reader.GetBoolean(9),
                        };
                        parameters.Add(currentParameter);
                        currentPeriod = null;
                    }

                    if (reader.IsDBNull(10)) continue;

                    var kalibrasiId = reader.GetInt64(10);
                    if (currentPeriod is null || currentPeriod.KalibrasiId != kalibrasiId)
                    {
                        currentPeriod = new PeriodBuilder
                        {
                            KalibrasiId = kalibrasiId,
                            Versi = reader.GetInt32(11),
                            TipeKalibrasi = Str(reader, 12),
                            BerlakuMulai = reader.GetDateTime(13),
                            BerlakuSampai = reader.IsDBNull(14) ? (DateTime?)null : reader.GetDateTime(14),
                            Aktif = !reader.IsDBNull(15) && reader.GetBoolean(15),
                            Keterangan = Str(reader, 16),
                            CreatedBy = Str(reader, 17),
                            CreatedDate = reader.IsDBNull(18) ? (DateTime?)null : reader.GetDateTime(18),
                        };
                        currentParameter.Periods.Add(currentPeriod);
                    }

                    if (!reader.IsDBNull(19))
                    {
                        currentPeriod.Nilai.Add(new
                        {
                            nama = Str(reader, 19),
                            nilai = reader.GetDecimal(20),
                            satuan = Str(reader, 21),
                        });
                    }
                }
            }

            return Ok(new
            {
                logger = loggerDto,
                parameters = parameters.Select(p => new
                {
                    sensorParameterId = p.SensorParameterId,
                    sensorId = p.SensorId,
                    sensorCode = p.SensorCode,
                    sensorName = p.SensorName,
                    parameterCode = p.ParameterCode,
                    namaParameter = p.NamaParameter,
                    jenisParameter = p.JenisParameter,
                    rawUnit = p.RawUnit,
                    outputUnit = p.OutputUnit,
                    aktif = p.Aktif,
                    periods = p.Periods.Select(k => new
                    {
                        kalibrasiId = k.KalibrasiId,
                        versi = k.Versi,
                        tipeKalibrasi = k.TipeKalibrasi,
                        berlakuMulai = k.BerlakuMulai,
                        berlakuSampai = k.BerlakuSampai,
                        aktif = k.Aktif,
                        keterangan = k.Keterangan,
                        createdBy = k.CreatedBy,
                        createdDate = k.CreatedDate,
                        nilai = k.Nilai,
                    }),
                }),
            });
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membaca kalibrasi logger {LoggerId}", loggerId);
            return ServiceUnavailable();
        }
    }

    /* =========================================================
       POST api/wad/kalibrasi/periode
       Buat periode satu bulan untuk semua parameter aktif logger,
       nilainya disalin dari periode terakhir sebelum bulan itu.
    ========================================================= */

    [HttpPost("periode")]
    public async Task<IActionResult> CreatePeriode([FromBody] PeriodeInput input, CancellationToken ct)
    {
        if (!await HasPermission(MenuPermission.Create)) return Forbid();

        if (input.LoggerId is null or <= 0)
            return BadRequest(new { message = "Logger wajib dipilih." });

        if (!TryParseMonth(input.Bulan, out var start))
            return BadRequest(new { message = "Format bulan harus yyyy-MM." });

        var bulan = start.ToString("yyyy-MM", CultureInfo.InvariantCulture);
        var end = start.AddMonths(1).AddSeconds(-1);
        var createdBy = CurrentUserName();

        const string sql = """
            WITH start_end AS (
                SELECT @bulan::timestamptz AS start_val, @bulanSelesai::timestamptz AS end_val
            ),
            inserted AS (
                INSERT INTO "MstKalibrasi"
                    ("SensorParameterID", "Versi", "TipeKalibrasi", "BerlakuMulai", "BerlakuSampai", "Aktif", "Keterangan", "CreatedBy", "CreatedDate")
                SELECT
                    P."SensorParameterID",
                    COALESCE((SELECT MAX(K0."Versi") FROM "MstKalibrasi" K0
                            WHERE K0."SensorParameterID" = P."SensorParameterID"), 0) + 1,
                    COALESCE(SRC."TipeKalibrasi", 'LINEAR'),
                    se.start_val, se.end_val, TRUE, @keterangan, @createdBy, now()
                FROM "MstSensor" S
                INNER JOIN "MstSensorParameter" P ON P."SensorID" = S."SensorID"
                CROSS JOIN start_end se
                LEFT JOIN LATERAL
                (
                    SELECT K2."KalibrasiID", K2."TipeKalibrasi"
                    FROM "MstKalibrasi" K2
                    WHERE K2."SensorParameterID" = P."SensorParameterID"
                      AND K2."BerlakuMulai" < se.start_val
                    ORDER BY K2."BerlakuMulai" DESC, K2."Versi" DESC
                    LIMIT 1
                ) AS SRC ON TRUE
                WHERE S."LoggerID" = @loggerId
                  AND S."Aktif" = TRUE
                  AND P."Aktif" = TRUE
                  AND NOT EXISTS
                  (
                      SELECT 1 FROM "MstKalibrasi" K3
                      WHERE K3."SensorParameterID" = P."SensorParameterID"
                        AND K3."BerlakuMulai" >= se.start_val
                        AND K3."BerlakuMulai" < se.start_val + INTERVAL '1 month'
                  )
                RETURNING "KalibrasiID", "SensorParameterID"
            ),
            param_insert AS (
                INSERT INTO "MstKalibrasiParameter"
                    ("KalibrasiID", "NamaParameter", "NilaiParameter", "Satuan", "Keterangan")
                SELECT I."KalibrasiID", KP."NamaParameter", KP."NilaiParameter", KP."Satuan", KP."Keterangan"
                FROM inserted AS I
                LEFT JOIN LATERAL
                (
                    SELECT K2."KalibrasiID"
                    FROM "MstKalibrasi" K2
                    WHERE K2."SensorParameterID" = I."SensorParameterID"
                      AND K2."BerlakuMulai" < (SELECT start_val FROM start_end)
                    ORDER BY K2."BerlakuMulai" DESC, K2."Versi" DESC
                    LIMIT 1
                ) AS SRC ON TRUE
                INNER JOIN "MstKalibrasiParameter" KP ON KP."KalibrasiID" = SRC."KalibrasiID"
            )
            SELECT
                I."KalibrasiID", I."SensorParameterID",
                P."ParameterCode", P."NamaParameter",
                K."Versi", K."BerlakuMulai", K."BerlakuSampai"
            FROM inserted AS I
            INNER JOIN "MstKalibrasi" K ON K."KalibrasiID" = I."KalibrasiID"
            INNER JOIN "MstSensorParameter" P ON P."SensorParameterID" = I."SensorParameterID"
            ORDER BY P."SensorParameterID";

            SELECT COUNT(*)
            FROM "MstSensor" S
            INNER JOIN "MstSensorParameter" P ON P."SensorID" = S."SensorID"
            WHERE S."LoggerID" = @loggerId AND S."Aktif" = TRUE AND P."Aktif" = TRUE;
            """;

        try
        {
            var connection = await OpenAsync(ct);
            await using var transaction = await connection.BeginTransactionAsync(ct);

            var created = new List<object>();
            var activeParameters = 0;

            await using (var command = CreateCommand(
                connection, sql,
                // Batas periode dikalibrasi mengikuti konvensi yang sudah ada di data:
                // tengah malam UTC. Dikirim sebagai instan eksplisit supaya tidak
                // bergeser mengikuti zona waktu koneksi (produksi: America/New_York).
                ("@bulan", new DateTimeOffset(start, TimeSpan.Zero), DbType.DateTimeOffset),
                ("@bulanSelesai", new DateTimeOffset(end, TimeSpan.Zero), DbType.DateTimeOffset),
                ("@loggerId", input.LoggerId.Value, DbType.Int32),
                ("@keterangan", $"Kalibrasi bulanan {bulan} (nilai disalin dari periode sebelumnya)", DbType.String),
                ("@createdBy", createdBy, DbType.String)))
            {
                command.Transaction = transaction;
                await using var reader = await command.ExecuteReaderAsync(ct);
                while (await reader.ReadAsync(ct))
                {
                    created.Add(new
                    {
                        kalibrasiId = reader.GetInt64(0),
                        sensorParameterId = reader.GetInt32(1),
                        parameterCode = Str(reader, 2),
                        namaParameter = Str(reader, 3),
                        versi = reader.GetInt32(4),
                        berlakuMulai = reader.GetDateTime(5),
                        berlakuSampai = reader.IsDBNull(6) ? (DateTime?)null : reader.GetDateTime(6),
                    });
                }

                if (await reader.NextResultAsync(ct) && await reader.ReadAsync(ct))
                    activeParameters = reader.GetInt32(0);
            }

            if (created.Count == 0)
            {
                await transaction.RollbackAsync(ct);
                return Conflict(new
                {
                    message = activeParameters == 0
                        ? "Logger ini belum memiliki parameter aktif."
                        : $"Periode {bulan} sudah ada atau parameter belum memiliki riwayat kalibrasi untuk disalin.",
                });
            }

            await transaction.CommitAsync(ct);

            return Ok(new
            {
                bulan,
                created,
                skipped = Math.Max(0, activeParameters - created.Count),
            });
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal membuat periode kalibrasi {Bulan} untuk logger {LoggerId}", bulan, input.LoggerId);
            return ServiceUnavailable();
        }
    }

    /* =========================================================
       PUT api/wad/kalibrasi/{kalibrasiId}
       Ubah nilai SCALE/OFFSET/TIP_FACTOR pada satu periode.
    ========================================================= */

    [HttpPut("{kalibrasiId:long}")]
    public async Task<IActionResult> Update(long kalibrasiId, [FromBody] UpdateInput input, CancellationToken ct)
    {
        if (!await HasPermission(MenuPermission.Update)) return Forbid();

        var values = new List<(string Name, decimal Value)>();
        foreach (var item in input.Nilai ?? [])
        {
            var name = NormalizeValueName(item.Nama);
            if (name is null)
                return BadRequest(new { message = $"Nama parameter kalibrasi tidak dikenal: {item.Nama}." });
            if (values.Any(x => x.Name == name))
                return BadRequest(new { message = $"Parameter {name} dikirim lebih dari sekali." });
            values.Add((name, item.Nilai));
        }

        var keterangan = input.Keterangan?.Trim();
        if (values.Count == 0 && string.IsNullOrEmpty(keterangan))
            return BadRequest(new { message = "Tidak ada perubahan yang dikirim." });

        try
        {
            var connection = await OpenAsync(ct);

            const string targetSql = """
                SELECT K."KalibrasiID", P."ParameterCode"
                FROM "MstKalibrasi" K
                INNER JOIN "MstSensorParameter" P ON P."SensorParameterID" = K."SensorParameterID"
                WHERE K."KalibrasiID" = @kalibrasiId;
                """;

            string? parameterCode = null;
            await using (var command = CreateCommand(connection, targetSql, ("@kalibrasiId", kalibrasiId, DbType.Int64)))
            await using (var reader = await command.ExecuteReaderAsync(ct))
            {
                if (await reader.ReadAsync(ct)) parameterCode = Str(reader, 1);
            }

            if (parameterCode is null) return NotFound(new { message = "Periode kalibrasi tidak ditemukan." });

            const string nilaiSql = """
                SELECT "NamaParameter", "NilaiParameter"
                FROM "MstKalibrasiParameter"
                WHERE "KalibrasiID" = @kalibrasiId;
                """;

            var existing = new Dictionary<string, decimal>(StringComparer.OrdinalIgnoreCase);
            await using (var command = CreateCommand(connection, nilaiSql, ("@kalibrasiId", kalibrasiId, DbType.Int64)))
            await using (var reader = await command.ExecuteReaderAsync(ct))
            {
                while (await reader.ReadAsync(ct)) existing[Str(reader, 0) ?? ""] = reader.GetDecimal(1);
            }

            var changed = values
                .Where(v => !existing.TryGetValue(v.Name, out var current) || current != v.Value)
                .ToList();

            var keteranganChanged = keterangan is not null && !string.Equals(
                keterangan,
                await ReadKeteranganAsync(connection, kalibrasiId, ct),
                StringComparison.Ordinal);

            if (changed.Count == 0 && !keteranganChanged)
            {
                return Ok(new { kalibrasiId, unchanged = true, message = "Nilai tidak berubah." });
            }

            await using var transaction = await connection.BeginTransactionAsync(ct);

            if (keteranganChanged)
            {
                await using var command = CreateCommand(
                    connection,
                    "UPDATE \"MstKalibrasi\" SET \"Keterangan\" = @keterangan WHERE \"KalibrasiID\" = @kalibrasiId;",
                    ("@kalibrasiId", kalibrasiId, DbType.Int64),
                    ("@keterangan", keterangan, DbType.String));
                command.Transaction = transaction;
                await command.ExecuteNonQueryAsync(ct);
            }

            foreach (var (name, value) in changed)
            {
                const string updateSql = """
                    UPDATE "MstKalibrasiParameter"
                    SET "NilaiParameter" = @nilai
                    WHERE "KalibrasiID" = @kalibrasiId AND "NamaParameter" = @nama;
                    """;

                int affected;
                await using (var command = CreateCommand(
                    connection, updateSql,
                    ("@kalibrasiId", kalibrasiId, DbType.Int64),
                    ("@nama", name, DbType.String),
                    ("@nilai", value, DbType.Decimal)))
                {
                    command.Transaction = transaction;
                    affected = await command.ExecuteNonQueryAsync(ct);
                }

                if (affected == 0)
                {
                    await using var insert = CreateCommand(
                        connection,
                        """
                        INSERT INTO "MstKalibrasiParameter" ("KalibrasiID", "NamaParameter", "NilaiParameter", "Satuan", "Keterangan")
                        VALUES (@kalibrasiId, @nama, @nilai, NULL, NULL);
                        """,
                        ("@kalibrasiId", kalibrasiId, DbType.Int64),
                        ("@nama", name, DbType.String),
                        ("@nilai", value, DbType.Decimal));
                    insert.Transaction = transaction;
                    await insert.ExecuteNonQueryAsync(ct);
                }
            }

            await transaction.CommitAsync(ct);

            return Ok(new
            {
                kalibrasiId,
                parameterCode,
                nilai = values.Select(v => new { nama = v.Name, nilai = v.Value }),
            });
        }
        catch (DbException error)
        {
            logger.LogError(error, "Gagal mengubah kalibrasi {KalibrasiId}", kalibrasiId);
            return ServiceUnavailable();
        }
    }

    /* =========================================================
       HELPER
    ========================================================= */

    private sealed class ParameterBuilder
    {
        public int SensorParameterId { get; init; }
        public int SensorId { get; init; }
        public string? SensorCode { get; init; }
        public string? SensorName { get; init; }
        public string? ParameterCode { get; init; }
        public string? NamaParameter { get; init; }
        public string? JenisParameter { get; init; }
        public string? RawUnit { get; init; }
        public string? OutputUnit { get; init; }
        public bool Aktif { get; init; }
        public List<PeriodBuilder> Periods { get; } = [];
    }

    private sealed class PeriodBuilder
    {
        public long KalibrasiId { get; init; }
        public int Versi { get; init; }
        public string? TipeKalibrasi { get; init; }
        public DateTime BerlakuMulai { get; init; }
        public DateTime? BerlakuSampai { get; init; }
        public bool Aktif { get; init; }
        public string? Keterangan { get; init; }
        public string? CreatedBy { get; init; }
        public DateTime? CreatedDate { get; init; }
        public List<object> Nilai { get; } = [];
    }

    private Task<bool> HasPermission(MenuPermission permission) =>
        permissions.HasPermissionAsync(User, MenuCode, permission);

    private async Task<DbConnection> OpenAsync(CancellationToken ct)
    {
        var connection = db.Database.GetDbConnection();
        if (connection.State != ConnectionState.Open) await connection.OpenAsync(ct);
        return connection;
    }

    private static DbCommand CreateCommand(
        DbConnection connection,
        string sql,
        params (string Name, object? Value, DbType Type)[] parameters)
    {
        var command = connection.CreateCommand();
        command.CommandText = sql;
        command.CommandTimeout = 120;

        foreach (var (name, value, type) in parameters)
        {
            var parameter = command.CreateParameter();
            parameter.ParameterName = name;
            parameter.DbType = type;
            parameter.Value = value ?? DBNull.Value;
            command.Parameters.Add(parameter);
        }

        return command;
    }

    private static async Task<string?> ReadKeteranganAsync(DbConnection connection, long kalibrasiId, CancellationToken ct)
    {
        await using var command = CreateCommand(
            connection,
            "SELECT \"Keterangan\" FROM \"MstKalibrasi\" WHERE \"KalibrasiID\" = @kalibrasiId;",
            ("@kalibrasiId", kalibrasiId, DbType.Int64));

        var value = await command.ExecuteScalarAsync(ct);
        return value is DBNull or null ? null : value.ToString()?.Trim();
    }

    private static string? NormalizeValueName(string? name)
    {
        var normalized = name?.Trim().ToUpperInvariant();
        return normalized is not null && ValueNames.Contains(normalized) ? normalized : null;
    }

    private static bool TryParseMonth(string? value, out DateTime start)
    {
        start = default;
        if (!DateOnly.TryParseExact(value?.Trim(), "yyyy-MM", CultureInfo.InvariantCulture,
                DateTimeStyles.None, out var month))
            return false;

        start = month.ToDateTime(TimeOnly.MinValue);
        return true;
    }

    private string CurrentUserName()
    {
        var name = User.FindFirstValue(ClaimTypes.Name)
            ?? User.Identity?.Name
            ?? User.FindFirstValue(ClaimTypes.Email)
            ?? "SYSTEM";

        name = name.Trim();
        return name.Length > 50 ? name[..50] : name;
    }

    private static string? Str(DbDataReader reader, int index)
    {
        if (reader.IsDBNull(index)) return null;
        var value = reader.GetValue(index).ToString();
        return value?.Trim();
    }

    private ObjectResult ServiceUnavailable() =>
        StatusCode(StatusCodes.Status503ServiceUnavailable,
            new { message = "Gagal mengakses kalibrasi di database MyKTTATest. Coba lagi beberapa saat." });
}
