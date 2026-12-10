using System.Data.Common;
using System.Globalization;

namespace AuthUtility.Api.IoT;

public static class IotHistoryPivot
{
    public static DateTime ToUtc(DateTime wib) => new DateTimeOffset(
        DateTime.SpecifyKind(wib, DateTimeKind.Unspecified), TimeSpan.FromHours(7)).UtcDateTime;

    public static string Sql(bool ascending) => $$"""
        WITH watermark AS (
            SELECT COALESCE(@snapshotRawId, MAX("RawID")) AS val
            FROM "TrnLoggerRawHdr"
            WHERE "LoggerID" = @loggerId
        ),
        now_cte AS (
            SELECT now() + INTERVAL '7 hours' AS val
        ),
        active_since_cte AS (
            SELECT (SELECT val FROM now_cte) - INTERVAL '30 days' AS val
        ),
        HistoryHeaders AS (
            SELECT H."RawID", H."LoggerID", H."TanggalSensor", H."ReceivedAt",
                CASE @aggregation
                    WHEN 'hour' THEN date_trunc('hour', H."TanggalSensor")
                    WHEN 'day' THEN date_trunc('day', H."TanggalSensor")::timestamptz
                    WHEN 'month' THEN date_trunc('month', H."TanggalSensor")
                    ELSE H."TanggalSensor"
                END AS "Bucket"
            FROM "TrnLoggerRawHdr" AS H
            CROSS JOIN watermark
            WHERE H."LoggerID" = @loggerId
              AND H."TanggalSensor" >= @from
              AND H."TanggalSensor" < @to
              AND H."RawID" <= watermark.val
        ),
        HistoryTimes AS (
            SELECT "Bucket" FROM HistoryHeaders GROUP BY "Bucket"
        ),
        total_cte AS (
            SELECT COUNT(*) AS total, COALESCE((SELECT val FROM watermark), 0) AS snapshot
            FROM HistoryTimes
        ),
        ParameterIds AS (
            SELECT DISTINCT RD."SensorParameterID"
            FROM "TrnLoggerRawDtl" RD
            INNER JOIN "TrnLoggerRawHdr" H ON H."RawID" = RD."RawID"
            INNER JOIN "MstSensorParameter" P ON P."SensorParameterID" = RD."SensorParameterID"
            INNER JOIN "MstSensor" S ON S."SensorID" = P."SensorID"
            CROSS JOIN active_since_cte
            CROSS JOIN now_cte
            WHERE H."LoggerID" = @loggerId
              AND H."RawID" <= (SELECT val FROM watermark)
              AND H."TanggalSensor" >= active_since_cte.val
              AND H."TanggalSensor" <= now_cte.val
              AND S."Aktif" = TRUE
              AND P."Aktif" = TRUE
        ),
        parameters AS (
            SELECT P."SensorParameterID", P."ParameterCode", P."NamaParameter",
                COALESCE(V."Satuan", P."OutputUnit") AS "Satuan"
            FROM ParameterIds I
            INNER JOIN "MstSensorParameter" P ON P."SensorParameterID" = I."SensorParameterID"
            LEFT JOIN LATERAL (
                SELECT "Satuan" FROM "vw_WadLoggerKalibrasi"
                WHERE "LoggerID" = @loggerId AND "SensorParameterID" = I."SensorParameterID"
                  AND NULLIF(TRIM("Satuan"), '') IS NOT NULL
                ORDER BY "SensorCode", "ParameterCode", "Satuan"
                LIMIT 1
            ) V ON TRUE
            ORDER BY P."SensorParameterID"
        ),
        HistoryPage AS (
            SELECT "Bucket" FROM HistoryTimes
            ORDER BY "Bucket" {{(ascending ? "ASC" : "DESC")}}
            OFFSET @offset LIMIT @pageSize
        ),
        Ranked AS (
            SELECT H."Bucket", H."RawID", H."ReceivedAt", V."SensorParameterID", V."NilaiKalibrasi",
                ROW_NUMBER() OVER (
                    PARTITION BY H."LoggerID", H."TanggalSensor", V."SensorParameterID"
                    ORDER BY H."ReceivedAt" DESC, H."RawID" DESC, V."RawDtlID" DESC
                ) AS "Revision"
            FROM HistoryHeaders H
            INNER JOIN HistoryPage T ON T."Bucket" = H."Bucket"
            INNER JOIN "vw_WadLoggerKalibrasi" V ON V."RawID" = H."RawID"
            WHERE V."StatusKalibrasi" = 'OK' AND V."NilaiKalibrasi" IS NOT NULL
        )
        SELECT 'total' AS result_type, total, snapshot, 0::INTEGER AS sensor_parameter_id,
            NULL::VARCHAR AS parameter_code, NULL::VARCHAR AS nama_parameter,
            NULL::VARCHAR AS satuan, NULL::TIMESTAMPTZ AS bucket,
            NULL::BIGINT AS raw_id, NULL::TIMESTAMPTZ AS received_at,
            NULL::NUMERIC AS value
        FROM total_cte

        UNION ALL

        SELECT 'parameter' AS result_type, 0::BIGINT AS total, 0::BIGINT AS snapshot,
            "SensorParameterID", "ParameterCode", "NamaParameter", "Satuan",
            NULL::TIMESTAMPTZ AS bucket, NULL::BIGINT AS raw_id,
            NULL::TIMESTAMPTZ AS received_at, NULL::NUMERIC AS value
        FROM parameters

        UNION ALL

        SELECT 'data' AS result_type, 0::BIGINT AS total, 0::BIGINT AS snapshot,
            "SensorParameterID", NULL::VARCHAR AS parameter_code, NULL::VARCHAR AS nama_parameter,
            NULL::VARCHAR AS satuan, "Bucket", MAX("RawID"), MAX("ReceivedAt"),
            CASE WHEN @aggregation = 'sample' THEN MAX("NilaiKalibrasi")
                 WHEN @aggregationMode = 'sum' THEN SUM("NilaiKalibrasi")
                 ELSE AVG("NilaiKalibrasi") END AS value
        FROM Ranked WHERE "Revision" = 1
        GROUP BY "Bucket", "SensorParameterID"
        ORDER BY 1, 7 {{(ascending ? "ASC" : "DESC")}}, 4;
        """;

    public static async Task<Result> Read(DbDataReader reader, int loggerId, int page, int pageSize, string aggregation, CancellationToken ct)
    {
        long total = 0;
        long snapshot = 0;
        var parameters = new List<Parameter>();
        var rows = new List<Row>();
        Row? current = null;

        while (await reader.ReadAsync(ct))
        {
            var resultType = reader.IsDBNull(0) ? null : reader.GetString(0);

            if (resultType == "total")
            {
                total = reader.GetInt64(1);
                snapshot = reader.GetInt64(2);
            }
            else if (resultType == "parameter")
            {
                parameters.Add(new Parameter(
                    reader.GetInt32(3),
                    Text(reader, 4),
                    Text(reader, 5),
                    Text(reader, 6),
                    true));
            }
            else if (resultType == "data")
            {
                var ts = ToUtc(reader.GetDateTime(7));
                if (current?.Ts != ts)
                {
                    current = new Row(loggerId, ts, new Dictionary<string, string?>());
                    rows.Add(current);
                }
                if (!reader.IsDBNull(3))
                {
                    var sensorParamId = reader.GetInt32(3).ToString(CultureInfo.InvariantCulture);
                    current.Data[sensorParamId] = reader.IsDBNull(10)
                        ? null : reader.GetDecimal(10).ToString(CultureInfo.InvariantCulture);
                }
            }
        }

        return new Result(loggerId, total, page, pageSize, snapshot, aggregation, "Asia/Jakarta", parameters, rows);
    }

    private static string? Text(DbDataReader reader, int index) => reader.IsDBNull(index) ? null : reader.GetString(index).Trim();
    public sealed record Parameter(int SensorParameterId, string? ParameterCode, string? NamaParameter, string? Satuan, bool Active);
    public sealed record Row(int LoggerId, DateTime Ts, Dictionary<string, string?> Data);
    public sealed record Result(int LoggerId, long Total, int Page, int PageSize, long SnapshotRawId, string Aggregation, string TimeZone, IReadOnlyList<Parameter> Parameters, IReadOnlyList<Row> Data);
}
