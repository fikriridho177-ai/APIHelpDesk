namespace AuthUtility.Api.Gis;

// GUID sentinel yang menandai layer "persil" (RSUP/GHS/RSTM) sebagai target edit,
// supaya GisEditController tahu bahwa publish harus menulis ke MstPersilGeom (helpdesk DB)
// bukan ke WebGIS eksternal.
public static class PersilLayerIds
{
    public static readonly Guid RSUP = new("00000000-0000-4000-8000-0000000000c1");
    public static readonly Guid GHS = new("00000000-0000-4000-8000-0000000000c2");
    public static readonly Guid RSTM = new("00000000-0000-4000-8000-0000000000c3");

    public static string? Sumber(Guid layerId) => layerId switch
    {
        var g when g == RSUP => "RSUP",
        var g when g == GHS => "GHS",
        var g when g == RSTM => "RSTM",
        _ => null,
    };

    public static Guid LayerId(string sumber) => sumber.Trim().ToUpperInvariant() switch
    {
        "RSUP" => RSUP,
        "GHS" => GHS,
        "RSTM" => RSTM,
        _ => Guid.Empty,
    };
}
