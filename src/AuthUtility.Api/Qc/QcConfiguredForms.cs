using System.Text.Json.Nodes;
using static AuthUtility.Api.Qc.QcConfiguredGrid.Kind;

namespace AuthUtility.Api.Qc;

internal static class QcConfiguredForms
{
    private static readonly QcConfiguredGrid Tebas = new(
        "Tebas dan Sanitasi", "TrnQcInspSampelTebasSanitasi", "vwQcTebasSanitasiDetail", "vwQcTebasSanitasiRekap",
        "samples", 44,
        [
            new("jalurSampel", "JalurSampel", Text, 50),
            new("luasM2", "LuasM2", Numeric),
            new("tebasDiAtas20Cm", "TebasDiAtas20Cm", Numeric),
            new("tebasDiBawah20Cm", "TebasDiBawah20Cm", Numeric),
            new("jumlahPohon", "JumlahPohon", Integer),
            new("gulmaMerambatPohon", "GulmaMerambatPohon", Integer),
            new("buahBajang", "BuahBajang", Integer),
            new("kelapaTumbuh", "KelapaTumbuh", Integer),
            new("perdu", "Perdu", Integer),
            new("pelepahTandanSabut", "PelepahTandanSabut", Integer),
            new("kategoriHB", "KategoriHB", Text, 1, ["H", "B"]),
        ], ["spupRotasi", "subpersil"], CheckTebas);

    private static readonly QcConfiguredGrid PupukTabur = Pupuk("Tabur", 7,
        [new("pupukDicampurKg", "PupukDicampurKg", Numeric)]);
    private static readonly QcConfiguredGrid PupukDasar = Pupuk("Dasar", 8,
        [new("luasHa", "LuasHa", Numeric), new("nomorJalurSampel", "NomorJalurSampel", Text, 50)]);
    private static readonly QcConfiguredGrid PupukPower = Pupuk("Power", 11, []);

    private static readonly QcConfiguredGrid Inventaris = new(
        "Inventaris Kelapa", "TrnQcInspInventarisKelapa", "vwQcInventarisKelapaDetail", "vwQcInventarisKelapaRekap", "samples", 50,
        [
            new("jalurSampel", "JalurSampel", Text, 50),
            new("bulanTanam", "BulanTanam", Month),
            new("hitungWilayah", "HitungWilayah", Integer),
            new("hitungQc", "HitungQc", Integer),
            new("tanamanTm", "TanamanTm", Integer),
            new("tanamanTbm", "TanamanTbm", Integer),
            new("tumbang", "Tumbang", Integer), new("mati", "Mati", Integer),
            new("stres", "Stres", Integer), new("nonHybrid", "NonHybrid", Integer),
            new("keterangan", "Keterangan", Text, 250, Optional: true),
        ], ["subpersil"]);

    private static readonly QcConfiguredGrid Pengiriman = new(
        "Pengiriman Nenas", "TrnQcInspPengirimanNenas", "vwQcPengirimanNenasDetail", "vwQcPengirimanNenasRekap", "samples", 10,
        [
            new("persilKode", "PersilKode", Text, 100),
            new("tkBor", "TkBor", Integer), new("tkKhl", "TkKhl", Integer),
            new("n1", "N1", Integer), new("n2", "N2", Integer), new("n3", "N3", Integer),
            new("n4", "N4", Integer), new("n5", "N5", Integer),
            new("kcb", "Kcb", Text, 50, Optional: true),
            new("jenisKegiatan", "JenisKegiatan", Text, 100, Optional: true),
            new("mulaiMuat", "MulaiMuat", Time, Optional: true),
            new("selesaiMuat", "SelesaiMuat", Time, Optional: true),
            new("tindakanPreventif", "TindakanPreventif", Text, 250, Optional: true),
            new("keterangan", "Keterangan", Text, 250, Optional: true),
        ], ["subpersil", "noIb", "operator", "jamBerangkat", "jamTiba", "namaPemborong"]);

    private static QcConfiguredGrid Pupuk(string jenis, int max, QcConfiguredGrid.Field[] extra) => new(
        $"Pupuk {jenis}", $"TrnQcInspDosisPupuk{jenis}", $"vwQcPupuk{jenis}Detail", $"vwQcPupuk{jenis}Rekap",
        "fertilizers", max,
        [
            new("jenisPupuk", "JenisPupuk", Text, 100),
            ..extra,
            new("kgPerEmber", "KgPerEmber", Numeric),
            new("pohonPerBaris", "PohonPerBaris", Integer),
            new("jumlahBaris", "JumlahBaris", Integer),
            new("dosisJadwal", "DosisJadwal", Numeric),
            new("nomorJalurKontrol", "NomorJalurKontrol", Text, 50, Optional: true),
            new("keterangan", "Keterangan", Text, 250, Optional: true),
        ], ["subpersil", "kriteriaPenerimaan", "noIcarLama", "aplikasiKe", "umurSaatAplikasi",
            "jumlahPohonPerEmber", "namaPemborong", "lamaAplikasiMenit"],
        row => row["PohonPerBaris"]!.GetValue<int>() == 0 || row["JumlahBaris"]!.GetValue<int>() == 0
            ? "Jumlah pohon per baris dan jumlah baris harus positif." : null);

    internal static QcConfiguredGrid? Find(string? code) => code switch
    {
        "QC-TEBAS-SANITASI" => Tebas,
        "QC-PUPUK-TABUR-NNS" => PupukTabur,
        "QC-PUPUK-DASAR-NNS" => PupukDasar,
        "QC-PUPUK-POWER-NNS" => PupukPower,
        "QC-INVENTARIS-KLP" => Inventaris,
        "QC-PENGIRIMAN-NNS" => Pengiriman,
        _ => null
    };

    private static string? CheckTebas(JsonObject row)
    {
        if (row["TebasDiAtas20Cm"]!.GetValue<decimal>() + row["TebasDiBawah20Cm"]!.GetValue<decimal>() >
            row["LuasM2"]!.GetValue<decimal>())
            return "Jumlah luas kelas tebasan tidak boleh melebihi luas sampel.";
        var trees = row["JumlahPohon"]!.GetValue<int>();
        return new[] { "GulmaMerambatPohon", "BuahBajang", "KelapaTumbuh", "Perdu", "PelepahTandanSabut" }
            .Any(field => row[field]!.GetValue<int>() > trees)
            ? "Hitungan per faktor sanitasi tidak boleh melebihi jumlah pohon sampel." : null;
    }
}
