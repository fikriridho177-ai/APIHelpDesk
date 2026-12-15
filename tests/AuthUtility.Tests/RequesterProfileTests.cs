using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using System.Security.Claims;
using AuthUtility.Api.Controllers;
using AuthUtility.Application.DTOs.Layanan;
using AuthUtility.Domain.Entities;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;

namespace AuthUtility.Tests;

public class RequesterProfileTests
{
    [Fact]
    public void RequesterSourceIsTheHelpDeskUserView()
    {
        using var db = new AppDbContext(new DbContextOptionsBuilder<AppDbContext>()
            .UseNpgsql("Host=localhost;Database=unused;Username=unused;Password=unused").Options);
        var source = db.Model.GetEntityTypes().SingleOrDefault(entity => entity.GetViewName() == "vwUtlUser");
        Assert.NotNull(source);
        Assert.Null(source.GetTableName());
        var sql = db.RequesterUserProfiles.Where(profile => profile.Id == 7 && profile.Active).ToQueryString();
        Assert.Contains("\"vwUtlUser\"", sql);
        Assert.Contains("\"Departemen\"", sql);
        Assert.Contains("\"DeptID\"", sql);
    }

    private static LayananController Controller(AppDbContext db) => new(db)
    {
        ControllerContext = new() { HttpContext = new DefaultHttpContext
        { User = new(new ClaimsIdentity([new Claim(ClaimTypes.NameIdentifier, "7")], "test")) } }
    };

    [Fact]
    public async Task PrefillUsesTheCurrentUsersViewRowInsteadOfTheUserTable()
    {
        await using var db = new AppDbContext(new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);
        db.Users.Add(new UtlUser { Id = 7, UserId = "account", Name = "Old name", Email = "old@example.com" });
        db.RequesterUserProfiles.AddRange(
            new RequesterUserProfile { Id = 7, Name = "View name", Email = "view@example.com", Phone = "08123", DeptId = "20", Department = "GIS Department", CompanyId = 3, Active = true },
            new RequesterUserProfile { Id = 8, Name = "Another user", Active = true });
        await db.SaveChangesAsync();

        var response = Assert.IsType<OkObjectResult>(await Controller(db).GetRequesterProfile());
        var profile = Assert.IsType<LynRequesterProfileDto>(response.Value);
        Assert.Equal("View name", profile.Name);
        Assert.Equal("view@example.com", profile.Email);
        Assert.Equal("08123", profile.Phone);
        Assert.Equal("20", profile.DeptId);
        Assert.Equal(3, profile.CompanyId);
        Assert.Contains("GIS Department", System.Text.Json.JsonSerializer.Serialize(profile));
    }

    [Theory]
    [InlineData(false)]
    [InlineData(true)]
    public async Task MissingOrInactiveViewProfilesDoNotFallBackToUserTable(bool exists)
    {
        await using var db = new AppDbContext(new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);
        db.Users.Add(new UtlUser { Id = 7, Name = "Table user", Active = true });
        if (exists) db.RequesterUserProfiles.Add(new RequesterUserProfile { Id = 7, Active = false });
        await db.SaveChangesAsync();
        Assert.IsType<ForbidResult>(await Controller(db).GetRequesterProfile());
    }
}
