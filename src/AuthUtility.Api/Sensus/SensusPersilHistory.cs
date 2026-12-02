namespace AuthUtility.Api.Sensus;

public static class SensusPersilHistory
{
    public sealed record Entry(string Source, string PersilId, string Code, string? Wilayah,
        string? Afdeling, int JenisId, DateOnly Last, int Count);

    public static string[] Sources(string source) => source switch
    {
        "RSUP_KELAPA" => [source, "KLP"],
        "RSUP_NANAS" => [source, "TNM_NNS", "LHN_NNS"],
        _ => [source],
    };

    public static Dictionary<(string PersilId, int JenisId), (Entry Latest, int Count)> Match(
        string source, IEnumerable<PersilReader.Persil> parcels, IEnumerable<Entry> entries)
    {
        var current = parcels.ToList();
        var ids = current.Select(p => p.PersilId!.Trim()).ToHashSet(StringComparer.Ordinal);
        var allowed = Sources(source).ToHashSet(StringComparer.Ordinal);
        var legacyKeys = current.SelectMany(parcel => new[] { parcel.Kode, parcel.PersilKode }
                .Where(code => !string.IsNullOrWhiteSpace(code) && !string.IsNullOrWhiteSpace(parcel.Wilayah))
                .Select(code => (Key: Location(code, parcel.Wilayah, parcel.Afdeling), Id: parcel.PersilId!.Trim())))
            .Distinct()
            .ToLookup(x => x.Key, x => x.Id);

        var result = new Dictionary<(string, int), (Entry, int)>();
        foreach (var entry in entries)
        {
            if (!allowed.Contains(entry.Source)) continue;
            var id = entry.PersilId.Trim();
            if (entry.Source == source)
            {
                if (!ids.Contains(id)) continue;
            }
            else
            {
                var matches = legacyKeys[Location(entry.Code, entry.Wilayah, entry.Afdeling)].ToArray();
                if (!matches.Contains(id, StringComparer.Ordinal))
                {
                    if (matches.Length != 1) continue;
                    id = matches[0];
                }
            }

            var key = (id, entry.JenisId);
            if (!result.TryGetValue(key, out var previous))
                result[key] = (entry, entry.Count);
            else
                result[key] = (entry.Last > previous.Item1.Last ||
                    (entry.Last == previous.Item1.Last && entry.Source == source) ? entry : previous.Item1,
                    previous.Item2 + entry.Count);
        }
        return result;
    }

    private static (string Code, string Wilayah, string Afdeling) Location(string? code, string? wilayah, string? afdeling) =>
        (Normalize(code), Normalize(wilayah), Normalize(afdeling));

    private static string Normalize(string? value) => value?.Trim().ToUpperInvariant() ?? "";
}
