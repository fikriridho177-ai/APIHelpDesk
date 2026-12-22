using System.Globalization;
using AuthUtility.Api.Configuration;
using Microsoft.Data.SqlClient;

namespace AuthUtility.Api.Sensus;

public partial class PersilReader
{
    private static readonly string[] IdColumns = ["PersilID", "IDPersil", "Id"];
    private static readonly string[] CodeColumns = ["KodePersil", "Persil", "PersilKode", "NamaPersil", "NoPersil", "Kode"];
    private static readonly string[] SubparcelColumns = ["KodeSubPersil", "SubPersil", "SubPersilKode", "NamaSubPersil"];
    private static readonly string[] RegionColumns = ["KodeWilayah", "Wilayah", "WilayahKode"];
    private static readonly string[] DivisionColumns = ["KodeAfdeling", "Afdeling", "AfdelingKode", "Divisi", "Div"];

    public static readonly IReadOnlyDictionary<string, Source> CompanySources =
        new[] { (Company: "RSUP", Database: "MyPAD"), (Company: "GHS", Database: "MyPADGHS"), (Company: "RSTM", Database: "MyPADRSTM") }
            .SelectMany(company => new[]
            {
                CompanySource(company.Company, company.Database, "KELAPA", "tblMstPersilKelapa"),
                CompanySource(company.Company, company.Database, "NANAS", "vwNNSTrnInventarisNenasAll")
            })
            .ToDictionary(source => source.Key, StringComparer.OrdinalIgnoreCase);

    private static Source CompanySource(string company, string database, string commodity, string view) =>
        new($"{company}_{commodity}", $"{company} · {commodity}", database, view, "", true, commodity, database + "Connection");

    public static Source QcSource(string company, string commodity)
    {
        company = company.Trim().ToUpperInvariant();
        commodity = commodity.Trim().ToUpperInvariant();
        if (company is not ("RSUP" or "GHS" or "RSTM"))
            throw new ArgumentException("Company QC harus RSUP, GHS, atau RSTM.", nameof(company));
        if (commodity is not ("KELAPA" or "NANAS"))
            throw new ArgumentException("Komoditas QC harus NANAS atau KELAPA.", nameof(commodity));
        return CompanySources[$"{company}_{commodity}"];
    }

    public record QcPersil(string PersilId, string PersilKode, string? Wilayah, string? Afdeling, string? Subpersil)
    {
        public string? BulanTanam { get; init; }
    }

    public Task<List<QcPersil>> ListQcAsync(Source source) =>
        QueryCompanyPersilsAsync(source, MapQcPersil);

    private Task<List<Persil>> ListCompanyPersilsAsync(Source source, string? wilayah, string? search, bool withDetail) =>
        QueryCompanyPersilsAsync(source, row => MapCompanyPersil(source, row, withDetail), wilayah, search);

    internal Task<List<Persil>> ListCompanyPersilsForSyncAsync(Source source) =>
        QueryCompanyPersilsAsync(source, row => MapCompanyPersil(source, row, withDetail: true), limit: null);

    private async Task<Persil?> FindCompanyPersilAsync(Source source, string id, bool withDetail) =>
        (await QueryCompanyPersilsAsync(source, row => MapCompanyPersil(source, row, withDetail), id: id, limit: 1)).FirstOrDefault();

    private async Task<List<string>> CompanyWilayahAsync(Source source)
    {
        await using var connection = OpenCompanyConnection(source);
        await connection.OpenAsync();
        var columns = await ReadViewSchemaAsync(connection, source);
        var region = ColumnText(columns, RegionColumns);
        if (region == "NULL") return [];

        await using var command = connection.CreateCommand();
        command.CommandText = $"SELECT DISTINCT {region} AS Wilayah FROM [dbo].[{source.Table}] WHERE {ActiveFilter(source, columns)}{region} IS NOT NULL ORDER BY Wilayah";
        await using var reader = await command.ExecuteReaderAsync();
        var regions = new List<string>();
        while (await reader.ReadAsync()) regions.Add(reader.GetString(0));
        return regions;
    }

    private async Task<List<T>> QueryCompanyPersilsAsync<T>(Source source, Func<Dictionary<string, object?>, T> map,
        string? region = null, string? search = null, string? id = null, int? limit = MaxRows + 1,
        bool rnaKelapaMaster = false, bool activeOnly = false)
    {
        await using var connection = OpenCompanyConnection(source);
        await connection.OpenAsync();
        var columns = await ReadViewSchemaAsync(connection, source);
        var code = ColumnText(columns, CodeColumns);
        var subparcel = ColumnText(columns, SubparcelColumns);
        if (code == "NULL" && subparcel == "NULL")
            throw new InvalidOperationException("View persil tidak menyediakan kolom kode persil.");

        var parcel = rnaKelapaMaster ? ColumnText(columns, ["KodePersil"]) : FirstText(code, subparcel);
        if (parcel == "NULL") throw new InvalidOperationException("Master persil RNA tidak memiliki kolom KodePersil.");
        var wilayah = ColumnText(columns, RegionColumns);
        var afdeling = ColumnText(columns, DivisionColumns);
        var fallbackId = string.Join(" + N'|' + ", new[] { wilayah, afdeling, parcel, subparcel }
            .Select(part => $"ISNULL({part}, N'')"));
        var parcelId = FirstText(ColumnText(columns, IdColumns), fallbackId);

        await using var command = connection.CreateCommand();
        var filters = new List<string> { $"{parcel} IS NOT NULL" };
        if (!string.IsNullOrWhiteSpace(region))
        {
            filters.Add($"{wilayah} = @region");
            command.Parameters.AddWithValue("@region", region.Trim());
        }
        if (!string.IsNullOrWhiteSpace(search))
        {
            filters.Add($"({parcel} LIKE @search OR {subparcel} LIKE @search OR {parcelId} LIKE @search)");
            command.Parameters.AddWithValue("@search", $"%{search.Trim()}%");
        }
        if (id != null)
        {
            filters.Add(subparcel == "NULL"
                ? $"{parcelId} = @id"
                : $"({parcelId} = @id OR {subparcel} = @id)");
            command.Parameters.AddWithValue("@id", id.Trim());
        }

        // Some company masters do not expose an activity flag.
        var activeFilter = ActiveFilter(source, columns, activeOnly);
        var top = limit.HasValue ? $"TOP ({limit.Value}) " : "";
        command.CommandText = $"SELECT {top}* FROM [dbo].[{source.Table}] WHERE {activeFilter}{string.Join(" AND ", filters)} ORDER BY {(rnaKelapaMaster ? "[KodePersil]" : parcel)}, {parcelId}";
        await using var reader = await command.ExecuteReaderAsync();
        var rows = new List<T>();
        while (await reader.ReadAsync()) rows.Add(map(ReadAll(reader)));
        return rows;
    }

    private SqlConnection OpenCompanyConnection(Source source)
    {
        var name = source.ConnectionName;
        var connectionString = configuration == null || name == null ? null : SqlServerConnectionString.Get(configuration, name);
        if (string.IsNullOrWhiteSpace(connectionString))
            throw new InvalidOperationException($"Koneksi database persil {name} belum tersedia.");
        return new SqlConnection(connectionString);
    }

    private static async Task<HashSet<string>> ReadViewSchemaAsync(SqlConnection connection, Source source)
    {
        await using var command = connection.CreateCommand();
        command.CommandText = $"SELECT TOP (0) * FROM [dbo].[{source.Table}]";
        await using var reader = await command.ExecuteReaderAsync();
        return Enumerable.Range(0, reader.FieldCount).Select(reader.GetName).ToHashSet(StringComparer.OrdinalIgnoreCase);
    }

    private static string ActiveFilter(Source source, HashSet<string> columns, bool activeOnly = false) =>
        (activeOnly || source.Komoditas == "KELAPA") && columns.Contains("NotActive") ? "[NotActive] = 0 AND " : "";

    private static string FirstText(params string[] candidates)
    {
        var existing = candidates.Where(column => column != "NULL").ToArray();
        return existing.Length switch
        {
            0 => "NULL",
            1 => existing[0],
            _ => $"COALESCE({string.Join(", ", existing)})"
        };
    }

    private static string ColumnText(HashSet<string> columns, string[] aliases) =>
        FirstText(aliases.Select(alias => columns.TryGetValue(alias, out var actual)
            ? $"NULLIF(LTRIM(RTRIM(CONVERT(nvarchar(400), [{actual}]))), N'')" : "NULL").ToArray());

    private static Persil MapCompanyPersil(Source source, Dictionary<string, object?> row, bool withDetail)
    {
        var parcel = MapQcPersil(row);
        var kode = source.Komoditas == "KELAPA"
            ? Text(row.GetValueOrDefault("Persil"))
            : Text(row.GetValueOrDefault("KodePersil")) ?? parcel.PersilKode;
        return new Persil(source.Key, kode, parcel.Afdeling, parcel.Wilayah,
            Number(row.GetValueOrDefault("Latitude") ?? DBNull.Value),
            Number(row.GetValueOrDefault("Longitude") ?? DBNull.Value),
            parcel.PersilId, kode, withDetail ? row : null, KodeSubPersil: parcel.Subpersil);
    }

    public static QcPersil MapQcPersil(IReadOnlyDictionary<string, object?> values)
    {
        var row = new Dictionary<string, object?>(values, StringComparer.OrdinalIgnoreCase);
        string? Get(string[] columns) => columns
            .Select(column => row.TryGetValue(column, out var value) && value != null && value != DBNull.Value
                ? Convert.ToString(value, CultureInfo.InvariantCulture)?.Trim() : null)
            .FirstOrDefault(value => !string.IsNullOrWhiteSpace(value));

        var subpersil = Get(SubparcelColumns);
        var persil = Get(CodeColumns) ?? subpersil;
        if (string.IsNullOrEmpty(persil))
            throw new InvalidOperationException("View persil tidak menyediakan kolom kode persil.");

        var wilayah = Get(RegionColumns);
        var afdeling = Get(DivisionColumns);
        var id = Get(IdColumns) ?? string.Join("|", wilayah, afdeling, persil, subpersil);
        var planting = SensusBusinessContext.FromPersil(row).BulanTanam;
        return new(id, persil, wilayah, afdeling, subpersil)
        {
            BulanTanam = planting is { Length: >= 7 } &&
                DateOnly.TryParseExact(planting[..7] + "-01", "yyyy-MM-dd", CultureInfo.InvariantCulture, DateTimeStyles.None, out _)
                ? planting[..7] : null
        };
    }
}
