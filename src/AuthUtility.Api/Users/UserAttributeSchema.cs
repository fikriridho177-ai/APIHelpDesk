using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Users;

// Kolom atribut karyawan PKBPayroll (snapshot) pada UtlUser.
// Dijalankan saat startup supaya app tetap boot walau migrasi manual belum dijalankan.
// Idempotent dan hanya untuk provider Npgsql (helpdesk PostgreSQL).
public static class UserAttributeSchema
{
    public static async Task EnsureAsync(AppDbContext db)
    {
        if (db.Database.ProviderName != "Npgsql.EntityFrameworkCore.PostgreSQL") return;

        await db.Database.ExecuteSqlRawAsync(
            "ALTER TABLE \"UtlUser\" ADD COLUMN IF NOT EXISTS \"JabatanName\" varchar(150)");
        await db.Database.ExecuteSqlRawAsync(
            "ALTER TABLE \"UtlUser\" ADD COLUMN IF NOT EXISTS \"Bagian\" varchar(150)");
        await db.Database.ExecuteSqlRawAsync(
            "ALTER TABLE \"UtlUser\" ADD COLUMN IF NOT EXISTS \"Departemen\" varchar(150)");
    }
}
