using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using AuthUtility.Api.IoT;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;

namespace AuthUtility.Api.Controllers;

// Jalur observasi development. Endpoint ini terpisah dari telemetry produksi:
// tidak menulis database, tidak mengirim MQTT, dan hanya meneruskan payload ke
// browser lewat hub realtime.
[ApiController]
[Route("api/iot/payload-inspector")]
public sealed class PayloadInspectorController(
    IOptions<PayloadInspectorOptions> options,
    PayloadInspectorBroadcaster broadcaster,
    ILogger<PayloadInspectorController> logger) : ControllerBase
{
    [HttpPost("ingest")]
    [AllowAnonymous]
    public async Task<IActionResult> Ingest()
    {
        var settings = options.Value;

        if (!settings.IsActive)
            return NotFound();

        var providedToken = Request.Headers["X-Inspector-Token"].ToString();
        if (!TokenMatches(providedToken, settings.DeveloperToken))
            return Unauthorized(new { message = "Token inspector tidak valid." });

        var firmwareMode = Header("X-Firmware-Mode");
        if (firmwareMode is not ("development_shadow" or "development_isolated"))
        {
            return StatusCode(StatusCodes.Status403Forbidden, new
            {
                message = "Header X-Firmware-Mode harus development_shadow atau development_isolated."
            });
        }

        var deviceId = Truncate(Header("X-Device-Id"), 64);
        if (deviceId.Length == 0)
            return BadRequest(new { message = "Header X-Device-Id wajib diisi." });

        var platform = Truncate(Header("X-Device-Platform"), 32);
        var firmwareVersion = Truncate(Header("X-Firmware-Version"), 32);

        var mqttStatus = Header("X-Mqtt-Status").ToLowerInvariant();
        if (mqttStatus is not ("success" or "fail" or "not_tested"))
            mqttStatus = "not_tested";

        var sourceMode = Header("X-Source-Mode").ToLowerInvariant();
        if (sourceMode is not ("realtime" or "buffer"))
            sourceMode = "realtime";

        var maxBytes = Math.Clamp(settings.MaxPayloadBytes, 512, 65536);
        var payload = await ReadBodyLimitedAsync(maxBytes);

        if (payload is null)
            return StatusCode(StatusCodes.Status413PayloadTooLarge, new { message = "Payload melebihi batas inspector." });

        if (string.IsNullOrWhiteSpace(payload))
            return BadRequest(new { message = "Payload kosong." });

        var validJson = true;
        try
        {
            using var document = JsonDocument.Parse(payload);
        }
        catch (JsonException)
        {
            validJson = false;
        }

        var payloadEvent = new PayloadInspectorEvent(
            Guid.NewGuid().ToString("N"),
            DateTimeOffset.UtcNow,
            deviceId,
            platform,
            firmwareMode,
            mqttStatus,
            sourceMode,
            payload,
            Encoding.UTF8.GetByteCount(payload),
            validJson);

        // Fire-and-forget: browser yang lambat/tidak ada tidak boleh menahan
        // firmware. Payload tidak disimpan di mana pun.
        _ = broadcaster.PublishAsync(payloadEvent);

        logger.LogDebug(
            "Inspector payload {DeviceId} mode={Mode} size={Size} mqtt={MqttStatus} valid={Valid}",
            deviceId,
            firmwareMode,
            payloadEvent.SizeBytes,
            mqttStatus,
            validJson);

        return StatusCode(StatusCodes.Status202Accepted, new
        {
            receivedAt = payloadEvent.ReceivedAt,
            sizeBytes = payloadEvent.SizeBytes,
            validJson
        });
    }

    [HttpGet("status")]
    [Authorize]
    public IActionResult Status()
    {
        var settings = options.Value;

        return Ok(new
        {
            enabled = settings.IsActive,
            subscribers = broadcaster.SubscriberCount
        });
    }

    private string Header(string name) => Request.Headers[name].ToString().Trim();

    private static string Truncate(string value, int maxLength)
        => value.Length <= maxLength ? value : value[..maxLength];

    private static bool TokenMatches(string provided, string expected)
    {
        if (provided.Length == 0 || expected.Length == 0)
            return false;

        var providedBytes = Encoding.UTF8.GetBytes(provided);
        var expectedBytes = Encoding.UTF8.GetBytes(expected);

        return providedBytes.Length == expectedBytes.Length
            && CryptographicOperations.FixedTimeEquals(providedBytes, expectedBytes);
    }

    private async Task<string?> ReadBodyLimitedAsync(int maxBytes)
    {
        if (Request.ContentLength is > 0 && Request.ContentLength > maxBytes)
            return null;

        using var reader = new StreamReader(
            Request.Body,
            Encoding.UTF8,
            detectEncodingFromByteOrderMarks: false,
            bufferSize: 1024,
            leaveOpen: true);

        var builder = new StringBuilder();
        var buffer = new char[1024];
        var totalBytes = 0;

        while (true)
        {
            var read = await reader.ReadAsync(buffer, HttpContext.RequestAborted);
            if (read == 0)
                break;

            totalBytes += Encoding.UTF8.GetByteCount(buffer.AsSpan(0, read));
            if (totalBytes > maxBytes)
                return null;

            builder.Append(buffer, 0, read);
        }

        return builder.ToString();
    }
}
