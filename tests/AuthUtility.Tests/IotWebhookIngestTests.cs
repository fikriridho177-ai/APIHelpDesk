using AuthUtility.Api.IoT;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace AuthUtility.Tests;

public sealed class IotWebhookIngestTests
{
    [Fact]
    public async Task Telemetry_from_webhook_updates_device_and_stores_report()
    {
        var databaseName = Guid.NewGuid().ToString();
        var services = new ServiceCollection();
        services.AddDbContext<AppDbContext>(options =>
            options.UseInMemoryDatabase(databaseName));
        await using var provider = services.BuildServiceProvider();

        var deviceAgentId = Guid.NewGuid();
        await using (var seedScope = provider.CreateAsyncScope())
        {
            var db = seedScope.ServiceProvider.GetRequiredService<AppDbContext>();
            db.IotDeviceAgents.Add(new IotDeviceAgent
            {
                Id = deviceAgentId,
                DeviceId = "AWLCR-002",
                Name = "Stasiun lingkungan",
                DeviceType = "AWLCR_ESP32",
                Platform = "ESP32",
                BoardType = "esp32-devkit-v1",
                BoardRevision = "",
                Location = "",
                Status = IotDeviceStatus.Offline,
                IsActive = true
            });
            await db.SaveChangesAsync();
        }

        var bridge = new MqttBridgeService(
            provider.GetRequiredService<IServiceScopeFactory>(),
            Options.Create(new IotMqttOptions()),
            NullLogger<MqttBridgeService>.Instance,
            new IngestDeadLetterQueue(NullLogger<IngestDeadLetterQueue>.Instance),
            new IotWorkerHeartbeatRegistry());

        var stored = await bridge.IngestExternalMessageAsync(
            "rsup/wad/devices/AWLCR-002/telemetry",
            """
            {"device_id":"AWLCR-002","temperature":29.4,"humidity":61,"water_level_cm":85.2,"rainfall_mm":0.28}
            """);

        Assert.True(stored);

        await using var verifyScope = provider.CreateAsyncScope();
        var verifyDb = verifyScope.ServiceProvider.GetRequiredService<AppDbContext>();
        var device = await verifyDb.IotDeviceAgents.SingleAsync(x => x.Id == deviceAgentId);
        var report = await verifyDb.IotDeviceReports.SingleAsync();

        Assert.Equal(IotDeviceStatus.Online, device.Status);
        Assert.Equal("mqtt-telemetry", report.Kind);
        Assert.Contains("85.2", report.PayloadJson);
    }
}
