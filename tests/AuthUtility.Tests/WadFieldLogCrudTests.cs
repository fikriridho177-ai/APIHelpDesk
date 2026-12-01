using System.Security.Claims;
using System.Text.Json;
using AuthUtility.Api.Controllers;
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

public class WadFieldLogCrudTests
{
    private static AppDbContext Database() => new(new DbContextOptionsBuilder<AppDbContext>()
        .UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);

    private static PersilMaster Master(long id, string sumber, string kode) => new()
    {
        Id = id, Sumber = sumber, KodePersil = kode, Komoditas = "KELAPA",
        Aktif = true, SyncedAt = DateTime.UtcNow, CreatedAt = DateTime.UtcNow,
    };

    private static WadSiponInspection Sipon(
        long id, string persil, long? masterId, decimal? lat = null, decimal? lng = null) => new()
    {
        Id = id, Persil = persil, PersilMasterId = masterId, Lintang = lat, Bujur = lng,
        Tanggal = new DateOnly(2026, 11, 20), Kondisi = "B", Komponen = "[]",
        CreatedBy = "uji", CreatedAt = DateTime.UtcNow,
    };

    private static WadFloodedLandObservation Lahan(
        long id, string persil, long? masterId, decimal? lat = null, decimal? lng = null) => new()
    {
        Id = id, Persil = persil, PersilMasterId = masterId, Lintang = lat, Bujur = lng,
        Tanggal = new DateOnly(2026, 11, 20), Kondisi = "LP",
        CreatedBy = "uji", CreatedAt = DateTime.UtcNow,
    };

    private static WadSiponInput SiponInput(
        string persil, long? masterId = null, decimal? lat = null, decimal? lng = null,
        DateOnly? tanggal = null, string keterangan = "") => new(
        persil, lat, lng, tanggal ?? new DateOnly(2026, 11, 21), "B",
        null, null, null, null, Array.Empty<string>(), keterangan, masterId);

    private static WadLahanInput LahanInput(
        string persil, long? masterId = null, decimal? lat = null, decimal? lng = null,
        DateOnly? tanggal = null) => new(
        persil, lat, lng, tanggal ?? new DateOnly(2026, 11, 21), "LP",
        null, null, null, null, null, masterId);

    private static WadOperationsController Controller(AppDbContext db, IPermissionService? permissions = null) =>
        new(db, null!, permissions ?? new TestPermissions(), new ConfigurationBuilder().Build(), null!,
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

    private static string Message(IActionResult result)
    {
        var bad = Assert.IsType<BadRequestObjectResult>(result);
        return JsonSerializer.Serialize(bad.Value);
    }

    [Fact]
    public async Task Sipon_Update_KeepsMasterId_WhenPersilTextUnchanged()
    {
        await using var db = Database();
        db.PersilMasters.Add(Master(2, "GHS_NANAS", "08-02"));
        db.WadSiponInspections.Add(Sipon(10, "08-02", 2));
        await db.SaveChangesAsync();

        var result = Assert.IsType<OkObjectResult>(
            await Controller(db).UpdateSipon(10, SiponInput("08-02", keterangan: "diubah"), default));
        var dto = Assert.IsType<WadSiponRecordDto>(result.Value);

        Assert.Equal(2, dto.PersilMasterId);
        Assert.Equal("diubah", dto.Keterangan);
        Assert.Equal(2, (await db.WadSiponInspections.SingleAsync()).PersilMasterId);
    }

    [Fact]
    public async Task Sipon_Update_LegacyNullReference_StaysNull()
    {
        await using var db = Database();
        db.PersilMasters.Add(Master(2, "GHS_NANAS", "08-02"));
        db.WadSiponInspections.Add(Sipon(11, "LAMA-TANPA-ID", null));
        await db.SaveChangesAsync();

        var result = Assert.IsType<OkObjectResult>(
            await Controller(db).UpdateSipon(11, SiponInput("LAMA-TANPA-ID", keterangan: "tetap null"), default));
        var dto = Assert.IsType<WadSiponRecordDto>(result.Value);

        Assert.Null(dto.PersilMasterId);
        Assert.Equal("LAMA-TANPA-ID", dto.Persil);
    }

    [Fact]
    public async Task Sipon_Update_AmbiguousNewCodeWithoutId_IsRejected()
    {
        await using var db = Database();
        db.PersilMasters.AddRange(Master(1, "GHS_KELAPA", "08-02"), Master(2, "GHS_NANAS", "08-02"));
        db.WadSiponInspections.Add(Sipon(12, "P-01", 1));
        await db.SaveChangesAsync();

        var message = Message(await Controller(db).UpdateSipon(12, SiponInput("08-02"), default));

        Assert.Contains("lebih dari satu", message);
        Assert.Equal("P-01", (await db.WadSiponInspections.SingleAsync()).Persil);
        Assert.Equal(1, (await db.WadSiponInspections.SingleAsync()).PersilMasterId);
    }

    [Fact]
    public async Task Sipon_Update_ExplicitCandidateWithSameCode_ChangesReference()
    {
        await using var db = Database();
        db.PersilMasters.AddRange(Master(1, "GHS_KELAPA", "08-02"), Master(2, "GHS_NANAS", "08-02"));
        db.WadSiponInspections.Add(Sipon(13, "08-02", 1));
        await db.SaveChangesAsync();

        var result = Assert.IsType<OkObjectResult>(
            await Controller(db).UpdateSipon(13, SiponInput("08-02", masterId: 2), default));
        var dto = Assert.IsType<WadSiponRecordDto>(result.Value);

        Assert.Equal(2, dto.PersilMasterId);
        Assert.Equal(2, (await db.WadSiponInspections.SingleAsync()).PersilMasterId);
    }

    [Fact]
    public async Task Sipon_Update_RejectsZeroCoordinates_UnlessLegacyUnchanged()
    {
        await using var db = Database();
        db.PersilMasters.Add(Master(1, "GHS_KELAPA", "P01"));
        db.WadSiponInspections.AddRange(
            Sipon(14, "P01", 1, 0, 0),
            Sipon(15, "P01", 1, -6.5m, 106.7m));
        await db.SaveChangesAsync();

        var controller = Controller(db);
        var legacy = Assert.IsType<OkObjectResult>(
            await controller.UpdateSipon(14, SiponInput("P01", lat: 0, lng: 0, keterangan: "lama"), default));
        Assert.Equal(0m, Assert.IsType<WadSiponRecordDto>(legacy.Value).Lintang);

        Assert.Contains("0,0", Message(await controller.UpdateSipon(15, SiponInput("P01", lat: 0, lng: 0), default)));
        Assert.Equal(-6.5m, (await db.WadSiponInspections.SingleAsync(x => x.Id == 15)).Lintang);
    }

    [Fact]
    public async Task Sipon_Create_RejectsZeroCoordinates()
    {
        await using var db = Database();
        db.PersilMasters.Add(Master(1, "GHS_KELAPA", "P01"));
        await db.SaveChangesAsync();

        var message = Message(await Controller(db).CreateSipon(SiponInput("P01", lat: 0, lng: 0), default));

        Assert.Contains("0,0", message);
        Assert.Empty(db.WadSiponInspections);
    }

    [Fact]
    public async Task Sipon_Detail_ReturnsCoordinates_AndMissingRowIsNotFound()
    {
        await using var db = Database();
        db.WadSiponInspections.Add(Sipon(16, "P01", null, -6.5m, 106.7m));
        await db.SaveChangesAsync();

        var controller = Controller(db);
        var result = Assert.IsType<OkObjectResult>(await controller.GetSiponDetail(16, default));
        var dto = Assert.IsType<WadSiponRecordDto>(result.Value);
        Assert.Equal(-6.5m, dto.Lintang);
        Assert.Equal(106.7m, dto.Bujur);

        Assert.IsType<NotFoundObjectResult>(await controller.GetSiponDetail(999, default));
    }

    [Fact]
    public async Task Sipon_Delete_RequiresPermission_AndRemovesRowWhenAllowed()
    {
        await using var db = Database();
        db.WadSiponInspections.Add(Sipon(17, "P01", null));
        await db.SaveChangesAsync();

        var forbidden = await Controller(db, new TestPermissions(delete: false)).DeleteSipon(17, default);
        Assert.IsType<ForbidResult>(forbidden);
        Assert.Single(db.WadSiponInspections);

        var result = await Controller(db, new TestPermissions(delete: true)).DeleteSipon(17, default);
        Assert.IsType<NoContentResult>(result);
        Assert.Empty(db.WadSiponInspections);
    }

    [Fact]
    public async Task Lahan_Update_KeepsReference_AndDeleteRequiresPermission()
    {
        await using var db = Database();
        db.PersilMasters.Add(Master(3, "RSTM_KELAPA", "K-1"));
        db.WadFloodedLandObservations.Add(Lahan(20, "K-1", 3, -6.5m, 106.7m));
        await db.SaveChangesAsync();

        var controller = Controller(db, new TestPermissions(delete: false));
        var updated = Assert.IsType<OkObjectResult>(
            await controller.UpdateLahanTergenang(20, LahanInput("K-1"), default));
        Assert.Equal(3, Assert.IsType<WadLahanRecordDto>(updated.Value).PersilMasterId);

        Assert.IsType<ForbidResult>(await controller.DeleteLahanTergenang(20, default));
        Assert.Single(db.WadFloodedLandObservations);

        Assert.IsType<NoContentResult>(
            await Controller(db, new TestPermissions(delete: true)).DeleteLahanTergenang(20, default));
        Assert.Empty(db.WadFloodedLandObservations);
    }

    [Fact]
    public async Task Sipon_Update_RejectsDefaultDate()
    {
        await using var db = Database();
        db.WadSiponInspections.Add(Sipon(18, "P01", null));
        await db.SaveChangesAsync();

        var input = new WadSiponInput(
            "P01", null, null, default, "B", null, null, null, null, Array.Empty<string>(), "", null);
        var message = Message(await Controller(db).UpdateSipon(18, input, default));
        Assert.Contains("Tanggal", message);
    }

    private sealed class TestPermissions(bool read = true, bool create = true, bool update = true, bool delete = true)
        : IPermissionService
    {
        public Task<bool> IsSuperAdminAsync(ClaimsPrincipal principal) => Task.FromResult(false);

        public Task<bool> HasPermissionAsync(ClaimsPrincipal principal, string menuCode, MenuPermission permission) =>
            Task.FromResult(permission switch
            {
                MenuPermission.Read => read,
                MenuPermission.Create => create,
                MenuPermission.Update => update,
                MenuPermission.Delete => delete,
                _ => false,
            });

        public Task<CurrentMenuPermissionDto?> GetPermissionsAsync(ClaimsPrincipal principal, string menuCode) =>
            Task.FromResult<CurrentMenuPermissionDto?>(null);
    }
}
