using System.Security.Claims;
using System.Text.Json;
using AuthUtility.Api.IoT;
using AuthUtility.Application.DTOs.IoT;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/iot/management")]
public sealed class IotManagementController(
    AppDbContext db,
    MyKTTATestDbContext loggerDb,
    IPermissionService permissions,
    IIotDeviceCredentialService credentials,
    IotFirmwareService firmware,
    IIotMqttPublisher mqttPublisher,
    IotDiscoveryRegistry discoveries,
    IConfiguration configuration,
    Microsoft.Extensions.Options.IOptions<IotMqttOptions> mqttOptions,
    ILogger<IotManagementController> logger,
    IotProvisioningService? provisioning = null
) : ControllerBase
{
    [HttpGet("devices")]
    public async Task<IActionResult> ListDevices()
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();

        var devices = await db.IotDeviceAgents
            .AsNoTracking()
            .OrderBy(x => x.Name)
            .ToListAsync(HttpContext.RequestAborted);

        var loggerMap = await LoadLoggerMap(HttpContext.RequestAborted);

        return Ok(devices.Select(device =>
        {
            var dto = ToDeviceDto(device);
            string? loggerCode = null;
            string? loggerName = null;
            if (device.LoggerId.HasValue && loggerMap.TryGetValue(device.LoggerId.Value, out var loggerInfo))
            {
                loggerCode = loggerInfo.Code;
                loggerName = loggerInfo.Name;
            }
            return new
            {
                dto.Id,
                dto.DeviceId,
                dto.Name,
                dto.DeviceType,
                dto.Platform,
                dto.BoardType,
                dto.BoardRevision,
                dto.Location,
                dto.Description,
                dto.LoggerId,
                loggerCode,
                loggerName,
                dto.ChipId,
                dto.MacAddress,
                dto.OwnerType,
                dto.OwnerId,
                dto.OwnerLabel,
                dto.Status,
                dto.IsActive,
                dto.LastSeenAt,
                dto.LastFirmwareVersion,
                dto.LastIpAddress,
                dto.LastRssi,
                dto.LastUptimeSeconds,
                dto.LastBatteryVolt,
                dto.Capabilities
            };
        }));
    }

    [HttpGet("discoveries")]
    public async Task<IActionResult> ListDiscoveries()
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();

        var candidates = discoveries.Snapshot();
        if (candidates.Count == 0)
            return Ok(Array.Empty<IotDiscoveredDevice>());

        var registeredDeviceIds = await db.IotDeviceAgents
            .AsNoTracking()
            .Select(x => x.DeviceId)
            .ToListAsync(HttpContext.RequestAborted);
        var registered = new HashSet<string>(registeredDeviceIds, StringComparer.OrdinalIgnoreCase);

        return Ok(candidates.Where(entry => !registered.Contains(entry.DeviceId)));
    }

    [HttpGet("loggers")]
    public async Task<IActionResult> ListLoggers()
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();

        var loggers = await LoadLoggerMap(HttpContext.RequestAborted);
        return Ok(loggers.Select(kvp => new { id = kvp.Key, code = kvp.Value.Code, name = kvp.Value.Name }));
    }

    [HttpPost("devices")]
    public async Task<IActionResult> ProvisionDevice([FromBody] IotDeviceProvisionRequest request)
    {
        if (!await HasAccess(MenuPermission.Create))
            return Forbid();
        if (string.IsNullOrWhiteSpace(request.DeviceId) || string.IsNullOrWhiteSpace(request.Name))
            return BadRequest(new { message = "deviceId dan name wajib diisi." });

        var deviceId = request.DeviceId.Trim();
        var exists = await db.IotDeviceAgents
            .AnyAsync(x => x.DeviceId.ToLower() == deviceId.ToLower(), HttpContext.RequestAborted);
        if (exists)
            return Conflict(new { message = "deviceId sudah terdaftar." });

        var discovered = discoveries.Find(deviceId);
        var boardType = !string.IsNullOrWhiteSpace(request.BoardType)
            ? request.BoardType.Trim()
            : discovered?.BoardType ?? "";
        var boardRevision = !string.IsNullOrWhiteSpace(request.BoardRevision)
            ? request.BoardRevision.Trim()
            : discovered?.BoardRevision ?? "";

        var ownerType = CleanText(request.OwnerType, 64);
        var ownerId = CleanText(request.OwnerId, 128);
        var ownerLabel = CleanText(request.OwnerLabel, 200);
        if (ownerType is not null && ownerLabel is null)
            return BadRequest(new { message = "Nama pemilik wajib diisi jika tipe pemilik diisi." });

        var now = DateTimeOffset.UtcNow;
        var hardware = HardwareIdentityForBoard(boardType);
        var device = new IotDeviceAgent
        {
            Id = Guid.NewGuid(),
            DeviceId = deviceId,
            Name = request.Name.Trim(),
            DeviceType = hardware?.DeviceType
                ?? (string.IsNullOrWhiteSpace(request.DeviceType) ? "ESP8266" : request.DeviceType.Trim()),
            Platform = hardware?.Platform
                ?? (string.IsNullOrWhiteSpace(request.Platform) ? "ESP8266" : request.Platform.Trim()),
            BoardType = boardType,
            BoardRevision = boardRevision,
            Location = request.Location.Trim(),
            Description = string.IsNullOrWhiteSpace(request.Description) ? null : request.Description.Trim(),
            LoggerId = request.LoggerId,
            ChipId = discovered?.ChipId,
            MacAddress = discovered?.MacAddress,
            OwnerType = ownerType,
            OwnerId = ownerType is null ? null : ownerId,
            OwnerLabel = ownerLabel,
            // Perangkat baru harus bisa melakukan heartbeat pertama. Status
            // Disabled ditujukan untuk perangkat yang sengaja dinonaktifkan;
            // provisioning sendiri bukan tindakan disable.
            Status = IotDeviceStatus.Offline,
            IsActive = true,
            CapabilitiesJson = discovered?.Capabilities.GetRawText(),
            CreatedAt = now,
            UpdatedAt = now
        };
        var material = credentials.Create();

        db.IotDeviceAgents.Add(device);
        if (ownerType is not null && ownerLabel is not null)
        {
            db.IotDeviceAssignments.Add(new IotDeviceAssignment
            {
                Id = Guid.NewGuid(),
                DeviceAgentId = device.Id,
                OwnerType = ownerType,
                OwnerId = ownerId,
                OwnerLabel = ownerLabel,
                CreatedBy = CurrentUserId(),
                StartedAt = now
            });
        }
        db.IotDeviceCredentials.Add(new IotDeviceCredential
        {
            Id = Guid.NewGuid(),
            DeviceAgentId = device.Id,
            KeyPrefix = material.Prefix,
            Salt = material.Salt,
            KeyHash = material.Hash,
            CreatedAt = now
        });
        db.IotDeviceConfigurations.Add(new IotDeviceConfiguration
        {
            Id = Guid.NewGuid(),
            DeviceAgentId = device.Id,
            DesiredVersion = 1,
            DesiredJson = "{}",
            DesiredStatus = IotConfigurationStatus.Applied,
            DesiredUpdatedAt = now
        });
        AddActivity(device.Id, "device", discovered is null
            ? $"Perangkat {device.Name} diprovisioning."
            : $"Perangkat {device.Name} diprovisioning dari beacon discovery.");
        await db.SaveChangesAsync(HttpContext.RequestAborted);

        if (discovered is not null)
            discoveries.Remove(deviceId);

        var response = new IotDeviceProvisionResponse(ToDeviceDto(device), material.PlaintextKey);
        return CreatedAtAction(nameof(GetDevice), new { deviceId = device.DeviceId }, response);
    }

    [HttpGet("devices/{deviceId}")]
    public async Task<IActionResult> GetDevice(string deviceId)
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();

        var device = await FindDevice(deviceId);
        return device is null
            ? NotFound(new { message = "Perangkat tidak ditemukan." })
            : Ok(ToDeviceDto(device));
    }

    [HttpGet("devices/{deviceId}/assignments")]
    public async Task<IActionResult> GetAssignments(string deviceId)
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();

        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });

        var assignments = await db.IotDeviceAssignments
            .AsNoTracking()
            .Where(x => x.DeviceAgentId == device.Id)
            .OrderByDescending(x => x.StartedAt)
            .ToListAsync(HttpContext.RequestAborted);
        return Ok(assignments.Select(x => new IotDeviceAssignmentDto
        {
            Id = x.Id,
            OwnerType = x.OwnerType,
            OwnerId = x.OwnerId,
            OwnerLabel = x.OwnerLabel,
            Notes = x.Notes,
            CreatedBy = x.CreatedBy,
            StartedAt = x.StartedAt,
            EndedAt = x.EndedAt,
            IsCurrent = x.EndedAt is null
        }));
    }

    [HttpPatch("devices/{deviceId}")]
    public async Task<IActionResult> UpdateDevice(
        string deviceId,
        [FromBody] IotDeviceUpdateRequest request)
    {
        if (!await HasAccess(MenuPermission.Update))
            return Forbid();

        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });

        string? requestedOwnerType = null;
        string? requestedOwnerId = null;
        string? requestedOwnerLabel = null;
        if (request.OwnerType is not null)
        {
            requestedOwnerType = CleanText(request.OwnerType, 64);
            requestedOwnerId = CleanText(request.OwnerId, 128);
            requestedOwnerLabel = CleanText(request.OwnerLabel, 200);
            if (requestedOwnerType is not null && requestedOwnerLabel is null)
                return BadRequest(new { message = "Nama pemilik wajib diisi jika tipe pemilik diisi." });
        }

        if (!string.IsNullOrWhiteSpace(request.Name)) device.Name = request.Name.Trim();
        if (!string.IsNullOrWhiteSpace(request.BoardType))
        {
            device.BoardType = request.BoardType.Trim();
            var hardware = HardwareIdentityForBoard(device.BoardType);
            if (hardware is not null)
            {
                device.DeviceType = hardware.Value.DeviceType;
                device.Platform = hardware.Value.Platform;
            }
        }
        if (!string.IsNullOrWhiteSpace(request.BoardRevision)) device.BoardRevision = request.BoardRevision.Trim();
        if (!string.IsNullOrWhiteSpace(request.Location)) device.Location = request.Location.Trim();
        if (request.Description is not null) device.Description = request.Description.Trim();
        if (request.LoggerId.HasValue) device.LoggerId = request.LoggerId.Value;
        if (request.IsActive.HasValue)
        {
            device.IsActive = request.IsActive.Value;
            if (!device.IsActive)
                device.Status = IotDeviceStatus.Disabled;
        }
        var now = DateTimeOffset.UtcNow;
        if (request.OwnerType is not null)
        {
            var activeAssignments = await db.IotDeviceAssignments
                .Where(x => x.DeviceAgentId == device.Id && x.EndedAt == null)
                .ToListAsync(HttpContext.RequestAborted);
            if (requestedOwnerType is null)
            {
                var hadOwner = device.OwnerType is not null;
                device.OwnerType = null;
                device.OwnerId = null;
                device.OwnerLabel = null;
                foreach (var assignment in activeAssignments)
                    assignment.EndedAt = now;
                if (hadOwner)
                    AddActivity(device.Id, "device", $"Kepemilikan perangkat {device.Name} dilepas.");
            }
            else if (!string.Equals(device.OwnerType, requestedOwnerType, StringComparison.OrdinalIgnoreCase)
                || !string.Equals(device.OwnerId, requestedOwnerId, StringComparison.OrdinalIgnoreCase)
                || !string.Equals(device.OwnerLabel, requestedOwnerLabel, StringComparison.Ordinal))
            {
                foreach (var assignment in activeAssignments)
                    assignment.EndedAt = now;
                device.OwnerType = requestedOwnerType;
                device.OwnerId = requestedOwnerId;
                device.OwnerLabel = requestedOwnerLabel;
                db.IotDeviceAssignments.Add(new IotDeviceAssignment
                {
                    Id = Guid.NewGuid(),
                    DeviceAgentId = device.Id,
                    OwnerType = requestedOwnerType,
                    OwnerId = requestedOwnerId,
                    OwnerLabel = requestedOwnerLabel!,
                    Notes = CleanText(request.OwnerNote, 500),
                    CreatedBy = CurrentUserId(),
                    StartedAt = now
                });
                AddActivity(device.Id, "device", $"Kepemilikan perangkat {device.Name} diubah ke {requestedOwnerLabel}.");
            }
        }
        device.UpdatedAt = now;
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return Ok(ToDeviceDto(device));
    }

    [HttpPost("devices/{deviceId}/claim-code")]
    public async Task<IActionResult> CreateClaimCode(string deviceId)
    {
        if (!await HasAccess(MenuPermission.Update))
            return Forbid();

        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });
        if (!device.IsActive || device.Status == IotDeviceStatus.Disabled)
            return Conflict(new { message = "Perangkat nonaktif tidak dapat diklaim. Aktifkan kembali terlebih dahulu." });

        var service = provisioning ?? new IotProvisioningService(db, credentials);
        var claim = await service.CreateClaimAsync(device, CurrentUserId(), HttpContext.RequestAborted);
        AddActivity(device.Id, "device", $"Kode klaim baru diterbitkan untuk {device.Name}.");
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return Ok(new IotDeviceClaimCodeResponse(device.Id, device.DeviceId, claim.ClaimCode, claim.ExpiresAt));
    }

    [HttpPost("devices/{deviceId}/rotate-key")]
    public async Task<IActionResult> RotateDeviceKey(string deviceId)
    {
        if (!await HasAccess(MenuPermission.Update))
            return Forbid();

        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });
        if (!device.IsActive || device.Status == IotDeviceStatus.Disabled)
            return Conflict(new { message = "Perangkat nonaktif tidak dapat berotasi kunci." });

        var published = await mqttPublisher.PublishDeviceCommandAsync(
            device.DeviceId,
            new Dictionary<string, object?> { ["command"] = "rotate_key" },
            HttpContext.RequestAborted);
        if (!published)
            return StatusCode(StatusCodes.Status503ServiceUnavailable, new
            {
                message = "MQTT bridge belum terhubung; perintah rotasi kunci belum terkirim. Coba lagi setelah perangkat online."
            });

        AddActivity(device.Id, "device", $"Perintah rotasi kunci dikirim ke {device.Name}.");
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return Accepted(new { deviceId = device.DeviceId, message = "Perintah rotasi kunci dikirim ke perangkat." });
    }

    [HttpDelete("devices/{deviceId}")]
    public async Task<IActionResult> DeleteDevice(string deviceId)
    {
        if (!await HasAccess(MenuPermission.Delete))
            return Forbid();

        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });

        device.IsActive = false;
        device.Status = IotDeviceStatus.Disabled;
        device.UpdatedAt = DateTimeOffset.UtcNow;
        foreach (var credential in device.Credentials)
            credential.RevokedAt = DateTimeOffset.UtcNow;
        foreach (var job in await db.IotOtaJobs
                     .Where(x => x.DeviceAgentId == device.Id
                         && x.Status != IotOtaStatus.Succeeded
                         && x.Status != IotOtaStatus.Failed)
                     .ToListAsync(HttpContext.RequestAborted))
        {
            job.Status = IotOtaStatus.Failed;
            job.FailureReason = "Perangkat dinonaktifkan operator.";
            job.LastActivityAt = DateTimeOffset.UtcNow;
        }

        AddActivity(device.Id, "device", $"Perangkat {device.Name} dinonaktifkan.");
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return NoContent();
    }

    [HttpGet("devices/{deviceId}/reports")]
    public async Task<IActionResult> GetReports(string deviceId, [FromQuery] int take = 100)
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();
        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });

        take = Math.Clamp(take, 1, 500);
        var reports = await db.IotDeviceReports
            .AsNoTracking()
            .Where(x => x.DeviceAgentId == device.Id)
            .OrderByDescending(x => x.ReceivedAt)
            .Take(take)
            .Select(x => new
            {
                x.Id,
                x.Kind,
                x.DeviceTimestamp,
                x.ReceivedAt,
                x.FirmwareVersion,
                x.PayloadJson,
                x.PayloadHash
            })
            .ToListAsync(HttpContext.RequestAborted);
        return Ok(reports);
    }

    // Riwayat MQTT produksi (read-only) untuk tab Payload Inspector mode "Terkirim".
    // Hanya membaca laporan Kind = mqtt-telemetry, tidak menulis apa pun.
    [HttpGet("devices/{deviceId}/telemetry-history")]
    public async Task<IActionResult> GetTelemetryHistory(
        string deviceId,
        [FromQuery] DateTimeOffset? from,
        [FromQuery] DateTimeOffset? to,
        [FromQuery] int take = 200)
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();
        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });

        var until = to ?? DateTimeOffset.UtcNow;
        var since = from ?? until.AddHours(-1);
        if (since > until)
            (since, until) = (until, since);

        take = Math.Clamp(take, 1, 500);
        var reports = await db.IotDeviceReports
            .AsNoTracking()
            .Where(x => x.DeviceAgentId == device.Id
                && x.Kind == "mqtt-telemetry"
                && x.ReceivedAt >= since
                && x.ReceivedAt <= until)
            .OrderByDescending(x => x.ReceivedAt)
            .Take(take)
            .Select(x => new
            {
                x.Id,
                x.DeviceTimestamp,
                x.ReceivedAt,
                x.FirmwareVersion,
                x.PayloadJson,
                x.PayloadHash
            })
            .ToListAsync(HttpContext.RequestAborted);

        return Ok(new
        {
            deviceId,
            from = since,
            to = until,
            count = reports.Count,
            items = reports
        });
    }

    [HttpGet("devices/{deviceId}/configuration")]
    public async Task<IActionResult> GetConfiguration(string deviceId)
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();
        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });

        var configuration = await db.IotDeviceConfigurations
            .AsNoTracking()
            .SingleOrDefaultAsync(x => x.DeviceAgentId == device.Id, HttpContext.RequestAborted);
        return configuration is null
            ? NotFound(new { message = "Konfigurasi perangkat belum tersedia." })
            : Ok(ToConfigurationDto(configuration));
    }

    [HttpPut("devices/{deviceId}/configuration")]
    public async Task<IActionResult> SaveConfiguration(
        string deviceId,
        [FromBody] IotConfigurationSaveRequest request)
    {
        if (!await HasAccess(MenuPermission.Update))
            return Forbid();
        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });

        var configuration = await db.IotDeviceConfigurations
            .SingleOrDefaultAsync(x => x.DeviceAgentId == device.Id, HttpContext.RequestAborted);
        var now = DateTimeOffset.UtcNow;
        var desiredJson = request.Configuration.ValueKind == JsonValueKind.Undefined
            ? "{}"
            : request.Configuration.GetRawText();
        if (configuration is null)
        {
            configuration = new IotDeviceConfiguration
            {
                Id = Guid.NewGuid(),
                DeviceAgentId = device.Id,
                DesiredVersion = 1,
                DesiredJson = desiredJson,
                DesiredStatus = IotConfigurationStatus.Pending,
                DesiredUpdatedAt = now
            };
            db.IotDeviceConfigurations.Add(configuration);
        }
        else
        {
            configuration.DesiredVersion++;
            configuration.DesiredJson = desiredJson;
            configuration.DesiredStatus = IotConfigurationStatus.Pending;
            configuration.DesiredUpdatedAt = now;
            configuration.RejectionReason = null;
        }

        AddActivity(device.Id, "configuration", $"Konfigurasi {device.Name} diperbarui.");
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return Ok(ToConfigurationDto(configuration));
    }

    [HttpGet("sensor-types")]
    public async Task<IActionResult> ListSensorTypes()
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();
        var types = await db.IotSensorTypes.AsNoTracking().OrderBy(x => x.Name).ToListAsync(HttpContext.RequestAborted);
        return Ok(types.Select(ToSensorTypeDto));
    }

    [HttpPost("sensor-types")]
    public async Task<IActionResult> CreateSensorType([FromBody] IotSensorTypeRequest request)
    {
        if (!await HasAccess(MenuPermission.Create))
            return Forbid();
        if (string.IsNullOrWhiteSpace(request.Code) || string.IsNullOrWhiteSpace(request.Name))
            return BadRequest(new { message = "Code dan name sensor type wajib diisi." });
        var code = request.Code.Trim();
        if (await db.IotSensorTypes.AnyAsync(x => x.Code.ToLower() == code.ToLower(), HttpContext.RequestAborted))
            return Conflict(new { message = "Code sensor type sudah digunakan." });

        var sensorType = new IotSensorType
        {
            Id = Guid.NewGuid(),
            Code = code,
            Name = request.Name.Trim(),
            Model = request.Model?.Trim(),
            Protocol = request.Protocol.Trim(),
            Unit = request.Unit.Trim(),
            ParametersJson = ToJson(request.Parameters),
            PinRequirementsJson = ToJson(request.PinRequirements),
            DriverKey = request.DriverKey.Trim(),
            IsActive = request.IsActive,
            CreatedAt = DateTimeOffset.UtcNow,
            UpdatedAt = DateTimeOffset.UtcNow
        };
        db.IotSensorTypes.Add(sensorType);
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return CreatedAtAction(nameof(ListSensorTypes), sensorType.Id, ToSensorTypeDto(sensorType));
    }

    [HttpPatch("sensor-types/{sensorTypeId:guid}")]
    public async Task<IActionResult> UpdateSensorType(Guid sensorTypeId, [FromBody] IotSensorTypeRequest request)
    {
        if (!await HasAccess(MenuPermission.Update))
            return Forbid();
        var sensorType = await db.IotSensorTypes.FindAsync(new object[] { sensorTypeId }, HttpContext.RequestAborted);
        if (sensorType is null)
            return NotFound(new { message = "Sensor type tidak ditemukan." });
        sensorType.Name = request.Name.Trim();
        sensorType.Model = request.Model?.Trim();
        sensorType.Protocol = request.Protocol.Trim();
        sensorType.Unit = request.Unit.Trim();
        sensorType.ParametersJson = ToJson(request.Parameters);
        sensorType.PinRequirementsJson = ToJson(request.PinRequirements);
        sensorType.DriverKey = request.DriverKey.Trim();
        sensorType.IsActive = request.IsActive;
        sensorType.UpdatedAt = DateTimeOffset.UtcNow;
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return Ok(ToSensorTypeDto(sensorType));
    }

    [HttpDelete("sensor-types/{sensorTypeId:guid}")]
    public async Task<IActionResult> DeleteSensorType(Guid sensorTypeId)
    {
        if (!await HasAccess(MenuPermission.Delete))
            return Forbid();
        var sensorType = await db.IotSensorTypes.FindAsync(new object[] { sensorTypeId }, HttpContext.RequestAborted);
        if (sensorType is null)
            return NotFound(new { message = "Sensor type tidak ditemukan." });
        if (await db.IotDeviceSensors.AnyAsync(x => x.SensorTypeId == sensorTypeId, HttpContext.RequestAborted))
            return Conflict(new { message = "Sensor type masih dipakai perangkat." });
        db.IotSensorTypes.Remove(sensorType);
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return NoContent();
    }

    [HttpGet("devices/{deviceId}/sensors")]
    public async Task<IActionResult> ListDeviceSensors(string deviceId)
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();
        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });
        var sensors = await db.IotDeviceSensors
            .AsNoTracking()
            .Where(x => x.DeviceAgentId == device.Id)
            .OrderBy(x => x.Label)
            .ToListAsync(HttpContext.RequestAborted);
        return Ok(sensors.Select(ToDeviceSensorDto));
    }

    [HttpPost("devices/{deviceId}/sensors")]
    public async Task<IActionResult> CreateDeviceSensor(string deviceId, [FromBody] IotDeviceSensorRequest request)
    {
        if (!await HasAccess(MenuPermission.Create))
            return Forbid();
        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });
        var type = await db.IotSensorTypes.FindAsync(new object[] { request.SensorTypeId }, HttpContext.RequestAborted);
        if (type is null)
            return BadRequest(new { message = "Sensor type tidak ditemukan." });
        if (string.IsNullOrWhiteSpace(request.Label))
            return BadRequest(new { message = "Label sensor wajib diisi." });

        var sensor = new IotDeviceSensor
        {
            Id = Guid.NewGuid(),
            DeviceAgentId = device.Id,
            SensorTypeId = type.Id,
            Label = request.Label.Trim(),
            Protocol = request.Protocol.Trim(),
            Unit = request.Unit.Trim(),
            PinMappingsJson = ToJson(request.PinMappings),
            ReadIntervalSeconds = Math.Max(1, request.ReadIntervalSeconds),
            CalibrationJson = request.Calibration is { } calibration && calibration.ValueKind != JsonValueKind.Undefined
                ? calibration.GetRawText()
                : null,
            IsEnabled = request.IsEnabled,
            CreatedAt = DateTimeOffset.UtcNow,
            UpdatedAt = DateTimeOffset.UtcNow
        };
        db.IotDeviceSensors.Add(sensor);
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return Ok(ToDeviceSensorDto(sensor));
    }

    [HttpPatch("device-sensors/{sensorId:guid}")]
    public async Task<IActionResult> UpdateDeviceSensor(Guid sensorId, [FromBody] IotDeviceSensorRequest request)
    {
        if (!await HasAccess(MenuPermission.Update))
            return Forbid();
        var sensor = await db.IotDeviceSensors.FindAsync(new object[] { sensorId }, HttpContext.RequestAborted);
        if (sensor is null)
            return NotFound(new { message = "Pemasangan sensor tidak ditemukan." });
        sensor.Label = request.Label.Trim();
        sensor.Protocol = request.Protocol.Trim();
        sensor.Unit = request.Unit.Trim();
        sensor.PinMappingsJson = ToJson(request.PinMappings);
        sensor.ReadIntervalSeconds = Math.Max(1, request.ReadIntervalSeconds);
        sensor.CalibrationJson = request.Calibration is { } calibration && calibration.ValueKind != JsonValueKind.Undefined
            ? calibration.GetRawText()
            : null;
        sensor.IsEnabled = request.IsEnabled;
        sensor.UpdatedAt = DateTimeOffset.UtcNow;
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return Ok(ToDeviceSensorDto(sensor));
    }

    [HttpDelete("device-sensors/{sensorId:guid}")]
    public async Task<IActionResult> DeleteDeviceSensor(Guid sensorId)
    {
        if (!await HasAccess(MenuPermission.Delete))
            return Forbid();
        var sensor = await db.IotDeviceSensors.FindAsync(new object[] { sensorId }, HttpContext.RequestAborted);
        if (sensor is null)
            return NotFound(new { message = "Pemasangan sensor tidak ditemukan." });
        db.IotDeviceSensors.Remove(sensor);
        await db.SaveChangesAsync(HttpContext.RequestAborted);
        return NoContent();
    }

    [HttpGet("devices/{deviceId}/diagnostics")]
    public async Task<IActionResult> GetDiagnostics(string deviceId)
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();
        var device = await FindDevice(deviceId);
        if (device is null)
            return NotFound(new { message = "Perangkat tidak ditemukan." });

        var reports = await db.IotDeviceReports
            .AsNoTracking()
            .Where(x => x.DeviceAgentId == device.Id)
            .OrderByDescending(x => x.ReceivedAt)
            .Take(20)
            .ToListAsync(HttpContext.RequestAborted);

        var latestReport = reports.FirstOrDefault();
        var latestTelemetryReport = reports.FirstOrDefault(x => x.Kind == "mqtt-telemetry")
            ?? reports.FirstOrDefault(x => x.Kind == "telemetry");

        var activityEvents = await db.IotActivityEvents
            .AsNoTracking()
            .Where(x => x.DeviceAgentId == device.Id)
            .OrderByDescending(x => x.OccurredAt)
            .Take(15)
            .ToListAsync(HttpContext.RequestAborted);

        var otaEvents = await db.IotOtaEvents
            .AsNoTracking()
            .Where(x => x.OtaJob.DeviceAgentId == device.Id)
            .OrderByDescending(x => x.OccurredAt)
            .Take(10)
            .ToListAsync(HttpContext.RequestAborted);

        var telemetryPayload = latestTelemetryReport is null ? null : ParseJsonElementOrNull(latestTelemetryReport.PayloadJson);
        var capabilities = ParseJsonElementOrNull(device.CapabilitiesJson);
        var uptimeSeconds = device.LastUptimeSeconds is { } reportedUptime
            ? (double?)reportedUptime
            : ReadNumberFrom(telemetryPayload, "up", "uptime_sec", "uptimeSeconds", "uptime");
        var resetReason = ReadTextFrom(telemetryPayload, "reset_reason", "resetReason")
            ?? ReadNestedText(capabilities, "connection", "resetReason");

        var feed = new List<DiagnosticActivityDto>();
        foreach (var report in reports.Where(x => x.Kind == "mqtt-telemetry").Take(5))
        {
            feed.Add(new DiagnosticActivityDto(
                $"report-{report.Id}",
                "telemetry",
                "telemetry received",
                $"Payload telemetry MQTT dari {device.DeviceId} diterima.",
                report.ReceivedAt,
                "neutral"));
        }

        foreach (var item in activityEvents)
        {
            var kind = ActivityKindFor(item.EventType);
            feed.Add(new DiagnosticActivityDto(
                $"activity-{item.Id}",
                kind,
                $"{kind} event",
                item.Message,
                item.OccurredAt,
                ActivityToneFor(kind, item.Message)));
        }

        foreach (var item in otaEvents)
        {
            var tone = item.EventType switch
            {
                IotOtaEventType.Confirmed => "positive",
                IotOtaEventType.Failed => "negative",
                _ => "warning"
            };
            var description = string.IsNullOrWhiteSpace(item.Message)
                ? $"Status OTA {item.EventType} diterima dari perangkat."
                : item.Message!;
            feed.Add(new DiagnosticActivityDto(
                $"ota-{item.Id}",
                "ota",
                "ota event",
                description,
                item.OccurredAt,
                tone));
        }

        var topicPrefix = (mqttOptions.Value.TopicPrefix ?? "rsup/wad").Trim().Trim('/');

        return Ok(new
        {
            device_id = device.DeviceId,
            connection = device.Status.ToString().ToLowerInvariant(),
            lastSeen = device.LastSeenAt,
            lastValidReadingAt = latestReport?.ReceivedAt,
            consecutiveFailures = 0,
            note = device.Status == IotDeviceStatus.Online ? "Heartbeat terakhir diterima." : "Belum ada heartbeat terbaru.",
            lastIpAddress = device.LastIpAddress,
            lastRssi = device.LastRssi,
            lastFirmwareVersion = device.LastFirmwareVersion,
            lastBatteryVolt = device.LastBatteryVolt,
            uptimeSeconds,
            resetReason,
            capabilities,
            latestTelemetry = latestTelemetryReport is null ? null : new
            {
                kind = latestTelemetryReport.Kind,
                source = latestTelemetryReport.Kind == "mqtt-telemetry" ? "mqtt" : "api",
                topic = latestTelemetryReport.Kind == "mqtt-telemetry" ? $"{topicPrefix}/devices/{device.DeviceId}/telemetry" : null,
                receivedAt = latestTelemetryReport.ReceivedAt,
                deviceTimestamp = latestTelemetryReport.DeviceTimestamp,
                firmwareVersion = latestTelemetryReport.FirmwareVersion,
                payload = telemetryPayload
            },
            activity = feed.OrderByDescending(x => x.OccurredAt).Take(20)
        });
    }

    private sealed record DiagnosticActivityDto(
        string Id,
        string Kind,
        string Title,
        string Description,
        DateTimeOffset OccurredAt,
        string Tone);

    private static string ActivityKindFor(string eventType) => eventType.Trim().ToLowerInvariant() switch
    {
        "mqtt-status" => "device",
        "ota" => "ota",
        "firmware" => "firmware",
        "configuration" => "configuration",
        "sensor" => "sensor",
        "diagnostic" => "diagnostic",
        var other when other.Length > 0 => other,
        _ => "device"
    };

    private static string ActivityToneFor(string kind, string message)
    {
        var text = message.ToLowerInvariant();
        if (kind == "device")
            return text.Contains("offline") ? "negative" : "positive";
        if (kind == "ota")
            return text.Contains("gagal") || text.Contains("failed") ? "negative" : "warning";
        if (kind == "firmware")
            return "positive";
        return "neutral";
    }

    private static double? ReadNumberFrom(JsonElement? element, params string[] names)
    {
        if (element is not { } payload || payload.ValueKind != JsonValueKind.Object)
            return null;
        foreach (var name in names)
        {
            if (!payload.TryGetProperty(name, out var value))
                continue;
            if (value.ValueKind == JsonValueKind.Number && value.TryGetDouble(out var number))
                return number;
            if (value.ValueKind == JsonValueKind.String && double.TryParse(value.GetString(), out number))
                return number;
        }
        return null;
    }

    private static string? ReadTextFrom(JsonElement? element, params string[] names)
    {
        if (element is not { } payload || payload.ValueKind != JsonValueKind.Object)
            return null;
        foreach (var name in names)
        {
            if (payload.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.String)
            {
                var text = value.GetString();
                if (!string.IsNullOrWhiteSpace(text))
                    return text;
            }
        }
        return null;
    }

    private static string? ReadNestedText(JsonElement? element, string parent, string name)
    {
        if (element is not { } payload || payload.ValueKind != JsonValueKind.Object)
            return null;
        return payload.TryGetProperty(parent, out var nested)
            ? ReadTextFrom(nested, name)
            : null;
    }

    [HttpGet("firmware")]
    public async Task<IActionResult> ListFirmware()
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();
        var packages = await db.IotFirmwarePackages
            .AsNoTracking()
            .OrderByDescending(x => x.CreatedAt)
            .ToListAsync(HttpContext.RequestAborted);
        return Ok(packages.Select(ToFirmwareDto));
    }

    [HttpPost("firmware")]
    [RequestSizeLimit(100 * 1024 * 1024)]
    public async Task<IActionResult> UploadFirmware(
        IFormFile? file,
        [FromForm] string packageName,
        [FromForm] string version,
        [FromForm] string targetMcu,
        [FromForm] string? compatibleBoardProfiles = null,
        [FromForm] string? compatibleHardwareRevisions = null,
        [FromForm] string? notes = null)
    {
        if (!await HasAccess(MenuPermission.Create))
            return Forbid();
        try
        {
            var package = await firmware.StoreAsync(
                file!,
                new IotFirmwareUploadMetadata
                {
                    PackageName = packageName,
                    Version = version,
                    TargetMcu = targetMcu,
                    CompatibleBoardProfiles = ParseList(compatibleBoardProfiles),
                    CompatibleHardwareRevisions = ParseList(compatibleHardwareRevisions),
                    Notes = notes
                },
                HttpContext.RequestAborted);
            AddActivity(null, "firmware", $"Firmware {package.Version} diunggah.");
            await db.SaveChangesAsync(HttpContext.RequestAborted);
            return Ok(ToFirmwareDto(package));
        }
        catch (IotFirmwareValidationException ex)
        {
            logger.LogWarning("Firmware upload ditolak: {Reason}", ex.Message);
            return BadRequest(new { message = ex.Message });
        }
        catch (IotFirmwareConflictException ex)
        {
            logger.LogWarning("Firmware upload bentrok: {Reason}", ex.Message);
            return Conflict(new { message = ex.Message });
        }
        catch (DbUpdateException ex)
        {
            logger.LogWarning(ex, "Firmware upload gagal disimpan karena duplikasi atau batas database.");
            return Conflict(new
            {
                message = "Firmware dengan target MCU dan versi yang sama sudah ada. Gunakan nomor versi baru atau status paket lama."
            });
        }
    }

    [HttpPatch("firmware/{firmwareId:guid}/status")]
    public async Task<IActionResult> UpdateFirmwareStatus(
        Guid firmwareId,
        [FromBody] IotFirmwareStatusRequest request)
    {
        if (!await HasAccess(MenuPermission.Update))
            return Forbid();

        var package = await db.IotFirmwarePackages.FindAsync(new object[] { firmwareId }, HttpContext.RequestAborted);
        if (package is null)
            return NotFound(new { message = "Firmware tidak ditemukan." });

        var status = request.Status?.Trim();
        if (string.Equals(status, "Active", StringComparison.OrdinalIgnoreCase))
            status = "Active";
        else if (string.Equals(status, "Withdrawn", StringComparison.OrdinalIgnoreCase))
            status = "Withdrawn";
        else
            return BadRequest(new { message = "Status firmware hanya boleh Active atau Withdrawn." });

        if (!string.Equals(package.Status, status, StringComparison.OrdinalIgnoreCase))
        {
            package.Status = status;
            AddActivity(null, "firmware", status == "Withdrawn"
                ? $"Firmware {package.Version} ditarik dari penugasan OTA."
                : $"Firmware {package.Version} diaktifkan kembali.");
            await db.SaveChangesAsync(HttpContext.RequestAborted);
        }

        return Ok(ToFirmwareDto(package));
    }

    [HttpPost("ota")]
    public async Task<IActionResult> CreateOta([FromBody] IotOtaCreateRequest request)
    {
        if (!await HasAccess(MenuPermission.Create))
            return Forbid();
        if (request.FirmwareId == Guid.Empty || request.DeviceIds.Count == 0)
            return BadRequest(new { message = "Firmware dan minimal satu device wajib dipilih." });

        var package = await db.IotFirmwarePackages.FindAsync(new object[] { request.FirmwareId }, HttpContext.RequestAborted);
        if (package is null)
            return NotFound(new { message = "Firmware tidak ditemukan." });
        if (!IotOtaRules.IsSupportedTargetMcu(package.TargetMcu))
            return BadRequest(new { message = "Target MCU firmware belum didukung untuk OTA." });
        if (!string.Equals(package.Status, "Active", StringComparison.OrdinalIgnoreCase))
            return Conflict(new { message = $"Firmware versi {package.Version} sudah ditarik dan tidak dapat ditugaskan." });

        var devices = new List<IotDeviceAgent>();
        foreach (var requestedId in request.DeviceIds)
        {
            var device = await FindDevice(requestedId);
            if (device is null)
                return NotFound(new { message = $"Perangkat '{requestedId}' tidak ditemukan." });
            if (!IsCompatible(package, device))
                return BadRequest(new { message = $"Firmware tidak kompatibel dengan perangkat '{device.DeviceId}'." });
            devices.Add(device);
        }

        var jobs = new List<IotOtaJob>();
        foreach (var device in devices.DistinctBy(x => x.Id))
        {
            var active = await db.IotOtaJobs.AnyAsync(x => x.DeviceAgentId == device.Id
                && x.Status != IotOtaStatus.Succeeded
                && x.Status != IotOtaStatus.Failed, HttpContext.RequestAborted);
            if (active)
                return Conflict(new { message = $"Perangkat '{device.DeviceId}' sudah memiliki job OTA aktif." });

            var now = DateTimeOffset.UtcNow;
            var job = new IotOtaJob
            {
                Id = Guid.NewGuid(),
                DeviceAgentId = device.Id,
                FirmwarePackageId = package.Id,
                Status = IotOtaStatus.Queued,
                Progress = 0,
                CurrentFirmwareVersion = device.LastFirmwareVersion,
                RequestedAt = now,
                LastActivityAt = now
            };
            db.IotOtaJobs.Add(job);
            AddActivity(device.Id, "ota", $"OTA firmware {package.Version} dijadwalkan.");
            jobs.Add(job);
        }

        await db.SaveChangesAsync(HttpContext.RequestAborted);

        foreach (var job in jobs)
        {
            var device = devices.First(x => x.Id == job.DeviceAgentId);
            await PublishOtaCommandAsync(device, job, package);
        }

        return Ok(jobs.Select(ToOtaJobDto));
    }

    /// <summary>Alias endpoint publik sesuai kontrak Hybrid MQTT.</summary>
    [HttpPost("/api/iot/ota/assign")]
    public Task<IActionResult> AssignOta([FromBody] IotOtaCreateRequest request) => CreateOta(request);

    private async Task PublishOtaCommandAsync(
        IotDeviceAgent device,
        IotOtaJob job,
        IotFirmwarePackage package)
    {
        // Di belakang reverse proxy, Request.Scheme bisa tetap http. URL unduh
        // yang dipakai perangkat sebaiknya eksplisit agar tidak salah skema.
        var configuredBase = configuration["IOT_OTA_PUBLIC_BASE_URL"]?.Trim();
        var baseUrl = string.IsNullOrWhiteSpace(configuredBase)
            ? $"{Request.Scheme}://{Request.Host}"
            : configuredBase.TrimEnd('/');
        var downloadUrl = $"{baseUrl}/api/iot/ota/download/{job.JobNumber}";
        var payload = new Dictionary<string, object?>
        {
            ["job_id"] = job.JobNumber,
            ["target_version"] = package.Version,
            ["firmware_url"] = downloadUrl,
            ["sha256"] = package.Sha256,
            ["size_bytes"] = package.SizeBytes
        };

        var published = await mqttPublisher.PublishOtaCommandAsync(
            device.DeviceId,
            payload,
            HttpContext.RequestAborted);
        if (!published)
        {
            logger.LogWarning(
                "Job OTA {JobNumber} untuk {DeviceId} tersimpan, tetapi perintah MQTT belum terkirim.",
                job.JobNumber,
                device.DeviceId);
        }
    }

    [HttpGet("ota")]
    public async Task<IActionResult> ListOta()
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();
        var jobs = await db.IotOtaJobs
            .AsNoTracking()
            .Include(x => x.Events)
            .OrderByDescending(x => x.RequestedAt)
            .ToListAsync(HttpContext.RequestAborted);
        return Ok(jobs.Select(x => new
        {
            job = ToOtaJobDto(x),
            events = x.Events.OrderBy(e => e.Sequence).Select(ToOtaEventDto)
        }));
    }

    [HttpGet("activity")]
    public async Task<IActionResult> ListActivity([FromQuery] int take = 100)
    {
        if (!await HasAccess(MenuPermission.Read))
            return Forbid();
        take = Math.Clamp(take, 1, 500);
        var events = await db.IotActivityEvents
            .AsNoTracking()
            .OrderByDescending(x => x.OccurredAt)
            .Take(take)
            .ToListAsync(HttpContext.RequestAborted);
        return Ok(events.Select(ToActivityDto));
    }

    private async Task<bool> HasAccess(MenuPermission permission)
    {
        if (await permissions.IsSuperAdminAsync(User))
            return true;
        return await permissions.HasPermissionAsync(User, "WAD_ECS_DEVICE_MANAGEMENT", permission)
            || await permissions.HasPermissionAsync(User, "WAD_ECS_PERANGKAT", permission)
            || await permissions.HasPermissionAsync(User, "WAD_ECS_STASIUN", permission);
    }

    private async Task<Dictionary<int, (string Code, string Name)>> LoadLoggerMap(CancellationToken ct)
    {
        var map = new Dictionary<int, (string, string)>();
        try
        {
            var connection = loggerDb.Database.GetDbConnection();
            if (connection.State != System.Data.ConnectionState.Open)
                await connection.OpenAsync(ct);

            await using var cmd = connection.CreateCommand();
            cmd.CommandText = """
                SELECT "LoggerID", "LoggerCode", "NamaLogger"
                FROM "MstLogger"
                WHERE "Aktif" = TRUE
                """;

            await using var reader = await cmd.ExecuteReaderAsync(ct);
            while (await reader.ReadAsync(ct))
            {
                map[reader.GetInt32(0)] = (reader.GetString(1), reader.GetString(2));
            }
        }
        catch (Exception ex)
        {
            logger.LogWarning(ex, "Gagal memuat daftar logger dari MstLogger");
        }
        return map;
    }

    private async Task<IotDeviceAgent?> FindDevice(string deviceId)
    {
        if (Guid.TryParse(deviceId, out var id))
        {
            var byGuid = await db.IotDeviceAgents
                .Include(x => x.Credentials)
                .SingleOrDefaultAsync(x => x.Id == id, HttpContext.RequestAborted);
            if (byGuid is not null)
                return byGuid;
        }

        var normalized = deviceId.Trim().ToLower();
        return await db.IotDeviceAgents
            .Include(x => x.Credentials)
            .SingleOrDefaultAsync(x => x.DeviceId.ToLower() == normalized, HttpContext.RequestAborted);
    }

    private void AddActivity(Guid? deviceId, string type, string message)
    {
        db.IotActivityEvents.Add(new IotActivityEvent
        {
            DeviceAgentId = deviceId,
            EventType = type,
            Message = message,
            OccurredAt = DateTimeOffset.UtcNow
        });
    }

    private static bool IsCompatible(IotFirmwarePackage package, IotDeviceAgent device)
    {
        var boardProfiles = ParseJsonArray(package.CompatibleBoardProfilesJson);
        var revisions = ParseJsonArray(package.CompatibleHardwareRevisionsJson);
        var boardMatch = boardProfiles.Contains(device.BoardType, StringComparer.OrdinalIgnoreCase);
        var revisionMatch = revisions.Length == 0
            || revisions.Contains(device.BoardRevision, StringComparer.OrdinalIgnoreCase);
        return boardMatch && revisionMatch;
    }

    private static (string DeviceType, string Platform)? HardwareIdentityForBoard(string? boardType)
    {
        return boardType?.Trim().ToLowerInvariant() switch
        {
            "esp32-devkit-v1" => ("AWLCR_ESP32", "ESP32"),
            "mega2560-esp8266" => ("MEGA_ESP8266", "ESP8266"),
            "esp8266-node" => ("ESP8266", "ESP8266"),
            _ => null
        };
    }

    private static string[] ParseList(string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
            return Array.Empty<string>();
        if (value.TrimStart().StartsWith("[", StringComparison.Ordinal))
        {
            try
            {
                return JsonSerializer.Deserialize<string[]>(value) ?? Array.Empty<string>();
            }
            catch (JsonException)
            {
                return Array.Empty<string>();
            }
        }
        return value.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries);
    }

    private static string[] ParseJsonArray(string json)
    {
        try
        {
            return JsonSerializer.Deserialize<string[]>(json) ?? Array.Empty<string>();
        }
        catch (JsonException)
        {
            return Array.Empty<string>();
        }
    }

    private string? CurrentUserId() =>
        User.FindFirstValue(ClaimTypes.NameIdentifier)
        ?? User.FindFirstValue(ClaimTypes.Name)
        ?? User.Identity?.Name
        ?? "system";

    private static string? CleanText(string? value, int maxLength)
    {
        if (string.IsNullOrWhiteSpace(value))
            return null;
        var trimmed = value.Trim();
        return trimmed.Length > maxLength ? trimmed[..maxLength] : trimmed;
    }

    private static string ToJson(JsonElement value) =>
        value.ValueKind == JsonValueKind.Undefined ? "{}" : value.GetRawText();

    private static IotDeviceDto ToDeviceDto(IotDeviceAgent x) => new()
    {
        Id = x.Id,
        DeviceId = x.DeviceId,
        Name = x.Name,
        DeviceType = x.DeviceType,
        Platform = x.Platform,
        BoardType = x.BoardType,
        BoardRevision = x.BoardRevision,
        Location = x.Location,
        Description = x.Description,
        LoggerId = x.LoggerId,
        ChipId = x.ChipId,
        MacAddress = x.MacAddress,
        OwnerType = x.OwnerType,
        OwnerId = x.OwnerId,
        OwnerLabel = x.OwnerLabel,
        Status = x.Status,
        IsActive = x.IsActive,
        LastSeenAt = x.LastSeenAt,
        LastFirmwareVersion = x.LastFirmwareVersion,
        LastIpAddress = x.LastIpAddress,
        LastRssi = x.LastRssi,
        LastUptimeSeconds = x.LastUptimeSeconds,
        LastBatteryVolt = x.LastBatteryVolt,
        Capabilities = ParseJsonElementOrNull(x.CapabilitiesJson)
    };

    private static IotConfigurationDto ToConfigurationDto(IotDeviceConfiguration x) => new()
    {
        Version = x.DesiredVersion,
        Configuration = ParseJsonElement(x.DesiredJson),
        Status = x.DesiredStatus,
        UpdatedAt = x.DesiredUpdatedAt
    };

    private static IotSensorTypeDto ToSensorTypeDto(IotSensorType x) => new()
    {
        Id = x.Id,
        Code = x.Code,
        Name = x.Name,
        Model = x.Model,
        Protocol = x.Protocol,
        Unit = x.Unit,
        Parameters = ParseJsonElement(x.ParametersJson),
        PinRequirements = ParseJsonElement(x.PinRequirementsJson),
        DriverKey = x.DriverKey,
        IsActive = x.IsActive
    };

    private static IotDeviceSensorDto ToDeviceSensorDto(IotDeviceSensor x) => new()
    {
        Id = x.Id,
        DeviceAgentId = x.DeviceAgentId,
        SensorTypeId = x.SensorTypeId,
        Label = x.Label,
        Protocol = x.Protocol,
        Unit = x.Unit,
        PinMappings = ParseJsonElement(x.PinMappingsJson),
        ReadIntervalSeconds = x.ReadIntervalSeconds,
        Calibration = x.CalibrationJson is null ? null : ParseJsonElement(x.CalibrationJson),
        IsEnabled = x.IsEnabled
    };

    private static IotFirmwareDto ToFirmwareDto(IotFirmwarePackage x) => new()
    {
        Id = x.Id,
        PackageName = x.PackageName,
        Version = x.Version,
        TargetMcu = x.TargetMcu,
        CompatibleBoardProfiles = ParseJsonArray(x.CompatibleBoardProfilesJson),
        Notes = x.Notes,
        FileName = x.FileName,
        SizeBytes = x.SizeBytes,
        Sha256 = x.Sha256,
        SignatureStatus = x.SignatureStatus,
        Status = string.IsNullOrWhiteSpace(x.Status) ? "Active" : x.Status,
        CreatedAt = x.CreatedAt
    };

    private static IotOtaJobDto ToOtaJobDto(IotOtaJob x) => new()
    {
        Id = x.Id,
        JobNumber = x.JobNumber,
        DeviceAgentId = x.DeviceAgentId,
        FirmwarePackageId = x.FirmwarePackageId,
        Status = x.Status,
        Progress = x.Progress,
        FailureReason = x.FailureReason,
        CurrentFirmwareVersion = x.CurrentFirmwareVersion,
        ReportedFirmwareVersion = x.ReportedFirmwareVersion,
        RequestedAt = x.RequestedAt,
        LastActivityAt = x.LastActivityAt
    };

    private static IotOtaEventDto ToOtaEventDto(IotOtaEvent x) => new()
    {
        Id = x.Id,
        OtaJobId = x.OtaJobId,
        Sequence = x.Sequence,
        EventType = x.EventType,
        Progress = x.Progress,
        Message = x.Message,
        ReportedFirmwareVersion = x.ReportedFirmwareVersion,
        OccurredAt = x.OccurredAt,
        ReceivedAt = x.ReceivedAt
    };

    private static IotActivityEventDto ToActivityDto(IotActivityEvent x) => new()
    {
        Id = x.Id,
        DeviceAgentId = x.DeviceAgentId,
        EventType = x.EventType,
        Message = x.Message,
        Details = x.DetailsJson is null ? null : ParseJsonElement(x.DetailsJson),
        OccurredAt = x.OccurredAt
    };

    private static JsonElement ParseJsonElement(string json)
    {
        using var document = JsonDocument.Parse(json);
        return document.RootElement.Clone();
    }

    private static JsonElement? ParseJsonElementOrNull(string? json)
    {
        if (string.IsNullOrWhiteSpace(json))
            return null;

        try
        {
            using var document = JsonDocument.Parse(json);
            return document.RootElement.Clone();
        }
        catch (JsonException)
        {
            return null;
        }
    }
}
