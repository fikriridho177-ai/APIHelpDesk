using System.Data;
using AuthUtility.Api.IoT;

namespace AuthUtility.Tests;

public sealed class IotHistoryPivotTests
{
    // Bentuk satu hasil gabungan: total, daftar parameter, lalu baris data.
    private static DataTable ResultSet()
    {
        var table = new DataTable();
        table.Columns.Add("result_type", typeof(string));
        table.Columns.Add("total", typeof(long));
        table.Columns.Add("snapshot", typeof(long));
        table.Columns.Add("sensor_parameter_id", typeof(int));
        table.Columns.Add("parameter_code", typeof(string));
        table.Columns.Add("nama_parameter", typeof(string));
        table.Columns.Add("satuan", typeof(string));
        table.Columns.Add("bucket", typeof(DateTime));
        table.Columns.Add("raw_id", typeof(long));
        table.Columns.Add("received_at", typeof(DateTime));
        table.Columns.Add("value", typeof(decimal));
        return table;
    }

    private static void AddTotal(DataTable table, long total, long snapshot)
    {
        var row = table.NewRow();
        row["result_type"] = "total";
        row["total"] = total;
        row["snapshot"] = snapshot;
        table.Rows.Add(row);
    }

    private static void AddParameter(DataTable table, int id)
    {
        var row = table.NewRow();
        row["result_type"] = "parameter";
        row["total"] = 0L;
        row["snapshot"] = 0L;
        row["sensor_parameter_id"] = id;
        row["parameter_code"] = $"P{id}";
        row["nama_parameter"] = $"Parameter {id}";
        row["satuan"] = "unit";
        table.Rows.Add(row);
    }

    // Npgsql mengembalikan timestamptz sebagai DateTime Kind=Utc; begitu juga simulasi ini.
    private static void AddData(DataTable table, DateTime bucketUtc, int parameterId, long rawId, decimal? value, DateTime? receivedUtc = null)
    {
        var row = table.NewRow();
        row["result_type"] = "data";
        row["total"] = 0L;
        row["snapshot"] = 0L;
        row["sensor_parameter_id"] = parameterId;
        row["bucket"] = DateTime.SpecifyKind(bucketUtc, DateTimeKind.Utc);
        row["raw_id"] = rawId;
        row["received_at"] = DateTime.SpecifyKind(receivedUtc ?? bucketUtc, DateTimeKind.Utc);
        if (value is not null) row["value"] = value.Value;
        table.Rows.Add(row);
    }

    private static async Task<IotHistoryPivot.Result> Read(DataTable table, int loggerId = 2, int page = 1)
    {
        using var reader = new DataTableReader(table);
        return await IotHistoryPivot.Read(reader, loggerId, page, 25, "sample", CancellationToken.None);
    }

    private static DataTable TenParameters(DateTime bucketUtc, decimal?[] sample)
    {
        var table = ResultSet();
        AddTotal(table, sample.Length, 123L);
        foreach (var id in Enumerable.Range(5, 10)) AddParameter(table, id);
        for (var i = 0; i < sample.Length; i++) AddData(table, bucketUtc, i + 5, 100L, sample[i]);
        return table;
    }

    [Fact]
    public async Task TenParametersProduceOneRowWithoutLosingZeroNullOrPrecision()
    {
        // Tengah malam WIB = 17:05 UTC sehari sebelumnya.
        var bucketUtc = new DateTime(2026, 11, 15, 17, 5, 0);
        decimal?[] sample = [0m, 25.4m, 24.7m, 96m, 0m, null, 1010.8m, 0m, 346m, 1.2m];
        var result = await Read(TenParameters(bucketUtc, sample));

        var row = Assert.Single(result.Data);
        Assert.Equal(10, row.Data.Count);
        Assert.Equal("0", row.Data["5"]);
        Assert.Equal("25.4", row.Data["6"]);
        Assert.Equal("96", row.Data["8"]);
        Assert.Null(row.Data["10"]);
        Assert.Equal("1010.8", row.Data["11"]);

        // Instan tetap benar, dan bagian tanggal string ISO mengikuti kalender WIB.
        Assert.Equal(new DateTimeOffset(2026, 11, 15, 17, 5, 0, TimeSpan.Zero), row.Ts);
        Assert.Equal(7, row.Ts.Offset.TotalHours);
        Assert.Equal("2026-11-16", row.Ts.ToString("yyyy-MM-dd", System.Globalization.CultureInfo.InvariantCulture));
        Assert.Equal(Enumerable.Range(5, 10), result.Parameters.Select(x => x.SensorParameterId));
        Assert.All(result.Parameters, parameter => Assert.True(parameter.Active));
    }

    [Fact]
    public async Task DistinctSecondsAndSubMillisecondTimestampsRemainSeparate()
    {
        var start = new DateTime(2026, 11, 15, 17, 5, 0);
        var table = ResultSet();
        AddTotal(table, 4, 123L);
        foreach (var bucket in new[] { start, start.AddTicks(1), start.AddSeconds(30), start.AddMinutes(5) })
            AddData(table, bucket, 5, 100L, 0.000001m);

        var result = await Read(table);

        Assert.Equal(4, result.Data.Count);
        Assert.Equal(4, result.Data.Select(x => x.Ts).Distinct().Count());
        Assert.All(result.Data, row => Assert.Equal("0.000001", row.Data["5"]));
    }

    [Fact]
    public async Task PaginationCountsTimestampGroupsAndKeepsAllParameters()
    {
        var bucket = new DateTime(2026, 11, 15, 17, 5, 0);
        var table = ResultSet();
        AddTotal(table, 300, 123L);
        foreach (var id in Enumerable.Range(5, 10))
        {
            AddParameter(table, id);
            AddData(table, bucket, id, 100L, id);
        }

        var result = await Read(table, page: 2);

        Assert.Equal(300, result.Total);
        Assert.Equal(2, result.Page);
        Assert.Equal(123, result.SnapshotRawId);
        Assert.Equal(10, Assert.Single(result.Data).Data.Count);
    }

    [Fact]
    public async Task SameTimestampOnDifferentLoggersKeepsLoggerIdentity()
    {
        var table = ResultSet();
        AddTotal(table, 1, 123L);
        AddData(table, new DateTime(2026, 11, 15, 17, 5, 0), 5, 100L, 0m);

        var first = await Read(table, loggerId: 1);
        var second = await Read(table, loggerId: 2);

        Assert.NotEqual(first.Data[0].LoggerId, second.Data[0].LoggerId);
        Assert.Equal(first.Data[0].Ts, second.Data[0].Ts);
    }

    [Fact]
    public async Task RowCarriesWibArrivalTimeSoClockSkewStaysVisible()
    {
        var table = ResultSet();
        AddTotal(table, 1, 123L);
        // Bucket 2026-11-16 00:05 WIB, payload baru masuk 01:30 WIB.
        AddData(table, new DateTime(2026, 11, 15, 17, 5, 0), 5, 100L, 1.5m, new DateTime(2026, 11, 15, 18, 30, 0));

        var row = Assert.Single((await Read(table)).Data);

        Assert.Equal(new DateTimeOffset(2026, 11, 16, 0, 5, 0, TimeSpan.FromHours(7)), row.Ts);
        Assert.Equal(new DateTimeOffset(2026, 11, 16, 1, 30, 0, TimeSpan.FromHours(7)), row.ReceivedAt);
        Assert.Equal(TimeSpan.FromHours(7), row.ReceivedAt?.Offset);
    }

    [Fact]
    public void QueryPaginatesBucketsBeforeJoiningDetailsAndResolvesRevisionsDeterministically()
    {
        var sql = IotHistoryPivot.Sql(false);

        Assert.True(
            sql.IndexOf("OFFSET @offset", StringComparison.Ordinal) <
            sql.IndexOf("Ranked AS", StringComparison.Ordinal));
        Assert.Contains("GROUP BY \"Bucket\", \"SensorParameterID\"", sql);
        Assert.Contains("PARTITION BY H.\"LoggerID\", H.\"TanggalSensor\", V.\"SensorParameterID\"", sql);
        Assert.Contains("V.\"StatusKalibrasi\" = 'OK'", sql);
        Assert.Contains("V.\"NilaiKalibrasi\" IS NOT NULL", sql);
        Assert.Contains("ORDER BY H.\"ReceivedAt\" DESC, H.\"RawID\" DESC, V.\"RawDtlID\" DESC", sql);
        Assert.Contains("H.\"RawID\" <= watermark.val", sql);
        Assert.Contains("MAX(\"ReceivedAt\")", sql);
        Assert.Contains("- INTERVAL '30 days'", sql);
        Assert.Contains("SELECT DISTINCT RD.\"SensorParameterID\"", sql);
        Assert.Contains("FROM \"TrnLoggerRawDtl\" RD", sql);
        Assert.Contains("S.\"Aktif\" = TRUE", sql);

        // Bucket dan pemfilteran tanggal harus eksplisit WIB, bukan zona koneksi server.
        Assert.Contains("AT TIME ZONE 'Asia/Jakarta'", sql);
        Assert.DoesNotContain("date_trunc('day', H.\"TanggalSensor\")", sql);

        // Urutan akhir harus memakai kolom Bucket (8), bukan satuan (7), supaya satu
        // pengamatan tidak terpecah menjadi beberapa baris.
        Assert.Contains("""ORDER BY 1, 8 DESC, 4""", sql);
        Assert.Contains("""ORDER BY 1, 8 ASC, 4""", IotHistoryPivot.Sql(true));
    }

    [Fact]
    public void CalibrationViewIsLockedToLoggerAndWindowSoTheJoinStaysIndexable()
    {
        var sql = IotHistoryPivot.Sql(false);
        var ranked = sql[sql.IndexOf("Ranked AS", StringComparison.Ordinal)..];

        // Tanpa gembok ini perencana memecah view dan mengubah V."RawID" = H."RawID"
        // menjadi join filter atas 891 juta pasangan baris (permintaan harian 50 detik).
        Assert.Contains("FROM \"vw_WadLoggerKalibrasi\"", ranked);
        Assert.Contains("WHERE \"LoggerID\" = @loggerId AND \"TanggalSensor\" >= @from AND \"TanggalSensor\" < @to", ranked);
    }

    [Fact]
    public void WindowParametersAreBoundAsUtcInstantsOfWibWallClock()
    {
        // Jam dinding WIB 00:00 harus menjadi instan 17:00 UTC sehari sebelumnya,
        // berapa pun zona waktu koneksi server.
        var instant = IotHistoryPivot.ToWibInstant(new DateTime(2026, 12, 16));

        Assert.Equal(DateTimeKind.Utc, instant.Kind);
        Assert.Equal(new DateTime(2026, 12, 15, 17, 0, 0, DateTimeKind.Utc), instant);
    }
}
