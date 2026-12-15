using System.Security.Claims;
using AuthUtility.Api.Presence;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using AuthUtility.Infrastructure.Security;
using Microsoft.AspNetCore.Http.Features;
using Microsoft.AspNetCore.SignalR;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using AuthUtility.Application.Interfaces;

namespace AuthUtility.Tests;

public class PresenceAccessTests
{
    [Theory]
    [InlineData(false, false, false, false)]
    [InlineData(true, false, false, false)]
    [InlineData(false, true, false, false)]
    [InlineData(true, true, false, true)]
    [InlineData(false, false, true, true)]
    public async Task OnlyPermittedViewersReceiveTheListWhileEveryoneIsTracked(bool view, bool read, bool superAdmin, bool allowed)
    {
        await using var db = new AppDbContext(new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);
        db.Groups.Add(new UtlGroup { Id = 1, Code = "TEST", IsSuperAdmin = superAdmin });
        db.Users.Add(new UtlUser { Id = 1, UserId = "user", Name = "Test User", GroupId = 1 });
        db.Menus.Add(new UtlMenu { Id = 1, Code = "ONLINE_USERS" });
        db.GroupMenus.Add(new UtlGroupMenu { GroupId = 1, MenuId = 1, CanView = view, CanRead = read });
        await db.SaveChangesAsync();
        var tracker = new AppPresenceTracker();
        using var services = new ServiceCollection().AddSingleton<IPermissionService>(new PermissionService(db)).BuildServiceProvider();
        var hub = ActivatorUtilities.CreateInstance<PresenceHub>(services, db, tracker);
        var clients = new TestClients();
        var groups = new TestGroups();
        hub.Context = new TestContext();
        hub.Clients = clients;
        hub.Groups = groups;

        await hub.OnConnectedAsync();

        Assert.Contains(1, tracker.GetOnlineUserIds());
        Assert.Equal(allowed, groups.Joined.Count > 0);
        Assert.Empty(clients.Everyone.Methods);
        Assert.Empty(clients.CallerProxy.Methods);
        Assert.Contains("OnlineUsers", clients.Viewers.Methods);

        hub.Context = new TestContext("connection-2");
        await hub.OnConnectedAsync(); // A second tab must not bypass list permissions.
        Assert.Equal(allowed, clients.CallerProxy.Methods.Contains("OnlineUsers"));

        clients.Viewers.Methods.Clear();
        await hub.OnDisconnectedAsync(null);
        Assert.Contains(1, tracker.GetOnlineUserIds());
        Assert.Empty(clients.Viewers.Methods);
        hub.Context = new TestContext();
        await hub.OnDisconnectedAsync(null);
        Assert.Empty(tracker.GetOnlineUserIds());
        Assert.Empty(clients.Everyone.Methods);
        Assert.Contains("OnlineUsers", clients.Viewers.Methods);
    }

    [Fact]
    public async Task SetupRegistersTheAccessMenuWithoutGrantsAndPreservesAdministratorChanges()
    {
        await using var db = new AppDbContext(new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);
        db.Menus.Add(new UtlMenu { Id = 10, Code = "UTILITY", MenuType = "GROUP" });
        await db.SaveChangesAsync();
        await PresenceMenuSetup.EnsureAsync(db);
        var menu = Assert.Single(await db.Menus.Where(menu => menu.Code == "ONLINE_USERS").ToListAsync());
        Assert.Equal(10, menu.ParentId);
        Assert.Equal("Status User Online", menu.Name);
        Assert.Empty(db.GroupMenus);

        menu.Active = false;
        menu.Name = "Pengguna Aktif";
        db.GroupMenus.Add(new UtlGroupMenu { GroupId = 1, MenuId = menu.Id, CanView = true, CanRead = true });
        await db.SaveChangesAsync();
        await PresenceMenuSetup.EnsureAsync(db);
        Assert.Single(await db.Menus.Where(menu => menu.Code == "ONLINE_USERS").ToListAsync());
        Assert.False(menu.Active);
        Assert.Equal("Pengguna Aktif", menu.Name);
        Assert.Single(db.GroupMenus);
    }

    private sealed class TestProxy : IClientProxy
    {
        public List<string> Methods { get; } = [];
        public Task SendCoreAsync(string method, object?[] args, CancellationToken cancellationToken = default)
        { Methods.Add(method); return Task.CompletedTask; }
    }

    private sealed class TestClients : IHubCallerClients
    {
        public TestProxy Everyone { get; } = new();
        public TestProxy CallerProxy { get; } = new();
        public TestProxy Viewers { get; } = new();
        public IClientProxy All => Everyone;
        public IClientProxy Caller => CallerProxy;
        public IClientProxy Others => Everyone;
        public IClientProxy AllExcept(IReadOnlyList<string> excludedConnectionIds) => Everyone;
        public IClientProxy Client(string connectionId) => CallerProxy;
        public IClientProxy Clients(IReadOnlyList<string> connectionIds) => Everyone;
        public IClientProxy Group(string groupName) => Viewers;
        public IClientProxy GroupExcept(string groupName, IReadOnlyList<string> excludedConnectionIds) => Viewers;
        public IClientProxy Groups(IReadOnlyList<string> groupNames) => Viewers;
        public IClientProxy OthersInGroup(string groupName) => Viewers;
        public IClientProxy User(string userId) => CallerProxy;
        public IClientProxy Users(IReadOnlyList<string> userIds) => Everyone;
    }

    private sealed class TestGroups : IGroupManager
    {
        public List<string> Joined { get; } = [];
        public Task AddToGroupAsync(string connectionId, string groupName, CancellationToken cancellationToken = default)
        { Joined.Add(groupName); return Task.CompletedTask; }
        public Task RemoveFromGroupAsync(string connectionId, string groupName, CancellationToken cancellationToken = default) => Task.CompletedTask;
    }

    private sealed class TestContext(string connectionId = "connection-1") : HubCallerContext
    {
        public override string ConnectionId => connectionId;
        public override string UserIdentifier => "1";
        public override ClaimsPrincipal User { get; } = new(new ClaimsIdentity([new Claim(ClaimTypes.NameIdentifier, "1")], "test"));
        public override IDictionary<object, object?> Items { get; } = new Dictionary<object, object?>();
        public override IFeatureCollection Features { get; } = new FeatureCollection();
        public override CancellationToken ConnectionAborted => CancellationToken.None;
        public override void Abort() { }
    }
}
