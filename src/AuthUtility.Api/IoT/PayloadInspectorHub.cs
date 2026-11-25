using AuthUtility.Application.Interfaces;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.SignalR;
using Microsoft.Extensions.Options;

namespace AuthUtility.Api.IoT;

// Realtime inspector (endpoint /hubs/payload-inspector). Hanya user yang
// berhak membuka Manajemen Perangkat & OTA. Hub tidak menyimpan payload.
[Authorize]
public sealed class PayloadInspectorHub(
    IPermissionService permissions,
    IOptions<PayloadInspectorOptions> options,
    PayloadInspectorBroadcaster broadcaster) : Hub
{
    public override async Task OnConnectedAsync()
    {
        if (!options.Value.IsActive)
        {
            Context.Abort();
            return;
        }

        if (!await CanReadAsync())
        {
            Context.Abort();
            return;
        }

        broadcaster.Connect(Context.ConnectionId);
        await Clients.Caller.SendAsync("InspectorStatus", new
        {
            enabled = true,
            subscribers = broadcaster.SubscriberCount
        });

        await base.OnConnectedAsync();
    }

    public override async Task OnDisconnectedAsync(Exception? exception)
    {
        broadcaster.Disconnect(Context.ConnectionId);
        await base.OnDisconnectedAsync(exception);
    }

    private async Task<bool> CanReadAsync()
    {
        var user = Context.User;

        if (user is null)
            return false;

        if (await permissions.IsSuperAdminAsync(user))
            return true;

        return await permissions.HasPermissionAsync(user, "WAD_ECS_DEVICE_MANAGEMENT", MenuPermission.Read)
            || await permissions.HasPermissionAsync(user, "WAD_ECS_PERANGKAT", MenuPermission.Read)
            || await permissions.HasPermissionAsync(user, "WAD_ECS_STASIUN", MenuPermission.Read);
    }
}
