using Microsoft.Extensions.Options;
using MQTTnet;
using MQTTnet.Client;
using MQTTnet.Protocol;

namespace AuthUtility.Api.IoT;

public sealed class IotMqttSinkOptions
{
    public bool Enabled { get; set; } = true;
    public string Username { get; set; } = "";
    public string Password { get; set; } = "";
    public List<string> Topics { get; set; } = new() { "PKB/#" };
}

public sealed class MqttTopicSinkService(
    IOptions<IotMqttOptions> mqttOptions,
    IOptions<IotMqttSinkOptions> sinkOptions,
    ILogger<MqttTopicSinkService> logger
) : BackgroundService
{
    private readonly IotMqttOptions _mqtt = mqttOptions.Value;
    private readonly IotMqttSinkOptions _sink = sinkOptions.Value;
    private IMqttClient? _client;

    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var topics = _sink.Topics
            .Where(t => !string.IsNullOrWhiteSpace(t))
            .Select(t => t.Trim())
            .Distinct(StringComparer.Ordinal)
            .ToArray();

        if (!_sink.Enabled || !_mqtt.Enabled || topics.Length == 0)
        {
            logger.LogInformation("MQTT topic sink nonaktif.");
            return;
        }

        var factory = new MqttFactory();
        _client = factory.CreateMqttClient();
        _client.ApplicationMessageReceivedAsync += _ => Task.CompletedTask;
        _client.DisconnectedAsync += context =>
        {
            logger.LogWarning("MQTT topic sink terputus: {Reason}", context.Reason);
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
                await _client.ConnectAsync(BuildClientOptions(), stoppingToken);

                var subscribeBuilder = new MqttClientSubscribeOptionsBuilder();
                foreach (var topic in topics)
                {
                    subscribeBuilder = subscribeBuilder.WithTopicFilter(
                        f => f.WithTopic(topic).WithQualityOfServiceLevel(MqttQualityOfServiceLevel.AtLeastOnce));
                }

                var subscribeResult = await _client.SubscribeAsync(subscribeBuilder.Build(), stoppingToken);
                var rejected = subscribeResult.Items
                    .Where(item => item.ResultCode is not (MqttClientSubscribeResultCode.GrantedQoS0
                        or MqttClientSubscribeResultCode.GrantedQoS1
                        or MqttClientSubscribeResultCode.GrantedQoS2))
                    .Select(item => $"{item.TopicFilter.Topic} ({item.ResultCode})")
                    .ToArray();

                if (rejected.Length > 0)
                {
                    logger.LogWarning(
                        "MQTT topic sink ditolak broker untuk filter: {Rejected}.",
                        string.Join(", ", rejected));
                    await _client.DisconnectAsync();
                    await DelayAsync(TimeSpan.FromSeconds(5), stoppingToken);
                    continue;
                }

                logger.LogInformation(
                    "MQTT topic sink terhubung ke {Broker} dan berlangganan {Topics} tanpa menyimpan payload.",
                    _mqtt.BrokerUrl,
                    string.Join(", ", topics));
            }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
            {
                break;
            }
            catch (Exception ex)
            {
                logger.LogWarning(ex, "MQTT topic sink gagal terhubung ke {Broker}; mencoba lagi.", _mqtt.BrokerUrl);
            }

            await DelayAsync(TimeSpan.FromSeconds(5), stoppingToken);
        }

        if (_client?.IsConnected == true)
        {
            try { await _client.DisconnectAsync(); }
            catch (Exception ex) { logger.LogDebug(ex, "MQTT sink disconnect saat shutdown gagal."); }
        }
    }

    private MqttClientOptions BuildClientOptions()
    {
        var raw = _mqtt.BrokerUrl.Trim();
        var secure = raw.StartsWith("mqtts://", StringComparison.OrdinalIgnoreCase)
            || raw.StartsWith("ssl://", StringComparison.OrdinalIgnoreCase);
        var normalized = raw
            .Replace("mqtt://", "tcp://", StringComparison.OrdinalIgnoreCase)
            .Replace("mqtts://", "ssl://", StringComparison.OrdinalIgnoreCase);
        var uri = new Uri(normalized);
        var port = uri.Port > 0 ? uri.Port : secure ? 8883 : 1883;

        var builder = new MqttClientOptionsBuilder()
            .WithClientId($"helpdesk-rule-sink-{Environment.MachineName}")
            .WithTcpServer(uri.Host, port)
            .WithCleanSession(true)
            .WithKeepAlivePeriod(TimeSpan.FromSeconds(30))
            .WithTimeout(TimeSpan.FromSeconds(15));

        if (!string.IsNullOrWhiteSpace(_sink.Username))
            builder = builder.WithCredentials(_sink.Username, _sink.Password);

        if (secure)
            builder = builder.WithTlsOptions(tls => tls.UseTls());

        return builder.Build();
    }

    private static async Task DelayAsync(TimeSpan delay, CancellationToken stoppingToken)
    {
        try { await Task.Delay(delay, stoppingToken); }
        catch (OperationCanceledException) { }
    }
}
