using System.Security.Claims;
using System.Text.Json;
using AuthUtility.Api.Controllers;
using AuthUtility.Api.IoT;
using AuthUtility.Application.DTOs.IoT;
using AuthUtility.Application.DTOs.Security;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace AuthUtility.Tests;

public sealed class IotManagementControllerTests
{
    [Fact]
    public void UploadFirmware_file_parameter_does_not_use_explicit_from_form_attribute()
    {
        var method = typeof(IotManagementController).GetMethod(nameof(IotManagementController.UploadFirmware));
        Assert.NotNull(method);

        var fileParameter = method!.GetParameters().Single(parameter => parameter.Name == "file");
        Assert.Empty(fileParameter.GetCustomAttributes(typeof(FromFormAttribute), inherit: true));
    }

    [Fact]
    public async Task Management_requires_permission_and_provisioning_returns_key_once()
    {
        await using var db = CreateDb();
        var denied = CreateManagementController(db, allow: false);
        var forbidden = await denied.ListDevices();
        Assert.IsType<ForbidResult>(forbidden);

        var controller = CreateManagementController(db, allow: true);
        var result = await controller.ProvisionDevice(new IotDeviceProvisionRequest
        {
            DeviceId = "esp8266-admin-001",
            Name = "Admin device",
            Platform = "ESP8266",
            BoardType = "esp8266-node"
        });

        var created = Assert.IsType<CreatedAtActionResult>(result);
        var response = Assert.IsType<IotDeviceProvisionResponse>(created.Value);
        Assert.StartsWith("iot_", response.DeviceKey, StringComparison.Ordinal);
        Assert.NotNull(await db.IotDeviceCredentials.SingleAsync());
        Assert.DoesNotContain(response.DeviceKey, await db.IotDeviceCredentials
            .Select(x => x.KeyHash.ToString())
            .ToListAsync());
    }

    [Fact]
    public async Task Provisioning_derives_the_hardware_identity_from_an_esp32_board_profile()
    {
        await using var db = CreateDb();
        var controller = CreateManagementController(db, allow: true);

        var result = await controller.ProvisionDevice(new IotDeviceProvisionRequest
        {
            DeviceId = "datalogger-esp32-001",
            Name = "DataLogger ESP32",
            DeviceType = "ESP8266",
            Platform = "ESP8266",
            BoardType = "esp32-devkit-v1"
        });

        var created = Assert.IsType<CreatedAtActionResult>(result);
        var response = Assert.IsType<IotDeviceProvisionResponse>(created.Value);
        Assert.Equal("AWLCR_ESP32", response.Device.DeviceType);
        Assert.Equal("ESP32", response.Device.Platform);
        Assert.Equal("esp32-devkit-v1", response.Device.BoardType);
    }

    [Fact]
    public async Task Provisioned_device_starts_offline_and_can_authenticate_before_first_heartbeat()
    {
        await using var db = CreateDb();
        var controller = CreateManagementController(db, allow: true);

        var result = await controller.ProvisionDevice(new IotDeviceProvisionRequest
        {
            DeviceId = "datalogger-esp32-auth-001",
            Name = "DataLogger ESP32 auth",
            BoardType = "esp32-devkit-v1"
        });

        var created = Assert.IsType<CreatedAtActionResult>(result);
        var response = Assert.IsType<IotDeviceProvisionResponse>(created.Value);
        var device = await db.IotDeviceAgents.SingleAsync();

        Assert.Equal(IotDeviceStatus.Offline, device.Status);

        var credentials = new IotDeviceCredentialService(db);
        var authenticated = await credentials.AuthenticateAsync(response.DeviceKey);
        Assert.NotNull(authenticated);
        Assert.Equal(device.Id, authenticated.Device.Id);
    }

    [Fact]
    public async Task Ota_assignment_rejects_incompatible_targets_and_creates_queued_job_for_compatible_device()
    {
        await using var db = CreateDb();
        var controller = CreateManagementController(db, allow: true);
        var compatible = new IotDeviceAgent
        {
            Id = Guid.NewGuid(),
            DeviceId = "esp8266-compatible",
            Name = "Compatible",
            BoardType = "esp8266-node",
            IsActive = true
        };
        var incompatible = new IotDeviceAgent
        {
            Id = Guid.NewGuid(),
            DeviceId = "mega-incompatible",
            Name = "Mega",
            BoardType = "mega2560-esp8266",
            IsActive = true
        };
        var firmware = new IotFirmwarePackage
        {
            Id = Guid.NewGuid(),
            PackageName = "ESP8266",
            Version = "2.0.0",
            TargetMcu = "ESP8266",
            CompatibleBoardProfilesJson = "[\"esp8266-node\"]",
            CompatibleHardwareRevisionsJson = "[]",
            FileName = "firmware.bin",
            StoragePath = "firmware.bin",
            SizeBytes = 10,
            Sha256 = "hash"
        };
        db.IotDeviceAgents.AddRange(compatible, incompatible);
        db.IotFirmwarePackages.Add(firmware);
        await db.SaveChangesAsync();

        var rejected = await controller.CreateOta(new IotOtaCreateRequest
        {
            FirmwareId = firmware.Id,
            DeviceIds = new[] { incompatible.DeviceId }
        });
        Assert.IsType<BadRequestObjectResult>(rejected);

        var accepted = await controller.CreateOta(new IotOtaCreateRequest
        {
            FirmwareId = firmware.Id,
            DeviceIds = new[] { compatible.DeviceId }
        });
        Assert.IsType<OkObjectResult>(accepted);
        var job = await db.IotOtaJobs.SingleAsync();
        Assert.Equal(IotOtaStatus.Queued, job.Status);
        Assert.Equal(compatible.Id, job.DeviceAgentId);
    }

    [Fact]
    public async Task Ota_assignment_accepts_esp32_package_for_awlcr_board()
    {
        await using var db = CreateDb();
        var controller = CreateManagementController(db, allow: true);
        var device = new IotDeviceAgent
        {
            Id = Guid.NewGuid(),
            DeviceId = "AWLCR-002",
            Name = "AWLCR-002",
            DeviceType = "AWLCR_ESP32",
            Platform = "ESP32",
            BoardType = "esp32-devkit-v1",
            IsActive = true
        };
        var firmware = new IotFirmwarePackage
        {
            Id = Guid.NewGuid(),
            PackageName = "AWLCR EnvMonitor",
            Version = "1.1.2",
            TargetMcu = "ESP32",
            CompatibleBoardProfilesJson = "[\"esp32-devkit-v1\"]",
            CompatibleHardwareRevisionsJson = "[]",
            FileName = "AWLCR_ESP32_EnvMonitor.ino.bin",
            StoragePath = "AWLCR_ESP32_EnvMonitor.ino.bin",
            SizeBytes = 1186112,
            Sha256 = "hash"
        };
        db.IotDeviceAgents.Add(device);
        db.IotFirmwarePackages.Add(firmware);
        await db.SaveChangesAsync();

        var accepted = await controller.CreateOta(new IotOtaCreateRequest
        {
            FirmwareId = firmware.Id,
            DeviceIds = new[] { device.DeviceId }
        });

        Assert.IsType<OkObjectResult>(accepted);
        var job = await db.IotOtaJobs.SingleAsync();
        Assert.Equal(IotOtaStatus.Queued, job.Status);
        Assert.Equal(device.Id, job.DeviceAgentId);
    }

    [Fact]
    public async Task Device_scoped_ota_events_require_order_and_exact_post_reboot_version()
    {
        await using var db = CreateDb();
        var credentials = new IotDeviceCredentialService(db);
        var device = new IotDeviceAgent
        {
            Id = Guid.NewGuid(),
            DeviceId = "esp8266-ota",
            Name = "OTA device",
            BoardType = "esp8266-node",
            IsActive = true
        };
        var material = credentials.Create();
        db.IotDeviceAgents.Add(device);
        db.IotDeviceCredentials.Add(new IotDeviceCredential
        {
            Id = Guid.NewGuid(),
            DeviceAgentId = device.Id,
            KeyPrefix = material.Prefix,
            Salt = material.Salt,
            KeyHash = material.Hash
        });
        var firmware = new IotFirmwarePackage
        {
            Id = Guid.NewGuid(),
            PackageName = "ESP8266",
            Version = "2.0.0",
            TargetMcu = "ESP8266",
            CompatibleBoardProfilesJson = "[\"esp8266-node\"]",
            CompatibleHardwareRevisionsJson = "[]",
            FileName = "firmware.bin",
            StoragePath = "firmware.bin",
            SizeBytes = 10,
            Sha256 = "hash"
        };
        var job = new IotOtaJob
        {
            Id = Guid.NewGuid(),
            DeviceAgentId = device.Id,
            FirmwarePackageId = firmware.Id,
            FirmwarePackage = firmware
        };
        db.IotFirmwarePackages.Add(firmware);
        db.IotOtaJobs.Add(job);
        await db.SaveChangesAsync();

        var agent = new IotAgentController(
            db,
            credentials,
            new IotDiscoveryRegistry(TimeProvider.System),
            Options.Create(new IotDeviceOptions()),
            NullLogger<IotAgentController>.Instance);
        agent.ControllerContext = new ControllerContext { HttpContext = new DefaultHttpContext() };
        agent.Request.Headers["X-Device-Key"] = material.PlaintextKey;

        var skipped = await agent.RecordOtaEvent(job.Id, new IotOtaEventRequest
        {
            DeviceId = device.DeviceId,
            EventType = IotOtaEventType.Installing,
            Progress = 75,
            OccurredAt = DateTimeOffset.UtcNow
        });
        Assert.IsType<ConflictObjectResult>(skipped);

        foreach (var (eventType, progress) in new[]
        {
            (IotOtaEventType.Downloading, 0),
            (IotOtaEventType.Verifying, 45),
            (IotOtaEventType.Installing, 75),
            (IotOtaEventType.Rebooting, 100),
            (IotOtaEventType.WaitingConfirmation, 100)
        })
        {
            var response = await agent.RecordOtaEvent(job.Id, new IotOtaEventRequest
            {
                DeviceId = device.DeviceId,
                EventType = eventType,
                Progress = progress,
                OccurredAt = DateTimeOffset.UtcNow
            });
            Assert.IsType<OkObjectResult>(response);
        }

        var mismatch = await agent.ConfirmOta(job.Id, new IotOtaConfirmRequest
        {
            DeviceId = device.DeviceId,
            ReportedFirmwareVersion = "1.9.9",
            ReportedAt = DateTimeOffset.UtcNow
        });
        Assert.IsType<ConflictObjectResult>(mismatch);
        Assert.Equal(IotOtaStatus.Failed, await db.IotOtaJobs.Select(x => x.Status).SingleAsync());

        var successJob = new IotOtaJob
        {
            Id = Guid.NewGuid(),
            DeviceAgentId = device.Id,
            FirmwarePackageId = firmware.Id,
            Status = IotOtaStatus.WaitingConfirmation,
            Progress = 100,
            FirmwarePackage = firmware
        };
        db.IotOtaJobs.Add(successJob);
        await db.SaveChangesAsync();

        var success = await agent.ConfirmOta(successJob.Id, new IotOtaConfirmRequest
        {
            DeviceId = device.DeviceId,
            ReportedFirmwareVersion = "2.0.0",
            ReportedAt = DateTimeOffset.UtcNow
        });
        Assert.IsType<OkObjectResult>(success);
        Assert.Equal(IotOtaStatus.Succeeded, await db.IotOtaJobs
            .Where(x => x.Id == successJob.Id)
            .Select(x => x.Status)
            .SingleAsync());

        var repeatedSuccess = await agent.ConfirmOta(successJob.Id, new IotOtaConfirmRequest
        {
            DeviceId = device.DeviceId,
            ReportedFirmwareVersion = "2.0.0",
            ReportedAt = DateTimeOffset.UtcNow
        });
        Assert.IsType<OkObjectResult>(repeatedSuccess);
    }

    [Fact]
    public async Task Firmware_download_is_limited_to_the_assigned_device_job()
    {
        var root = Path.Combine(Path.GetTempPath(), $"apihelpdesk-download-{Guid.NewGuid():N}");
        Directory.CreateDirectory(root);
        try
        {
            await using var db = CreateDb();
            var credentials = new IotDeviceCredentialService(db);
            var first = new IotDeviceAgent
            {
                Id = Guid.NewGuid(),
                DeviceId = "esp8266-download-1",
                Name = "Download 1",
                BoardType = "esp8266-node",
                IsActive = true
            };
            var second = new IotDeviceAgent
            {
                Id = Guid.NewGuid(),
                DeviceId = "esp8266-download-2",
                Name = "Download 2",
                BoardType = "esp8266-node",
                IsActive = true
            };
            var firstMaterial = credentials.Create();
            var secondMaterial = credentials.Create();
            db.IotDeviceAgents.AddRange(first, second);
            db.IotDeviceCredentials.AddRange(
                new IotDeviceCredential
                {
                    Id = Guid.NewGuid(), DeviceAgentId = first.Id, KeyPrefix = firstMaterial.Prefix,
                    Salt = firstMaterial.Salt, KeyHash = firstMaterial.Hash
                },
                new IotDeviceCredential
                {
                    Id = Guid.NewGuid(), DeviceAgentId = second.Id, KeyPrefix = secondMaterial.Prefix,
                    Salt = secondMaterial.Salt, KeyHash = secondMaterial.Hash
                });
            var package = new IotFirmwarePackage
            {
                Id = Guid.NewGuid(),
                PackageName = "ESP8266",
                Version = "3.0.0",
                TargetMcu = "ESP8266",
                CompatibleBoardProfilesJson = "[\"esp8266-node\"]",
                CompatibleHardwareRevisionsJson = "[]",
                FileName = "firmware.bin",
                StoragePath = "stored.bin",
                SizeBytes = 3,
                Sha256 = "hash"
            };
            db.IotFirmwarePackages.Add(package);
            db.IotOtaJobs.Add(new IotOtaJob
            {
                Id = Guid.NewGuid(),
                DeviceAgentId = second.Id,
                FirmwarePackageId = package.Id,
                FirmwarePackage = package
            });
            await db.SaveChangesAsync();
            await File.WriteAllBytesAsync(Path.Combine(root, package.StoragePath), new byte[] { 1, 2, 3 });

            var service = new IotFirmwareService(db, new IotFirmwareOptions { StoragePath = root });
            var agent = new IotAgentController(db, credentials, new IotDiscoveryRegistry(TimeProvider.System), Options.Create(new IotDeviceOptions()), NullLogger<IotAgentController>.Instance, service);
            agent.ControllerContext = new ControllerContext { HttpContext = new DefaultHttpContext() };
            agent.Request.Headers["X-Device-Key"] = firstMaterial.PlaintextKey;

            var denied = await agent.DownloadFirmware(package.Id);
            Assert.IsType<ForbidResult>(denied);

            db.IotOtaJobs.Add(new IotOtaJob
            {
                Id = Guid.NewGuid(),
                DeviceAgentId = first.Id,
                FirmwarePackageId = package.Id,
                FirmwarePackage = package
            });
            await db.SaveChangesAsync();
            var allowed = await agent.DownloadFirmware(package.Id);
            Assert.IsType<PhysicalFileResult>(allowed);
        }
        finally
        {
            if (Directory.Exists(root))
                Directory.Delete(root, recursive: true);
        }
    }

    [Fact]
    public async Task Withdrawn_firmware_is_rejected_for_new_ota_assignment()
    {
        await using var db = CreateDb();
        var controller = CreateManagementController(db, allow: true);
        var device = new IotDeviceAgent
        {
            Id = Guid.NewGuid(),
            DeviceId = "esp32-withdrawn",
            Name = "Withdrawn target",
            BoardType = "esp32-devkit-v1",
            IsActive = true
        };
        var firmware = new IotFirmwarePackage
        {
            Id = Guid.NewGuid(),
            PackageName = "AWLCR LITE",
            Version = "1.0.5",
            TargetMcu = "ESP32",
            CompatibleBoardProfilesJson = "[\"esp32-devkit-v1\"]",
            CompatibleHardwareRevisionsJson = "[]",
            FileName = "firmware.bin",
            StoragePath = "firmware.bin",
            SizeBytes = 10,
            Sha256 = "hash",
            Status = "Active"
        };
        db.IotDeviceAgents.Add(device);
        db.IotFirmwarePackages.Add(firmware);
        await db.SaveChangesAsync();

        var withdrawn = await controller.UpdateFirmwareStatus(firmware.Id, new IotFirmwareStatusRequest
        {
            Status = "Withdrawn"
        });
        Assert.IsType<OkObjectResult>(withdrawn);
        Assert.Equal("Withdrawn", await db.IotFirmwarePackages.Select(x => x.Status).SingleAsync());

        var rejected = await controller.CreateOta(new IotOtaCreateRequest
        {
            FirmwareId = firmware.Id,
            DeviceIds = new[] { device.DeviceId }
        });
        var conflict = Assert.IsType<ConflictObjectResult>(rejected);
        Assert.Contains("ditarik", JsonSerializer.Serialize(conflict.Value), StringComparison.OrdinalIgnoreCase);
        Assert.Empty(await db.IotOtaJobs.ToListAsync());
    }

    [Fact]
    public async Task Owner_assignment_history_records_changes_and_release()
    {
        await using var db = CreateDb();
        var controller = CreateManagementController(db, allow: true);

        var provisioned = await controller.ProvisionDevice(new IotDeviceProvisionRequest
        {
            DeviceId = "datalogger-owner-001",
            Name = "DataLogger Owner",
            BoardType = "esp32-devkit-v1",
            OwnerType = "divisi",
            OwnerId = "wad",
            OwnerLabel = "Divisi WAD"
        });
        var created = Assert.IsType<CreatedAtActionResult>(provisioned);
        var response = Assert.IsType<IotDeviceProvisionResponse>(created.Value);
        Assert.Equal("Divisi WAD", response.Device.OwnerLabel);

        var initial = await db.IotDeviceAssignments.SingleAsync();
        Assert.Null(initial.EndedAt);
        Assert.Equal("Divisi WAD", initial.OwnerLabel);

        var changed = await controller.UpdateDevice("datalogger-owner-001", new IotDeviceUpdateRequest
        {
            Name = "DataLogger Owner",
            OwnerType = "wilayah",
            OwnerId = "wilayah-1",
            OwnerLabel = "Wilayah 1",
            OwnerNote = "Pindah tanggung jawab"
        });
        Assert.IsType<OkObjectResult>(changed);

        var afterChange = await db.IotDeviceAssignments
            .OrderBy(x => x.StartedAt)
            .ToListAsync();
        Assert.Equal(2, afterChange.Count);
        Assert.NotNull(afterChange[0].EndedAt);
        Assert.Null(afterChange[1].EndedAt);
        Assert.Equal("Wilayah 1", afterChange[1].OwnerLabel);
        Assert.Equal("Pindah tanggung jawab", afterChange[1].Notes);

        var released = await controller.UpdateDevice("datalogger-owner-001", new IotDeviceUpdateRequest
        {
            Name = "DataLogger Owner",
            OwnerType = ""
        });
        Assert.IsType<OkObjectResult>(released);
        var device = await db.IotDeviceAgents.SingleAsync();
        Assert.Null(device.OwnerType);
        Assert.Null(device.OwnerLabel);
        Assert.All(await db.IotDeviceAssignments.ToListAsync(), item => Assert.NotNull(item.EndedAt));

        var history = await controller.GetAssignments("datalogger-owner-001");
        var ok = Assert.IsType<OkObjectResult>(history);
        var assignments = Assert.IsAssignableFrom<IEnumerable<IotDeviceAssignmentDto>>(ok.Value).ToList();
        Assert.Equal(2, assignments.Count);
        Assert.All(assignments, item => Assert.False(item.IsCurrent));
    }

    [Fact]
    public async Task Management_claim_code_returns_one_time_code_for_active_device()
    {
        await using var db = CreateDb();
        var controller = CreateManagementController(db, allow: true);
        var device = new IotDeviceAgent
        {
            Id = Guid.NewGuid(),
            DeviceId = "esp32-claim-code",
            Name = "Claim code device",
            BoardType = "esp32-devkit-v1",
            IsActive = true
        };
        db.IotDeviceAgents.Add(device);
        await db.SaveChangesAsync();

        var response = await controller.CreateClaimCode(device.DeviceId);

        var ok = Assert.IsType<OkObjectResult>(response);
        var claim = Assert.IsType<IotDeviceClaimCodeResponse>(ok.Value);
        Assert.Equal(device.DeviceId, claim.DeviceId);
        Assert.StartsWith("clm_", claim.ClaimCode, StringComparison.Ordinal);
        Assert.True(claim.ExpiresAt > DateTimeOffset.UtcNow);
        Assert.Single(await db.IotProvisioningClaims.ToListAsync());
    }

    private static IotManagementController CreateManagementController(AppDbContext db, bool allow)
    {
        var credentials = new IotDeviceCredentialService(db);
        var firmware = new IotFirmwareService(db, new IotFirmwareOptions
        {
            StoragePath = Path.Combine(Path.GetTempPath(), $"apihelpdesk-management-{Guid.NewGuid():N}")
        });
        var loggerDbOptions = new DbContextOptionsBuilder<MyKTTATestDbContext>()
            .UseInMemoryDatabase($"logger-test-{Guid.NewGuid():N}")
            .Options;
        var loggerDb = new MyKTTATestDbContext(loggerDbOptions);
        var controller = new IotManagementController(
            db,
            loggerDb,
            new FakePermissionService(allow),
            credentials,
            firmware,
            new FakeMqttPublisher(),
            new IotDiscoveryRegistry(TimeProvider.System),
            new ConfigurationBuilder().Build(),
            Options.Create(new IotMqttOptions()),
            NullLogger<IotManagementController>.Instance);
        controller.ControllerContext = new ControllerContext
        {
            HttpContext = new DefaultHttpContext
            {
                User = new ClaimsPrincipal(new ClaimsIdentity("test"))
            }
        };
        return controller;
    }

    private static AppDbContext CreateDb() =>
        new(new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString())
            .Options);

    private sealed class FakeMqttPublisher : IIotMqttPublisher
    {
        public bool IsConnected => true;

        public Task<bool> PublishOtaCommandAsync(
            string deviceId,
            IReadOnlyDictionary<string, object?> payload,
            CancellationToken cancellationToken = default) => Task.FromResult(true);

        public Task<bool> PublishDeviceCommandAsync(
            string deviceId,
            IReadOnlyDictionary<string, object?> payload,
            CancellationToken cancellationToken = default) => Task.FromResult(true);
    }

    private sealed class FakePermissionService(bool allow) : IPermissionService
    {
        public Task<bool> IsSuperAdminAsync(ClaimsPrincipal principal) => Task.FromResult(false);

        public Task<bool> HasPermissionAsync(ClaimsPrincipal principal, string menuCode, MenuPermission permission) =>
            Task.FromResult(allow);

        public Task<CurrentMenuPermissionDto?> GetPermissionsAsync(ClaimsPrincipal principal, string menuCode) =>
            Task.FromResult<CurrentMenuPermissionDto?>(null);
    }
}
