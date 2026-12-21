using System.Security.Claims;
using System.IO.Compression;
using System.Text.Json;
using AuthUtility.Api.Controllers;
using AuthUtility.Api.Gis;
using AuthUtility.Application.DTOs.Security;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Caching.Memory;

namespace AuthUtility.Tests;

public class GisLayerCreationTests
{
    private static readonly IConfiguration Config = new ConfigurationBuilder().Build();

    [Fact]
    public async Task WorkflowNotificationsFilterCompanyAndKeepReadStatePerUser()
    {
        await using var db = Database();
        db.Groups.Add(new UtlGroup { Id = 7, Code = "MANAGER__GIS", Name = "Manager GIS" });
        db.Users.AddRange(new UtlUser { Id = 1, CompanyId = 20 }, new UtlUser { Id = 2, CompanyId = 30 },
            new UtlUser { Id = 3, CompanyId = 10, GroupId = 7 });
        db.GroupCompanies.Add(new UtlGroupCompany { GroupId = 7, CompanyId = 20 });
        var now = DateTime.UtcNow;
        db.GisLayerEdits.AddRange(new GisLayerEdit { Id = 11, CreatedByUserId = 1 },
            new GisLayerEdit { Id = 12, CreatedByUserId = 2 });
        db.LynRequestLogs.AddRange(
            new LynRequestLog { Id = 51, GisEditId = 11, UserId = 1, GisCompany = "GHS", Action = "GIS_SUBMITTED", CreatedAt = now },
            new LynRequestLog { Id = 52, GisEditId = 12, UserId = 2, GisCompany = "RSTM", Action = "GIS_SUBMITTED", CreatedAt = now });
        db.SnsHeaders.AddRange(new SnsHeader { Id = 21, PersilSumber = "GHS_KELAPA", PetugasUserId = 1 },
            new SnsHeader { Id = 22, PersilSumber = "RSTM_KELAPA", PetugasUserId = 2 });
        db.SnsLogs.AddRange(new SnsLog { Id = 61, HeaderId = 21, Action = "SUBMIT" },
            new SnsLog { Id = 62, HeaderId = 22, Action = "SUBMIT" });
        await db.SaveChangesAsync();
        await using var payroll = new PKBPayrollDbContext(new DbContextOptionsBuilder<PKBPayrollDbContext>().Options);
        using var cache = new MemoryCache(new MemoryCacheOptions());
        cache.Set("workflow-notification-payroll-company", new Dictionary<int, string> { [10] = "RSUPPKB", [20] = "GHS", [30] = "RSTM" });
        var controller = NotificationController(db, payroll, cache, 3,
            new Permissions([MenuPermission.Read, MenuPermission.Approve], includeRna: true));

        var first = JsonSerializer.SerializeToElement(Assert.IsType<OkObjectResult>(await controller.List(default)).Value);
        Assert.True(first.GetProperty("enabled").GetBoolean());
        Assert.Equal(1, first.GetProperty("unread").GetInt32());
        Assert.Equal(new long[] { 51 }, first.GetProperty("items").EnumerateArray()
            .Select(x => x.GetProperty("EventId").GetInt64()).ToArray());
        Assert.IsType<NotFoundResult>(await controller.MarkRead("GIS", 52, default));
        Assert.IsType<NotFoundResult>(await controller.MarkRead("RNA", 61, default));
        Assert.IsType<NoContentResult>(await controller.MarkRead("GIS", 51, default));
        Assert.IsType<NoContentResult>(await controller.MarkRead("GIS", 51, default));
        Assert.Equal(3, (await db.WorkflowNoticeReads.SingleAsync()).UserId);
        var next = JsonSerializer.SerializeToElement(Assert.IsType<OkObjectResult>(await controller.List(default)).Value);
        Assert.Equal(0, next.GetProperty("unread").GetInt32());
    }

    [Fact]
    public async Task WorkflowNotificationsScopeByDivisionAndConcernedParties()
    {
        await using var db = Database();
        db.Groups.AddRange(
            new UtlGroup { Id = 8, Code = "RNA_AKSES_PENUH", Name = "RNA - Akses Penuh" },
            new UtlGroup { Id = 9, Code = "WAD_AKSES_PENUH", Name = "WAD - Akses Penuh" },
            new UtlGroup { Id = 10, Code = "SuperAdmin", Name = "Super Admin", IsSuperAdmin = true });
        db.Users.AddRange(
            new UtlUser { Id = 1, CompanyId = 20, GroupId = 8 },
            new UtlUser { Id = 2, CompanyId = 30, GroupId = 8 },
            new UtlUser { Id = 4, CompanyId = 10, GroupId = 8 },
            new UtlUser { Id = 5, CompanyId = 10, GroupId = 9 },
            new UtlUser { Id = 6, CompanyId = 10, GroupId = 10 });
        db.GroupCompanies.Add(new UtlGroupCompany { GroupId = 8, CompanyId = 20 });
        var now = DateTime.UtcNow;
        db.GisLayerEdits.Add(new GisLayerEdit { Id = 11, CreatedByUserId = 1 });
        db.LynRequestLogs.Add(new LynRequestLog { Id = 51, GisEditId = 11, UserId = 1, GisCompany = "GHS", Action = "GIS_SUBMITTED", CreatedAt = now });
        db.SnsHeaders.AddRange(
            new SnsHeader { Id = 21, PersilSumber = "GHS_KELAPA", PetugasUserId = 1 },
            new SnsHeader { Id = 22, PersilSumber = "RSTM_KELAPA", PetugasUserId = 2 });
        db.SnsLogs.AddRange(
            new SnsLog { Id = 61, HeaderId = 21, Action = "SUBMIT" },
            new SnsLog { Id = 62, HeaderId = 22, Action = "SUBMIT" },
            new SnsLog { Id = 63, HeaderId = 21, Action = "APPROVE", ToStatus = SnsStatus.Approved });
        await db.SaveChangesAsync();
        await using var payroll = new PKBPayrollDbContext(new DbContextOptionsBuilder<PKBPayrollDbContext>().Options);
        using var cache = new MemoryCache(new MemoryCacheOptions());
        cache.Set("workflow-notification-payroll-company", new Dictionary<int, string> { [10] = "RSUPPKB", [20] = "GHS", [30] = "RSTM" });

        var reviewer = NotificationController(db, payroll, cache, 4,
            new Permissions([MenuPermission.Read, MenuPermission.Approve], includeRna: true));
        var reviewFeed = JsonSerializer.SerializeToElement(Assert.IsType<OkObjectResult>(await reviewer.List(default)).Value);
        Assert.True(reviewFeed.GetProperty("enabled").GetBoolean());
        Assert.Equal(1, reviewFeed.GetProperty("unread").GetInt32());
        var reviewItem = Assert.Single(reviewFeed.GetProperty("items").EnumerateArray());
        Assert.Equal(61, reviewItem.GetProperty("EventId").GetInt64());
        Assert.Equal("RNA", reviewItem.GetProperty("Stream").GetString());
        Assert.True(reviewItem.GetProperty("Review").GetBoolean());
        Assert.IsType<NotFoundResult>(await reviewer.MarkRead("GIS", 51, default));
        Assert.IsType<NotFoundResult>(await reviewer.MarkRead("RNA", 62, default));

        var owner = NotificationController(db, payroll, cache, 1,
            new Permissions([MenuPermission.Read, MenuPermission.Create], includeMobile: true));
        var ownerFeed = JsonSerializer.SerializeToElement(Assert.IsType<OkObjectResult>(await owner.List(default)).Value);
        Assert.True(ownerFeed.GetProperty("enabled").GetBoolean());
        Assert.Equal(1, ownerFeed.GetProperty("unread").GetInt32());
        var ownerItem = Assert.Single(ownerFeed.GetProperty("items").EnumerateArray());
        Assert.Equal(63, ownerItem.GetProperty("EventId").GetInt64());
        Assert.Equal("RNA", ownerItem.GetProperty("Stream").GetString());
        Assert.False(ownerItem.GetProperty("Review").GetBoolean());

        var wad = NotificationController(db, payroll, cache, 5,
            new Permissions([MenuPermission.Read, MenuPermission.Approve], includeRna: true));
        var wadFeed = JsonSerializer.SerializeToElement(Assert.IsType<OkObjectResult>(await wad.List(default)).Value);
        Assert.False(wadFeed.GetProperty("enabled").GetBoolean());
        Assert.Equal(0, wadFeed.GetProperty("unread").GetInt32());
        Assert.Empty(wadFeed.GetProperty("items").EnumerateArray());
        Assert.IsType<NotFoundResult>(await wad.MarkRead("RNA", 61, default));

        var superAdmin = NotificationController(db, payroll, cache, 6,
            new Permissions([MenuPermission.Read, MenuPermission.Approve], includeRna: true, superAdmin: true));
        var adminFeed = JsonSerializer.SerializeToElement(Assert.IsType<OkObjectResult>(await superAdmin.List(default)).Value);
        Assert.True(adminFeed.GetProperty("enabled").GetBoolean());
        Assert.Equal(3, adminFeed.GetProperty("unread").GetInt32());
        Assert.Equal(new long[] { 51, 61, 62 }, adminFeed.GetProperty("items").EnumerateArray()
            .Select(x => x.GetProperty("EventId").GetInt64()).Order().ToArray());
        Assert.IsType<NoContentResult>(await superAdmin.MarkRead("RNA", 62, default));
    }

    [Fact]
    public async Task PointBatchSubmitsTogetherAndReviewIsIndependentWhenActiveStorageIsUnavailable()
    {
        await using var db = Database();
        db.Menus.AddRange(new UtlMenu { Id = 1, Code = "LYN_GIS", Name = "GIS" },
            new UtlMenu { Id = 2, ParentId = 1, Code = "MAP", Name = "Pemetaan" });
        db.LynRequests.Add(new LynRequest { Id = 100, MenuId = 2, RequesterUserId = 1, Title = "Pemetaan pohon" });
        var layer = new GisLayerEdit
        {
            LayerId = Guid.NewGuid(), LayerName = "Pohon kelapa", LayerType = "VECTOR", ActionType = "CREATE_LAYER",
            Status = GisEditStatus.Dipublikasikan, PublishState = "PUBLISHED",
            FeatureGeojson = """{"type":"Point","coordinates":[103,0]}""",
            Properties = """{"geometryType":"Point","category":"Data Lahan"}""",
        };
        db.GisLayerEdits.Add(layer);
        await db.SaveChangesAsync();
        await using var reader = new GisLayerReader(Config);
        var submitter = Controller(db, reader, 1, MenuPermission.Create);
        var reviewer = Controller(db, reader, 2, MenuPermission.Approve);
        var batchId = Guid.NewGuid();
        var drafts = Enumerable.Range(1, 2).Select(number => new GisLayerEdit
        {
            BatchId = batchId, LayerId = layer.LayerId, LayerName = layer.LayerName, CreatedByUserId = 1,
            FeatureGeojson = """{"type":"Point","coordinates":[103,0]}""",
            Properties = JsonSerializer.Serialize(new { nama = $"Pohon {number}", Company = "GHS" }),
        }).ToList();
        db.GisLayerEdits.AddRange(drafts);
        await db.SaveChangesAsync();
        Assert.Equal(2, drafts.Count);
        Assert.All(drafts, row => Assert.Equal(GisEditStatus.Draf, row.Status));
        Assert.IsType<OkObjectResult>(await submitter.SubmitPointBatch(batchId, 100, default));
        Assert.All(drafts, row => Assert.Equal(GisEditStatus.MenungguPeriksa, row.Status));
        Assert.Single(await db.LynRequestLogs.Where(x => x.Action == "GIS_SUBMITTED").ToListAsync());

        Assert.IsType<OkObjectResult>(await reviewer.Review(drafts[0].Id, new("APPROVE", null), default));
        Assert.Equal("FAILED", drafts[0].PublishState);
        Assert.Equal(GisEditStatus.MenungguPeriksa, drafts[1].Status);
        Assert.DoesNotContain("Pohon 1", layer.FeatureGeojson!);
        Assert.DoesNotContain("Pohon 2", layer.FeatureGeojson!);
        Assert.Contains("Data Lahan", layer.Properties!);
        Assert.IsType<OkObjectResult>(await reviewer.Review(drafts[1].Id, new("REVISE", "Periksa titik"), default));
        Assert.IsType<OkObjectResult>(await submitter.SubmitPointBatch(batchId, 100, default));
        Assert.Equal(GisEditStatus.MenungguPeriksa, drafts[1].Status);
        Assert.Contains(await db.LynRequestLogs.ToListAsync(), x => x.GisEditId == drafts[1].Id && x.Action == "GIS_RESUBMITTED");
    }

    [Fact]
    public async Task PersilPickedOnMapLoadsOnlyTheExactActiveBlockInTheSelectedLayer()
    {
        await using var db = Database();
        db.MstPersilGeoms.AddRange(
            new MstPersilGeom { Id = 41, Sumber = "RSUP", KodePersil = "A.03-05", KodeBlok = "A", Aktif = true },
            new MstPersilGeom { Id = 42, Sumber = "RSUP", KodePersil = "A.03-05", KodeBlok = "B", Aktif = true },
            new MstPersilGeom { Id = 43, Sumber = "GHS", KodePersil = "A.03-05", Aktif = true },
            new MstPersilGeom { Id = 44, Sumber = "RSUP", KodePersil = "A.03-05", Aktif = false });
        await db.SaveChangesAsync();
        await using var reader = new GisLayerReader(Config);
        var controller = Controller(db, reader, 1);
        var logger = Microsoft.Extensions.Logging.Abstractions.NullLogger<GisEditController>.Instance;

        async Task<string[]> ReadIds(long id)
        {
            var result = Assert.IsType<OkObjectResult>(
                await controller.LayerFeatures(logger, PersilLayerIds.RSUP, search: null, featureId: id));
            return JsonSerializer.SerializeToElement(result.Value).GetProperty("features").EnumerateArray()
                .Select(feature => feature.GetProperty("id").GetString()!).ToArray();
        }

        Assert.Equal(new[] { "42" }, await ReadIds(42));
        Assert.Empty(await ReadIds(43));
        Assert.Empty(await ReadIds(44));
    }

    [Fact]
    public async Task ApprovalQueueIncludesSubmittedAndFailedEditsForGisReviewersOnly()
    {
        await using var db = Database();
        db.GisLayerEdits.AddRange(
            new GisLayerEdit { Id = 11, Status = GisEditStatus.MenungguPeriksa, CreatedByUserId = 1, Properties = """{"Persil":"A.03-05"}""" },
            new GisLayerEdit { Id = 12, Status = GisEditStatus.Dipublikasikan, PublishState = "FAILED", CreatedByUserId = 1 },
            new GisLayerEdit { Id = 13, Status = GisEditStatus.Dipublikasikan, PublishState = "PUBLISHED", CreatedByUserId = 1 },
            new GisLayerEdit { Id = 14, Status = GisEditStatus.Draf, CreatedByUserId = 1 });
        await db.SaveChangesAsync();
        await using var reader = new GisLayerReader(Config);
        var viewer = Controller(db, reader, 1);
        var reviewer = Controller(db, reader, 2, MenuPermission.Approve);

        Assert.IsType<ForbidResult>(await viewer.List(null, null, null, approvalQueue: true));
        var result = Assert.IsType<OkObjectResult>(await reviewer.List(null, null, null, approvalQueue: true));
        var response = JsonSerializer.SerializeToElement(result.Value);
        var rows = response.GetProperty("items").EnumerateArray();
        Assert.Equal(new long[] { 12, 11 }, rows.Select(row => row.GetProperty("Id").GetInt64()));
        Assert.Equal("A.03-05", response.GetProperty("targetLabels").GetProperty("11").GetString());
    }

    [Fact]
    public async Task InternalCatalogCanBeConfiguredWithoutWebGis()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string, string?>
        {
            ["ConnectionStrings:DefaultConnection"] = "Host=localhost;Database=helpdesk",
            ["ConnectionStrings:WebGis"] = "invalid legacy configuration",
            ["Gis:StorageRoot"] = Path.GetTempPath()
        }).Build();

        await using var reader = new GisLayerReader(config);
        Assert.True(reader.Configured);
        Assert.True(reader.RasterAvailable);
    }

    [Fact]
    public async Task LegacyWebGisConfigurationDoesNotBlockHelpDeskDrafts()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string, string?>
        {
            ["ConnectionStrings:WebGis"] = "Host=<ip-server-gis>;Database=webgis"
        }).Build();
        await using var reader = new GisLayerReader(config);
        Assert.False(reader.Configured);
        Assert.False((await reader.CheckAsync(default)).Connected);
        await using var db = Database();
        var controller = Controller(db, reader, userId: 1, MenuPermission.Create);
        var result = Assert.IsType<OkObjectResult>(await controller.Layers(
            Microsoft.Extensions.Logging.Abstractions.NullLogger<GisEditController>.Instance, default));
        var catalog = JsonSerializer.SerializeToElement(result.Value);
        Assert.True(catalog.GetProperty("configured").GetBoolean());
        Assert.Contains("Persil RSUP", catalog.GetProperty("items").GetRawText());
        Assert.IsType<OkObjectResult>(await controller.List(null, null, null, mine: true));
    }

    [Fact]
    public async Task PointDraftCanBePostedAsMultipartWithoutTicket()
    {
        var builder = WebApplication.CreateBuilder();
        var dbName = Guid.NewGuid().ToString();
        builder.Services.AddDbContext<AppDbContext>(options => options.UseInMemoryDatabase(dbName));
        builder.Services.AddSingleton<IPermissionService>(new Permissions([MenuPermission.Create]));
        builder.Services.AddSingleton<GisLayerReader>();
        builder.Services.AddScoped<GisLayerPublisher>();
        builder.Services.AddScoped<PersilGeomPublisher>();
        builder.Services.AddAuthorization();
        builder.Services.AddControllers().AddApplicationPart(typeof(GisEditController).Assembly);

        await using var app = builder.Build();
        app.Urls.Add("http://127.0.0.1:0");
        app.Use((context, next) =>
        {
            context.User = new ClaimsPrincipal(new ClaimsIdentity(
                [new Claim(ClaimTypes.NameIdentifier, "1")], "test"));
            return next(context);
        });
        app.UseAuthorization();
        app.MapControllers();
        await app.StartAsync();

        using var http = new HttpClient { BaseAddress = new Uri(app.Urls.Single()) };
        using var payload = new MultipartFormDataContent();
        foreach (var pair in new Dictionary<string, string>
        {
            ["LayerName"] = "Pos", ["Code"] = "001", ["Category"] = "Fasilitas", ["Company"] = "RSUPPKB", ["Region"] = "W3",
            ["Parcel"] = "10.02", ["LayerType"] = "VECTOR", ["GeometryType"] = "Point",
            ["Epsg"] = "4326", ["Geometry"] = """{"type":"Point","coordinates":[102,-1]}""",
            ["TicketId"] = "",
        })
            payload.Add(new StringContent(pair.Value), pair.Key);
        using var response = await http.PostAsync("/api/gis/edit/new-layer", payload);
        var responseBody = await response.Content.ReadAsStringAsync();
        Assert.True(response.IsSuccessStatusCode, $"{response.StatusCode}: {responseBody}");
        using var scope = app.Services.CreateScope();
        var row = await scope.ServiceProvider.GetRequiredService<AppDbContext>().GisLayerEdits.SingleAsync();
        Assert.Null(row.TicketId);
        Assert.Equal(GisEditStatus.Draf, row.Status);
        Assert.Equal("CREATE_LAYER", row.ActionType);
    }

    [Theory]
    [InlineData("Point", "[102,-1]", 0, 0)]
    [InlineData("LineString", "[[102,-1],[102.001,-1]]", 0, 111)]
    [InlineData("Polygon", "[[[102,-1],[102.001,-1],[102.001,-0.999],[102,-0.999],[102,-1]]]", 12362, 445)]
    public void CalculatesMetricsForEachDrawTool(string type, string coordinates, double area, double length)
    {
        using var doc = JsonDocument.Parse($$"""{"type":"{{type}}","coordinates":{{coordinates}}}""");
        var output = JsonSerializer.SerializeToElement(GisLayerGeometry.Analyze(doc.RootElement, type));
        Assert.InRange(output.GetProperty("areaSquareMeters").GetDouble(), area * .99, area * 1.01);
        Assert.InRange(output.GetProperty("lengthMeters").GetDouble(), length * .99, length * 1.01);
        if (type == "Polygon")
        {
            Assert.InRange(output.GetProperty("areaHa").GetDouble(), area * .99 / 10_000, area * 1.01 / 10_000);
            Assert.InRange(output.GetProperty("perimeterMeters").GetDouble(), length * .99, length * 1.01);
            Assert.Equal(JsonValueKind.Null, output.GetProperty("lineLengthMeters").ValueKind);
        }
        if (type == "LineString")
        {
            Assert.InRange(output.GetProperty("lineLengthMeters").GetDouble(), length * .99, length * 1.01);
            Assert.Equal(JsonValueKind.Null, output.GetProperty("perimeterMeters").ValueKind);
        }
        var centroid = output.GetProperty("centroid");
        Assert.InRange(centroid[0].GetDouble(), 102, 102.001);
        Assert.InRange(centroid[1].GetDouble(), -1, -.999);
    }

    [Fact]
    public async Task PersilDraftMeasuresGeometryAndKeepsTheCompanyLayer()
    {
        await using var db = Database();
        await using var reader = new GisLayerReader(Config);
        var owner = Controller(db, reader, userId: 1, MenuPermission.Create);
        var geometry = JsonSerializer.Deserialize<JsonElement>(
            """{"type":"Polygon","coordinates":[[[103,0],[103.001,0],[103.001,0.001],[103,0]]]}""");
        var properties = JsonSerializer.Deserialize<JsonElement>(
            """{"Company":"GHS","KodeWilayah":"W2","Persil":"A.03-05","PersilId":"87","PersilSource":"GHS_KELAPA","luasHa":999}""");
        var input = new GisEditController.EditInput(PersilLayerIds.GHS.ToString(), "Persil GHS", "CREATE", null, geometry, properties, null);
        Assert.IsType<OkObjectResult>(await owner.Create(input, default));
        var draft = await db.GisLayerEdits.SingleAsync();
        Assert.Equal(PersilLayerIds.GHS, draft.LayerId);
        using var snapshot = JsonDocument.Parse(draft.Properties!);
        Assert.Equal("87", snapshot.RootElement.GetProperty("PersilId").GetString());
        Assert.InRange(snapshot.RootElement.GetProperty("LuasHa").GetDouble(), 0.6, 0.65);
        Assert.InRange(snapshot.RootElement.GetProperty("KelilingM").GetDouble(), 375, 385);
        Assert.Equal(103.0005, snapshot.RootElement.GetProperty("Bujur").GetDouble(), 6);
        Assert.Equal(0.0005, snapshot.RootElement.GetProperty("Lintang").GetDouble(), 6);
        Assert.False(snapshot.RootElement.TryGetProperty("luasHa", out _));
        Assert.Empty(db.MstPersilGeoms);
    }

    [Fact]
    public async Task DrawingNeedsGisTicketAndApprovalBeforePublication()
    {
        await using var db = Database();
        db.Menus.AddRange(
            new UtlMenu { Id = 1, Code = "LYN_GIS", Name = "GIS" },
            new UtlMenu { Id = 2, ParentId = 1, Code = "GIS_LAYANAN", Name = "Layanan GIS" },
            new UtlMenu { Id = 3, ParentId = 2, Code = "PEMETAAN", Name = "Pemetaan GIS" });
        db.LynRequests.Add(new LynRequest { Id = 100, MenuId = 3, RequesterUserId = 1, Title = "Pemetaan" });
        await db.SaveChangesAsync();
        await using var reader = new GisLayerReader(Config);
        var owner = Controller(db, reader, userId: 1, MenuPermission.Create);
        var reviewer = Controller(db, reader, userId: 2, MenuPermission.Approve);
        var viewer = Controller(db, reader, userId: 3);
        var input = new GisEditController.LayerForm
        {
            LayerName = "Pos", Code = "POS-1", Category = "Fasilitas", Company = "RSUPPKB", Region = "W3",
            LayerType = "VECTOR", GeometryType = "Point", Epsg = 4326,
            Geometry = """{"type":"Point","coordinates":[102,-1]}""",
        };
        Assert.IsType<ForbidResult>(await viewer.SaveLayer(null, input, Config, default));
        Assert.IsType<OkObjectResult>(await owner.SaveLayer(null, input, Config, default));
        var row = Assert.Single(db.GisLayerEdits);
        Assert.Equal("CREATE_LAYER", row.ActionType);
        Assert.Equal("VECTOR", row.LayerType);
        Assert.IsType<ForbidResult>(await viewer.LayerContent(row.Id, "geojson", Config, default));
        Assert.IsType<BadRequestObjectResult>(await owner.Submit(row.Id, null, default));
        Assert.IsType<BadRequestObjectResult>(await owner.Submit(row.Id, 999, default));
        Assert.IsType<OkObjectResult>(await owner.Submit(row.Id, 100, default));
        Assert.IsType<BadRequestObjectResult>(await owner.SaveLayer(row.Id, input, Config, default));
        Assert.IsType<OkObjectResult>(await reviewer.Review(row.Id, new("REJECT", "Perbaiki"), default));
        input.TicketId = 100;
        input.LayerName = "Pos RSUP";
        input.Geometry = null;
        Assert.IsType<OkObjectResult>(await owner.SaveLayer(row.Id, input, Config, default));
        Assert.IsType<OkObjectResult>(await owner.Submit(row.Id, null, default));
        Assert.IsType<ForbidResult>(await owner.Review(row.Id, new("APPROVE", null), default));
        Assert.IsType<OkObjectResult>(await reviewer.Review(row.Id, new("APPROVE", null), default));
        Assert.Equal("FAILED", row.PublishState);
        var catalog = Assert.IsType<OkObjectResult>(await viewer.PublishedLayers(default));
        Assert.Equal("[]", JsonSerializer.Serialize(catalog.Value));
        Assert.IsType<ForbidResult>(await viewer.LayerContent(row.Id, "geojson", Config, default));
        var draft = Assert.IsType<ContentResult>(await reviewer.LayerContent(row.Id, "geojson", Config, default));
        Assert.Contains("POS-1", draft.Content);
        var shp = Assert.IsType<FileContentResult>(await reviewer.LayerContent(row.Id, "shp", Config, default));
        using var zip = new ZipArchive(new MemoryStream(shp.FileContents));
        Assert.Equal(5, zip.Entries.Count);
    }

    [Fact]
    public async Task GeoJsonImportIsStoredWithoutGdal()
    {
        await using var db = Database();
        await using var reader = new GisLayerReader(Config);
        var owner = Controller(db, reader, userId: 1, MenuPermission.Create);
        var input = new GisEditController.LayerForm
        {
            LayerName = "Titik Fasilitas", Code = "FAS-1", Category = "Fasilitas", Company = "RSUPPKB", Region = "W3",
            LayerType = "VECTOR",
            File = File("""
                {"type":"FeatureCollection","features":[
                  {"type":"Feature","properties":{"nama":"A"},"geometry":{"type":"Point","coordinates":[102,-1]}},
                  {"type":"Feature","properties":{"nama":"B"},"geometry":{"type":"Point","coordinates":[102.001,-1.001]}}
                ]}
                """, "titik.geojson"),
        };
        Assert.IsType<OkObjectResult>(await owner.SaveLayer(null, input, Config, default));
        var row = await db.GisLayerEdits.SingleAsync();
        Assert.Equal("UPLOAD_LAYER", row.ActionType);
        Assert.Contains("nama", row.FeatureGeojson);
        var properties = JsonSerializer.Deserialize<JsonElement>(row.Properties!);
        Assert.Equal("geojson", properties.GetProperty("format").GetString());
        Assert.Equal("Point", properties.GetProperty("geometryType").GetString());
        Assert.Equal(4326, properties.GetProperty("epsg").GetInt32());
        Assert.Equal(2, properties.GetProperty("metrics").GetProperty("featureCount").GetInt32());
    }

    [Theory]
    [InlineData("GET", "other_database", false)]
    [InlineData("POST", "other_database", true)]
    [InlineData("POST", "helpdeskasd", false)]
    public void GisWritesAreRestrictedToTheHelpDeskDatabase(string method, string database, bool rejected)
    {
        var services = new ServiceCollection();
        services.AddDbContext<AppDbContext>(options =>
            options.UseNpgsql($"Host=localhost;Database={database};Username=test"));
        using var provider = services.BuildServiceProvider();
        using var scope = provider.CreateScope();
        var http = new DefaultHttpContext { RequestServices = scope.ServiceProvider };
        http.Request.Method = method;
        var action = new ActionContext(http, new Microsoft.AspNetCore.Routing.RouteData(),
            new Microsoft.AspNetCore.Mvc.Abstractions.ActionDescriptor());
        var context = new Microsoft.AspNetCore.Mvc.Filters.ActionExecutingContext(action, [],
            new Dictionary<string, object?>(), new object());

        new GisHelpDeskWriteAttribute().OnActionExecuting(context);

        if (rejected) Assert.Equal(503, Assert.IsType<ObjectResult>(context.Result).StatusCode);
        else Assert.Null(context.Result);
    }

    [Fact]
    public async Task PersilImportKeepsExistingLayerAndDoesNotWriteActivePersilBeforeApproval()
    {
        await using var db = Database();
        await using var reader = new GisLayerReader(Config);
        var owner = Controller(db, reader, userId: 1, MenuPermission.Create);
        var existing = new MstPersilGeom
        {
            Sumber = "GHS", KodePersil = "A.03-05", KodeWilayah = "W2", Aktif = true,
        };
        db.MstPersilGeoms.Add(existing);
        await db.SaveChangesAsync();
        var input = new GisEditController.LayerForm
        {
            LayerName = "Persil GHS", Code = "P-GHS", Category = "Data Lahan",
            Region = "W2", Company = "RSUPPKB", LayerType = "VECTOR",
            TargetLayerId = PersilLayerIds.GHS, ImportMode = "UPSERT",
            File = File("""
                {"type":"Feature","properties":{"KodePersil":"A.03-05"},
                 "geometry":{"type":"Polygon","coordinates":[[[102,-1],[102.001,-1],[102.001,-0.999],[102,-0.999],[102,-1]]]}}
                """, "persil.geojson"),
        };
        Assert.IsType<BadRequestObjectResult>(await owner.SaveLayer(null, input, Config, default));
        input.Company = "GHS";
        Assert.IsType<OkObjectResult>(await owner.SaveLayer(null, input, Config, default));
        var draft = await db.GisLayerEdits.SingleAsync();
        Assert.Equal(PersilLayerIds.GHS, draft.LayerId);
        Assert.Equal("UPDATE", draft.Operation);
        using var geometry = JsonDocument.Parse(draft.FeatureGeojson!);
        var attributes = geometry.RootElement.GetProperty("features")[0].GetProperty("properties");
        Assert.Equal("A.03-05", attributes.GetProperty("Persil").GetString());
        Assert.Equal("GHS", attributes.GetProperty("Company").GetString());
        Assert.True(attributes.GetProperty("LuasHa").GetDouble() > 0);
        Assert.Null((await db.MstPersilGeoms.SingleAsync()).GeoJson);
    }

    [Fact]
    public void SelfIntersectingPolygonIsRejected()
    {
        using var doc = JsonDocument.Parse("""
            {"type":"Polygon","coordinates":[[[0,1],[-0.588,-0.809],[0.951,0.309],[-0.951,0.309],[0.588,-0.809],[0,1]]]}
            """);
        var error = Assert.Throws<InvalidDataException>(() => GisLayerGeometry.Analyze(doc.RootElement, "Polygon"));
        Assert.Contains("memotong dirinya sendiri", error.Message);
    }

    [Fact]
    public void ParcelRingWithRepeatAndTinyGapIsAccepted()
    {
        using var doc = JsonDocument.Parse("""
            {"type":"Polygon","coordinates":[[[102,-1],[102,-1],[102.0015,-1],[102.001,-0.999],[102,-0.999],[102,-0.9999999]]]}
            """);
        var output = JsonSerializer.SerializeToElement(GisLayerGeometry.Analyze(doc.RootElement, "Polygon"));
        Assert.InRange(output.GetProperty("areaSquareMeters").GetDouble(), 15000, 16000);
    }

    [Fact]
    public void ProjectedCoordinatesAskForEpsgSource()
    {
        using var doc = JsonDocument.Parse("""
            {"type":"Polygon","coordinates":[[[469000,9561000],[469100,9561000],[469100,9561100],[469000,9561100],[469000,9561000]]]}
            """);
        var error = Assert.Throws<InvalidDataException>(() => GisLayerGeometry.Analyze(doc.RootElement, "Polygon"));
        Assert.Contains("Isi kolom EPSG", error.Message);
    }

    [Fact]
    public async Task DrawnDraftGeometryCanBeReplaced()
    {
        await using var db = Database();
        await using var reader = new GisLayerReader(Config);
        var owner = Controller(db, reader, userId: 1, MenuPermission.Create, MenuPermission.Update);
        var input = new GisEditController.LayerForm
        {
            LayerName = "Area", Code = "AR-1", Category = "Area", Company = "RSUPPKB", Region = "W3", LayerType = "VECTOR",
            GeometryType = "Polygon", Epsg = 4326,
            Geometry = """{"type":"Polygon","coordinates":[[[102,-1],[102.001,-1],[102.001,-0.999],[102,-0.999],[102,-1]]]}""",
        };
        Assert.IsType<OkObjectResult>(await owner.SaveLayer(null, input, Config, default));
        var row = await db.GisLayerEdits.SingleAsync();
        var before = row.FeatureGeojson;
        input.Geometry = """{"type":"Polygon","coordinates":[[[102.01,-1],[102.011,-1],[102.011,-0.999],[102.01,-0.999],[102.01,-1]]]}""";
        Assert.IsType<OkObjectResult>(await owner.SaveLayer(row.Id, input, Config, default));
        Assert.NotEqual(before, row.FeatureGeojson);
        Assert.Contains("102.01", row.FeatureGeojson!);
        Assert.Contains("\"format\":\"draw\"", row.Properties);
    }

    [Fact]
    public async Task FeatureBrowserReportsUnconfiguredWebGis()
    {
        await using var db = Database();
        await using var reader = new GisLayerReader(Config);
        var viewer = Controller(db, reader, userId: 1);
        var result = Assert.IsType<OkObjectResult>(await viewer.LayerFeatures(
            Microsoft.Extensions.Logging.Abstractions.NullLogger<GisEditController>.Instance,
            Guid.NewGuid(), "hd-1", 10, default));
        Assert.False(JsonSerializer.SerializeToElement(result.Value).GetProperty("configured").GetBoolean());
    }

    [Fact]
    public async Task RasterPreviewAndOriginalAreProtectedUntilApproval()
    {
        await using var db = Database();
        var row = new GisLayerEdit
        {
            ActionType = "UPLOAD_LAYER", LayerType = "RASTER", LayerId = Guid.NewGuid(), CreatedByUserId = 1,
            RasterFile = [1, 2], RasterPreview = [3, 4], Status = GisEditStatus.MenungguPeriksa,
        };
        db.GisLayerEdits.Add(row);
        await db.SaveChangesAsync();
        await using var reader = new GisLayerReader(Config);
        var reviewer = Controller(db, reader, userId: 2, MenuPermission.Approve);
        var viewer = Controller(db, reader, userId: 3);
        Assert.IsType<ForbidResult>(await viewer.LayerContent(row.Id, "preview", Config, default));
        var draft = Assert.IsType<FileContentResult>(await reviewer.LayerContent(row.Id, "preview", Config, default));
        Assert.Equal("image/png", draft.ContentType);
        Assert.IsType<OkObjectResult>(await reviewer.Review(row.Id, new("APPROVE", null), default));
        Assert.Equal("FAILED", row.PublishState);
        Assert.IsType<ForbidResult>(await viewer.LayerContent(row.Id, "tiff", Config, default));
        var download = Assert.IsType<FileContentResult>(await reviewer.LayerContent(row.Id, "tiff", Config, default));
        Assert.Equal(row.RasterFile, download.FileContents);
    }

    private static FormFile File(string json, string name)
    {
        var bytes = System.Text.Encoding.UTF8.GetBytes(json);
        return new FormFile(new MemoryStream(bytes), 0, bytes.Length, "File", name);
    }

    private static AppDbContext Database() => new(new DbContextOptionsBuilder<AppDbContext>()
        .UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);

    private static GisEditController Controller(AppDbContext db, GisLayerReader reader, int userId, params MenuPermission[] grants) =>
        new(db, reader, new GisLayerPublisher(db), new PersilGeomPublisher(db), new Permissions(grants))
        {
            ControllerContext = new()
            {
                HttpContext = new DefaultHttpContext { User = new(new ClaimsIdentity(
                    new[] { new Claim(ClaimTypes.NameIdentifier, userId.ToString()) }, "test")) }
            }
        };

    private static WorkflowNotificationsController NotificationController(
        AppDbContext db, PKBPayrollDbContext payroll, IMemoryCache cache, int userId, IPermissionService permissions) =>
        new(db, payroll, permissions, cache, Config,
            Microsoft.Extensions.Logging.Abstractions.NullLogger<WorkflowNotificationsController>.Instance)
        {
            ControllerContext = new ControllerContext { HttpContext = new DefaultHttpContext
            {
                User = new ClaimsPrincipal(new ClaimsIdentity([new Claim(ClaimTypes.NameIdentifier, userId.ToString())], "test"))
            } }
        };

    private sealed class Permissions(
        MenuPermission[] grants, bool includeRna = false, bool includeMobile = false, bool superAdmin = false) : IPermissionService
    {
        public Task<bool> IsSuperAdminAsync(ClaimsPrincipal principal) => Task.FromResult(superAdmin);
        public Task<bool> HasPermissionAsync(ClaimsPrincipal principal, string menuCode, MenuPermission permission) =>
            Task.FromResult(superAdmin || ((menuCode == "GIS_PETA" || includeRna && menuCode == "SNS_APPROVAL" ||
                includeMobile && menuCode == "SNS_MOBILE") && (permission == MenuPermission.Read || grants.Contains(permission))));
        public Task<CurrentMenuPermissionDto?> GetPermissionsAsync(ClaimsPrincipal principal, string menuCode) =>
            Task.FromResult<CurrentMenuPermissionDto?>(null);
    }
}
