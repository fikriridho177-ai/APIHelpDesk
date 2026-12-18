using System.Security.Claims;
using System.Text.Json;
using AuthUtility.Api.Controllers;
using AuthUtility.Api.Gis;
using AuthUtility.Application.DTOs.Security;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Tests;

// Identitas persil di sisi master GIS. Uji alur tulis WAD (sipon & lahan tergenang)
// ikut dihapus 2026-12-16 bersama endpointnya; aturan resolusi kode→master tetap
// dijaga lewat perilaku sinkronisasi dan pencarian persil di bawah ini.
public class WadPersilIdentityTests
{
    private static AppDbContext Database() => new(new DbContextOptionsBuilder<AppDbContext>()
        .UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);

    private static PersilMaster Master(
        long id, string sumber, string kode, string komoditas = "KELAPA",
        string? nama = null, bool aktif = true) => new()
    {
        Id = id, Sumber = sumber, KodePersil = kode, Komoditas = komoditas,
        NamaPersil = nama, Aktif = aktif, SyncedAt = DateTime.UtcNow, CreatedAt = DateTime.UtcNow,
    };

    [Fact]
    public async Task PersilSearch_ShowsEveryCandidateForAmbiguousCode()
    {
        await using var db = Database();
        db.PersilMasters.AddRange(
            Master(1, "GHS_KELAPA", "08-02"),
            Master(2, "GHS_NANAS", "08-02", "NANAS"),
            Master(3, "MYPAD_KELAPA", "09-01"));
        await db.SaveChangesAsync();

        var controller = new GisPersilController(
            db, new PersilMasterSyncService(db, new FakeSourceReader()), new AllowAllPermissions());
        var result = Assert.IsType<OkObjectResult>(
            await controller.List("08-02", null, null, null, true, 50, default));

        using var doc = JsonDocument.Parse(JsonSerializer.Serialize(result.Value));
        var items = doc.RootElement.GetProperty("items").EnumerateArray().ToList();
        Assert.Equal(2, items.Count);
        Assert.Equal(new[] { "GHS_KELAPA", "GHS_NANAS" },
            items.Select(x => x.GetProperty("Sumber").GetString()).OrderBy(x => x).ToArray());
        Assert.All(items, x => Assert.Equal("08-02", x.GetProperty("KodePersil").GetString()));
    }

    [Fact]
    public async Task PersilMap_ResponseSerializesActiveGeometryAndAttributes()
    {
        await using var db = Database();
        using var source = JsonDocument.Parse("""
            {"type":"Feature","geometry":{"type":"Polygon","coordinates":[[[103,0],[104,0],[104,1],[103,0]]]},"properties":{"Wilayah":"W3"}}
            """);
        db.MstPersilGeoms.AddRange(
            new MstPersilGeom { Id = 1, Sumber = "RSUP", KodePersil = "A.03-05", KodeWilayah = "W4", Aktif = true, GeoJson = source.RootElement.Clone() },
            new MstPersilGeom { Id = 2, Sumber = "RSUP", KodePersil = "B.01-01", Aktif = true });
        await db.SaveChangesAsync();
        var controller = new GisPersilController(db, new PersilMasterSyncService(db, new FakeSourceReader()), new AllowAllPermissions());

        var result = Assert.IsType<OkObjectResult>(await controller.ListPersilGeom("RSUP", null));
        using var response = JsonDocument.Parse(JsonSerializer.Serialize(result.Value));
        var features = response.RootElement.GetProperty("features");
        Assert.Equal(2, features.GetArrayLength());
        Assert.Equal("Polygon", features[0].GetProperty("geometry").GetProperty("type").GetString());
        Assert.Equal("W4", features[0].GetProperty("properties").GetProperty("Wilayah").GetString());
        Assert.Equal(JsonValueKind.Null, features[1].GetProperty("geometry").ValueKind);
    }

    [Fact]
    public async Task Sync_RepeatedRuns_KeepMasterIds_AndDeactivateInsteadOfDelete()
    {
        await using var db = Database();
        var reader = new FakeSourceReader();
        reader.Data["MYPAD_KELAPA"] = new List<PersilMasterRaw> { Raw("A"), Raw("B") };
        var sync = new PersilMasterSyncService(db, reader);

        await sync.SyncAsync("MYPAD_KELAPA");
        var first = await db.PersilMasters.OrderBy(x => x.KodePersil).ToListAsync();
        Assert.Equal(2, first.Count);
        var idA = first[0].Id;
        var idB = first[1].Id;

        reader.Data["MYPAD_KELAPA"] = new List<PersilMasterRaw> { Raw("A"), Raw("B", "Nama baru") };
        await sync.SyncAsync("MYPAD_KELAPA");
        var second = await db.PersilMasters.OrderBy(x => x.KodePersil).ToListAsync();
        Assert.Equal(new[] { idA, idB }, second.Select(x => x.Id).ToArray());
        Assert.Equal("Nama baru", second[1].NamaPersil);

        reader.Data["MYPAD_KELAPA"] = new List<PersilMasterRaw> { Raw("A") };
        await sync.SyncAsync("MYPAD_KELAPA");
        var third = await db.PersilMasters.OrderBy(x => x.KodePersil).ToListAsync();
        Assert.Equal(2, third.Count);
        Assert.Equal(idB, third[1].Id);
        Assert.False(third[1].Aktif);

        reader.Data["MYPAD_KELAPA"] = new List<PersilMasterRaw> { Raw("A"), Raw("B") };
        await sync.SyncAsync("MYPAD_KELAPA");
        var fourth = await db.PersilMasters.OrderBy(x => x.KodePersil).ToListAsync();
        Assert.Equal(new[] { idA, idB }, fourth.Select(x => x.Id).ToArray());
        Assert.True(fourth[1].Aktif);
    }

    [Fact]
    public async Task Sync_DuplicateRowsInOneSource_ProduceSingleMasterRow()
    {
        await using var db = Database();
        var reader = new FakeSourceReader();
        reader.Data["MYPAD_KELAPA"] = new List<PersilMasterRaw>
        {
            Raw("A", lat: 0.3m, lng: 103.4m),
            Raw("A", "Duplikat"),
        };

        await new PersilMasterSyncService(db, reader).SyncAsync("MYPAD_KELAPA");

        var row = Assert.Single(db.PersilMasters);
        Assert.Equal("A", row.KodePersil);
        Assert.Equal(0.3m, row.Latitude);
    }

    private static PersilMasterRaw Raw(
        string kode, string? nama = null, decimal? lat = null, decimal? lng = null) => new(
        "MYPAD_KELAPA", kode, null, nama, "KELAPA", "W01", null, null, null,
        1m, 10, 100, null, null, null, null, lat, lng, null, true);

    private sealed class FakeSourceReader : IPersilMasterSourceReader
    {
        public Dictionary<string, List<PersilMasterRaw>> Data { get; } = new();
        public IReadOnlyList<string> SumberKeys => new[] { "MYPAD_KELAPA" };

        public Task<IReadOnlyList<PersilMasterRaw>> ReadAsync(string sumber, CancellationToken ct = default) =>
            Task.FromResult<IReadOnlyList<PersilMasterRaw>>(
                Data.TryGetValue(sumber, out var rows) ? rows : new List<PersilMasterRaw>());

        public Task<IReadOnlyList<TmatPointRaw>> ReadTmatAsync(CancellationToken ct = default) =>
            Task.FromResult<IReadOnlyList<TmatPointRaw>>(Array.Empty<TmatPointRaw>());
    }

    private sealed class AllowAllPermissions : IPermissionService
    {
        public Task<bool> IsSuperAdminAsync(ClaimsPrincipal principal) => Task.FromResult(true);
        public Task<bool> HasPermissionAsync(ClaimsPrincipal principal, string menuCode, MenuPermission permission) => Task.FromResult(true);
        public Task<CurrentMenuPermissionDto?> GetPermissionsAsync(ClaimsPrincipal principal, string menuCode) => Task.FromResult<CurrentMenuPermissionDto?>(null);
    }
}
