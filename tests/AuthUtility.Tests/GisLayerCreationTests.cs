using System.Security.Claims;
using System.IO.Compression;
using System.Text.Json;
using AuthUtility.Api.Controllers;
using AuthUtility.Api.Gis;
using AuthUtility.Api.WebGis;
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

namespace AuthUtility.Tests;

public class GisLayerCreationTests
{
    private static readonly IConfiguration Config = new ConfigurationBuilder().Build();

    [Fact]
    public async Task WebGisExampleHostDoesNotBlockHelpdeskDrafts()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string, string?>
        {
            ["ConnectionStrings:WebGis"] = "Host=<ip-server-gis>;Database=webgis"
        }).Build();
        await using var reader = new WebGisReader(config);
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
        builder.Services.AddSingleton<WebGisReader>();
        builder.Services.AddSingleton<GisWebGisPublisher>();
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
            ["LayerName"] = "Pos", ["Code"] = "001", ["Category"] = "Fasilitas", ["Region"] = "W3",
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
        var centroid = output.GetProperty("centroid");
        Assert.InRange(centroid[0].GetDouble(), 102, 102.001);
        Assert.InRange(centroid[1].GetDouble(), -1, -.999);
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
        await using var reader = new WebGisReader(Config);
        var owner = Controller(db, reader, userId: 1, MenuPermission.Create);
        var reviewer = Controller(db, reader, userId: 2, MenuPermission.Approve);
        var viewer = Controller(db, reader, userId: 3);
        var input = new GisEditController.LayerForm
        {
            LayerName = "Pos", Code = "POS-1", Category = "Fasilitas", Region = "RSUP",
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
        Assert.Equal("PUBLISHED", row.PublishState);
        var catalog = Assert.IsType<OkObjectResult>(await viewer.PublishedLayers(default));
        Assert.Contains("Pos RSUP", JsonSerializer.Serialize(catalog.Value));
        var geojson = Assert.IsType<ContentResult>(await viewer.LayerContent(row.Id, "geojson", Config, default));
        Assert.Contains("POS-1", geojson.Content);
        var shp = Assert.IsType<FileContentResult>(await viewer.LayerContent(row.Id, "shp", Config, default));
        using var zip = new ZipArchive(new MemoryStream(shp.FileContents));
        Assert.Equal(5, zip.Entries.Count);
        Assert.Equal(128, zip.GetEntry("layer.shp")!.Length);
        Assert.Equal(108, zip.GetEntry("layer.shx")!.Length);
        using var geometry = new BinaryReader(zip.GetEntry("layer.shp")!.Open());
        Assert.Equal(108, geometry.ReadBytes(108).Length);
        Assert.Equal(1, geometry.ReadInt32());
        Assert.Equal(102, geometry.ReadDouble());
        Assert.Equal(-1, geometry.ReadDouble());
    }

    [Fact]
    public async Task GeoJsonImportIsStoredWithoutGdal()
    {
        await using var db = Database();
        await using var reader = new WebGisReader(Config);
        var owner = Controller(db, reader, userId: 1, MenuPermission.Create);
        var input = new GisEditController.LayerForm
        {
            LayerName = "Titik Fasilitas", Code = "FAS-1", Category = "Fasilitas", Region = "RSUP",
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
        await using var reader = new WebGisReader(Config);
        var owner = Controller(db, reader, userId: 1, MenuPermission.Create, MenuPermission.Update);
        var input = new GisEditController.LayerForm
        {
            LayerName = "Area", Code = "AR-1", Category = "Area", Region = "W3", LayerType = "VECTOR",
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
        await using var reader = new WebGisReader(Config);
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
        await using var reader = new WebGisReader(Config);
        var reviewer = Controller(db, reader, userId: 2, MenuPermission.Approve);
        var viewer = Controller(db, reader, userId: 3);
        Assert.IsType<ForbidResult>(await viewer.LayerContent(row.Id, "preview", Config, default));
        var draft = Assert.IsType<FileContentResult>(await reviewer.LayerContent(row.Id, "preview", Config, default));
        Assert.Equal("image/png", draft.ContentType);
        Assert.IsType<OkObjectResult>(await reviewer.Review(row.Id, new("APPROVE", null), default));
        var download = Assert.IsType<FileContentResult>(await viewer.LayerContent(row.Id, "tiff", Config, default));
        Assert.Equal(row.RasterFile, download.FileContents);
    }

    private static FormFile File(string json, string name)
    {
        var bytes = System.Text.Encoding.UTF8.GetBytes(json);
        return new FormFile(new MemoryStream(bytes), 0, bytes.Length, "File", name);
    }

    private static AppDbContext Database() => new(new DbContextOptionsBuilder<AppDbContext>()
        .UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);

    private static GisEditController Controller(AppDbContext db, WebGisReader reader, int userId, params MenuPermission[] grants) =>
        new(db, reader, new GisWebGisPublisher(Config), new PersilGeomPublisher(db), new Permissions(grants))
        {
            ControllerContext = new()
            {
                HttpContext = new DefaultHttpContext { User = new(new ClaimsIdentity(
                    new[] { new Claim(ClaimTypes.NameIdentifier, userId.ToString()) }, "test")) }
            }
        };

    private sealed class Permissions(MenuPermission[] grants) : IPermissionService
    {
        public Task<bool> IsSuperAdminAsync(ClaimsPrincipal principal) => Task.FromResult(false);
        public Task<bool> HasPermissionAsync(ClaimsPrincipal principal, string menuCode, MenuPermission permission) =>
            Task.FromResult(menuCode == "GIS_PETA" && (permission == MenuPermission.Read || grants.Contains(permission)));
        public Task<CurrentMenuPermissionDto?> GetPermissionsAsync(ClaimsPrincipal principal, string menuCode) =>
            Task.FromResult<CurrentMenuPermissionDto?>(null);
    }
}
