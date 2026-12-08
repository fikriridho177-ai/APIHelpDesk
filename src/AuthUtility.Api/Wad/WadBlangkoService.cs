using System.Globalization;
using System.Text.RegularExpressions;
using DocumentFormat.OpenXml;
using DocumentFormat.OpenXml.Packaging;
using DocumentFormat.OpenXml.Spreadsheet;

namespace AuthUtility.Api.Wad;

// Mengisi blangko resmi Curah Hujan Wilayah (W1–W4) serta TMAK dan TMAT dari
// template Job. Hanya sel input yang diubah: nilai pengamatan per tanggal dan
// kepala blangko (bulan, tahun, kode blok). Formula, tanda tangan, gambar, dan
// tata letak tetap.
public static class WadBlangkoService
{
    public sealed record RainRow(string Pos, DateTime Tanggal, decimal? Pagi, decimal? Sore);
    public sealed record TmakRow(string Pos, DateTime Tanggal, decimal? Nilai);
    public sealed record TmatRow(string Pos, string Wilayah, DateTime Tanggal, decimal? Nilai);

    private static readonly string[] MonthNames =
    {
        "", "Januari", "Februari", "Maret", "April", "Mei", "Juni",
        "Juli", "Agustus", "September", "Oktober", "November", "Desember",
    };

    public static byte[] BuildCurahHujan(
        Stream template,
        IReadOnlyCollection<string> gauges,
        IReadOnlyCollection<RainRow> monthRows,
        int year,
        int month)
    {
        using var output = new MemoryStream();
        template.CopyTo(output);
        output.Position = 0;

        using (var document = SpreadsheetDocument.Open(output, true))
        {
            var workbookPart = document.WorkbookPart
                ?? throw new InvalidDataException("Template blangko tidak memiliki workbook.");
            var workbook = workbookPart.Workbook;
            PrepareWorkbook(workbook);

            for (var wilayah = 1; wilayah <= 4; wilayah += 1)
            {
                var sheet = workbook.Sheets?.Elements<Sheet>()
                    .FirstOrDefault(item => item.Name == $"W {wilayah}");
                var sheetId = sheet?.Id?.Value;
                if (sheetId == null) continue;
                if (workbookPart.GetPartById(sheetId) is not WorksheetPart worksheetPart) continue;
                var worksheet = worksheetPart.Worksheet;

                var prefix = $"W{wilayah}-";
                var gauge = gauges
                    .Where(pos => pos.StartsWith(prefix, StringComparison.OrdinalIgnoreCase))
                    .OrderBy(pos => pos, StringComparer.OrdinalIgnoreCase)
                    .FirstOrDefault();
                var series = monthRows
                    .Where(row => gauge != null ? string.Equals(row.Pos, gauge, StringComparison.OrdinalIgnoreCase)
                        : row.Pos.StartsWith(prefix, StringComparison.OrdinalIgnoreCase))
                    .Where(row => row.Tanggal.Year == year && row.Tanggal.Month == month)
                    .ToList();

                var blok = (gauge ?? series.FirstOrDefault()?.Pos ?? "").Split('-').ElementAtOrDefault(1);
                if (!string.IsNullOrWhiteSpace(blok)) SetText(worksheet, "D9", $": {blok}");
                SetText(worksheet, "D7", $": {MonthNames[month]}");
                SetText(worksheet, "D8", $": {year}");

                foreach (var day in series)
                {
                    var rowIndex = 11 + day.Tanggal.Day;
                    SetNumber(worksheet, $"D{rowIndex}", day.Pagi);
                    SetNumber(worksheet, $"E{rowIndex}", day.Sore);
                }

                worksheet.Save();
            }

            workbook.Save();
        }

        return output.ToArray();
    }

    public static string MonthLabel(int month) => MonthNames[month];

    public static string FileName(int year, int month, string? titik = null) =>
        $"Blangko Curah Hujan {MonthNames[month]} {year}{TitikSuffix(titik)}.xlsx";

    public static string FileName(string kind, int year, int month, string? titik = null) =>
        $"Blangko {kind} {MonthNames[month]} {year}{TitikSuffix(titik)}.xlsx";

    // Rentang harian/mingguan memakai label periode bebas (mis. "04 Desember 2026").
    public static string FileName(string kind, string periodLabel, string? titik = null) =>
        $"Blangko {kind} {periodLabel}{TitikSuffix(titik)}.xlsx";

    public static string FileNameAnnual(int year) =>
        $"Rekap TMAT, TMAK & Curah Hujan {year}.xlsx";

    private static string TitikSuffix(string? titik) =>
        string.IsNullOrWhiteSpace(titik)
            ? ""
            : $" - {Regex.Replace(titik.Trim(), @"[\\/:*?""<>|]", "-")}";

    // TMAK: empat kolom pengamatan mingguan (tanggal baris 6, nilai per lokasi
    // mulai baris 7). Lokasi dicocokkan dengan kode blok pada view TMAK.
    public static byte[] BuildTmak(
        Stream template,
        IReadOnlyCollection<TmakRow> readings,
        int year,
        int month)
    {
        var monthReadings = readings
            .Where(row => row.Tanggal.Year == year && row.Tanggal.Month == month)
            .ToList();
        var codes = monthReadings
            .Select(row => row.Pos)
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .OrderBy(pos => pos, StringComparer.OrdinalIgnoreCase)
            .Select(pos => (Pos: pos, Tokens: Tokens(pos)))
            .ToList();

        using var output = new MemoryStream();
        template.CopyTo(output);
        output.Position = 0;

        using (var document = SpreadsheetDocument.Open(output, true))
        {
            var workbookPart = document.WorkbookPart
                ?? throw new InvalidDataException("Template blangko tidak memiliki workbook.");
            PrepareWorkbook(workbookPart.Workbook);
            var shared = workbookPart.SharedStringTablePart?.SharedStringTable;

            var layout = new (string Sheet, string MonthCell, string LabelColumn, int FirstValueColumn)[]
            {
                ("W1", "H2", "B", 3),
                ("W2", "H2", "B", 3),
                ("W3", "I2", "C", 4),
                ("W4", "I2", "C", 4),
                ("KIN", "I2", "C", 4),
            };

            foreach (var spec in layout)
            {
                var worksheet = FindWorksheet(workbookPart, spec.Sheet);
                if (worksheet == null) continue;

                SetText(worksheet, spec.MonthCell, $"Bulan : {MonthNames[month]} {year}");
                var rataRow = FindRowContaining(worksheet, shared, "Rata-Rata", 6, 40);

                var matched = new List<(int Row, List<TmakRow> Items)>();
                for (var rowIndex = 7; rowIndex < (rataRow ?? 0); rowIndex += 1)
                {
                    var label = ReadCellText(worksheet, $"{spec.LabelColumn}{rowIndex}", shared);
                    if (string.IsNullOrWhiteSpace(label)) continue;
                    var pos = BestMatch(label, codes)?.Pos;
                    if (pos == null) continue;
                    matched.Add((rowIndex, monthReadings
                        .Where(item => string.Equals(item.Pos, pos, StringComparison.OrdinalIgnoreCase))
                        .ToList()));
                }

                var buckets = new (int From, int To)[] { (1, 7), (8, 15), (16, 22), (23, 31) };
                var sheetReadings = matched.SelectMany(item => item.Items).ToList();
                for (var bucket = 0; bucket < buckets.Length; bucket += 1)
                {
                    var (from, to) = buckets[bucket];
                    var dates = sheetReadings
                        .Where(item => item.Tanggal.Day >= from && item.Tanggal.Day <= to)
                        .Select(item => item.Tanggal.Date)
                        .ToList();
                    if (dates.Count == 0) continue;
                    SetSerial(worksheet, $"{ColumnLetter(spec.FirstValueColumn + bucket)}6", dates.Max());
                }

                foreach (var (rowIndex, items) in matched)
                {
                    for (var bucket = 0; bucket < buckets.Length; bucket += 1)
                    {
                        var (from, to) = buckets[bucket];
                        var pick = items
                            .Where(item => item.Nilai != null && item.Tanggal.Day >= from && item.Tanggal.Day <= to)
                            .OrderByDescending(item => item.Tanggal)
                            .ThenByDescending(item => item.Nilai)
                            .FirstOrDefault();
                        SetNumber(worksheet, $"{ColumnLetter(spec.FirstValueColumn + bucket)}{rowIndex}", pick?.Nilai);
                    }
                }

                worksheet.Save();
            }

            workbookPart.Workbook.Save();
        }

        return output.ToArray();
    }

    // TMAT: periode I (tanggal 1–15) dan periode II (16–31); nilai terakhir per
    // periode. Kode TPMAT dicocokkan dengan KodePersil pada view TMAT.
    public static byte[] BuildTmat(
        Stream template,
        IReadOnlyCollection<TmatRow> readings,
        int year,
        int month)
    {
        var monthReadings = readings
            .Where(row => row.Tanggal.Year == year && row.Tanggal.Month == month)
            .ToList();

        using var output = new MemoryStream();
        template.CopyTo(output);
        output.Position = 0;

        using (var document = SpreadsheetDocument.Open(output, true))
        {
            var workbookPart = document.WorkbookPart
                ?? throw new InvalidDataException("Template blangko tidak memiliki workbook.");
            PrepareWorkbook(workbookPart.Workbook);
            var shared = workbookPart.SharedStringTablePart?.SharedStringTable;

            var layout = new (string Sheet, string Prefix, bool Kin)[]
            {
                ("W1", "W1-", false),
                (" W2", "W2-", false),
                (" W3", "W3-", false),
                ("W4", "W4-", false),
                ("KIN 01", "", true),
            };

            foreach (var spec in layout)
            {
                var worksheet = FindWorksheet(workbookPart, spec.Sheet);
                if (worksheet == null) continue;

                var bulanRow = FindRowContaining(worksheet, shared, "Bulan/Tahun", 1, 12);
                if (bulanRow == null) continue;
                SetText(worksheet, $"D{bulanRow}", $": {MonthNames[month]}");
                SetNumber(worksheet, $"E{bulanRow}", year);

                var headerRow = FindRowContaining(worksheet, shared, "KODE TPMAT", 1, 20);
                if (headerRow == null) continue;
                var keteranganRow = FindRowContaining(worksheet, shared, "Keterangan", headerRow.Value + 1, 60)
                    ?? headerRow.Value + 40;

                var candidates = monthReadings
                    .Select(item => (Item: item, Code: ScopeCode(item, spec.Prefix, spec.Kin)))
                    .Where(item => item.Code != null)
                    .GroupBy(item => item.Item.Pos, StringComparer.OrdinalIgnoreCase)
                    .Select(group => (Pos: group.Key, Tokens: Tokens(group.First().Code!)))
                    .OrderBy(item => item.Pos, StringComparer.OrdinalIgnoreCase)
                    .ToList();

                for (var rowIndex = headerRow.Value + 2; rowIndex < keteranganRow; rowIndex += 1)
                {
                    var labelRill = ReadCellText(worksheet, $"C{rowIndex}", shared);
                    var labelSk = ReadCellText(worksheet, $"D{rowIndex}", shared);
                    if (string.IsNullOrWhiteSpace(labelRill) && string.IsNullOrWhiteSpace(labelSk)) continue;

                    var pos = MatchRow(labelRill, labelSk, candidates);
                    if (pos == null) continue;
                    var items = monthReadings
                        .Where(item => string.Equals(item.Pos, pos, StringComparison.OrdinalIgnoreCase))
                        .ToList();
                    WritePeriod(worksheet, items, 1, 15, $"E{rowIndex}", $"F{rowIndex}");
                    WritePeriod(worksheet, items, 16, 31, $"G{rowIndex}", $"H{rowIndex}");
                }

                worksheet.Save();
            }

            workbookPart.Workbook.Save();
        }

        return output.ToArray();
    }

    // Rekap tahunan resmi: satu berkas gabungan berisi Curah Hujan bulanan,
    // TMAK per periode, dan TMAT manual per periode. Nilai periodik memakai
    // aturan blangko bulanan: pengamatan terakhir pada tanggal 1–15 / 16–31.
    // Formula, grafik, dan tanda tangan template tetap seperti aslinya.
    public static byte[] BuildRekapTahunan(
        Stream template,
        int year,
        IReadOnlyCollection<string> gauges,
        IReadOnlyCollection<RainRow> rainRows,
        IReadOnlyCollection<TmakRow> tmakRows,
        IReadOnlyCollection<TmatRow> tmatRows)
    {
        using var output = new MemoryStream();
        template.CopyTo(output);
        output.Position = 0;

        using (var document = SpreadsheetDocument.Open(output, true))
        {
            var workbookPart = document.WorkbookPart
                ?? throw new InvalidDataException("Template rekap tidak memiliki workbook.");
            PrepareWorkbook(workbookPart.Workbook);
            var shared = workbookPart.SharedStringTablePart?.SharedStringTable;

            FillAnnualRain(workbookPart, gauges, rainRows, year);
            FillAnnualTmak(workbookPart, shared, tmakRows, year);
            FillAnnualTmat(workbookPart, shared, tmatRows, year);
            SetYearLabel(workbookPart, "From TMAT Manual Bulanan", "D5", year);
            SetYearLabel(workbookPart, "TMAK Per Bulan", "C4", year);

            workbookPart.Workbook.Save();
        }

        return output.ToArray();
    }

    // Curah Hujan: total mm dan jumlah hari hujan per bulan untuk gauge utama
    // tiap wilayah (sama dengan blangko bulanan) serta kolom KM9.
    private static void FillAnnualRain(
        WorkbookPart workbookPart,
        IReadOnlyCollection<string> gauges,
        IReadOnlyCollection<RainRow> rows,
        int year)
    {
        var worksheet = FindWorksheet(workbookPart, "Curah Hujan");
        if (worksheet == null) return;
        SetText(worksheet, "C4", $"TAHUN {year}");

        var columns = new (int TotalColumn, int DaysColumn, Func<string, bool> Match)[]
        {
            (3, 4, pos => pos.StartsWith("W1-", StringComparison.OrdinalIgnoreCase)),
            (5, 6, pos => pos.StartsWith("W2-", StringComparison.OrdinalIgnoreCase)),
            (7, 8, pos => pos.StartsWith("W3-", StringComparison.OrdinalIgnoreCase)),
            (9, 10, pos => pos.StartsWith("W4-", StringComparison.OrdinalIgnoreCase)),
            (11, 12, IsKm9Gauge),
        };

        foreach (var (totalColumn, daysColumn, match) in columns)
        {
            var gauge = gauges
                .Where(match)
                .OrderBy(pos => pos, StringComparer.OrdinalIgnoreCase)
                .FirstOrDefault();
            if (gauge == null) continue;

            var series = rows
                .Where(row => string.Equals(row.Pos, gauge, StringComparison.OrdinalIgnoreCase)
                    && row.Tanggal.Year == year)
                .ToList();
            for (var month = 1; month <= 12; month += 1)
            {
                var monthRows = series.Where(row => row.Tanggal.Month == month).ToList();
                if (monthRows.Count == 0) continue;

                var total = monthRows.Sum(row => (row.Pagi ?? 0m) + (row.Sore ?? 0m));
                var rainyDays = monthRows
                    .GroupBy(row => row.Tanggal.Day)
                    .Count(group => group.Sum(row => (row.Pagi ?? 0m) + (row.Sore ?? 0m)) > 0m);
                var rowIndex = 8 + month - 1;
                SetNumber(worksheet, $"{ColumnLetter(totalColumn)}{rowIndex}", total);
                SetNumber(worksheet, $"{ColumnLetter(daysColumn)}{rowIndex}", rainyDays);
            }
        }

        worksheet.Save();
    }

    private static void FillAnnualTmak(
        WorkbookPart workbookPart,
        SharedStringTable? shared,
        IReadOnlyCollection<TmakRow> readings,
        int year)
    {
        var worksheet = FindWorksheet(workbookPart, "TMAK Per Priode");
        if (worksheet == null) return;
        SetText(worksheet, "C4", $"TAHUN {year}");

        var yearRows = readings.Where(row => row.Tanggal.Year == year).ToList();
        var candidates = yearRows
            .Select(row => row.Pos)
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .OrderBy(pos => pos, StringComparer.OrdinalIgnoreCase)
            .Select(pos => (Pos: pos, Tokens: Tokens(pos)))
            .ToList();

        var empty = 0;
        for (var rowIndex = 7; rowIndex <= 60; rowIndex += 1)
        {
            var label = ReadCellText(worksheet, $"B{rowIndex}", shared);
            if (string.IsNullOrWhiteSpace(label))
            {
                empty += 1;
                if (empty >= 3) break;
                continue;
            }
            empty = 0;

            var pos = BestMatch(label, candidates)?.Pos;
            if (pos == null) continue;
            var items = yearRows
                .Where(item => string.Equals(item.Pos, pos, StringComparison.OrdinalIgnoreCase))
                .Select(item => (item.Tanggal, item.Nilai))
                .ToList();
            WriteAnnualCells(worksheet, rowIndex, 5, items);
        }

        worksheet.Save();
    }

    private static void FillAnnualTmat(
        WorkbookPart workbookPart,
        SharedStringTable? shared,
        IReadOnlyCollection<TmatRow> readings,
        int year)
    {
        var worksheet = FindWorksheet(workbookPart, "Fom TMAT Manual Priode");
        if (worksheet == null) return;
        SetText(worksheet, "D5", $"TAHUN {year}");

        var yearRows = readings.Where(row => row.Tanggal.Year == year).ToList();
        var candidates = yearRows
            .Select(row => row.Pos)
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .Select(pos => (Pos: pos, Tokens: Tokens(StripRegion(pos))))
            .OrderBy(item => item.Pos, StringComparer.OrdinalIgnoreCase)
            .ToList();

        var empty = 0;
        for (var rowIndex = 9; rowIndex <= 140; rowIndex += 1)
        {
            var labelRill = ReadCellText(worksheet, $"C{rowIndex}", shared);
            var labelSk = ReadCellText(worksheet, $"D{rowIndex}", shared);
            if (string.IsNullOrWhiteSpace(labelRill) && string.IsNullOrWhiteSpace(labelSk))
            {
                empty += 1;
                if (empty >= 3) break;
                continue;
            }
            empty = 0;

            var pos = MatchRow(labelRill, labelSk, candidates);
            if (pos == null) continue;
            var items = yearRows
                .Where(item => string.Equals(item.Pos, pos, StringComparison.OrdinalIgnoreCase))
                .Select(item => (item.Tanggal, item.Nilai))
                .ToList();
            WriteAnnualCells(worksheet, rowIndex, 8, items);
        }

        worksheet.Save();
    }

    private static void WriteAnnualCells(
        Worksheet worksheet,
        int rowIndex,
        int firstColumn,
        List<(DateTime Tanggal, decimal? Nilai)> items)
    {
        for (var month = 1; month <= 12; month += 1)
        {
            var baseColumn = firstColumn + (month - 1) * 2;
            WriteAnnualPeriod(worksheet, rowIndex, baseColumn, items, month, 1, 15);
            WriteAnnualPeriod(worksheet, rowIndex, baseColumn + 1, items, month, 16, 31);
        }
    }

    private static void WriteAnnualPeriod(
        Worksheet worksheet,
        int rowIndex,
        int column,
        List<(DateTime Tanggal, decimal? Nilai)> items,
        int month,
        int fromDay,
        int toDay)
    {
        var pick = items
            .Where(item => item.Nilai != null
                && item.Tanggal.Month == month
                && item.Tanggal.Day >= fromDay
                && item.Tanggal.Day <= toDay)
            .OrderByDescending(item => item.Tanggal)
            .ThenByDescending(item => item.Nilai)
            .FirstOrDefault();
        if (pick.Nilai == null) return;
        SetNumber(worksheet, $"{ColumnLetter(column)}{rowIndex}", pick.Nilai);
    }

    private static void SetYearLabel(WorkbookPart workbookPart, string sheetName, string address, int year)
    {
        var worksheet = FindWorksheet(workbookPart, sheetName);
        if (worksheet == null) return;
        SetText(worksheet, address, $"TAHUN {year}");
        worksheet.Save();
    }

    private static string StripRegion(string pos) =>
        Regex.Replace(pos, @"^W\d+-", "", RegexOptions.IgnoreCase);

    // Kolom KM9 pada rekap curah hujan memakai gauge pos KM9/KIN bila ada.
    private static bool IsKm9Gauge(string pos)
    {
        if (pos.StartsWith("KI", StringComparison.OrdinalIgnoreCase)) return true;
        return Regex.IsMatch(pos, @"KM\s*-?\s*0?9(?!\d)", RegexOptions.IgnoreCase);
    }

    private static void WritePeriod(
        Worksheet worksheet,
        List<TmatRow> items,
        int fromDay,
        int toDay,
        string dateAddress,
        string valueAddress)
    {
        var pick = items
            .Where(item => item.Nilai != null && item.Tanggal.Day >= fromDay && item.Tanggal.Day <= toDay)
            .OrderByDescending(item => item.Tanggal)
            .ThenByDescending(item => item.Nilai)
            .FirstOrDefault();
        if (pick == null) return;
        SetText(worksheet, dateAddress, pick.Tanggal.ToString("dd/MM/yyyy", CultureInfo.InvariantCulture));
        SetNumber(worksheet, valueAddress, pick.Nilai);
    }

    private static string? ScopeCode(TmatRow item, string prefix, bool kin)
    {
        if (!kin)
            return item.Pos.StartsWith(prefix, StringComparison.OrdinalIgnoreCase)
                ? item.Pos[prefix.Length..].Trim()
                : null;
        var isKin = string.Equals(item.Wilayah, "KIN", StringComparison.OrdinalIgnoreCase)
            || item.Pos.StartsWith("KI-", StringComparison.OrdinalIgnoreCase);
        if (!isKin) return null;
        var match = Regex.Match(item.Pos, @"^KI-?\d+-", RegexOptions.IgnoreCase);
        return match.Success ? item.Pos[match.Length..].Trim() : item.Pos.Trim();
    }

    private static void PrepareWorkbook(Workbook workbook)
    {
        if (workbook.CalculationProperties == null)
            workbook.AppendChild(new CalculationProperties());
        workbook.CalculationProperties!.FullCalculationOnLoad = true;
    }

    private static Worksheet? FindWorksheet(WorkbookPart workbookPart, string name)
    {
        var sheet = workbookPart.Workbook.Sheets?.Elements<Sheet>()
            .FirstOrDefault(item => string.Equals(item.Name?.Value?.Trim(), name.Trim(), StringComparison.OrdinalIgnoreCase));
        var sheetId = sheet?.Id?.Value;
        if (sheetId == null) return null;
        return workbookPart.GetPartById(sheetId) as WorksheetPart is { } part ? part.Worksheet : null;
    }

    private static uint? FindRowContaining(
        Worksheet worksheet,
        SharedStringTable? shared,
        string token,
        uint startRow,
        uint endRow)
    {
        for (var row = startRow; row <= endRow; row += 1)
        {
            foreach (var column in new[] { "A", "B", "C", "D" })
            {
                var text = ReadCellText(worksheet, $"{column}{row}", shared);
                if (text != null && text.Contains(token, StringComparison.OrdinalIgnoreCase)) return row;
            }
        }
        return null;
    }

    private static string? ReadCellText(Worksheet worksheet, string address, SharedStringTable? shared)
    {
        var cell = FindCell(worksheet, address);
        if (cell == null) return null;
        if (cell.DataType?.Value == CellValues.SharedString
            && cell.CellValue != null
            && int.TryParse(cell.CellValue.Text, NumberStyles.Integer, CultureInfo.InvariantCulture, out var index)
            && shared != null
            && index >= 0 && index < shared.ChildElements.Count)
        {
            return shared.ElementAt(index).InnerText;
        }
        if (cell.DataType?.Value == CellValues.InlineString)
            return cell.InlineString?.InnerText;
        return cell.CellValue?.Text;
    }

    private static string? MatchRow(
        string? labelRill,
        string? labelSk,
        List<(string Pos, List<object> Tokens)> candidates)
    {
        var rill = BestMatch(labelRill, candidates);
        var sk = BestMatch(labelSk, candidates);
        if (rill == null) return sk?.Pos;
        if (sk == null) return rill.Value.Pos;
        return rill.Value.Score >= sk.Value.Score ? rill.Value.Pos : sk.Value.Pos;
    }

    private static (string Pos, int Score)? BestMatch(
        string? label,
        List<(string Pos, List<object> Tokens)> candidates)
    {
        if (string.IsNullOrWhiteSpace(label)) return null;
        var labelTokens = Tokens(label);
        if (labelTokens.Count == 0) return null;

        (string Pos, int Score)? best = null;
        foreach (var (pos, tokens) in candidates)
        {
            foreach (var left in TokenVariants(labelTokens, isLabel: true))
            {
                foreach (var right in TokenVariants(tokens, isLabel: false))
                {
                    var (length, exact) = CommonPrefix(left, right);
                    if (!exact && length < 2) continue;
                    var score = (exact ? 1000 : 0) + length * 10 - Math.Abs(right.Count - left.Count);
                    if (best == null || score > best.Value.Score) best = (pos, score);
                }
            }
        }
        return best;
    }

    private static (int Length, bool Exact) CommonPrefix(List<object> left, List<object> right)
    {
        var length = 0;
        while (length < left.Count && length < right.Count && Equals(left[length], right[length]))
            length += 1;
        return (length, length == left.Count && length == right.Count);
    }

    // Variasi token: label resmi memakai awalan sub-blok "A."/"B." yang tidak
    // ada pada kode view; kode view kadang memakai awalan huruf tunggal.
    private static IEnumerable<List<object>> TokenVariants(List<object> tokens, bool isLabel)
    {
        yield return tokens;
        if (tokens.Count < 3 || tokens[0] is not string first || first.Length != 1) yield break;
        if (isLabel)
        {
            if (first is "A" or "B") yield return tokens.Skip(1).ToList();
        }
        else if (tokens[1] is string)
        {
            yield return tokens.Skip(1).ToList();
        }
    }

    private static readonly HashSet<string> LabelNoise = new(StringComparer.Ordinal) { "PSL", "KNL" };

    private static List<object> Tokens(string? text)
    {
        var tokens = new List<object>();
        if (string.IsNullOrWhiteSpace(text)) return tokens;
        foreach (Match chunk in Regex.Matches(text.ToUpperInvariant(), @"\d+|[A-Z]+"))
        {
            var value = chunk.Value;
            if (char.IsDigit(value[0]))
            {
                if (int.TryParse(value, NumberStyles.None, CultureInfo.InvariantCulture, out var number))
                    tokens.Add(number);
                continue;
            }
            if (!LabelNoise.Contains(value)) tokens.Add(value);
        }
        return tokens;
    }

    private static string ColumnLetter(int column)
    {
        var letters = "";
        while (column > 0)
        {
            var remainder = (column - 1) % 26;
            letters = (char)('A' + remainder) + letters;
            column = (column - 1) / 26;
        }
        return letters;
    }

    private static void SetSerial(Worksheet worksheet, string address, DateTime value)
    {
        var cell = GetCell(worksheet, address);
        KeepStyle(worksheet, cell);
        cell.CellFormula = null;
        cell.InlineString = null;
        cell.DataType = CellValues.Number;
        cell.CellValue = new CellValue(value.ToOADate().ToString("0.#####", CultureInfo.InvariantCulture));
    }

    private static void SetText(Worksheet worksheet, string address, string text)
    {
        var cell = GetCell(worksheet, address);
        KeepStyle(worksheet, cell);
        cell.CellFormula = null;
        cell.CellValue = null;
        cell.DataType = CellValues.InlineString;
        cell.InlineString = new InlineString(new Text(text) { Space = SpaceProcessingModeValues.Preserve });
    }

    private static void SetNumber(Worksheet worksheet, string address, decimal? value)
    {
        var cell = GetCell(worksheet, address);
        KeepStyle(worksheet, cell);
        cell.CellFormula = null;
        cell.InlineString = null;
        cell.CellValue = value == null ? null : new CellValue(value.Value.ToString(CultureInfo.InvariantCulture));
        cell.DataType = value == null ? null : CellValues.Number;
    }

    // Sel baru mengikuti format sel pasangannya (PAGI/SORE) atau baris pertama.
    private static void KeepStyle(Worksheet worksheet, Cell cell)
    {
        if (cell.StyleIndex != null) return;
        var reference = cell.CellReference!.Value!;
        var column = new string(reference.TakeWhile(char.IsLetter).ToArray());
        var row = reference[column.Length..];
        var sibling = column == "D" ? $"E{row}" : column == "E" ? $"D{row}" : null;
        var style = (sibling == null ? null : FindCell(worksheet, sibling)?.StyleIndex) ?? FindCell(worksheet, "D12")?.StyleIndex;
        if (style != null) cell.StyleIndex = style.Value;
    }

    private static Cell? FindCell(Worksheet worksheet, string address)
    {
        var rowIndex = uint.Parse(new string(address.SkipWhile(char.IsLetter).ToArray()), CultureInfo.InvariantCulture);
        var row = worksheet.GetFirstChild<SheetData>()?.Elements<Row>()
            .FirstOrDefault(item => item.RowIndex?.Value == rowIndex);
        return row?.Elements<Cell>()
            .FirstOrDefault(item => string.Equals(item.CellReference?.Value, address, StringComparison.OrdinalIgnoreCase));
    }

    private static Cell GetCell(Worksheet worksheet, string address)
    {
        var sheetData = worksheet.GetFirstChild<SheetData>()
            ?? worksheet.AppendChild(new SheetData());
        var rowIndex = uint.Parse(new string(address.SkipWhile(char.IsLetter).ToArray()), CultureInfo.InvariantCulture);

        Row? row = null;
        foreach (var candidate in sheetData.Elements<Row>())
        {
            if (candidate.RowIndex == null) continue;
            if (candidate.RowIndex.Value == rowIndex) { row = candidate; break; }
            if (candidate.RowIndex.Value > rowIndex)
            {
                row = new Row { RowIndex = rowIndex };
                candidate.InsertBeforeSelf(row);
                break;
            }
        }
        row ??= sheetData.AppendChild(new Row { RowIndex = rowIndex });

        var columnKey = new string(address.TakeWhile(char.IsLetter).ToArray());
        Cell? cell = null;
        foreach (var candidate in row.Elements<Cell>())
        {
            var candidateReference = candidate.CellReference?.Value;
            if (candidateReference == null) continue;
            if (string.Equals(candidateReference, address, StringComparison.OrdinalIgnoreCase)) { cell = candidate; break; }
            if (string.CompareOrdinal(new string(candidateReference.TakeWhile(char.IsLetter).ToArray()), columnKey) > 0)
            {
                cell = new Cell { CellReference = address };
                candidate.InsertBeforeSelf(cell);
                break;
            }
        }
        return cell ?? row.AppendChild(new Cell { CellReference = address });
    }
}
