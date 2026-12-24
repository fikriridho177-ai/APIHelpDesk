using System.Collections.Concurrent;
using System.Globalization;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using MQTTnet;
using MQTTnet.Client;
using MQTTnet.Protocol;

namespace AuthUtility.Api.IoT;

public sealed class IotMqttOptions
{
    public string BrokerUrl { get; set; } = "";
    public string Username { get; set; } = "";
    public string Password { get; set; } = "";
    public string TopicPrefix { get; set; } = "rsup/wad";

    // Pemetaan device MQTT -> kode logger. Bila diisi, telemetri
    // mentah (TMAK_DISTANCE, RAIN_TIP, ...) ikut disimpan ke TrnLoggerRawHdr
    // di PostgreSQL sehingga kalibrasi bulanan vw_WadLoggerKalibrasi berlaku.
    public Dictionary<string, string> LegacyLoggerMap { get; set; } =
        new(StringComparer.OrdinalIgnoreCase);

    // Topik vendor (LPA, Sinaubumi, dll) yang payload-nya langsung diteruskan
    // ke LegacyLoggerDataStore. Format topik: PKB/{VENDOR}/{LOCATION}/Data/Main
    public List<string> VendorTopics { get; set; } = new();

    public bool Enabled => !string.IsNullOrWhiteSpace(BrokerUrl);
}

public interface IIotMqttPublisher
{
    bool IsConnected { get; }

    Task<bool> PublishOtaCommandAsync(
        string deviceId,
        IReadOnlyDictionary<string, object?> payload,
        CancellationToken cancellationToken = default);

    Task<bool> PublishDeviceCommandAsync(
        string deviceId,
        IReadOnlyDictionary<string, object?> payload,
        CancellationToken cancellationToken = default);
}

/// <summary>
/// Jembatan MQTT dua arah: topik perangkat diperbarui ke PostgreSQL dan
/// perintah OTA dipublikasikan dari API ke topik perangkat.
/// </summary>
public sealed class MqttBridgeService(
    IServiceScopeFactory scopeFactory,
    IOptions<IotMqttOptions> options,
    ILogger<MqttBridgeService> logger,
    IngestDeadLetterQueue deadLetter,
    IotWorkerHeartbeatRegistry heartbeat
) : BackgroundService, IIotMqttPublisher
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    private readonly IotMqttOptions _options = options.Value;
    private readonly SemaphoreSlim _dbGate = new(1, 1);
    private readonly ConcurrentDictionary<string, byte> _loggedUnknownDevices = new();
    private IMqttClient? _client;

    public bool IsConnected => _client?.IsConnected == true;

    /// <summary>
    /// Jalur ingest untuk webhook EMQX. Dipakai ketika bridge MQTT tidak
    /// berjalan, sehingga payload dari webhook memakai penulisan database
    /// dan aturan status yang sama dengan bridge.
    /// </summary>
    public async Task<bool> IngestExternalMessageAsync(
        string topic,
        string payload,
        CancellationToken cancellationToken = default)
    {
        if (string.IsNullOrWhiteSpace(topic) || string.IsNullOrWhiteSpace(payload))
            return false;

        var deviceId = ExtractDeviceId(topic);
        if (deviceId is null)
            return false;

        var isTelemetry = topic.EndsWith("/telemetry", StringComparison.OrdinalIgnoreCase);
        var isStatus = topic.EndsWith("/status", StringComparison.OrdinalIgnoreCase);
        if (!isTelemetry && !isStatus)
            return false;

        await _dbGate.WaitAsync(cancellationToken);
        try
        {
            if (isTelemetry)
                await ApplyTelemetryAsync(deviceId, payload);
            else
                await ApplyStatusAsync(deviceId, payload);

            return true;
        }
        finally
        {
            _dbGate.Release();
        }
    }

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        heartbeat.Register(
            IotWorkerHeartbeatRegistry.MqttBridgeKey,
            "Jembatan MQTT",
            _options.Enabled);
        deadLetter.Start();

        if (!_options.Enabled)
        {
            logger.LogInformation(
                "MQTT bridge nonaktif. Set MQTT_BROKER_URL untuk menghubungkan broker {Prefix}/devices/+/status.",
                Prefix);
            return;
        }

        var factory = new MqttFactory();
        _client = factory.CreateMqttClient();
        _client.ApplicationMessageReceivedAsync += context => HandleMessageAsync(context);
        _client.DisconnectedAsync += context =>
        {
            logger.LogWarning("MQTT bridge terputus: {Reason}", context.Reason);
            heartbeat.SetConnected(
                IotWorkerHeartbeatRegistry.MqttBridgeKey,
                false,
                context.Reason.ToString());
            return Task.CompletedTask;
        };

        while (!stoppingToken.IsCancellationRequested)
        {
            if (_client.IsConnected)
            {
                await DelayAsync(TimeSpan.FromSeconds(10), stoppingToken);
                continue;
            }

            try
            {
                var clientOptions = BuildClientOptions();
                await _client.ConnectAsync(clientOptions, stoppingToken);

                var subscribeBuilder = new MqttClientSubscribeOptionsBuilder()
                    .WithTopicFilter(f => f.WithTopic($"{Prefix}/devices/+/status").WithQualityOfServiceLevel(MqttQualityOfServiceLevel.AtLeastOnce))
                    .WithTopicFilter(f => f.WithTopic($"{Prefix}/devices/+/telemetry").WithQualityOfServiceLevel(MqttQualityOfServiceLevel.AtLeastOnce))
                    .WithTopicFilter(f => f.WithTopic($"{Prefix}/devices/+/ota/status").WithQualityOfServiceLevel(MqttQualityOfServiceLevel.AtLeastOnce));

                foreach (var vendorTopic in _options.VendorTopics
                    .Where(t => !string.IsNullOrWhiteSpace(t)))
                {
                    subscribeBuilder = subscribeBuilder.WithTopicFilter(
                        f => f.WithTopic(vendorTopic).WithQualityOfServiceLevel(MqttQualityOfServiceLevel.AtLeastOnce));
                }

                var subscribe = subscribeBuilder.Build();
                await _client.SubscribeAsync(subscribe, stoppingToken);
                heartbeat.SetConnected(IotWorkerHeartbeatRegistry.MqttBridgeKey, true);

                var vendorInfo = _options.VendorTopics.Count > 0
                    ? $" dan {_options.VendorTopics.Count} topik vendor"
                    : "";
                logger.LogInformation(
                    "MQTT bridge terhubung ke {Broker} dan berlangganan {Prefix}/devices/+/status|telemetry|ota/status{VendorInfo}.",
                    _options.BrokerUrl,
                    Prefix,
                    vendorInfo);
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
            catch (Exception ex)
            {
                logger.LogWarning(ex, "MQTT bridge gagal terhubung ke {Broker}; mencoba lagi.", _options.BrokerUrl);
                heartbeat.SetConnected(
                    IotWorkerHeartbeatRegistry.MqttBridgeKey,
                    false,
                    ex.Message);
            }

            await DelayAsync(TimeSpan.FromSeconds(5), stoppingToken);
        }

        if (_client?.IsConnected == true)
        {
            try { await _client.DisconnectAsync(); }
            catch (Exception ex) { logger.LogDebug(ex, "MQTT disconnect saat shutdown gagal."); }
        }

        heartbeat.SetConnected(IotWorkerHeartbeatRegistry.MqttBridgeKey, false);
    }

    public async Task<bool> PublishOtaCommandAsync(
        string deviceId,
        IReadOnlyDictionary<string, object?> payload,
        CancellationToken cancellationToken = default)
    {
        if (_client?.IsConnected != true)
        {
            logger.LogWarning(
                "Perintah OTA untuk {DeviceId} tidak terkirim: MQTT bridge tidak terhubung.",
                deviceId);
            return false;
        }

        try
        {
            var message = new MqttApplicationMessageBuilder()
                .WithTopic($"{Prefix}/devices/{deviceId}/ota/cmd")
                .WithPayload(JsonSerializer.Serialize(payload, JsonOptions))
                .WithQualityOfServiceLevel(MqttQualityOfServiceLevel.AtLeastOnce)
                .Build();

            await _client.PublishAsync(message, cancellationToken);
            logger.LogInformation("Perintah OTA dipublikasikan untuk {DeviceId}.", deviceId);
            return true;
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Gagal mempublikasikan perintah OTA untuk {DeviceId}.", deviceId);
            return false;
        }
    }

    public async Task<bool> PublishDeviceCommandAsync(
        string deviceId,
        IReadOnlyDictionary<string, object?> payload,
        CancellationToken cancellationToken = default)
    {
        if (_client?.IsConnected != true)
        {
            logger.LogWarning(
                "Perintah device untuk {DeviceId} tidak terkirim: MQTT bridge tidak terhubung.",
                deviceId);
            return false;
        }

        try
        {
            var message = new MqttApplicationMessageBuilder()
                .WithTopic($"{Prefix}/devices/{deviceId}/cmd")
                .WithPayload(JsonSerializer.Serialize(payload, JsonOptions))
                .WithQualityOfServiceLevel(MqttQualityOfServiceLevel.AtLeastOnce)
                .Build();

            await _client.PublishAsync(message, cancellationToken);
            logger.LogInformation("Perintah device dipublikasikan untuk {DeviceId}.", deviceId);
            return true;
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Gagal mempublikasikan perintah device untuk {DeviceId}.", deviceId);
            return false;
        }
    }

    private string Prefix => _options.TopicPrefix.Trim().Trim('/');

    private MqttClientOptions BuildClientOptions()
    {
        var raw = _options.BrokerUrl.Trim();
        var secure = raw.StartsWith("mqtts://", StringComparison.OrdinalIgnoreCase)
            || raw.StartsWith("ssl://", StringComparison.OrdinalIgnoreCase);
        var normalized = raw
            .Replace("mqtt://", "tcp://", StringComparison.OrdinalIgnoreCase)
            .Replace("mqtts://", "ssl://", StringComparison.OrdinalIgnoreCase);
        var uri = new Uri(normalized);
        var port = uri.Port > 0 ? uri.Port : secure ? 8883 : 1883;

        var builder = new MqttClientOptionsBuilder()
            .WithClientId($"helpdesk-api-{Environment.MachineName}")
            .WithTcpServer(uri.Host, port)
            .WithCleanSession(false)
            .WithKeepAlivePeriod(TimeSpan.FromSeconds(30))
            .WithTimeout(TimeSpan.FromSeconds(15));

        if (!string.IsNullOrWhiteSpace(_options.Username))
            builder = builder.WithCredentials(_options.Username, _options.Password);

        if (secure)
            builder = builder.WithTlsOptions(tls => tls.UseTls());

        return builder.Build();
    }

    private Task HandleMessageAsync(MqttApplicationMessageReceivedEventArgs context)
    {
        var topic = context.ApplicationMessage.Topic;
        var payload = context.ApplicationMessage.ConvertPayloadToString();

        if (string.IsNullOrWhiteSpace(payload))
            return Task.CompletedTask;

        if (IsVendorTopic(topic))
        {
            _ = Task.Run(async () =>
            {
                await _dbGate.WaitAsync();
                try
                {
                    await HandleVendorMessageAsync(topic, payload);
                }
                catch (Exception ex)
                {
                    logger.LogError(ex, "Gagal memproses pesan vendor MQTT {Topic}.", topic);
                    var loggerCode = ExtractLoggerCodeFromPayload(payload);
                    deadLetter.Enqueue("mqtt-bridge", loggerCode, topic, payload, ex.Message);
                }
                finally
                {
                    _dbGate.Release();
                }
            });
            return Task.CompletedTask;
        }

        var deviceId = ExtractDeviceId(topic);
        if (deviceId is null)
            return Task.CompletedTask;

        _ = Task.Run(async () =>
        {
            await _dbGate.WaitAsync();
            try
            {
                if (topic.EndsWith("/ota/status", StringComparison.OrdinalIgnoreCase))
                    await ApplyOtaStatusAsync(deviceId, payload);
                else if (topic.EndsWith("/telemetry", StringComparison.OrdinalIgnoreCase))
                    await ApplyTelemetryAsync(deviceId, payload);
                else if (topic.EndsWith("/status", StringComparison.OrdinalIgnoreCase))
                    await ApplyStatusAsync(deviceId, payload);
            }
            catch (Exception ex)
            {
                logger.LogError(ex, "Gagal memproses pesan MQTT {Topic}.", topic);
                deadLetter.Enqueue("mqtt-bridge", deviceId, topic, payload, ex.Message);
            }
            finally
            {
                _dbGate.Release();
            }
        });

        return Task.CompletedTask;
    }

    private bool IsVendorTopic(string topic)
    {
        foreach (var pattern in _options.VendorTopics)
        {
            if (string.IsNullOrWhiteSpace(pattern)) continue;
            if (MqttTopicFilterMatches(pattern, topic))
                return true;
        }
        return false;
    }

    private static bool MqttTopicFilterMatches(string pattern, string topic)
    {
        var patternParts = pattern.Split('/');
        var topicParts = topic.Split('/');

        for (var i = 0; i < patternParts.Length; i++)
        {
            if (patternParts[i] == "+")
            {
                if (i >= topicParts.Length) return false;
                continue;
            }
            if (patternParts[i] == "#")
                return true;
            if (i >= topicParts.Length ||
                !string.Equals(patternParts[i], topicParts[i], StringComparison.OrdinalIgnoreCase))
                return false;
        }

        return patternParts.Length == topicParts.Length;
    }

    private async Task HandleVendorMessageAsync(string topic, string payload)
    {
        using var json = ParseJson(payload);
        if (json is null)
        {
            logger.LogWarning("Payload vendor {Topic} bukan JSON valid.", topic);
            return;
        }

        var root = json.RootElement;
        var loggerCode = (root.TryGetProperty("logger", out var loggerObj) &&
                          loggerObj.ValueKind == JsonValueKind.Object)
            ? ReadString(loggerObj, "code")
            : ReadString(root, "logger_code", "loggerCode");

        if (string.IsNullOrWhiteSpace(loggerCode))
        {
            logger.LogWarning("Payload vendor {Topic} tanpa logger.code.", topic);
            return;
        }

        var tsRaw = ReadString(root, "ts", "timestamp");
        if (string.IsNullOrWhiteSpace(tsRaw) ||
            !LegacyLoggerDataStore.TryParseSensorTime(tsRaw, out var sensorTime))
        {
            logger.LogWarning("Payload vendor {Topic} untuk logger {LoggerCode} tanpa timestamp valid.", topic, loggerCode);
            return;
        }

        if (LegacyLoggerDataStore.IsSensorTimeTooFarFuture(sensorTime, LegacyLoggerDataStore.NowWib()))
        {
            logger.LogWarning(
                "Payload vendor {Topic} untuk logger {LoggerCode} ditolak: ts {TanggalSensor} lebih dari {Toleransi} jam di depan jam server.",
                topic,
                loggerCode,
                sensorTime,
                LegacyLoggerDataStore.FutureSensorToleranceHours);
            return;
        }

        var data = new Dictionary<string, JsonElement>(StringComparer.OrdinalIgnoreCase);
        if (root.TryGetProperty("data", out var dataElement) &&
            dataElement.ValueKind == JsonValueKind.Object)
        {
            foreach (var prop in dataElement.EnumerateObject())
            {
                if (prop.Value.ValueKind == JsonValueKind.Number)
                    data[prop.Name] = prop.Value;
            }
        }

        if (data.Count == 0)
        {
            logger.LogWarning("Payload vendor {Topic} untuk logger {LoggerCode} tanpa data sensor.", topic, loggerCode);
            return;
        }

        var status = new Dictionary<string, JsonElement>(StringComparer.OrdinalIgnoreCase);
        if (root.TryGetProperty("status", out var statusElement) &&
            statusElement.ValueKind == JsonValueKind.Object)
        {
            foreach (var prop in statusElement.EnumerateObject())
                status[prop.Name] = prop.Value;
        }
        foreach (var code in data.Keys)
        {
            if (!status.ContainsKey(code))
                status[code] = JsonSerializer.SerializeToElement("OK");
        }

        var ket = ReadString(root, "ket", "keterangan") ?? $"Vendor {topic}";

        var request = new LegacySaveRequest
        {
            Logger = new LegacySaveLoggerRef { Code = loggerCode.Trim() },
            Ts = tsRaw,
            Data = data,
            Status = status,
            Device = new LegacySaveDeviceInfo(),
            Ket = ket
        };

        using var scope = scopeFactory.CreateScope();
        var store = scope.ServiceProvider.GetRequiredService<LegacyLoggerDataStore>();
        var outcome = await store.SaveAsync(request, sensorTime, payload, CancellationToken.None);

        if (outcome is null)
        {
            logger.LogWarning(
                "Logger vendor {LoggerCode} dari topik {Topic} tidak ditemukan atau tidak aktif.",
                loggerCode, topic);
        }
        else
        {
            logger.LogDebug(
                "Data vendor {LoggerCode} dari {Topic} disimpan: {Action} RawID {RawId}, {JumlahRaw} raw, {JumlahHasil} hasil.",
                loggerCode, topic, outcome.Action, outcome.RawId, outcome.JumlahRaw, outcome.JumlahHasil);
        }
    }

    private string? ExtractDeviceId(string topic)
    {
        var marker = $"{Prefix}/devices/";
        if (!topic.StartsWith(marker, StringComparison.OrdinalIgnoreCase))
            return null;

        var rest = topic[marker.Length..];
        var slash = rest.IndexOf('/');
        if (slash <= 0)
            return null;

        return Uri.UnescapeDataString(rest[..slash]);
    }

    private async Task ApplyStatusAsync(string mqttDeviceId, string payload)
    {
        using var json = ParseJson(payload);
        if (json is null) return;

        var deviceId = ReadString(json.RootElement, "device_id", "deviceId") ?? mqttDeviceId;
        var status = ReadString(json.RootElement, "status")?.Trim().ToLowerInvariant() ?? "offline";
        var isOnline = status is "online" or "connected" or "up";

        await using var scope = scopeFactory.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var device = await FindDeviceAsync(db, deviceId);
        if (device is null) { LogUnknown(deviceId); return; }

        var now = DateTimeOffset.UtcNow;
        var previous = device.Status;
        device.Status = isOnline
            ? IotDeviceStatus.Online
            : device.IsActive ? IotDeviceStatus.Offline : IotDeviceStatus.Disabled;
        device.UpdatedAt = now;

        if (isOnline)
        {
            device.LastSeenAt = now;
            device.LastFirmwareVersion = ReadString(json.RootElement, "fw_version", "firmware", "firmware_version") ?? device.LastFirmwareVersion;
            device.LastIpAddress = ReadString(json.RootElement, "ip", "ip_address") ?? device.LastIpAddress;
            device.LastRssi = ReadInt(json.RootElement, "rssi") ?? device.LastRssi;
        }

        if (previous != device.Status)
        {
            db.IotActivityEvents.Add(new IotActivityEvent
            {
                DeviceAgentId = device.Id,
                EventType = "mqtt-status",
                Message = isOnline
                    ? $"Perangkat {device.DeviceId} online via MQTT."
                    : $"Perangkat {device.DeviceId} offline (LWT/disconnect).",
                OccurredAt = now
            });
        }

        if (isOnline)
            await ConfirmWaitingOtaAsync(db, device, device.LastFirmwareVersion, now);

        await db.SaveChangesAsync();
    }

    private async Task ApplyTelemetryAsync(string mqttDeviceId, string payload)
    {
        using var json = ParseJson(payload);
        if (json is null) return;

        var deviceId = ReadString(json.RootElement, "device_id", "deviceId") ?? mqttDeviceId;

        await using var scope = scopeFactory.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var device = await FindDeviceAsync(db, deviceId);
        if (device is null) { LogUnknown(deviceId); return; }

        var now = DateTimeOffset.UtcNow;
        // Firmware 1.2.1 memakai kode pendek; kunci lama tetap dibaca agar
        // baris buffer yang dibuat firmware sebelumnya tidak hilang.
        var firmware = ReadString(json.RootElement, "fw", "fw_version", "firmware", "firmware_version");
        device.Status = IotDeviceStatus.Online;
        device.LastSeenAt = now;
        device.UpdatedAt = now;
        device.LastFirmwareVersion = firmware ?? device.LastFirmwareVersion;
        device.LastUptimeSeconds = ReadLong(json.RootElement, "up", "uptime_sec", "uptimeSeconds", "uptime") ?? device.LastUptimeSeconds;
        device.LastRssi = ReadInt(json.RootElement, "rs", "rssi") ?? device.LastRssi;
        device.LastBatteryVolt = ReadDouble(json.RootElement, "bv", "battery_volt", "batteryVolt") ?? device.LastBatteryVolt;

        var hash = Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(payload))).ToLowerInvariant();
        db.IotDeviceReports.Add(new IotDeviceReport
        {
            DeviceAgentId = device.Id,
            Kind = "mqtt-telemetry",
            DeviceTimestamp = now,
            ReceivedAt = now,
            FirmwareVersion = device.LastFirmwareVersion ?? "",
            PayloadJson = payload,
            PayloadHash = hash
        });

        await ConfirmWaitingOtaAsync(db, device, device.LastFirmwareVersion, now);
        await db.SaveChangesAsync();

        await TryIngestLegacyRawAsync(scope.ServiceProvider, deviceId, json.RootElement, payload);
    }

    /// <summary>
    /// Meneruskan telemetri mentah ke tabel raw logger (PostgreSQL) bila device
    /// dipetakan ke kode logger. Firmware mengirim nilai mentah (jarak cm, pulsa
    /// tipping bucket); konversi memakai kalibrasi bulanan di DB.
    /// </summary>
    private async Task TryIngestLegacyRawAsync(
        IServiceProvider services,
        string mqttDeviceId,
        JsonElement root,
        string payload)
    {
        if (!_options.LegacyLoggerMap.TryGetValue(mqttDeviceId, out var loggerCode)
            || string.IsNullOrWhiteSpace(loggerCode))
            return;

        var tsRaw = ReadString(root, "ts", "timestamp");
        if (string.IsNullOrWhiteSpace(tsRaw)
            || !LegacyLoggerDataStore.TryParseDeviceTimestamp(tsRaw, out var sensorTime))
        {
            logger.LogWarning(
                "Telemetri {DeviceId} tanpa timestamp valid; data mentah tidak diteruskan ke logger {LoggerCode}.",
                mqttDeviceId,
                loggerCode);
            return;
        }

        if (LegacyLoggerDataStore.IsSensorTimeTooFarFuture(sensorTime, LegacyLoggerDataStore.NowWib()))
        {
            logger.LogWarning(
                "Telemetri {DeviceId} ditolak: ts {TanggalSensor} lebih dari {Toleransi} jam di depan jam server, data mentah tidak diteruskan ke logger {LoggerCode}.",
                mqttDeviceId,
                sensorTime,
                LegacyLoggerDataStore.FutureSensorToleranceHours,
                loggerCode);
            return;
        }

        var data = new Dictionary<string, JsonElement>(StringComparer.OrdinalIgnoreCase);
        CopyNumber(root, data, "TMAK_DISTANCE", "ds", "distance_cm");
        CopyNumber(root, data, "RAIN_TIP", "tc", "tip_count");
        CopyNumber(root, data, "TEMPERATURE", "tp", "temperature", "temp_c");
        CopyNumber(root, data, "HUMIDITY", "hm", "humidity", "hum_pct");
        CopyNumber(root, data, "SOIL_MOISTURE", "sm", "soil_moisture", "soil_pct");
        if (data.Count == 0) return;

        var status = new Dictionary<string, JsonElement>(StringComparer.OrdinalIgnoreCase);
        foreach (var code in data.Keys)
            status[code] = JsonSerializer.SerializeToElement("OK");

        var request = new LegacySaveRequest
        {
            Logger = new LegacySaveLoggerRef { Code = loggerCode.Trim() },
            Ts = tsRaw,
            Data = data,
            Status = status,
            Device = new LegacySaveDeviceInfo
            {
                Rssi = ReadInt(root, "rs", "rssi"),
                Wifi = true,
                Mqtt = true,
                Uptime = ReadLong(root, "up", "uptime_sec", "uptimeSeconds", "uptime"),
            },
            Ket = $"MQTT {mqttDeviceId}"
        };

        try
        {
            var store = services.GetRequiredService<LegacyLoggerDataStore>();
            var outcome = await store.SaveAsync(request, sensorTime, payload, CancellationToken.None);
            if (outcome is null)
                logger.LogWarning(
                    "Logger legacy {LoggerCode} untuk device MQTT {DeviceId} tidak ditemukan atau tidak aktif; data mentah tidak disimpan.",
                    loggerCode,
                    mqttDeviceId);
            else
                logger.LogDebug(
                    "Data mentah {DeviceId} disimpan ke logger {LoggerCode}: {Action} RawID {RawId}.",
                    mqttDeviceId,
                    loggerCode,
                    outcome.Action,
                    outcome.RawId);
        }
        catch (Exception ex)
        {
            logger.LogError(
                ex,
                "Gagal menyimpan data mentah MQTT {DeviceId} ke logger {LoggerCode}.",
                mqttDeviceId,
                loggerCode);
        }
    }

    private static void CopyNumber(
        JsonElement root,
        Dictionary<string, JsonElement> data,
        string parameterCode,
        params string[] keys)
    {
        foreach (var key in keys)
        {
            if (!root.TryGetProperty(key, out var value)) continue;

            if (value.ValueKind == JsonValueKind.Number)
            {
                data[parameterCode] = value.Clone();
                return;
            }

            if (value.ValueKind == JsonValueKind.String
                && decimal.TryParse(value.GetString(), NumberStyles.Float, CultureInfo.InvariantCulture, out var parsed))
            {
                data[parameterCode] = JsonSerializer.SerializeToElement(parsed);
                return;
            }
        }
    }

    private async Task ApplyOtaStatusAsync(string mqttDeviceId, string payload)
    {
        using var json = ParseJson(payload);
        if (json is null) return;

        var deviceId = ReadString(json.RootElement, "device_id", "deviceId") ?? mqttDeviceId;
        var state = (ReadString(json.RootElement, "state") ?? "").Trim().ToUpperInvariant();
        var progress = Math.Clamp(ReadInt(json.RootElement, "progress") ?? 0, 0, 100);
        var error = ReadString(json.RootElement, "error") ?? "";
        var jobIdRaw = json.RootElement.TryGetProperty("job_id", out var jobElement)
            || json.RootElement.TryGetProperty("jobId", out jobElement)
            ? jobElement
            : default;

        await using var scope = scopeFactory.CreateAsyncScope();
        var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        var device = await FindDeviceAsync(db, deviceId);
        if (device is null) { LogUnknown(deviceId); return; }

        var job = await FindOtaJobAsync(db, jobIdRaw, device.Id);
        if (job is null)
        {
            logger.LogWarning("OTA status untuk job {Job} tidak ditemukan (device {DeviceId}).", jobIdRaw, deviceId);
            return;
        }

        var now = DateTimeOffset.UtcNow;
        var previousStatus = job.Status;
        var previousProgress = job.Progress;
        IotOtaEventType? eventType = null;
        string? message = string.IsNullOrWhiteSpace(error) ? null : error.Trim();

        switch (state)
        {
            case "DOWNLOADING":
                job.Status = IotOtaStatus.Downloading;
                eventType = IotOtaEventType.Downloading;
                message ??= "Firmware sedang diunduh oleh perangkat.";
                break;
            case "FLASHING":
            case "INSTALLING":
                job.Status = IotOtaStatus.Installing;
                eventType = IotOtaEventType.Installing;
                message ??= "Firmware ditulis ke slot OTA.";
                break;
            case "REBOOTING":
                job.Status = IotOtaStatus.Rebooting;
                eventType = IotOtaEventType.Rebooting;
                message ??= "Perangkat restart ke firmware baru.";
                break;
            case "SUCCESS":
                job.Status = IotOtaStatus.Succeeded;
                job.Progress = 100;
                job.ReportedFirmwareVersion = job.FirmwarePackage?.Version;
                job.ConfirmedAt = now;
                eventType = IotOtaEventType.Confirmed;
                message ??= "Firmware baru berjalan dan dikonfirmasi perangkat.";
                if (job.FirmwarePackage is not null)
                {
                    device.LastFirmwareVersion = job.FirmwarePackage.Version;
                    device.LastSeenAt = now;
                }
                break;
            case "FAILED":
                job.Status = IotOtaStatus.Failed;
                job.FailureReason = string.IsNullOrWhiteSpace(error) ? "Perangkat melaporkan OTA gagal." : error.Trim();
                eventType = IotOtaEventType.Failed;
                message = job.FailureReason;
                break;
            default:
                logger.LogDebug("OTA state {State} dari {DeviceId} diabaikan.", state, deviceId);
                return;
        }

        job.Progress = Math.Clamp(progress, 0, 100);
        job.LastActivityAt = now;

        var statusChanged = job.Status != previousStatus;
        var progressChanged = job.Progress != previousProgress;
        if (eventType is not null && (statusChanged || progressChanged))
        {
            var lastSequence = await db.IotOtaEvents
                .Where(x => x.OtaJobId == job.Id)
                .MaxAsync(x => (int?)x.Sequence) ?? 0;
            db.IotOtaEvents.Add(new IotOtaEvent
            {
                OtaJobId = job.Id,
                Sequence = lastSequence + 1,
                EventType = eventType.Value,
                Progress = job.Progress,
                Message = message,
                ReportedFirmwareVersion = job.ReportedFirmwareVersion,
                OccurredAt = now,
                ReceivedAt = now
            });
        }

        db.IotActivityEvents.Add(new IotActivityEvent
        {
            DeviceAgentId = device.Id,
            EventType = "ota-mqtt",
            Message = $"OTA {state} {job.Progress}% dari {device.DeviceId}.",
            OccurredAt = now
        });

        await db.SaveChangesAsync();
    }

    private static async Task ConfirmWaitingOtaAsync(
        AppDbContext db,
        IotDeviceAgent device,
        string? reportedVersion,
        DateTimeOffset now)
    {
        if (string.IsNullOrWhiteSpace(reportedVersion))
            return;

        var waiting = await db.IotOtaJobs
            .Include(x => x.FirmwarePackage)
            .Where(x => x.DeviceAgentId == device.Id && x.Status == IotOtaStatus.WaitingConfirmation)
            .OrderByDescending(x => x.RequestedAt)
            .FirstOrDefaultAsync();
        if (waiting is null)
            return;

        var target = waiting.FirmwarePackage?.Version;
        if (string.IsNullOrWhiteSpace(target))
            return;

        if (!string.Equals(target.Trim(), reportedVersion.Trim(), StringComparison.OrdinalIgnoreCase))
            return;

        waiting.Status = IotOtaStatus.Succeeded;
        waiting.Progress = 100;
        waiting.ReportedFirmwareVersion = reportedVersion.Trim();
        waiting.ConfirmedAt = now;
        waiting.LastActivityAt = now;
        var lastSequence = await db.IotOtaEvents
            .Where(x => x.OtaJobId == waiting.Id)
            .MaxAsync(x => (int?)x.Sequence) ?? 0;
        db.IotOtaEvents.Add(new IotOtaEvent
        {
            OtaJobId = waiting.Id,
            Sequence = lastSequence + 1,
            EventType = IotOtaEventType.Confirmed,
            Progress = 100,
            Message = "Heartbeat pascareboot mengonfirmasi versi target.",
            ReportedFirmwareVersion = reportedVersion.Trim(),
            OccurredAt = now,
            ReceivedAt = now
        });
    }

    private static async Task<IotDeviceAgent?> FindDeviceAsync(AppDbContext db, string deviceId) =>
        await db.IotDeviceAgents.FirstOrDefaultAsync(x => x.DeviceId.ToLower() == deviceId.ToLower());

    private static async Task<IotOtaJob?> FindOtaJobAsync(AppDbContext db, JsonElement jobId, Guid deviceAgentId)
    {
        IQueryable<IotOtaJob> query = db.IotOtaJobs
            .Include(x => x.FirmwarePackage)
            .Where(x => x.DeviceAgentId == deviceAgentId);

        if (jobId.ValueKind == JsonValueKind.Number && jobId.TryGetInt64(out var number))
            return await query.FirstOrDefaultAsync(x => x.JobNumber == number);

        if (jobId.ValueKind == JsonValueKind.String)
        {
            var text = jobId.GetString();
            if (long.TryParse(text, out number))
                return await query.FirstOrDefaultAsync(x => x.JobNumber == number);
            if (Guid.TryParse(text, out var guid))
                return await query.FirstOrDefaultAsync(x => x.Id == guid);
        }

        return null;
    }

    private static JsonDocument? ParseJson(string payload)
    {
        try { return JsonDocument.Parse(payload); }
        catch (JsonException) { return null; }
    }

    private static string? ReadString(JsonElement element, params string[] names)
    {
        foreach (var name in names)
        {
            if (!element.TryGetProperty(name, out var value)) continue;
            if (value.ValueKind == JsonValueKind.String) return value.GetString();
            if (value.ValueKind is JsonValueKind.Number or JsonValueKind.True or JsonValueKind.False)
                return value.ToString();
        }
        return null;
    }

    private static int? ReadInt(JsonElement element, params string[] names)
    {
        foreach (var name in names)
        {
            if (!element.TryGetProperty(name, out var value)) continue;
            if (value.ValueKind == JsonValueKind.Number)
            {
                if (value.TryGetInt32(out var number)) return number;
                if (value.TryGetDouble(out var real)) return (int)Math.Round(real);
            }
            if (value.ValueKind == JsonValueKind.String && int.TryParse(value.GetString(), out var parsed))
                return parsed;
        }
        return null;
    }

    private static long? ReadLong(JsonElement element, params string[] names)
    {
        foreach (var name in names)
        {
            if (!element.TryGetProperty(name, out var value)) continue;
            if (value.ValueKind == JsonValueKind.Number && value.TryGetInt64(out var number)) return number;
            if (value.ValueKind == JsonValueKind.String && long.TryParse(value.GetString(), out var parsed)) return parsed;
        }
        return null;
    }

    private static double? ReadDouble(JsonElement element, params string[] names)
    {
        foreach (var name in names)
        {
            if (!element.TryGetProperty(name, out var value)) continue;
            if (value.ValueKind == JsonValueKind.Number && value.TryGetDouble(out var number)) return number;
            if (value.ValueKind == JsonValueKind.String && double.TryParse(value.GetString(), out var parsed)) return parsed;
        }
        return null;
    }

    private static string? ExtractLoggerCodeFromPayload(string payload)
    {
        try
        {
            using var doc = JsonDocument.Parse(payload);
            var root = doc.RootElement;
            if (root.TryGetProperty("logger", out var loggerObj) &&
                loggerObj.ValueKind == JsonValueKind.Object &&
                loggerObj.TryGetProperty("code", out var code))
                return code.GetString();
        }
        catch { }
        return null;
    }

    private void LogUnknown(string deviceId)
    {
        if (_loggedUnknownDevices.TryAdd(deviceId, 0))
            logger.LogWarning("Pesan MQTT dari device {DeviceId} diabaikan: perangkat belum terdaftar.", deviceId);
    }

    private static async Task DelayAsync(TimeSpan delay, CancellationToken cancellationToken)
    {
        try { await Task.Delay(delay, cancellationToken); }
        catch (OperationCanceledException) { }
    }
}
