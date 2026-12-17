namespace AuthUtility.Api.IoT;

// MstLogger.SourceType adalah varchar yang boleh kosong dan tanpa constraint. Operator
// memindahkan isinya dari VENDOR/INTERNAL ke Internal/LPA/Sinaubumi pada 2026-12-17,
// jadi pencocokan di sini abai huruf besar-kecil: perbedaan penulisan tidak boleh
// membuat filter mengembalikan nol baris tanpa pesan apa pun.
public static class IotSourceTypes
{
    // Label yang ditampilkan ke operator, urutan sama dengan filter di Portal IoT.
    public static readonly IReadOnlyList<string> Labels = ["Internal", "LPA", "Sinaubumi"];

    private static readonly Dictionary<string, string[]> Aliases =
        new(StringComparer.OrdinalIgnoreCase)
        {
            ["INTERNAL"] = ["Internal"],
            ["LPA"] = ["LPA"],
            ["SINAUBUMI"] = ["Sinaubumi"],
            // Nilai lama yang dipecah: perangkat vendor kini dibedakan mereknya.
            ["VENDOR"] = ["LPA", "Sinaubumi"],
        };

    public const string Usage = "Internal, LPA, atau Sinaubumi";

    public static bool IsKnown(string? value) =>
        !string.IsNullOrWhiteSpace(value) && Aliases.ContainsKey(value.Trim());

    // Fragmen WHERE untuk kolom SourceType. Nilainya selalu berasal dari tabel alias di
    // atas, bukan dari teks bebas pemanggil, sehingga penyisipan langsung tetap aman.
    public static string BuildPredicate(string column, string value)
    {
        var quoted = Aliases[value.Trim()]
            .Select(entry => $"'{entry.ToUpperInvariant()}'");

        return $"upper({column}) IN ({string.Join(", ", quoted)})";
    }
}
