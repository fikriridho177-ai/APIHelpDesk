using System.Text.Json;
using AuthUtility.Api.Gis;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Tests;

// Edit persil harus menunjuk baris, bukan kode: satu KodePersil boleh punya beberapa blok.
public class PersilGeomPublisherTests
{
    private static async Task<AppDbContext> Database(params MstPersilGeom[] rows)
    {
        var db = new AppDbContext(new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);
        if (rows.Length > 0) db.MstPersilGeoms.AddRange(rows);
        await db.SaveChangesAsync();
        return db;
    }

    private static MstPersilGeom Baris(int id, string sumber, string kode, string wilayah = "W4", string divisi = "4/1",
        string blok = "", int seq = 0, bool aktif = true) => new()
    {
        Id = id,
        Sumber = sumber,
        KodePersil = kode,
        KodeWilayah = wilayah,
        KodeDivisi = divisi,
        KodeBlok = blok,
        BlokSeq = seq,
        Aktif = aktif,
        GeomValid = true,
        GeoJson = JsonDocument.Parse(
            $"{{\"type\":\"Feature\",\"geometry\":{{\"type\":\"Polygon\",\"coordinates\":[[[102,{id}],[102.1,{id}],[102.1,{id + 1}],[102,{id + 1}],[102,{id}]]]}},\"properties\":{{\"kodePersil\":\"{kode}\"}}}}").RootElement.Clone(),
    };

    private const string GeometriBaru =
        """
        {"type":"Polygon","coordinates":[[[103,0],[103.2,0],[103.2,0.4],[103,0.4],[103,0]]]}
        """;

    [Fact]
    public async Task Create_and_update_GHS_stay_in_GHS_even_with_a_matching_RSUP_code()
    {
        await using var db = await Database(Baris(11, "RSUP", "A.03-05"));
        var publisher = new PersilGeomPublisher(db);
        var source = PersilLayerIds.Sumber(PersilLayerIds.GHS)!;

        var added = await publisher.ApplyAsync(source, "CREATE", "A.03-05", GeometriBaru, null);
        Assert.True(added.Published);
        var changed = await publisher.ApplyAsync(source, "UPDATE", added.Note, GeometriBaru,
            """{"Sumber":"RSUP","Wilayah":"W2"}""");

        Assert.True(changed.Published);
        var rows = await db.MstPersilGeoms.ToListAsync();
        Assert.Equal("W2", Assert.Single(rows, row => row.Sumber == "GHS").KodeWilayah);
        Assert.Null(Assert.Single(rows, row => row.Sumber == "RSUP").UpdatedAt);
    }

    [Fact]
    public async Task Update_dua_blok_sekode_hanya_mengubah_baris_yang_dipilih()
    {
        var db = await Database(Baris(11, "RSUP", "A.06-17", seq: 0), Baris(12, "RSUP", "A.06-17", seq: 1));
        var publisher = new PersilGeomPublisher(db);

        var hasil = await publisher.ApplyAsync("RSUP", "UPDATE", "12", GeometriBaru, null);

        Assert.True(hasil.Published);
        Assert.Equal("12", hasil.Note);
        var rows = await db.MstPersilGeoms.OrderBy(x => x.Id).ToListAsync();
        Assert.Null(rows[0].BboxWest);
        Assert.Equal("(103, 0)", BboxTeks(rows[1]));
        Assert.NotEqual(rows[0].GeoJson, rows[1].GeoJson);
    }

    [Fact]
    public async Task Update_dengan_kode_samar_tidak_dipilih_sebagai_default()
    {
        var db = await Database(Baris(21, "RSTM", "B.B2", seq: 0), Baris(22, "RSTM", "B.B2", seq: 1));
        var publisher = new PersilGeomPublisher(db);

        var hasil = await publisher.ApplyAsync("RSTM", "UPDATE", "B.B2", GeometriBaru, null);

        Assert.False(hasil.Published);
        Assert.Contains("beberapa blok", hasil.Note);
        Assert.All(await db.MstPersilGeoms.ToListAsync(), r => Assert.Null(r.UpdatedAt));
    }

    [Fact]
    public async Task Update_kode_tunggal_tetap_jalan_untuk_draf_lama()
    {
        var db = await Database(Baris(31, "GHS", "17-08"));
        var publisher = new PersilGeomPublisher(db);

        var hasil = await publisher.ApplyAsync("GHS", "UPDATE", "17-08", GeometriBaru, null);

        Assert.True(hasil.Published);
        Assert.Equal("31", hasil.Note);
        Assert.NotNull((await db.MstPersilGeoms.SingleAsync()).UpdatedAt);
    }

    [Fact]
    public async Task Create_kode_sudah_ada_menambah_blok_baris_bukan_menimpa()
    {
        var db = await Database(Baris(41, "RSUP", "A.07-17", seq: 0));
        var publisher = new PersilGeomPublisher(db);

        var hasil = await publisher.ApplyAsync("RSUP", "CREATE", "A.07-17", GeometriBaru,
            """{"Wilayah":"W4","Divisi":"4/1"}""");

        Assert.True(hasil.Published);
        var rows = await db.MstPersilGeoms.OrderBy(x => x.Id).ToListAsync();
        Assert.Equal(2, rows.Count);
        Assert.Equal(0, rows[0].BlokSeq);
        Assert.Equal(1, rows[1].BlokSeq);
        Assert.Equal("(103, 0)", BboxTeks(rows[1]));
    }

    [Fact]
    public async Task Create_tanpa_kode_tetap_tersimpan_dengan_penanda()
    {
        var db = await Database();
        var publisher = new PersilGeomPublisher(db);

        var hasil = await publisher.ApplyAsync("RSUP", "CREATE", null, GeometriBaru, null);

        Assert.True(hasil.Published);
        var row = await db.MstPersilGeoms.SingleAsync();
        Assert.StartsWith("BELUM-BERKODE-", row.KodePersil);
        Assert.True(row.PerluDiperbaiki);
        Assert.Equal(row.Id.ToString(), hasil.Note);
    }

    [Fact]
    public async Task Create_geometri_kembar_dianggap_publish_ulang()
    {
        var db = await Database();
        var publisher = new PersilGeomPublisher(db);
        var properties = """{"KodePersil":"A.99","LuasHa":"12.5"}""";

        var pertama = await publisher.ApplyAsync("RSUP", "CREATE", "A.99", GeometriBaru, properties);
        var kedua = await publisher.ApplyAsync("RSUP", "CREATE", "A.99", GeometriBaru, properties);

        Assert.True(pertama.Published);
        Assert.True(kedua.Published);
        Assert.Equal(pertama.Note, kedua.Note);
        Assert.Single(await db.MstPersilGeoms.ToListAsync());
    }

    [Fact]
    public async Task Update_properties_ikut_mengisi_kolom_tabel()
    {
        var db = await Database(Baris(51, "RSUP", "A.10-01", wilayah: null, divisi: null));
        var publisher = new PersilGeomPublisher(db);
        var properties = """{"NamaPersil":"Blok Baru","Komoditas":"nanas","LuasHa":"8.25","Divisi":"7/2","kodeBlok":"b1"}""";

        var hasil = await publisher.ApplyAsync("RSUP", "UPDATE", "51", GeometriBaru, properties);

        Assert.True(hasil.Published);
        var row = await db.MstPersilGeoms.SingleAsync();
        Assert.Equal("Blok Baru", row.NamaPersil);
        Assert.Equal("NANAS", row.Komoditas);
        Assert.Equal(8.25m, row.LuasHa);
        Assert.Equal("7/2", row.KodeDivisi);
        Assert.Equal("b1", row.KodeBlok);
    }

    [Fact]
    public async Task Update_yang_menabrak_kombinasi_baris_lain_ditolak()
    {
        var db = await Database(
            Baris(61, "RSUP", "A.05-17", seq: 0),
            Baris(62, "RSUP", "A.05-17", seq: 1),
            Baris(63, "RSUP", "A.05-17", blok: "b2", seq: 0));
        var publisher = new PersilGeomPublisher(db);

        // Baris 61 dipindah ke blok "b2" padahal baris 63 sudah menempati kombinasi itu.
        var hasil = await publisher.ApplyAsync("RSUP", "UPDATE", "61", GeometriBaru, """{"kodeBlok":"b2"}""");

        Assert.False(hasil.Published);
        Assert.Contains("sudah dipakai", hasil.Note);
        // Controller menyimpan draft setelah publish; perubahan baris yang ditolak tidak boleh ikut tersimpan.
        await db.SaveChangesAsync();
        var tersimpan = await db.MstPersilGeoms.AsNoTracking().SingleAsync(x => x.Id == 61);
        Assert.Equal("", tersimpan.KodeBlok);
        Assert.Null(tersimpan.UpdatedAt);
    }

    [Fact]
    public async Task Update_geometri_bukan_json_ditolak_tanpa_menyentuh_baris()
    {
        var db = await Database(Baris(65, "RSUP", "A.15-02"));
        var publisher = new PersilGeomPublisher(db);

        var hasil = await publisher.ApplyAsync("RSUP", "UPDATE", "65", "{\"type\":\"Polygon\",", null);

        Assert.False(hasil.Published);
        Assert.Contains("JSON", hasil.Note);
        var tersimpan = await db.MstPersilGeoms.AsNoTracking().SingleAsync(x => x.Id == 65);
        Assert.Null(tersimpan.UpdatedAt);
        Assert.True(tersimpan.GeomValid);
    }

    [Fact]
    public async Task Create_koordinat_masih_utm_ditandai_perlu_diperbaiki()
    {
        var db = await Database();
        var publisher = new PersilGeomPublisher(db);
        var utm = """{"type":"Polygon","coordinates":[[[438000,9793000],[438100,9793000],[438100,9793200],[438000,9793200],[438000,9793000]]]}""";

        var hasil = await publisher.ApplyAsync("GHS", "CREATE", "17-99", utm, null);

        Assert.True(hasil.Published);
        var row = await db.MstPersilGeoms.SingleAsync();
        Assert.False(row.GeomValid);
        Assert.True(row.PerluDiperbaiki);
        Assert.Null(row.BboxWest);
    }

    [Fact]
    public async Task Delete_hanya_menandai_baris_target()
    {
        var db = await Database(Baris(71, "RSUP", "A.12-06", seq: 0), Baris(72, "RSUP", "A.12-06", seq: 1));
        var publisher = new PersilGeomPublisher(db);

        var hasil = await publisher.ApplyAsync("RSUP", "DELETE", "71", null, null);

        Assert.True(hasil.Published);
        Assert.False((await db.MstPersilGeoms.FindAsync(71))!.Aktif);
        Assert.True((await db.MstPersilGeoms.FindAsync(72))!.Aktif);
    }

    [Fact]
    public async Task Target_nomor_baris_yang_hilang_dilaporkan_jelas()
    {
        var db = await Database(Baris(81, "RSUP", "A.20-01"));
        var publisher = new PersilGeomPublisher(db);

        var hasil = await publisher.ApplyAsync("RSTM", "UPDATE", "81", GeometriBaru, null);

        Assert.False(hasil.Published);
        Assert.Contains("#81", hasil.Note);
    }

    private static string BboxTeks(MstPersilGeom row) =>
        row.BboxWest is null ? "()" : $"({row.BboxWest}, {row.BboxSouth})";
}
