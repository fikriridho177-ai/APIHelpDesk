using System.Security.Claims;
using AuthUtility.Infrastructure.Data;
using AuthUtility.Application.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Presence;

public record OnlineUserDto(int Id, string UserId, string Name, string? Group);

// Koneksi realtime daftar user online (endpoint: /hubs/presence).
// Dibuka frontend untuk semua user yang login, di semua halaman.
//
// Event yang dikirim ke client:
//   OnlineUsers(users) - daftar lengkap user online; dikirim ke koneksi yang baru terhubung,
//                        hanya kepada client dengan hak View dan Read ONLINE_USERS.
[Authorize]
public class PresenceHub(AppDbContext db, AppPresenceTracker presence, IPermissionService permissions) : Hub
{
    private const string ViewersGroup = "online-users-viewers";
    private int CurrentUserId => int.Parse(Context.User!.FindFirstValue(ClaimTypes.NameIdentifier)!);

    public override async Task OnConnectedAsync()
    {
        var permission = await permissions.GetPermissionsAsync(Context.User!, PresenceMenuSetup.MenuCode);
        var canView = permission is { CanView: true, CanRead: true };
        if (canView)
            await Groups.AddToGroupAsync(Context.ConnectionId, ViewersGroup);

        var changed = presence.Connect(CurrentUserId, Context.ConnectionId);

        if (changed)
            await Clients.Group(ViewersGroup).SendAsync("OnlineUsers", await GetOnlineUsers());
        else if (canView)
            await Clients.Caller.SendAsync("OnlineUsers", await GetOnlineUsers()); // tab kedua: daftar tidak berubah

        await base.OnConnectedAsync();
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        if (presence.Disconnect(CurrentUserId, Context.ConnectionId))
            await Clients.Group(ViewersGroup).SendAsync("OnlineUsers", await GetOnlineUsers());

        await base.OnDisconnectedAsync(exception);
    }

    private async Task<List<OnlineUserDto>> GetOnlineUsers()
    {
        var ids = presence.GetOnlineUserIds();

        return await db.Users
            .Where(x => ids.Contains(x.Id))
            .OrderBy(x => x.Name)
            .Select(x => new OnlineUserDto(x.Id, x.UserId, x.Name, x.Group != null ? x.Group.Name : null))
            .ToListAsync();
    }
}
