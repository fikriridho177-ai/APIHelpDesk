using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Infrastructure.Data;

// Database MyKTTATest (PostgreSQL) - data sensor ECS Monitoring (akses WAD).
// Dibaca untuk monitoring; ditulis hanya oleh ingest logger legacy
// (endpoint SaveData dan jembatan MQTT) ke tabel TrnLoggerRaw*.
public class MyKTTATestDbContext : DbContext
{
    public MyKTTATestDbContext(
        DbContextOptions<MyKTTATestDbContext> options
    ) : base(options)
    {
    }
}
