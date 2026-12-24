using System.Globalization;
using System.Text.Json;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using System.Data.Common;
using Npgsql;

namespace AuthUtility.Api.IoT;

public sealed class LegacySaveRequest
{
    public LegacySaveLoggerRef? Logger { get; set; }
    public string? Ts { get; set; }
    public Dictionary<string, JsonElement>? Data { get; set; }
    public Dictionary<string, JsonElement>? Status { get; set; }
    public LegacySaveDeviceInfo? Device { get; set; }
    public string? Ket { get; set; }
}

public sealed class LegacySaveLoggerRef
{
    public string? Code { get; set; }
}

public sealed class LegacySaveDeviceInfo
{
    public int? Rssi { get; set; }
    public bool? Wifi { get; set; }
    public bool? Mqtt { get; set; }
    public long? Uptime { get; set; }
    public long? FreeHeap { get; set; }
}

public sealed record LegacyIngestOutcome(
    long RawId,
    string Action,
    int JumlahRaw,
    int JumlahHasil,
    IReadOnlyList<string> UnknownParameters);

/// <summary>
/// Penulis data mentah logger ke MyKTTATest (TrnLoggerRawHdr/Dtl + status).
/// Dipakai endpoint ingest legacy dan jembatan MQTT, sehingga kedua jalur
/// memakai aturan upsert dan status yang sama.
/// Kalibrasi dihitung on-the-fly oleh vw_WadLoggerKalibrasi; tabel TrnLoggerHasil
/// tidak lagi ditulis.
/// </summary>
public sealed class LegacyLoggerDataStore(
    MyKTTATestDbContext db,
    ILogger<LegacyLoggerDataStore> logger)
{
    // Sentinel perangkat masuk sebagai angka yang "sah" (StatusData tetap OK), sedangkan
    // vw_WadLoggerDaily dan vw_WadLoggerKalibrasi menghitung Min/Rata/Max langsung dari
    // RawValue tanpa melihat StatusData. Batas di bawah adalah rentang fisik per kode
    // parameter; nilai di luarnya dianggap bukan pengukuran.
    private static readonly IReadOnlyDictionary<string, (decimal Min, decimal Max)> PlausibleRange =
        new Dictionary<string, (decimal Min, decimal Max)>(StringComparer.OrdinalIgnoreCase)
        {
            // Riser ultrasonik < 2,5 m: tanpa gema JSN-SR04T melaporkan 284-417 cm.
            ["TMAK_DISTANCE"] = (-20m, 250m),
            // Di bawah derau termal tidak ada sinyal LoRa yang nyata; perangkat kirim -999.
            ["LPA_RSSI"] = (-200m, 0m),
            // 300 tip/5 menit = 60 mm; lompatan counter setelah reset mencapai 1748 tip.
            ["RAIN_TIP"] = (0m, 300m),
        };

    // Gema lengket: angka yang diulang persis tanpa variasi saat alat sebenarnya mengukur
    // nilai lain di menit-menit sekitarnya. Ada di DALAM rentang fisik, jadi PlausibleRange
    // tidak mungkin menangkapnya. AWLCR-ESP32-001 mengunci 80,00 cm dalam blok sampai 60
    // menit (187 baris, 14-24 Des 2026) di antara jarak nyata 38,6-69,8 cm; Mega tidak
    // pernah mengirim 80,00, sehingga aturan ini hanya mematikan gema palsu tersebut.
    private static readonly IReadOnlyDictionary<string, decimal> StuckEchoValue =
        new Dictionary<string, decimal>(StringComparer.OrdinalIgnoreCase)
        {
            ["TMAK_DISTANCE"] = 80.00m,
        };

    /// <summary>
    /// Mengembalikan batas yang dilanggar ("250" atau "-200") bila nilai berada di luar
    /// rentang fisik parameter, atau null bila wajar.
    /// </summary>
    public static string? ViolationOfPlausibleRange(string parameterCode, decimal value)
    {
        if (!PlausibleRange.TryGetValue(parameterCode, out var range)) return null;
        if (value < range.Min) return range.Min.ToString(CultureInfo.InvariantCulture);
        if (value > range.Max) return range.Max.ToString(CultureInfo.InvariantCulture);
        return null;
    }

    /// <summary>
    /// Mengembalikan nilai yang merupakan gema lengket ("80") bila parameter itu punya
    /// kunci perangkat yang sama persis, atau null bila angkanya pengukuran biasa.
    /// </summary>
    public static string? StuckEchoOf(string parameterCode, decimal value)
    {
        if (!StuckEchoValue.TryGetValue(parameterCode, out var stuck)) return null;
        return value == stuck ? stuck.ToString(CultureInfo.InvariantCulture) : null;
    }

    public async Task<LegacyIngestOutcome?> SaveAsync(
        LegacySaveRequest request,
        DateTime sensorTime,
        string payloadRaw,
        CancellationToken ct)
    {
        var loggerCode = request.Logger?.Code?.Trim();
        if (string.IsNullOrEmpty(loggerCode))
            return null;

        const int maxAttempts = 3;
        for (var attempt = 1; attempt <= maxAttempts; attempt++)
        {
            try
            {
                return await ExecuteSaveAsync(request, sensorTime, payloadRaw, loggerCode, ct);
            }
            catch (Exception ex) when (attempt < maxAttempts && IsTransient(ex))
            {
                logger.LogWarning(ex,
                    "Ingest legacy {LoggerCode} gagal (percobaan {Attempt}/{Max}); mencoba lagi.",
                    loggerCode, attempt, maxAttempts);
                await Task.Delay(TimeSpan.FromMilliseconds(200 * (1 << (attempt - 1))), ct);
            }
        }

        throw new InvalidOperationException("Unreachable");
    }

    private static bool IsTransient(Exception ex)
    {
        if (ex is NpgsqlException npgsqlEx && npgsqlEx.IsTransient)
            return true;
        if (ex is TimeoutException)
            return true;
        if (ex is System.IO.IOException)
            return true;
        if (ex.InnerException is not null && IsTransient(ex.InnerException))
            return true;
        return false;
    }

    private async Task<LegacyIngestOutcome?> ExecuteSaveAsync(
        LegacySaveRequest request,
        DateTime sensorTime,
        string payloadRaw,
        string loggerCode,
        CancellationToken ct)
    {
        DbConnection? connection = null;
        DbTransaction? transaction = null;

        try
        {
            connection = db.Database.GetDbConnection();
            if (connection.State != System.Data.ConnectionState.Open)
                await connection.OpenAsync(ct);

            var loggerRow = await FindActiveLogger(connection, loggerCode, ct);
            if (loggerRow is null)
                return null;

            transaction = await connection.BeginTransactionAsync(ct);

            var header = await UpsertRawHeader(
                connection,
                transaction,
                loggerRow.Value.LoggerId,
                sensorTime,
                Truncate(request.Ket, 100),
                payloadRaw,
                ct);

            var rawId = header.RawId;

            var jumlahRaw = 0;
            var unknownParameters = new List<string>();

            foreach (var (parameterCodeRaw, rawValue) in request.Data ?? new())
            {
                var parameterCode = parameterCodeRaw.Trim();
                if (parameterCode.Length == 0) continue;

                var parameter = await FindSensorParameter(
                    connection,
                    transaction,
                    loggerRow.Value.LoggerId,
                    parameterCode,
                    ct);

                if (parameter is null)
                {
                    unknownParameters.Add(parameterCode);
                    continue;
                }

                var statusData = Truncate(
                    ReadStatus(request.Status, parameterCode),
                    30) ?? "UNKNOWN";

                var (rawNumeric, rawText) = ParseRawValue(rawValue);

                var pelanggaran = rawNumeric is null
                    ? null
                    : ViolationOfPlausibleRange(parameterCode, rawNumeric.Value)
                      ?? StuckEchoOf(parameterCode, rawNumeric.Value);

                if (pelanggaran is not null)
                {
                    var alasan = StuckEchoOf(parameterCode, rawNumeric!.Value) is not null
                        ? "adalah gema lengket perangkat"
                        : $"melewati batas {pelanggaran}";
                    logger.LogWarning(
                        "Ingest legacy {LoggerCode}: {ParameterCode} {Value} {Alasan}, disimpan tanpa nilai.",
                        loggerCode, parameterCode, rawNumeric.Value, alasan);

                    rawText = Truncate($"OUT_OF_RANGE:{rawNumeric.Value.ToString(CultureInfo.InvariantCulture)}", 250);
                    rawNumeric = null;
                    statusData = "OUT_OF_RANGE";
                }

                await UpsertRawDetail(
                    connection,
                    transaction,
                    rawId,
                    parameter.Value.SensorParameterId,
                    rawNumeric,
                    Truncate(rawText, 250),
                    statusData,
                    ct);

                jumlahRaw++;
            }

            await UpsertLoggerStatus(
                connection,
                transaction,
                loggerRow.Value.LoggerId,
                sensorTime,
                request.Device,
                Truncate(request.Ket, 250),
                ct);

            await transaction.CommitAsync(ct);

            return new LegacyIngestOutcome(
                rawId,
                header.Action,
                jumlahRaw,
                0,
                unknownParameters);
        }
        catch (Exception ex)
        {
            if (transaction is not null)
            {
                try { await transaction.RollbackAsync(ct); }
                catch (Exception rollbackEx) { logger.LogWarning(rollbackEx, "Rollback ingest legacy gagal."); }
            }

            logger.LogError(ex, "Ingest legacy logger {LoggerCode} gagal.", loggerCode);
            throw;
        }
        finally
        {
            if (transaction is not null) await transaction.DisposeAsync();
        }
    }

    public static bool TryParseSensorTime(string value, out DateTime result)
    {
        string[] formats =
        {
            "yyyy-MM-dd HH:mm:ss",
            "yyyy-MM-dd'T'HH:mm:ss",
            "yyyy-MM-dd HH:mm:ss.FFFFFFF",
            "yyyy-MM-dd'T'HH:mm:ss.FFFFFFF"
        };

        return DateTime.TryParseExact(
            value.Trim(),
            formats,
            CultureInfo.InvariantCulture,
            DateTimeStyles.None,
            out result);
    }

    /// <summary>
    /// Timestamp perangkat MQTT bisa berformat ISO dengan offset
    /// (2026-12-02T11:15:00+07:00) atau waktu dinding WIB tanpa offset.
    /// TanggalSensor legacy disimpan sebagai waktu dinding WIB.
    /// </summary>
    public static bool TryParseDeviceTimestamp(string value, out DateTime result)
    {
        if (TryParseSensorTime(value, out result))
            return true;

        if (DateTimeOffset.TryParse(value, CultureInfo.InvariantCulture, DateTimeStyles.None, out var parsed))
        {
            result = parsed.ToOffset(TimeSpan.FromHours(7)).DateTime;
            return true;
        }

        return false;
    }

    /// <summary>
    /// Toleransi maju TanggalSensor terhadap jam server. Enam jam memberi ruang
    /// selisih jam perangkat-server dan jeda antar pelaporan (terpanjang 15 menit)
    /// tanpa pernah membuka jalur untuk cacat yang benar-benar terjadi: dua payload
    /// AWLC-PKB-001 tertanggal 2035 (sembilan tahun maju) dan geser zona waktu
    /// +12 jam pada 2026-12.
    /// </summary>
    public const int FutureSensorToleranceHours = 6;

    /// <summary>Jam dinding WIB, searah dengan cara TanggalSensor disimpan.</summary>
    public static DateTime NowWib() =>
        DateTimeOffset.UtcNow.ToOffset(TimeSpan.FromHours(7)).DateTime;

    public static bool IsSensorTimeTooFarFuture(DateTime sensorTimeWib, DateTime nowWib) =>
        sensorTimeWib > nowWib.AddHours(FutureSensorToleranceHours);

    private static async Task<(int LoggerId, string LoggerCode)?> FindActiveLogger(
        DbConnection connection,
        string loggerCode,
        CancellationToken ct)
    {
        await using var cmd = connection.CreateCommand();
        cmd.CommandText = """
            SELECT "LoggerID", "LoggerCode"
            FROM "MstLogger"
            WHERE "LoggerCode" = @LoggerCode AND "Aktif" = TRUE
            LIMIT 1
            """;
        AddParam(cmd, "@LoggerCode", loggerCode);

        await using var reader = await cmd.ExecuteReaderAsync(ct);
        if (!await reader.ReadAsync(ct)) return null;

        return (reader.GetInt32(0), reader.GetString(1));
    }

    /// <summary>
    /// ts perangkat adalah waktu dinding WIB tanpa zona. Kolom "TanggalSensor" bertipe
    /// timestamptz, jadi konversinya dikerjakan di C#: Npgsql menolak offset selain 0 dan
    /// nilai tanpa zona ditafsirkan memakai zona koneksi (produksi: America/New_York, +12 jam).
    /// </summary>
    public static DateTime ToSensorInstant(DateTime wallClockWib) =>
        DateTime.SpecifyKind(wallClockWib.AddHours(-7), DateTimeKind.Utc);

    private static async Task<(long RawId, string Action)> UpsertRawHeader(
        DbConnection connection,
        DbTransaction transaction,
        int loggerId,
        DateTime sensorTime,
        string? ket,
        string payloadRaw,
        CancellationToken ct)
    {
        await using (var find = connection.CreateCommand())
        {
            find.Transaction = transaction;
            find.CommandText = """
                SELECT "RawID"
                FROM "TrnLoggerRawHdr"
                WHERE "LoggerID" = @LoggerID AND "TanggalSensor" = @TanggalSensor
                LIMIT 1
                """;
            AddParam(find, "@LoggerID", loggerId);
            AddParam(find, "@TanggalSensor", ToSensorInstant(sensorTime));

            var existing = await find.ExecuteScalarAsync(ct);
            if (existing is not null && existing is not DBNull)
            {
                var rawId = Convert.ToInt64(existing, CultureInfo.InvariantCulture);

                await using var update = connection.CreateCommand();
                update.Transaction = transaction;
                // Header lama bisa menampung pembacaan berikutnya (kunci LoggerID+TanggalSensor),
                // jadi waktu terima harus ikut maju: AgeSeconds di panel pemantauan dihitung dari sini.
                update.CommandText = """
                    UPDATE "TrnLoggerRawHdr"
                    SET "Ket" = @Ket, "PayloadRaw" = @PayloadRaw, "ReceivedAt" = NOW()
                    WHERE "RawID" = @RawID
                    """;
                AddParam(update, "@RawID", rawId);
                AddParam(update, "@Ket", ket);
                AddParam(update, "@PayloadRaw", payloadRaw);
                await update.ExecuteNonQueryAsync(ct);

                return (rawId, "updated");
            }
        }

        await using var insert = connection.CreateCommand();
        insert.Transaction = transaction;
        insert.CommandText = """
            INSERT INTO "TrnLoggerRawHdr"
                ("LoggerID", "TanggalSensor", "ReceivedAt", "Ket", "PayloadRaw")
            VALUES
                (@LoggerID, @TanggalSensor, NOW(), @Ket, @PayloadRaw)
            RETURNING "RawID"
            """;
        AddParam(insert, "@LoggerID", loggerId);
        AddParam(insert, "@TanggalSensor", ToSensorInstant(sensorTime));
        AddParam(insert, "@Ket", ket);
        AddParam(insert, "@PayloadRaw", payloadRaw);

        var inserted = await insert.ExecuteScalarAsync(ct);
        if (inserted is null || inserted is DBNull)
            throw new InvalidOperationException("RawID gagal diperoleh setelah INSERT TrnLoggerRawHdr");

        return (Convert.ToInt64(inserted, CultureInfo.InvariantCulture), "inserted");
    }

    private static async Task<(int SensorParameterId, string? OutputUnit)?> FindSensorParameter(
        DbConnection connection,
        DbTransaction transaction,
        int loggerId,
        string parameterCode,
        CancellationToken ct)
    {
        await using var cmd = connection.CreateCommand();
        cmd.Transaction = transaction;
        cmd.CommandText = """
            SELECT SP."SensorParameterID", SP."OutputUnit"
            FROM "MstSensorParameter" AS SP
            INNER JOIN "MstSensor" AS S ON S."SensorID" = SP."SensorID"
            WHERE S."LoggerID" = @LoggerID
              AND SP."ParameterCode" = @ParameterCode
              AND S."Aktif" = TRUE
              AND SP."Aktif" = TRUE
            LIMIT 1
            """;
        AddParam(cmd, "@LoggerID", loggerId);
        AddParam(cmd, "@ParameterCode", parameterCode);

        await using var reader = await cmd.ExecuteReaderAsync(ct);
        if (!await reader.ReadAsync(ct)) return null;

        return (
            reader.GetInt32(0),
            reader.IsDBNull(1) ? null : reader.GetString(1));
    }

    private static async Task<long> UpsertRawDetail(
        DbConnection connection,
        DbTransaction transaction,
        long rawId,
        int sensorParameterId,
        decimal? rawNumeric,
        string? rawText,
        string statusData,
        CancellationToken ct)
    {
        await using (var find = connection.CreateCommand())
        {
            find.Transaction = transaction;
            find.CommandText = """
                SELECT "RawDtlID"
                FROM "TrnLoggerRawDtl"
                WHERE "RawID" = @RawID AND "SensorParameterID" = @SensorParameterID
                ORDER BY "RawDtlID" DESC
                LIMIT 1
                """;
            AddParam(find, "@RawID", rawId);
            AddParam(find, "@SensorParameterID", sensorParameterId);

            var existing = await find.ExecuteScalarAsync(ct);
            if (existing is not null && existing is not DBNull)
            {
                var rawDtlId = Convert.ToInt64(existing, CultureInfo.InvariantCulture);

                await using var update = connection.CreateCommand();
                update.Transaction = transaction;
                update.CommandText = """
                    UPDATE "TrnLoggerRawDtl"
                    SET "RawValue" = @RawValue, "RawText" = @RawText, "StatusData" = @StatusData,
                        "CreatedDate" = NOW()
                    WHERE "RawDtlID" = @RawDtlID
                    """;
                AddParam(update, "@RawDtlID", rawDtlId);
                AddParam(update, "@RawValue", rawNumeric);
                AddParam(update, "@RawText", rawText);
                AddParam(update, "@StatusData", statusData);
                await update.ExecuteNonQueryAsync(ct);

                return rawDtlId;
            }
        }

        await using var insert = connection.CreateCommand();
        insert.Transaction = transaction;
        insert.CommandText = """
            INSERT INTO "TrnLoggerRawDtl"
                ("RawID", "SensorParameterID", "RawValue", "RawText", "StatusData", "CreatedDate")
            VALUES
                (@RawID, @SensorParameterID, @RawValue, @RawText, @StatusData, NOW())
            RETURNING "RawDtlID"
            """;
        AddParam(insert, "@RawID", rawId);
        AddParam(insert, "@SensorParameterID", sensorParameterId);
        AddParam(insert, "@RawValue", rawNumeric);
        AddParam(insert, "@RawText", rawText);
        AddParam(insert, "@StatusData", statusData);

        var inserted = await insert.ExecuteScalarAsync(ct);
        if (inserted is null || inserted is DBNull)
            throw new InvalidOperationException(
                $"RawDtlID gagal diperoleh untuk SensorParameterID {sensorParameterId}");

        return Convert.ToInt64(inserted, CultureInfo.InvariantCulture);
    }

    private static async Task UpsertLoggerStatus(
        DbConnection connection,
        DbTransaction transaction,
        int loggerId,
        DateTime sensorTime,
        LegacySaveDeviceInfo? device,
        string? ket,
        CancellationToken ct)
    {
        await using (var find = connection.CreateCommand())
        {
            find.Transaction = transaction;
            find.CommandText = """
                SELECT "StatusID"
                FROM "TrnLoggerStatus"
                WHERE "LoggerID" = @LoggerID
                LIMIT 1
                """;
            AddParam(find, "@LoggerID", loggerId);

            var existing = await find.ExecuteScalarAsync(ct);
            if (existing is not null && existing is not DBNull)
            {
                await using var update = connection.CreateCommand();
                update.Transaction = transaction;
                update.CommandText = """
                    UPDATE "TrnLoggerStatus"
                    SET "Tanggal" = @Tanggal,
                        "RSSI" = @RSSI,
                        "WiFiConnected" = @WiFiConnected,
                        "MQTTConnected" = @MQTTConnected,
                        "UptimeSec" = @UptimeSec,
                        "FreeHeap" = @FreeHeap,
                        "Ket" = @Ket
                    WHERE "LoggerID" = @LoggerID
                    """;
                AddParam(update, "@LoggerID", loggerId);
                AddStatusParameters(update, sensorTime, device, ket);
                await update.ExecuteNonQueryAsync(ct);

                return;
            }
        }

        await using var insert = connection.CreateCommand();
        insert.Transaction = transaction;
        insert.CommandText = """
            INSERT INTO "TrnLoggerStatus"
                ("LoggerID", "Tanggal", "RSSI", "WiFiConnected", "MQTTConnected", "UptimeSec", "FreeHeap", "Ket")
            VALUES
                (@LoggerID, @Tanggal, @RSSI, @WiFiConnected, @MQTTConnected, @UptimeSec, @FreeHeap, @Ket)
            """;
        AddParam(insert, "@LoggerID", loggerId);
        AddStatusParameters(insert, sensorTime, device, ket);
        await insert.ExecuteNonQueryAsync(ct);
    }

    private static void AddStatusParameters(
        DbCommand cmd,
        DateTime sensorTime,
        LegacySaveDeviceInfo? device,
        string? ket)
    {
        AddParam(cmd, "@Tanggal", ToSensorInstant(sensorTime));
        AddParam(cmd, "@RSSI", device?.Rssi);
        AddParam(cmd, "@WiFiConnected", device?.Wifi);
        AddParam(cmd, "@MQTTConnected", device?.Mqtt);
        AddParam(cmd, "@UptimeSec", device?.Uptime);
        AddParam(cmd, "@FreeHeap", device?.FreeHeap);
        AddParam(cmd, "@Ket", ket);
    }

    private static string? ReadStatus(Dictionary<string, JsonElement>? status, string parameterCode)
    {
        if (status is null) return null;

        foreach (var (key, value) in status)
        {
            if (!string.Equals(key.Trim(), parameterCode, StringComparison.OrdinalIgnoreCase))
                continue;

            return value.ValueKind switch
            {
                JsonValueKind.String => value.GetString(),
                JsonValueKind.Null or JsonValueKind.Undefined => null,
                _ => value.GetRawText()
            };
        }

        return null;
    }

    private static (decimal? Numeric, string? Text) ParseRawValue(JsonElement value)
    {
        switch (value.ValueKind)
        {
            case JsonValueKind.Number:
                return value.TryGetDecimal(out var numeric)
                    ? (numeric, null)
                    : (null, value.GetRawText());

            case JsonValueKind.String:
                var text = value.GetString();
                if (text is not null
                    && decimal.TryParse(text, NumberStyles.Float, CultureInfo.InvariantCulture, out var parsed))
                {
                    return (parsed, null);
                }

                return (null, text);

            case JsonValueKind.Null:
            case JsonValueKind.Undefined:
                return (null, null);

            default:
                return (null, value.GetRawText());
        }
    }

    private static void AddParam(DbCommand cmd, string name, object? value)
    {
        var parameter = cmd.CreateParameter();
        parameter.ParameterName = name;
        parameter.Value = value ?? DBNull.Value;
        cmd.Parameters.Add(parameter);
    }

    private static string? Truncate(string? value, int maxLength)
    {
        if (string.IsNullOrEmpty(value)) return value;
        return value.Length <= maxLength ? value : value[..maxLength];
    }
}
