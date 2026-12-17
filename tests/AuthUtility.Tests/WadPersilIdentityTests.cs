using System.Security.Claims;
using System.Text.Json;
using AuthUtility.Api.Controllers;
using AuthUtility.Api.Gis;
using AuthUtility.Api.Wad;
using AuthUtility.Application.DTOs.Security;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;

namespace AuthUtility.Tests;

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

    private static WadOperationsController Controller(AppDbContext db) =>
        new(db, null!, new AllowAllPermissions(), new ConfigurationBuilder().Build(), null!,
            NullLogger<WadOperationsController>.Instance)
        {
            ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext
                {
                    User = new ClaimsPrincipal(new ClaimsIdentity(
                        new[] { new Claim(ClaimTypes.NameIdentifier, "17") }, "test")),
                },
            },
        };

    private static WadSiponInput Sipon(string? persil, long? masterId = null) => new(
        persil, null, null, DateOnly.FromDateTime(DateTime.UtcNow), "B",
        null, null, null, null, Array.Empty<string>(), null, masterId);

    private static WadLahanInput Lahan(string? persil, long? masterId = null) => new(
        persil, null, null, DateOnly.FromDateTime(DateTime.UtcNow), "LP",
        null, null, null, null, null, masterId);

    private static string Message(IActionResult result)
    {
        var bad = Assert.IsType<BadRequestObjectResult>(result);
        return JsonSerializer.Serialize(bad.Value);
    }

    [Fact]
    public async Task Sipon_AmbiguousCodeWithoutId_IsRejectedWithoutPickingSource()
    {
        await using var db = Database();
        db.PersilMasters.AddRange(
            Master(1, "GHS_KELAPA", "08-02"),
            Master(2, "GHS_NANAS", "08-02", "NANAS"));
        await db.SaveChangesAsync();

        var message = Message(await Controller(db).CreateSipon(Sipon("08-02"), default));

        Assert.Contains("lebih dari satu", message);
        Assert.Contains("GHS_KELAPA", message);
        Assert.Contains("GHS_NANAS", message);
        Assert.Empty(db.WadSiponInspections);
    }

    [Fact]
    public async Task Sipon_ExplicitId_StoresCanonicalCodeAndReference()
    {
        await using var db = Database();
        db.PersilMasters.AddRange(
            Master(1, "GHS_KELAPA", "08-02"),
            Master(2, "GHS_NANAS", "08-02", "NANAS"));
        await db.SaveChangesAsync();

        var result = Assert.IsType<OkObjectResult>(
            await Controller(db).CreateSipon(Sipon(null, masterId: 2), default));
        var dto = Assert.IsType<WadSiponRecordDto>(result.Value);

        Assert.Equal("08-02", dto.Persil);
        Assert.Equal(2, dto.PersilMasterId);
        var row = Assert.Single(db.WadSiponInspections);
        Assert.Equal(2, row.PersilMasterId);
    }

    [Fact]
    public async Task Sipon_TextMismatchWithId_IsRejected()
    {
        await using var db = Database();
        db.PersilMasters.Add(Master(1, "GHS_KELAPA", "P01"));
        await db.SaveChangesAsync();

        var message = Message(await Controller(db).CreateSipon(Sipon("P02", masterId: 1), default));
        Assert.Contains("tidak cocok", message);
        Assert.Empty(db.WadSiponInspections);
    }

    [Fact]
    public async Task Sipon_UnknownOrInactiveId_IsRejected()
    {
        await using var db = Database();
        db.PersilMasters.Add(Master(1, "GHS_KELAPA", "P01", aktif: false));
        await db.SaveChangesAsync();

        var controller = Controller(db);
        Assert.Contains("tidak ditemukan", Message(await controller.CreateSipon(Sipon(null, masterId: 99), default)));
        Assert.Contains("tidak ditemukan", Message(await controller.CreateSipon(Sipon(null, masterId: 1), default)));
        Assert.Empty(db.WadSiponInspections);
    }

    [Fact]
    public async Task Sipon_LegacyUniqueCode_StillWorksAndResolvesReference()
    {
        await using var db = Database();
        db.PersilMasters.Add(Master(7, "MYPAD_KELAPA", "P01"));
        await db.SaveChangesAsync();

        var result = Assert.IsType<OkObjectResult>(await Controller(db).CreateSipon(Sipon("p01"), default));
        var dto = Assert.IsType<WadSiponRecordDto>(result.Value);
        Assert.Equal("p01", dto.Persil);
        Assert.Equal(7, dto.PersilMasterId);
    }

    [Fact]
    public async Task Sipon_EmptyMaster_KeepsLegacyBehaviourWithoutReference()
    {
        await using var db = Database();

        var result = Assert.IsType<OkObjectResult>(await Controller(db).CreateSipon(Sipon("BEBAS-1"), default));
        var dto = Assert.IsType<WadSiponRecordDto>(result.Value);
        Assert.Equal("BEBAS-1", dto.Persil);
        Assert.Null(dto.PersilMasterId);
    }

    [Fact]
    public async Task Sipon_UnknownCode_IsRejected()
    {
        await using var db = Database();
        db.PersilMasters.Add(Master(1, "GHS_KELAPA", "P01"));
        await db.SaveChangesAsync();

        Assert.Contains("tidak ada di master", Message(await Controller(db).CreateSipon(Sipon("X-99"), default)));
    }

    [Fact]
    public async Task Lahan_ExplicitId_StoresReference_AndOldRowsStayReadable()
    {
        await using var db = Database();
        db.PersilMasters.Add(Master(3, "RSTM_KELAPA", "K-1"));
        db.WadFloodedLandObservations.Add(new WadFloodedLandObservation
        {
            Id = 50, Persil = "LAMA-TANPA-ID", Kondisi = "LP",
            Tanggal = DateOnly.FromDateTime(DateTime.UtcNow), CreatedBy = "lama",
        });
        await db.SaveChangesAsync();

        var controller = Controller(db);
        var created = Assert.IsType<OkObjectResult>(await controller.CreateLahanTergenang(Lahan("K-1", masterId: 3), default));
        var dto = Assert.IsType<WadLahanRecordDto>(created.Value);
        Assert.Equal(3, dto.PersilMasterId);

        var list = Assert.IsType<OkObjectResult>(await controller.GetLahanTergenang(default));
        var response = Assert.IsType<WadLahanResponse>(list.Value);
        Assert.Contains(response.Items, x => x.Persil == "LAMA-TANPA-ID" && x.PersilMasterId == null);
    }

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
