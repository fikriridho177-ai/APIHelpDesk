namespace AuthUtility.Api.IoT;

// Development-only payload inspector. Default nonaktif; token tidak boleh
// di-commit. Aktifkan lewat environment:
//   PayloadInspector__Enabled=true
//   PayloadInspector__DeveloperToken=<token development>
public sealed class PayloadInspectorOptions
{
    public bool Enabled { get; set; }

    public string DeveloperToken { get; set; } = "";

    public int MaxPayloadBytes { get; set; } = 8192;

    public bool IsActive => Enabled && !string.IsNullOrWhiteSpace(DeveloperToken);
}
