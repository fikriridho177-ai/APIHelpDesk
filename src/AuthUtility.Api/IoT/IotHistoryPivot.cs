using System.Data.Common;
using System.Globalization;

namespace AuthUtility.Api.IoT;

public static class IotHistoryPivot
{
    public static DateTime ToUtc(DateTime wib) => new DateTimeOffset(
        DateTime.SpecifyKind(wib, DateTimeKind.Unspecified), TimeSpan.FromHours(7)).UtcDateTime;

    public static string Sql(bool ascending) => $$"""
        DECLARE @watermark bigint = COALESCE(@snapshotRawId,
            (SELECT MAX(RawID) FROM dbo.TrnLoggerRawHdr WHERE LoggerID = @loggerId));
        DECLARE @now datetime2 = DATEADD(hour, 7, SYSUTCDATETIME());
        -- Kolom untuk semua parameter yang masih punya baris mentah dalam 30 hari terakhir.
        -- Nilai boleh NULL (sensor gagal baca) agar kolom tetap tampil.
        DECLARE @activeSince datetime2 = DATEADD(day, -30, @now);
        SELECT H.RawID, H.LoggerID, H.TanggalSensor, H.ReceivedAt,
            CASE @aggregation
                WHEN 'hour' THEN DATETIME2FROMPARTS(YEAR(H.TanggalSensor), MONTH(H.TanggalSensor), DAY(H.TanggalSensor), DATEPART(hour, H.TanggalSensor), 0, 0, 0, 7)
                WHEN 'day' THEN CONVERT(datetime2(7), CONVERT(date, H.TanggalSensor))
                WHEN 'month' THEN DATETIME2FROMPARTS(YEAR(H.TanggalSensor), MONTH(H.TanggalSensor), 1, 0, 0, 0, 0, 7)
                ELSE H.TanggalSensor END AS Bucket
        INTO #HistoryHeaders
        FROM dbo.TrnLoggerRawHdr AS H
        WHERE H.LoggerID = @loggerId AND H.TanggalSensor >= @from AND H.TanggalSensor < @to
          AND H.RawID <= @watermark;

        SELECT Bucket INTO #HistoryTimes FROM #HistoryHeaders GROUP BY Bucket;
        SELECT COUNT_BIG(*) AS Total, COALESCE(@watermark, 0) AS SnapshotRawId FROM #HistoryTimes;

        WITH ParameterIds AS (
            SELECT DISTINCT RD.SensorParameterID
            FROM dbo.TrnLoggerRawDtl RD
            INNER JOIN dbo.TrnLoggerRawHdr H ON H.RawID = RD.RawID
            INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = RD.SensorParameterID
            INNER JOIN dbo.MstSensor S ON S.SensorID = P.SensorID
            WHERE H.LoggerID = @loggerId AND H.RawID <= @watermark
              AND H.TanggalSensor >= @activeSince AND H.TanggalSensor <= @now
              AND S.Aktif = 1 AND P.Aktif = 1
        )
        SELECT P.SensorParameterID, P.ParameterCode, P.NamaParameter,
            COALESCE(V.Satuan, P.OutputUnit) AS Satuan
        FROM ParameterIds I
        INNER JOIN dbo.MstSensorParameter P ON P.SensorParameterID = I.SensorParameterID
        OUTER APPLY (
            SELECT TOP (1) Satuan FROM dbo.vw_WadLoggerKalibrasi
            WHERE LoggerID = @loggerId AND SensorParameterID = I.SensorParameterID
              AND NULLIF(LTRIM(RTRIM(Satuan)), '') IS NOT NULL
            ORDER BY SensorCode, ParameterCode, Satuan
        ) V
        ORDER BY P.SensorParameterID;

        SELECT Bucket INTO #HistoryPage FROM #HistoryTimes
        ORDER BY Bucket {{(ascending ? "ASC" : "DESC")}}
        OFFSET @offset ROWS FETCH NEXT @pageSize ROWS ONLY;

        WITH Ranked AS (
            SELECT H.Bucket, H.RawID, H.ReceivedAt, V.SensorParameterID, V.NilaiKalibrasi,
                ROW_NUMBER() OVER (
                    PARTITION BY H.LoggerID, H.TanggalSensor, V.SensorParameterID
                    ORDER BY H.ReceivedAt DESC, H.RawID DESC, V.RawDtlID DESC
                ) AS Revision
            FROM #HistoryHeaders H
            INNER JOIN #HistoryPage T ON T.Bucket = H.Bucket
            INNER JOIN dbo.vw_WadLoggerKalibrasi V ON V.RawID = H.RawID
            WHERE V.StatusKalibrasi = 'OK' AND V.NilaiKalibrasi IS NOT NULL
        )
        SELECT Bucket, SensorParameterID, MAX(RawID), MAX(ReceivedAt),
            CASE WHEN @aggregation = 'sample' THEN MAX(NilaiKalibrasi)
                 WHEN @aggregationMode = 'sum' THEN SUM(NilaiKalibrasi)
                 ELSE AVG(NilaiKalibrasi) END AS Value
        FROM Ranked WHERE Revision = 1
        GROUP BY Bucket, SensorParameterID
        ORDER BY Bucket {{(ascending ? "ASC" : "DESC")}}, SensorParameterID;
        DROP TABLE #HistoryPage, #HistoryTimes, #HistoryHeaders;
        """;

    public static async Task<Result> Read(DbDataReader reader, int loggerId, int page, int pageSize, string aggregation, CancellationToken ct)
    {
        await reader.ReadAsync(ct);
        var total = reader.GetInt64(0);
        var snapshot = reader.GetInt64(1);
        await reader.NextResultAsync(ct);
        var parameters = new List<Parameter>();
        while (await reader.ReadAsync(ct))
            parameters.Add(new Parameter(reader.GetInt32(0), Text(reader, 1), Text(reader, 2), Text(reader, 3), true));
        await reader.NextResultAsync(ct);
        var rows = new List<Row>();
        Row? current = null;
        while (await reader.ReadAsync(ct))
        {
            var ts = ToUtc(reader.GetDateTime(0));
            if (current?.Ts != ts)
            {
                current = new Row(loggerId, ts, new Dictionary<string, string?>());
                rows.Add(current);
            }
            if (!reader.IsDBNull(1))
                current.Data[reader.GetInt32(1).ToString(CultureInfo.InvariantCulture)] = reader.IsDBNull(4)
                    ? null : reader.GetDecimal(4).ToString(CultureInfo.InvariantCulture);
        }
        return new Result(loggerId, total, page, pageSize, snapshot, aggregation, "Asia/Jakarta", parameters, rows);
    }

    private static string? Text(DbDataReader reader, int index) => reader.IsDBNull(index) ? null : reader.GetString(index).Trim();
    public sealed record Parameter(int SensorParameterId, string? ParameterCode, string? NamaParameter, string? Satuan, bool Active);
    public sealed record Row(int LoggerId, DateTime Ts, Dictionary<string, string?> Data);
    public sealed record Result(int LoggerId, long Total, int Page, int PageSize, long SnapshotRawId, string Aggregation, string TimeZone, IReadOnlyList<Parameter> Parameters, IReadOnlyList<Row> Data);
}
