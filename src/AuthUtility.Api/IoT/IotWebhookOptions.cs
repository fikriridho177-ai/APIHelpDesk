namespace AuthUtility.Api.IoT;

public sealed class IotWebhookOptions
{
    /// <summary>
    /// Shared secret yang harus dikirim EMQX pada header X-Webhook-Token.
    /// Webhook nonaktif bila nilai ini kosong.
    /// </summary>
    public string Secret { get; set; } = "";

    public bool Enabled => !string.IsNullOrWhiteSpace(Secret);
}
