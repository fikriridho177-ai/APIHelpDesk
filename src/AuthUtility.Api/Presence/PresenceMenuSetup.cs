using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Presence;

public static class PresenceMenuSetup
{
    public const string MenuCode = "ONLINE_USERS";

    public static async Task EnsureAsync(AppDbContext db)
    {
        await using var transaction = db.Database.IsRelational() ? await db.Database.BeginTransactionAsync() : null;
        if (db.Database.ProviderName == "Npgsql.EntityFrameworkCore.PostgreSQL")
            await db.Database.ExecuteSqlRawAsync("SELECT pg_advisory_xact_lock(20261205, 1)");

        if (!await db.Menus.AnyAsync(menu => menu.Code == MenuCode))
        {
            var root = await db.Menus.FirstOrDefaultAsync(menu => menu.Active &&
                (menu.Code == "UTILITY" || menu.Code == "UTIL" || menu.Code == "UTL"));
            db.Menus.Add(new UtlMenu
            {
                Code = MenuCode,
                Name = "Status User Online",
                Description = "Melihat jumlah dan daftar pengguna yang sedang online di navbar (View dan Read).",
                ParentId = root?.Id,
                MenuType = "MENU",
                Icon = "users",
                SortOrder = 90,
                Active = true,
                CreatedBy = "presence-menu-setup",
            });
            // No group grants: administrators explicitly choose who can view this list.
            await db.SaveChangesAsync();
        }
        if (transaction != null) await transaction.CommitAsync();
    }
}
