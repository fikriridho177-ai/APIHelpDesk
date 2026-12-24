using System.Globalization;
using System.Reflection;
using DocumentFormat.OpenXml;
using DocumentFormat.OpenXml.Packaging;
using DocumentFormat.OpenXml.Spreadsheet;

namespace AuthUtility.Api.Wad;

// Dilempar saat blangko tidak bisa dipakai. Pesan sudah berbahasa Indonesia karena
// langsung ditampilkan halaman sebagai alasan gagalnya unduhan.
public sealed class WadBlangkoException(string pesan) : Exception(pesan);

/* =========================================================
   PENGISIAN BLANGKO OVERFLOW XLSX
   Template = salinan "Blangko Overflow.xlsx" resmi dari folder pekerjaan; foto contoh
   dibuang, logo, gaya, dan blok tanda tangan dipertahankan. Satu lembar = satu wilayah
   untuk satu minggu, tiap bangunan air menempati tujuh baris (Senin-Minggu) yang
   ditandai merge vertikal pada kolom C.
   Hanya nilai sel yang ditulis, sehingga merge, gambar, dan area cetak tidak berubah.
   Jumlah blok dibaca dari template, bukan angka yang dikira-kira.
========================================================= */

public static class WadOverflowBlangkoService
{
    private const string TemplateResource = "Wad.BlangkoOverflow.xlsx";
    private const uint BarisPerBangunan = 7;
    private const string Tanda = "✓";
    private static readonly string[] Hari = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"];

    public static byte[] Bangun(WadOverflowLembarDto lembar, ICollection<string>? peringatan = null)
    {
        using var stream = BukaTemplate();
        using var doc = SpreadsheetDocument.Open(stream, true);
        var workbookPart = doc.WorkbookPart
            ?? throw new WadBlangkoException("Template blangko overflow tidak dapat dibuka.");
        PrepareWorkbook(workbookPart.Workbook);
        var shared = workbookPart.GetPartsOfType<SharedStringTablePart>().FirstOrDefault()?.SharedStringTable;
        var sheets = workbookPart.Workbook.Sheets?.Elements<Sheet>().ToList() ?? [];

        var groups = lembar.Rows
            .GroupBy(row => KunciWilayah(row.Wilayah))
            .Where(group => group.Key.Length > 0)
            .ToDictionary(group => group.Key, PotongPerBangunan, StringComparer.Ordinal);
        var namaWilayah = lembar.Rows
            .Where(row => KunciWilayah(row.Wilayah).Length > 0)
            .GroupBy(row => KunciWilayah(row.Wilayah), StringComparer.Ordinal)
            .ToDictionary(group => group.Key, group => Teks(group.First().Wilayah), StringComparer.Ordinal);

        var terpakai = new List<string>();
        var kop = BulanLembar(lembar);
        foreach (var sheet in sheets)
        {
            var kunci = KunciWilayah(sheet.Name?.Value ?? "");
            if (kunci.Length == 0) continue;
            if (sheet.Id?.Value == null) continue;
            if (workbookPart.GetPartById(sheet.Id.Value) is not WorksheetPart part) continue;

            var worksheet = part.Worksheet;
            var blocks = BlokRows(worksheet);
            if (blocks.Count == 0) continue;

            if (!groups.TryGetValue(kunci, out var baris))
            {
                // Lembar wilayah lain ikut terkirim dalam satu berkas. Nama contoh pada
                // template dibersihkan supaya tidak terbaca sebagai catatan minggu ini.
                IsiKop(worksheet, shared, "", kop.Tahun, "");
                foreach (var start in blocks) KosongkanBlok(worksheet, start);
                continue;
            }

            IsiKop(worksheet, shared, kop.Label, kop.Tahun, lembar.Minggu);
            var terisi = IsiBangunan(worksheet, blocks, baris);
            if (terisi < baris.Count)
            {
                peringatan?.Add(
                    $"Lembar {sheet.Name?.Value} hanya punya {blocks.Count} blok bangunan, "
                    + $"{baris.Count - terisi} catatan minggu ini tidak ikut tercetak.");
            }
            terpakai.Add(kunci);
        }

        if (terpakai.Count == 0)
        {
            var diminta = string.IsNullOrWhiteSpace(lembar.Wilayah)
                ? "wilayah yang ada datanya"
                : lembar.Wilayah.Trim().StartsWith("wilayah", StringComparison.OrdinalIgnoreCase)
                    ? lembar.Wilayah.Trim()
                    : $"wilayah {lembar.Wilayah.Trim()}";
            throw new WadBlangkoException(
                $"Template blangko belum punya lembar untuk {diminta}. Nama lembar harus sama dengan wilayah bangunan air.");
        }

        foreach (var wilayah in groups.Keys
                     .Where(kunci => !terpakai.Contains(kunci, StringComparer.Ordinal))
                     .Select(kunci => namaWilayah.GetValueOrDefault(kunci) ?? kunci))
        {
            var nama = wilayah.Trim().StartsWith("Wilayah", StringComparison.OrdinalIgnoreCase)
                ? wilayah.Trim()
                : $"Wilayah {wilayah.Trim()}";
            peringatan?.Add($"{nama} belum punya lembar di template, catatannya tidak ikut tercetak.");
        }

        doc.Save();
        return stream.ToArray();
    }

    /* ---------- template & lembar ---------- */

    private static MemoryStream BukaTemplate()
    {
        using var resource = Assembly.GetExecutingAssembly().GetManifestResourceStream(TemplateResource)
            ?? throw new WadBlangkoException($"Template {TemplateResource} tidak ikut terpasang pada API.");
        var stream = new MemoryStream();
        resource.CopyTo(stream);
        stream.Position = 0;
        return stream;
    }

    private static void PrepareWorkbook(Workbook workbook)
    {
        if (workbook.CalculationProperties == null)
            workbook.AppendChild(new CalculationProperties());
        workbook.CalculationProperties!.FullCalculationOnLoad = true;
    }

    private static string KunciWilayah(string? nilai)
        => string.Join(' ', Teks(nilai).ToUpperInvariant().Split(' ', StringSplitOptions.RemoveEmptyEntries));

    // Bulan diambil dari Senin minggu itu supaya label "Bulan" konsisten dengan kode
    // minggu, walau tanggal acuan pengguna jatuh di bulan sebelah.
    private static (string Label, int Tahun) BulanLembar(WadOverflowLembarDto lembar)
    {
        var senin = ParseTanggal(lembar.AwalMinggu) ?? ParseTanggal(lembar.Rows.FirstOrDefault()?.Tanggal);
        var bulan = senin?.Month ?? lembar.Bulan;
        var tahun = senin?.Year ?? lembar.Tahun;
        var nama = CultureInfo.GetCultureInfo("id-ID").DateTimeFormat.GetMonthName(bulan);
        return ($"{nama} {tahun}", tahun);
    }

    private static DateOnly? ParseTanggal(string? nilai)
        => DateOnly.TryParseExact(Teks(nilai), "yyyy-MM-dd", CultureInfo.InvariantCulture,
            DateTimeStyles.None, out var hasil)
            ? hasil
            : null;

    private static string Teks(string? nilai) => (nilai ?? "").Trim();

    // Blok bangunan air = merge vertikal setinggi tujuh baris pada kolom C ("No").
    private static List<uint> BlokRows(Worksheet worksheet)
    {
        var hasil = new List<uint>();
        foreach (var merge in worksheet.Descendants<MergeCell>())
        {
            var bagian = Teks(merge.Reference?.Value).Split(':', StringSplitOptions.RemoveEmptyEntries);
            if (bagian.Length != 2) continue;
            var (kolomAwal, barisAwal) = UraikanReferensi(bagian[0]);
            var (kolomAkhir, barisAkhir) = UraikanReferensi(bagian[1]);
            if (kolomAwal != 3 || kolomAkhir != 3) continue;
            if (barisAkhir - barisAwal + 1 != BarisPerBangunan) continue;
            hasil.Add(barisAwal);
        }
        hasil.Sort();
        return hasil;
    }

    private static (int Column, uint Row) UraikanReferensi(string referensi)
    {
        var kolom = ColumnNomor(new string(referensi.TakeWhile(char.IsLetter).ToArray()));
        var angka = new string(referensi.SkipWhile(char.IsLetter).ToArray());
        return uint.TryParse(angka, NumberStyles.None, CultureInfo.InvariantCulture, out var baris)
            ? (kolom, baris)
            : (kolom, 0);
    }

    /* ---------- isi ---------- */

    // Label "Bulan :" / "Minggu:" ada di kolom keterangan kop; nilainya ditulis pada sel
    // tepat di kanannya. Judul disegar mengikuti tahun minggu agar tidak tertinggal.
    private static void IsiKop(
        Worksheet worksheet,
        SharedStringTable? shared,
        string bulan,
        int tahun,
        string minggu)
    {
        for (var baris = 1u; baris <= 10; baris += 1)
        {
            for (var kolom = 1; kolom <= 16; kolom += 1)
            {
                var teks = BacaTeks(worksheet, ColumnLetter(kolom) + baris, shared);
                if (teks == null) continue;
                var upper = teks.ToUpperInvariant();
                if (upper.Contains("BULAN")) SetText(worksheet, ColumnLetter(kolom + 1) + baris, bulan);
                else if (upper.Contains("MINGGU")) SetText(worksheet, ColumnLetter(kolom + 1) + baris, minggu);
                else if (upper.Contains("LAPORAN OVERFLOW"))
                    SetText(worksheet, ColumnLetter(kolom) + baris, $"LAPORAN OVERFLOW {tahun}");
            }
        }
    }

    // Baris datang sudah urut bangunan (tujuh hari per bangunan, mengikuti SortOrder
    // master), jadi dipotong per KodeAset berturut-turut. Urutan hari dirapikan di
    // dalam potongan, urutan bangunan tidak disentuh.
    private static List<List<WadOverflowRowDto>> PotongPerBangunan(IEnumerable<WadOverflowRowDto> rows)
    {
        var hasil = new List<List<WadOverflowRowDto>>();
        string? kunci = null;
        foreach (var row in rows)
        {
            if (!string.Equals(kunci, row.KodeAset, StringComparison.Ordinal))
            {
                kunci = row.KodeAset;
                hasil.Add([]);
            }
            hasil[^1].Add(row);
        }
        foreach (var potongan in hasil)
            potongan.Sort((kiri, kanan) => string.CompareOrdinal(kiri.Tanggal, kanan.Tanggal));
        return hasil;
    }

    private static int IsiBangunan(Worksheet worksheet, List<uint> blocks, List<List<WadOverflowRowDto>> bangunan)
    {
        var terisi = 0;
        for (var index = 0; index < blocks.Count; index += 1)
        {
            if (index >= bangunan.Count)
            {
                KosongkanBlok(worksheet, blocks[index]);
                continue;
            }
            IsiBlok(worksheet, blocks[index], index + 1, bangunan[index]);
            terisi += 1;
        }
        return terisi;
    }

    private static void IsiBlok(
        Worksheet worksheet,
        uint start,
        int nomor,
        IReadOnlyList<WadOverflowRowDto> hari)
    {
        var awal = hari[0];
        SetNumber(worksheet, $"C{start}", nomor);
        SetText(worksheet, $"D{start}", Teks(awal.Kanal));
        SetText(worksheet, $"E{start}", Teks(awal.NamaBangunan));
        SetText(worksheet, $"F{start}", UkuranBlok(awal));

        var buka = hari.Count(x => Sama(x.StatusOperasi, "BUKA"));
        var tutup = hari.Count(x => Sama(x.StatusOperasi, "TUTUP"));

        for (var index = 0; index < BarisPerBangunan; index += 1)
        {
            var baris = start + (uint)index;
            var item = index < hari.Count ? hari[index] : null;
            SetText(worksheet, $"H{baris}", item == null ? "" : LabelHari(item.Tanggal));
            IsiTanda(worksheet, $"I{baris}", item != null && Sama(item.StatusOperasi, "BUKA"));
            IsiTanda(worksheet, $"J{baris}", item != null && Sama(item.StatusOperasi, "TUTUP"));
            if (index == 0 && buka + tutup > 0) SetText(worksheet, $"K{baris}", $"{buka}/{tutup}");
            else KosongkanSel(worksheet, $"K{baris}");
            SetNumber(worksheet, $"L{baris}", item?.MukaAirCm);
            SetNumber(worksheet, $"M{baris}", item?.TinggiLuapanCm);
            SetText(worksheet, $"N{baris}", item == null ? "" : CatatanBlok(item));
        }
    }

    private static void IsiTanda(Worksheet worksheet, string address, bool terisi)
    {
        if (terisi) SetText(worksheet, address, Tanda);
        else KosongkanSel(worksheet, address);
    }

    // Blangko cuma punya satu kolom keterangan, jadi kondisi fisik dan detail bukaan
    // digabung. Sel dibiarkan kosong bila hari itu belum dicatat supaya petugas masih
    // bisa menulis tangan.
    private static string CatatanBlok(WadOverflowRowDto item)
        => string.Join(" — ", new[] { item.KondisiFisik, item.Keterangan }
            .Select(Teks)
            .Where(teks => teks.Length > 0));

    private static string UkuranBlok(WadOverflowRowDto item)
    {
        var papan = item.JumlahPapan is { } jumlah ? $"({jumlah} papan)" : "";
        return string.Join("\n", new[] { Teks(item.UkuranDimensi), papan }.Where(teks => teks.Length > 0));
    }

    private static string LabelHari(string tanggal)
    {
        var hari = ParseTanggal(tanggal);
        if (hari == null) return tanggal;
        return $"{Hari[((int)hari.Value.DayOfWeek + 6) % 7]} {hari.Value:dd-MM}";
    }

    private static bool Sama(string? kiri, string kanan) => string.Equals(Teks(kiri), kanan, StringComparison.OrdinalIgnoreCase);

    private static void KosongkanBlok(Worksheet worksheet, uint start)
    {
        foreach (var kolom in new[] { "C", "D", "E", "F" })
            KosongkanSel(worksheet, $"{kolom}{start}");
        for (var index = 0; index < BarisPerBangunan; index += 1)
        {
            var baris = start + (uint)index;
            foreach (var kolom in new[] { "G", "H", "I", "J", "K", "L", "M", "N" })
                KosongkanSel(worksheet, $"{kolom}{baris}");
        }
    }

    /* ---------- sel ---------- */

    private static string? BacaTeks(Worksheet worksheet, string address, SharedStringTable? shared)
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

    private static void SetText(Worksheet worksheet, string address, string text)
    {
        var cell = GetCell(worksheet, address);
        KeepStyle(worksheet, cell);
        cell.CellFormula = null;
        cell.CellValue = null;
        cell.InlineString = null;
        if (text.Length == 0)
        {
            cell.DataType = null;
            return;
        }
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

    private static void SetNumber(Worksheet worksheet, string address, int value)
        => SetNumber(worksheet, address, (decimal?)value);

    private static void KosongkanSel(Worksheet worksheet, string address)
    {
        var cell = FindCell(worksheet, address);
        if (cell == null) return;
        cell.CellFormula = null;
        cell.CellValue = null;
        cell.InlineString = null;
        cell.DataType = null;
    }

    // Sel baru (mis. nilai "Bulan" di O3) mengikuti format sel terdekat supaya tidak
    // muncul kotak polos di tengah kop blangko.
    private static void KeepStyle(Worksheet worksheet, Cell cell)
    {
        if (cell.StyleIndex != null) return;
        var referensi = cell.CellReference!.Value!;
        var kolom = new string(referensi.TakeWhile(char.IsLetter).ToArray());
        var baris = referensi[kolom.Length..];
        var nomorBaris = uint.Parse(baris, CultureInfo.InvariantCulture);
        var nomorKolom = ColumnNomor(kolom);
        for (var geser = 1; geser <= 3 && cell.StyleIndex == null; geser += 1)
        {
            var kiri = nomorKolom - geser > 0
                ? FindCell(worksheet, $"{ColumnLetter(nomorKolom - geser)}{baris}")
                : null;
            var atas = FindCell(worksheet, $"{kolom}{Math.Max(1, (int)nomorBaris - geser)}");
            cell.StyleIndex = kiri?.StyleIndex ?? atas?.StyleIndex;
        }
    }

    private static int ColumnNomor(string letters)
    {
        var kolom = 0;
        foreach (var karakter in letters.ToUpperInvariant())
            kolom = kolom * 26 + (karakter - 'A' + 1);
        return kolom;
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
        var sheetData = worksheet.GetFirstChild<SheetData>() ?? worksheet.AppendChild(new SheetData());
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
