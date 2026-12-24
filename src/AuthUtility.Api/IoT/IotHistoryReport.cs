using System.Data.Common;
using System.Globalization;
using System.Text.RegularExpressions;

namespace AuthUtility.Api.IoT;

public sealed class IotHistoryReportPeriod
{
    private IotHistoryReportPeriod(string code, string bucketUnit)
    {
        Code = code;
        BucketUnit = bucketUnit;
    }

    public string Code { get; }
    public string BucketUnit { get; }

    public static bool TryCreate(
        string? value,
        out IotHistoryReportPeriod period)
    {
        period = value?.Trim().ToLowerInvariant() switch
        {
            "day" => new("day", "hour"),
            "week" => new("week", "day"),
            "month" => new("month", "day"),
            "year" => new("year", "month"),
            _ => null!
        };

        return period is not null;
    }

    /// <summary>
    /// Interval pengambilan untuk periode harian. Logger mengirim tiap beberapa menit, jadi
    /// operator perlu melihat lebih halus dari satu jam. Periode mingguan/bulanan/tahunan
    /// tetap memakai bucket kalendernya masing-masing.
    /// </summary>
    public static bool TryParseBucket(string? value, out string bucket)
    {
        bucket = string.IsNullOrWhiteSpace(value)
            ? "hour"
            : value.Trim().ToLowerInvariant();
        return bucket is "hour" or "30min" or "5min";
    }

    public string WithBucket(string bucket) => Code == "day" ? bucket : BucketUnit;

    /// <summary>
    /// Periode laporan mengikuti kalender WIB: harian = tanggal terpilih, mingguan =
    /// Senin&ndash;Minggu, bulanan = tanggal 1 sampai akhir bulan, tahunan = Januari&ndash;Desember.
    /// </summary>
    public IotHistoryReportWindow Resolve(DateOnly anchorDate, string? bucket = null)
    {
        DateOnly fromDate;
        DateOnly toDate;

        switch (Code)
        {
            case "day":
                fromDate = anchorDate;
                toDate = anchorDate.AddDays(1);
                break;
            case "week":
                var daysSinceMonday = ((int)anchorDate.DayOfWeek + 6) % 7;
                fromDate = anchorDate.AddDays(-daysSinceMonday);
                toDate = fromDate.AddDays(7);
                break;
            case "month":
                fromDate = new DateOnly(anchorDate.Year, anchorDate.Month, 1);
                toDate = fromDate.AddMonths(1);
                break;
            case "year":
                fromDate = new DateOnly(anchorDate.Year, 1, 1);
                toDate = new DateOnly(anchorDate.Year + 1, 1, 1);
                break;
            default:
                throw new InvalidOperationException(
                    $"Periode laporan IoT tidak didukung: {Code}");
        }

        return new IotHistoryReportWindow(
            Code,
            bucket is null ? BucketUnit : WithBucket(bucket),
            anchorDate,
            fromDate,
            toDate);
    }
}

public sealed record IotHistoryReportWindow(
    string PeriodCode,
    string BucketUnit,
    DateOnly AnchorDate,
    DateOnly FromDate,
    DateOnly ToDate)
{
    public DateTime FromWib => FromDate.ToDateTime(TimeOnly.MinValue);
    public DateTime ToWib => ToDate.ToDateTime(TimeOnly.MinValue);
    public DateTimeOffset FromOffset => new(FromWib, TimeSpan.FromHours(7));
    public DateTimeOffset ToOffset => new(ToWib, TimeSpan.FromHours(7));
}

public sealed record IotHistoryReportParameter(
    int SensorParameterId,
    string Key,
    string? ParameterCode,
    string? NamaParameter,
    string? Satuan,
    string Aggregation);

public sealed record IotHistoryReportBucket(
    DateTimeOffset Bucket,
    string Session,
    Dictionary<string, decimal> Values);

public sealed record IotHistoryReportResult(
    int LoggerId,
    string Period,
    string AnchorDate,
    string Session,
    string BucketUnit,
    DateTimeOffset From,
    DateTimeOffset To,
    int Total,
    IReadOnlyList<IotHistoryReportParameter> Parameters,
    IReadOnlyList<IotHistoryReportBucket> Buckets);

public static class IotHistoryReport
{
    // Sama dengan klasifikasi curah hujan di frontend: parameter hujan dijumlahkan,
    // parameter lain dirata-ratakan di dalam bucket.
    private static readonly Regex RainPattern = new(
        "RAIN|RAINFALL|CURAH|HUJAN|PRECIP",
        RegexOptions.IgnoreCase | RegexOptions.Compiled);

    public static bool IsRainParameter(string? parameterCode, string? namaParameter) =>
        RainPattern.IsMatch($"{parameterCode} {namaParameter}");

    public static bool TryParseSession(string? value, out string session)
    {
        session = string.IsNullOrWhiteSpace(value)
            ? "all"
            : value.Trim().ToLowerInvariant();
        return session is "all" or "pagi" or "sore";
    }

    /// <summary>
    /// Nilai dibaca dari view kalibrasi (StatusKalibrasi = OK), revisi duplikat diambil
    /// yang terbaru, lalu dikelompokkan per bucket kalender WIB dan sesi Pagi/Sore.
    /// </summary>
    /// <summary>
    /// Ekspresi bucket dari daftar putih interval. Nilainya nie diisi langsung ke SQL supaya
    /// pemotongan 5/30 menit tetap waktu dinding WIB (LocalTs) dan tidak ikut zona koneksi.
    /// </summary>
    private static string BucketExpression(string bucketUnit) => bucketUnit switch
    {
        "hour" => """date_trunc('hour', R."LocalTs")""",
        "30min" => """date_trunc('hour', R."LocalTs") + make_interval(mins => ((EXTRACT(MINUTE FROM R."LocalTs")::int / 30) * 30))""",
        "5min" => """date_trunc('hour', R."LocalTs") + make_interval(mins => ((EXTRACT(MINUTE FROM R."LocalTs")::int / 5) * 5))""",
        "day" => """date_trunc('day', R."LocalTs")""",
        "month" => """date_trunc('month', R."LocalTs")""",
        _ => throw new InvalidOperationException(
            $"Bucket laporan IoT tidak didukung: {bucketUnit}")
    };

    public static string Sql(string bucketUnit)
    {
        var bucket = BucketExpression(bucketUnit);
        return $"""
        WITH Ranked AS (
            SELECT
                H."TanggalSensor" AT TIME ZONE 'Asia/Jakarta' AS "LocalTs",
                V."SensorParameterID",
                V."NilaiKalibrasi",
                V."Satuan",
                ROW_NUMBER() OVER (
                    PARTITION BY H."LoggerID", H."TanggalSensor", V."SensorParameterID"
                    ORDER BY H."ReceivedAt" DESC, H."RawID" DESC, V."RawDtlID" DESC
                ) AS "Revision"
            FROM "TrnLoggerRawHdr" AS H
            INNER JOIN (
                SELECT * FROM "vw_WadLoggerKalibrasi"
                WHERE "LoggerID" = @loggerId
                  AND "TanggalSensor" >= @from
                  AND "TanggalSensor" < @to
            ) AS V ON V."RawID" = H."RawID"
            WHERE H."LoggerID" = @loggerId
              AND H."TanggalSensor" >= @from
              AND H."TanggalSensor" < @to
              AND V."StatusKalibrasi" = 'OK'
              AND V."NilaiKalibrasi" IS NOT NULL
        ),
        Filtered AS (
            SELECT
                R."LocalTs",
                R."SensorParameterID",
                R."NilaiKalibrasi",
                R."Satuan",
                {bucket} AS "Bucket",
                CASE
                    WHEN EXTRACT(HOUR FROM R."LocalTs") < 12 THEN 'pagi'
                    ELSE 'sore'
                END AS "Session"
            FROM Ranked AS R
            WHERE R."Revision" = 1
        )
        SELECT
            F."Bucket",
            F."Session",
            F."SensorParameterID",
            MAX(P."ParameterCode") AS "ParameterCode",
            MAX(P."NamaParameter") AS "NamaParameter",
            COALESCE(
                MAX(NULLIF(TRIM(F."Satuan"), '')),
                MAX(P."OutputUnit")
            ) AS "Satuan",
            CASE
                WHEN UPPER(
                    COALESCE(MAX(P."ParameterCode"), '') || ' ' ||
                    COALESCE(MAX(P."NamaParameter"), '')
                ) ~ '(RAIN|RAINFALL|CURAH|HUJAN|PRECIP)'
                THEN SUM(F."NilaiKalibrasi")
                ELSE AVG(F."NilaiKalibrasi")
            END AS "Value"
        FROM Filtered AS F
        LEFT JOIN "MstSensorParameter" AS P
            ON P."SensorParameterID" = F."SensorParameterID"
        WHERE @session = 'all' OR F."Session" = @session
        GROUP BY F."Bucket", F."Session", F."SensorParameterID"
        ORDER BY F."Bucket", F."Session", F."SensorParameterID";
        """;
    }

    public static async Task<IotHistoryReportResult> Read(
        DbDataReader reader,
        int loggerId,
        IotHistoryReportWindow window,
        string session,
        CancellationToken ct)
    {
        var parameters = new Dictionary<int, IotHistoryReportParameter>();
        var keysByParameter = new Dictionary<int, string>();
        var usedKeys = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        var buckets = new List<IotHistoryReportBucket>();

        IotHistoryReportBucket? current = null;
        DateTime currentBucket = default;
        var currentSession = string.Empty;

        while (await reader.ReadAsync(ct))
        {
            var bucketLocal = DateTime.SpecifyKind(reader.GetDateTime(0), DateTimeKind.Unspecified);
            var bucketSession = reader.IsDBNull(1)
                ? string.Empty
                : reader.GetString(1).Trim().ToLowerInvariant();
            var sensorParameterId = reader.GetInt32(2);
            var parameterCode = Text(reader, 3);
            var namaParameter = Text(reader, 4);
            var satuan = Text(reader, 5);
            var value = reader.IsDBNull(6) ? 0m : reader.GetDecimal(6);

            if (!parameters.ContainsKey(sensorParameterId))
            {
                var baseKey = string.IsNullOrWhiteSpace(parameterCode)
                    ? $"PARAM_{sensorParameterId}"
                    : parameterCode!;
                var key = baseKey;
                if (!usedKeys.Add(key))
                {
                    key = $"{baseKey}_{sensorParameterId}";
                    usedKeys.Add(key);
                }

                keysByParameter[sensorParameterId] = key;
                parameters[sensorParameterId] = new IotHistoryReportParameter(
                    sensorParameterId,
                    key,
                    parameterCode,
                    namaParameter,
                    satuan,
                    IsRainParameter(parameterCode, namaParameter) ? "sum" : "average");
            }

            if (current is null ||
                currentBucket != bucketLocal ||
                !string.Equals(currentSession, bucketSession, StringComparison.Ordinal))
            {
                current = new IotHistoryReportBucket(
                    new DateTimeOffset(bucketLocal, TimeSpan.FromHours(7)),
                    bucketSession,
                    new Dictionary<string, decimal>());
                currentBucket = bucketLocal;
                currentSession = bucketSession;
                buckets.Add(current);
            }

            current.Values[keysByParameter[sensorParameterId]] = value;
        }

        return new IotHistoryReportResult(
            loggerId,
            window.PeriodCode,
            window.AnchorDate.ToString("yyyy-MM-dd", CultureInfo.InvariantCulture),
            session,
            window.BucketUnit,
            window.FromOffset,
            window.ToOffset,
            buckets.Count,
            parameters.Values.OrderBy(parameter => parameter.SensorParameterId).ToArray(),
            buckets);
    }

    private static string? Text(DbDataReader reader, int index)
    {
        if (reader.IsDBNull(index)) return null;
        var text = reader.GetString(index).Trim();
        return text.Length == 0 ? null : text;
    }
}
