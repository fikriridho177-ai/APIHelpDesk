using System.Text.Json;
using System.Text.Json.Nodes;
using AuthUtility.Api.Gis;
using AuthUtility.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

public partial class GisEditController
{
    internal static JsonObject PublishedCollection(string shape, string? metadata)
    {
        var original = JsonNode.Parse(shape)!.AsObject();
        var collection = (string?)original["type"] == "FeatureCollection"
            ? original
            : new JsonObject
            {
                ["type"] = "FeatureCollection",
                ["features"] = new JsonArray(new JsonObject
                {
                    ["type"] = "Feature",
                    ["geometry"] = original,
                    ["properties"] = JsonSerializer.SerializeToNode(VectorAttributes(metadata)),
                }),
            };
        var features = collection["features"]!.AsArray();
        var ids = new HashSet<string>(StringComparer.Ordinal);
        for (var i = 0; i < features.Count; i++)
        {
            var feature = features[i]!.AsObject();
            // Prefix each legacy ID deterministically and persist it on the first edit.
            var id = feature["id"]?.ToString();
            if (string.IsNullOrWhiteSpace(id) || !ids.Add(id))
            {
                id = $"hd-feature-{i + 1}";
                while (!ids.Add(id)) id += "-";
            }
            feature["id"] = id;
        }
        return collection;
    }

    private async Task<PublishOutcome> PublishActiveFeatureAsync(GisLayerEdit change, CancellationToken ct)
    {
        if (PersilLayerIds.Sumber(change.LayerId) is string source)
        {
            if (db.Database.IsNpgsql()) await db.Database.ExecuteSqlInterpolatedAsync(
                $"SELECT pg_advisory_xact_lock(hashtext({change.LayerId.ToString()}))", ct);
            return await persilPublisher.ApplyAsync(source, change.Operation, change.TargetFeatureId,
                change.FeatureGeojson, change.Properties, ct);
        }

        return await publisher.ApplyAsync(change.LayerId, change.Operation, change.TargetFeatureId,
            change.FeatureGeojson, change.Properties, change.Id, ct);
    }
}
