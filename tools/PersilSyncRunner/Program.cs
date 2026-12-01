// Runner dev: menjalankan PersilMasterSyncService sekali jalan (satu arah, idempotent).
// SQL Server HANYA dibaca (SELECT); seluruh tulis hanya ke PostgreSQL helpdeskasd.
// Pemakaian (dari folder repo APIHelpDesk):
//   dotnet run --project tools/PersilSyncRunner -- [SUMBER|all] [--skip-tmat]
using AuthUtility.Api.Gis;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;

var basePath = Path.GetFullPath(Path.Combine(AppContext.BaseDirectory, "..", "..", "..", "..", "..", "src", "AuthUtility.Api"));
var configuration = new ConfigurationBuilder()
    .SetBasePath(basePath)
    .AddJsonFile("appsettings.json", optional: false)
    .AddEnvironmentVariables()
    .Build();

var dbOptions = new DbContextOptionsBuilder<AppDbContext>()
    .UseNpgsql(configuration.GetConnectionString("DefaultConnection"))
    .Options;
using var db = new AppDbContext(dbOptions);

var sync = new PersilMasterSyncService(db, new SqlPersilMasterSourceReader(configuration));

var sumber = args.FirstOrDefault(a => !a.StartsWith("--") && !string.Equals(a, "all", StringComparison.OrdinalIgnoreCase));
var skipTmat = args.Contains("--skip-tmat");

Console.WriteLine($"DB target : {configuration.GetConnectionString("DefaultConnection")?.Split(';').First(p => p.StartsWith("Database", StringComparison.OrdinalIgnoreCase))}");
Console.WriteLine($"Sumber    : {sumber ?? "ALL (6 sumber)"}  |  TMAT: {(skipTmat ? "skip" : "ya")}");

var results = await sync.SyncAsync(sumber);
Console.WriteLine();
Console.WriteLine("=== Master persil (MstPersil) ===");
Console.WriteLine($"{"Sumber",-14}{"Dibaca",8}{"KodeUnik",10}{"Baru",7}{"Ubah",7}{"Nonaktif",10}{"TanpaKoord",12}");
foreach (var r in results)
    Console.WriteLine($"{r.Sumber,-14}{r.Dibaca,8}{r.KodeUnik,10}{r.Baru,7}{r.Diperbarui,7}{r.Dinonaktifkan,10}{r.TanpaKoordinat,12}");

if (!skipTmat)
{
    var tmat = await sync.SyncTmatAsync();
    Console.WriteLine();
    Console.WriteLine("=== Titik TMAT (MstWadObject Module='TMAT') ===");
    Console.WriteLine($"Dibaca={tmat.Dibaca} Baru={tmat.Baru} Ubah={tmat.Diperbarui} Nonaktif={tmat.Dinonaktifkan} TanpaKoordinat={tmat.TanpaKoordinat}");
}
Console.WriteLine("OK");
