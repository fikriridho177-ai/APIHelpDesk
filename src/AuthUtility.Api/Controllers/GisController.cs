using AuthUtility.Api.Gis;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Npgsql;

namespace AuthUtility.Api.Controllers;

// Peta GIS dari katalog dan PostGIS HelpDesk.
[ApiController]
[Route("api/gis")]
[Authorize]
public class GisController(
    GisLayerReader gisLayers,
    IPermissionService permissions,
    ILogger<GisController> logger
) : ControllerBase
{
    public const string MenuCode = "GIS_PETA";

    private Task<bool> CanRead() => permissions.HasPermissionAsync(User, MenuCode, MenuPermission.Read);

    [HttpGet("status")]
    public async Task<IActionResult> GetStatus(CancellationToken ct)
    {
        if (!await CanRead()) return Forbid();
        var (connected, message) = await gisLayers.CheckAsync(ct);
        if (!connected) logger.LogWarning("Peta GIS belum terhubung: {Message}", message);
        return Ok(new { configured = gisLayers.Configured, connected, rasterAvailable = gisLayers.RasterAvailable, message });
    }

    [HttpGet("layers")]
    public async Task<IActionResult> GetLayers(CancellationToken ct)
    {
        if (!await CanRead()) return Forbid();
        if (!gisLayers.Configured) return Unavailable("Peta GIS belum terhubung ke database HelpDesk.");
        NoStore();
        try
        {
            return Ok(new { layers = await gisLayers.ListLayersAsync(ct) });
        }
        catch (Exception error) when (error is NpgsqlException or PostgresException)
        {
            logger.LogError(error, "Gagal membaca katalog layer HelpDesk");
            return Unavailable("Data peta sementara tidak tersedia. Silakan coba lagi.");
        }
    }

    [HttpGet("layers/{id:guid}/preview")]
    public async Task<IActionResult> GetRasterPreview(Guid id, CancellationToken ct)
    {
        if (!await CanRead()) return Forbid();
        var data = await gisLayers.ReadRasterUploadAsync(id, "preview", ct);
        if (data == null) return NotFound();
        NoStore();
        return File(data, "image/png");
    }

    [HttpGet("layers/{id:guid}/tiles/{z:int}/{x:int}/{y}")]
    public async Task<IActionResult> GetVectorTile(Guid id, int z, int x, string y, CancellationToken ct)
    {
        if (!await CanRead()) return Forbid();
        if (!gisLayers.Configured) return Unavailable("Peta GIS belum terhubung ke database HelpDesk.");
        if (!TryTile(z, x, y, ".pbf", out var row)) return BadRequest(new { code = "INVALID_TILE", message = "Koordinat tile tidak valid." });
        NoStore();
        try
        {
            var tile = await gisLayers.GetVectorTileAsync(id, z, x, row, ct);
            CacheVersionedTile(tile);
            return ToResponse(tile, "application/vnd.mapbox-vector-tile");
        }
        catch (Exception error) when (error is NpgsqlException or PostgresException)
        {
            logger.LogError(error, "Gagal membaca tile vektor HelpDesk {Layer} {Z}/{X}/{Y}", id, z, x, row);
            return Unavailable("Data peta sementara tidak tersedia. Silakan coba lagi.");
        }
    }

    [HttpGet("layers/{id:guid}/raster/{z:int}/{x:int}/{y}")]
    public async Task<IActionResult> GetRasterTile(Guid id, int z, int x, string y, CancellationToken ct)
    {
        if (!await CanRead()) return Forbid();
        if (!gisLayers.Configured) return Unavailable("Peta GIS belum terhubung ke database HelpDesk.");
        if (!TryTile(z, x, y, ".png", out var row)) return BadRequest(new { code = "INVALID_TILE", message = "Koordinat tile tidak valid." });
        NoStore();
        try
        {
            var tile = await gisLayers.GetRasterTileAsync(id, z, x, row, ct);
            CacheVersionedTile(tile);
            return ToResponse(tile, "image/png");
        }
        catch (Exception error) when (error is NpgsqlException or PostgresException or IOException)
        {
            logger.LogError(error, "Gagal membaca tile raster HelpDesk {Layer} {Z}/{X}/{Y}", id, z, x, row);
            return Unavailable("Data peta sementara tidak tersedia. Silakan coba lagi.");
        }
    }

    // Batas tile XYZ: z 0..22, x/y < 2^z.
    private static bool TryTile(int z, int x, string yText, string extension, out int y)
    {
        y = -1;
        var text = yText.EndsWith(extension, StringComparison.OrdinalIgnoreCase) ? yText[..^extension.Length] : yText;
        if (!int.TryParse(text, out var value) || z < 0 || z > 22 || x < 0 || value < 0) return false;
        var size = 1L << z;
        if (x >= size || value >= size) return false;
        y = value;
        return true;
    }

    private void CacheVersionedTile(TileResult result)
    {
        if (result.Status is not (TileStatus.Ok or TileStatus.Empty) || !Request.Query.ContainsKey("v")) return;
        Response.Headers.CacheControl = "private, max-age=60";
        Response.Headers.Vary = "Authorization";
    }

    private IActionResult ToResponse(TileResult result, string contentType) => result.Status switch
    {
        TileStatus.Ok => File(result.Data!, contentType),
        TileStatus.Empty => File(Array.Empty<byte>(), contentType),
        TileStatus.Invalid => BadRequest(new { code = "INVALID_TILE", message = "Koordinat tile tidak valid." }),
        TileStatus.TooDense or TileStatus.TooLarge => UnprocessableEntity(new
        {
            code = result.Status == TileStatus.TooDense ? "TILE_TOO_DENSE" : "TILE_TOO_LARGE",
            message = "Tile ini melebihi batas pengiriman peta. Perbesar peta atau minta administrator GIS memecah dataset.",
        }),
        TileStatus.Timeout => Unavailable("Tile terlalu lama diproses. Perbesar peta lalu coba lagi."),
        _ => NotFound(new { code = "LAYER_NOT_FOUND", message = "Layer tidak tersedia." }),
    };

    private ObjectResult Unavailable(string message) =>
        StatusCode(StatusCodes.Status503ServiceUnavailable, new { code = "GIS_UNAVAILABLE", message });

    private void NoStore() => Response.Headers.CacheControl = "private, no-store";
}
