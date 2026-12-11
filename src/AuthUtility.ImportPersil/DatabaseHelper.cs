using Npgsql;

namespace AuthUtility.ImportPersil;

public class DatabaseHelper
{
    private readonly string _connectionString;

    public DatabaseHelper(string connectionString)
    {
        _connectionString = connectionString;
    }

    public static async Task<int> RunAsync(string[] args)
    {
        var noPostgis = args.Contains("--no-postgis");
        var connStr = args.FirstOrDefault(a => a.StartsWith("Host=") || a.StartsWith("Server="))
            ?? Environment.GetEnvironmentVariable("HELPDESK_DB");

        if (string.IsNullOrWhiteSpace(connStr))
        {
            Console.Error.WriteLine("Set HELPDESK_DB before running the import.");
            return 1;
        }

        var sqlFiles = args.Where(a => a.EndsWith(".sql", StringComparison.OrdinalIgnoreCase)).ToArray();

        Console.WriteLine($"Menghubungkan ke database...");
        var helper = new DatabaseHelper(connStr);

        try
        {
            await helper.TestConnectionAsync();

            var postgisAvailable = await helper.CheckPostGisAsync();
            Console.WriteLine($"PostGIS: {(postgisAvailable ? "tersedia" : "tidak tersedia")}");
            Console.WriteLine($"Mode: {(noPostgis ? "no-PostGIS (jsonb only)" : "PostGIS")}");

            if (!noPostgis && !postgisAvailable)
            {
                Console.WriteLine();
                Console.WriteLine("PostGIS tidak tersedia. Gunakan --no-postgis untuk mode tanpa PostGIS.");
                return 1;
            }

            // Jalankan migration
            Console.WriteLine();
            var migrationFile = noPostgis
                ? "2026-12-08-persil-geom-master-no-postgis.sql"
                : "2026-12-08-persil-geom-master.sql";
            var migrationPath = Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "..", "sql", migrationFile);
            Console.WriteLine($"Menjalankan migration: {migrationFile}...");
            var migrationSql = await File.ReadAllTextAsync(migrationPath);
            await helper.ExecuteSqlFileAsync(migrationSql);
            Console.WriteLine("Migration berhasil.");

            // Import data jika ada file SQL
            if (sqlFiles.Length > 0)
            {
                foreach (var sqlFile in sqlFiles)
                {
                    if (File.Exists(sqlFile))
                    {
                        Console.WriteLine();
                        Console.WriteLine($"Mengimport {Path.GetFileName(sqlFile)}...");
                        var importSql = await File.ReadAllTextAsync(sqlFile);
                        await helper.ExecuteSqlFileAsync(importSql);
                        Console.WriteLine($"Import {Path.GetFileName(sqlFile)} berhasil");
                    }
                    else
                    {
                        Console.Error.WriteLine($"File tidak ditemukan: {sqlFile}");
                    }
                }
            }

            // Verifikasi
            Console.WriteLine();
            await helper.VerifyImportAsync();

            return 0;
        }
        catch (Exception ex)
        {
            Console.Error.WriteLine($"Error: {ex.Message}");
            if (ex.InnerException != null)
                Console.Error.WriteLine($"  Inner: {ex.InnerException.Message}");
            return 1;
        }
    }

    public async Task TestConnectionAsync()
    {
        using var conn = new NpgsqlConnection(_connectionString);
        await conn.OpenAsync();
        Console.WriteLine($"Koneksi berhasil ke {conn.Database}");
    }

    public async Task<bool> CheckPostGisAsync()
    {
        using var conn = new NpgsqlConnection(_connectionString);
        await conn.OpenAsync();
        using var cmd = new NpgsqlCommand(
            "SELECT extversion FROM pg_extension WHERE extname = 'postgis'", conn);
        var version = await cmd.ExecuteScalarAsync();
        return version != null;
    }

    public async Task ExecuteSqlFileAsync(string sql)
    {
        using var conn = new NpgsqlConnection(_connectionString);
        await conn.OpenAsync();
        using var cmd = new NpgsqlCommand(sql, conn);
        cmd.CommandTimeout = 300;
        await cmd.ExecuteNonQueryAsync();
    }

    public async Task VerifyImportAsync()
    {
        using var conn = new NpgsqlConnection(_connectionString);
        await conn.OpenAsync();

        Console.WriteLine("Verifikasi import...");
        using var cmd = new NpgsqlCommand(
            "SELECT \"Sumber\", COUNT(*) FROM \"MstPersilGeom\" GROUP BY \"Sumber\" ORDER BY \"Sumber\"", conn);
        using var reader = await cmd.ExecuteReaderAsync();

        var total = 0;
        while (await reader.ReadAsync())
        {
            var sumber = reader.GetString(0);
            var count = reader.GetInt32(1);
            Console.WriteLine($"  {sumber}: {count} fitur");
            total += count;
        }

        Console.WriteLine($"  Total: {total} fitur");
    }
}
