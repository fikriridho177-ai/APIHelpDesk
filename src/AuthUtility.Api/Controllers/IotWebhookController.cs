using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using AuthUtility.Api.IoT;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;

namespace AuthUtility.Api.Controllers;

/// <summary>
/// Penerima webhook EMQX untuk status dan telemetry perangkat. Endpoint
/// memakai jalur ingest yang sama dengan MQTT bridge agar payload tersimpan
/// ke database ketika bridge tidak berjalan.
/// </summary>
[ApiController]
[Route("api/iot/webhook")]
public sealed class IotWebhookController(
    MqttBridgeService bridge,
    IOptions<IotWebhookOptions> webhookOptions,
    IOptions<IotMqttOptions> mqttOptions,
    ILogger<IotWebhookController> logger) : ControllerBase
{
    [HttpPost("emqx")]
    [AllowAnonymous]
    [RequestSizeLimit(64 * 1024)]
    public async Task<IActionResult> Emqx(CancellationToken cancellationToken)
    {
        var secret = webhookOptions.Value.Secret;
        if (string.IsNullOrWhiteSpace(secret))
        {
            return StatusCode(StatusCodes.Status503ServiceUnavailable, new
            {
                message = "Webhook IoT belum dikonfigurasi."
            });
        }

        if (!TokenMatches(secret))
            return Unauthorized(new { message = "Token webhook tidak valid." });

        var body = await ReadBodyAsync();
        if (string.IsNullOrWhiteSpace(body))
            return BadRequest(new { message = "Body webhook kosong." });

        string topic;
        string payload;
        try
        {
            using var document = JsonDocument.Parse(body);
            var root = document.RootElement;
            if (root.ValueKind != JsonValueKind.Object)
                return BadRequest(new { message = "Body webhook harus berupa objek JSON." });

            topic = ReadString(root, "topic", "topic_name", "Topic") ?? "";
            payload = ReadPayload(root) ?? "";
        }
        catch (JsonException)
        {
            return BadRequest(new { message = "Body webhook bukan JSON valid." });
        }

        if (string.IsNullOrWhiteSpace(topic) || string.IsNullOrWhiteSpace(payload))
            return BadRequest(new { message = "topic dan payload wajib diisi." });

        if (!IsSupportedTopic(topic))
        {
            return BadRequest(new
            {
                message = "Topik webhook harus berakhiran /telemetry atau /status."
            });
        }

        if (bridge.IsConnected)
        {
            logger.LogDebug(
                "Webhook {Topic} dilewati karena MQTT bridge aktif sebagai penulis database.",
                topic);
            return Accepted(new { status = "skipped", reason = "mqtt-bridge-active" });
        }

        try
        {
            var stored = await bridge.IngestExternalMessageAsync(topic, payload, cancellationToken);
            if (!stored)
                return BadRequest(new { message = "Topik atau payload webhook tidak dikenali." });

            return Accepted(new { status = "accepted" });
        }
        catch (Exception ex)
        {
            logger.LogError(ex, "Webhook gagal memproses topik {Topic}.", topic);
            return StatusCode(StatusCodes.Status500InternalServerError, new
            {
                message = "Gagal memproses webhook."
            });
        }
    }

    private bool IsSupportedTopic(string topic)
    {
        var prefix = (mqttOptions.Value.TopicPrefix ?? "").Trim().TrimEnd('/');
        if (prefix.Length == 0)
            prefix = "rsup/wad";

        if (!topic.StartsWith($"{prefix}/devices/", StringComparison.OrdinalIgnoreCase))
            return false;

        return topic.EndsWith("/telemetry", StringComparison.OrdinalIgnoreCase)
            || topic.EndsWith("/status", StringComparison.OrdinalIgnoreCase);
    }

    private bool TokenMatches(string expected)
    {
        var provided = Request.Headers["X-Webhook-Token"].ToString().Trim();
        if (provided.Length == 0)
        {
            var authorization = Request.Headers.Authorization.ToString().Trim();
            if (authorization.StartsWith("Bearer ", StringComparison.OrdinalIgnoreCase))
                provided = authorization["Bearer ".Length..].Trim();
        }

        if (provided.Length == 0)
            return false;

        var providedHash = SHA256.HashData(Encoding.UTF8.GetBytes(provided));
        var expectedHash = SHA256.HashData(Encoding.UTF8.GetBytes(expected));
        return CryptographicOperations.FixedTimeEquals(providedHash, expectedHash);
    }

    private async Task<string> ReadBodyAsync()
    {
        using var reader = new StreamReader(Request.Body, Encoding.UTF8);
        return await reader.ReadToEndAsync();
    }

    private static string? ReadString(JsonElement root, params string[] names)
    {
        foreach (var name in names)
        {
            if (root.TryGetProperty(name, out var value)
                && value.ValueKind == JsonValueKind.String)
            {
                var text = value.GetString();
                if (!string.IsNullOrWhiteSpace(text))
                    return text.Trim();
            }
        }

        return null;
    }

    private static string? ReadPayload(JsonElement root)
    {
        if (!root.TryGetProperty("payload", out var payload))
            return null;

        if (payload.ValueKind == JsonValueKind.String)
        {
            var text = payload.GetString() ?? "";
            var encoding = ReadString(root, "payload_encoding", "encoding");
            if (string.Equals(encoding, "base64", StringComparison.OrdinalIgnoreCase))
            {
                try
                {
                    text = Encoding.UTF8.GetString(Convert.FromBase64String(text));
                }
                catch (FormatException)
                {
                    return null;
                }
            }

            return text.Trim().Length == 0 ? null : text;
        }

        if (payload.ValueKind is JsonValueKind.Object or JsonValueKind.Array)
            return payload.GetRawText();

        return null;
    }
}
