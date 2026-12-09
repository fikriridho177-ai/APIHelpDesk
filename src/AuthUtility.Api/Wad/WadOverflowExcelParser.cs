using ClosedXML.Excel;

namespace AuthUtility.Api.Wad;

public static class WadOverflowExcelParser
{
    public sealed record ParsedBuilding(
        string KodeAset,
        string Kanal,
        string NamaBangunan,
        string? UkuranDimensi,
        string? Wilayah,
        List<ParsedLog> Logs);

    public sealed record ParsedLog(
        DateOnly TanggalLog,
        string? StatusOperasi,
        string? DetailBukaan,
        string? KondisiFisik,
        string? Keterangan);

    public sealed record ParseResult(
        List<ParsedBuilding> Buildings,
        List<string> Warnings);

    public static ParseResult Parse(Stream stream)
    {
        var warnings = new List<string>();
        var buildings = new List<ParsedBuilding>();

        using var workbook = new XLWorkbook(stream);

        foreach (var sheet in workbook.Worksheets)
        {
            var kodeAset = sheet.Name.Trim();
            if (!kodeAset.StartsWith("M", StringComparison.OrdinalIgnoreCase))
            {
                warnings.Add($"Sheet '{sheet.Name}' dilewati: bukan format M01–M46.");
                continue;
            }

            var building = ParseSheet(sheet, kodeAset, warnings);
            if (building != null) buildings.Add(building);
        }

        if (buildings.Count == 0)
            warnings.Add("Tidak ada data bangunan yang berhasil dibaca dari file.");

        return new ParseResult(buildings, warnings);
    }

    private static ParsedBuilding? ParseSheet(IXLWorksheet sheet, string kodeAset, List<string> warnings)
    {
        var lastRow = sheet.LastRowUsed()?.RowNumber() ?? 0;
        if (lastRow < 7)
        {
            warnings.Add($"Sheet '{kodeAset}' kosong atau terlalu pendek.");
            return null;
        }

        string? kanal = null;
        string? nama = null;
        string? ukuran = null;
        string? wilayah = null;
        var logs = new List<ParsedLog>();

        var currentRow = 6;
        while (currentRow <= lastRow)
        {
            var noCell = sheet.Cell(currentRow, 2);
            var noValue = noCell.GetValue<string>();

            if (!string.IsNullOrWhiteSpace(noValue) && int.TryParse(noValue.Trim(), out _))
            {
                kanal = ReadMergedOrCurrent(sheet, currentRow, 3);
                nama = ReadMergedOrCurrent(sheet, currentRow, 4);
                ukuran = ReadMergedOrCurrent(sheet, currentRow, 5);
                wilayah = ReadWilayah(sheet, currentRow);
            }

            var tanggalCell = sheet.Cell(currentRow, 7);
            var tanggalStr = tanggalCell.GetValue<string>();
            if (!string.IsNullOrWhiteSpace(tanggalStr))
            {
                var tanggal = ParseTanggal(tanggalStr.Trim());
                if (tanggal != null)
                {
                    var buka = ReadMergedOrCurrent(sheet, currentRow, 8);
                    var tutup = ReadMergedOrCurrent(sheet, currentRow, 9);
                    var keterangan = ReadMergedOrCurrent(sheet, currentRow, 10);

                    var (status, detail) = MapKondisi(buka, tutup, keterangan);
                    logs.Add(new ParsedLog(tanggal.Value, status, detail, null, keterangan?.Trim()));
                }
            }

            currentRow++;
        }

        if (string.IsNullOrWhiteSpace(nama))
        {
            warnings.Add($"Sheet '{kodeAset}': nama bangunan tidak ditemukan.");
            return null;
        }

        return new ParsedBuilding(kodeAset, kanal?.Trim() ?? "", nama.Trim(), ukuran?.Trim(), wilayah, logs);
    }

    private static string? ReadMergedOrCurrent(IXLWorksheet sheet, int row, int column)
    {
        var cell = sheet.Cell(row, column);
        var value = cell.GetValue<string>();
        if (!string.IsNullOrWhiteSpace(value)) return value.Trim();

        var merged = cell.MergedRange();
        if (merged != null)
        {
            var firstValue = merged.FirstCell().GetValue<string>();
            if (!string.IsNullOrWhiteSpace(firstValue)) return firstValue.Trim();
        }
        return null;
    }

    private static string? ReadWilayah(IXLWorksheet sheet, int row)
    {
        for (var r = row; r >= 6; r--)
        {
            var cell = sheet.Cell(r, 2);
            var value = cell.GetValue<string>();
            if (!string.IsNullOrWhiteSpace(value) && value.Trim().StartsWith("Wilayah", StringComparison.OrdinalIgnoreCase))
                return value.Trim();
        }
        return null;
    }

    private static DateOnly? ParseTanggal(string text)
    {
        var parts = text.Split(' ', 2, StringSplitOptions.RemoveEmptyEntries);
        if (parts.Length < 2) return null;

        if (!int.TryParse(parts[0], out var day)) return null;
        var month = ParseMonth(parts[1]);
        if (month == null) return null;

        var year = 2026;
        try
        {
            return new DateOnly(year, month.Value, day);
        }
        catch
        {
            return null;
        }
    }

    private static int? ParseMonth(string text)
    {
        var lower = text.ToLowerInvariant();
        if (lower.StartsWith("jan")) return 1;
        if (lower.StartsWith("feb")) return 2;
        if (lower.StartsWith("mar")) return 3;
        if (lower.StartsWith("apr")) return 4;
        if (lower.StartsWith("mei")) return 5;
        if (lower.StartsWith("jun")) return 6;
        if (lower.StartsWith("jul")) return 7;
        if (lower.StartsWith("agu")) return 8;
        if (lower.StartsWith("sep")) return 9;
        if (lower.StartsWith("okt")) return 10;
        if (lower.StartsWith("nov")) return 11;
        if (lower.StartsWith("des")) return 12;
        return null;
    }

    private static (string? status, string? detail) MapKondisi(string? buka, string? tutup, string? keterangan)
    {
        var bukaTrim = buka?.Trim().ToUpperInvariant();
        var tutupTrim = tutup?.Trim().ToUpperInvariant();

        if (bukaTrim == "P" || bukaTrim == "T")
        {
            var status = bukaTrim == "P" ? "BUKA" : "TUTUP";
            var detail = keterangan?.Trim();
            return (status, detail);
        }

        if (!string.IsNullOrWhiteSpace(keterangan))
        {
            var ket = keterangan.Trim().ToLowerInvariant();
            if (ket.Contains("buka") || ket.Contains("dibuka")) return ("BUKA", keterangan.Trim());
            if (ket.Contains("tutup") || ket.Contains("ditutup")) return ("TUTUP", keterangan.Trim());
        }

        return (null, keterangan?.Trim());
    }
}
