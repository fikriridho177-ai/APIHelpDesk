namespace AuthUtility.Api.Wad;

// Kontrak respons dua endpoint WAD yang masih dipakai Portal IoT: lapisan Peta
// Monitoring (pengamatan air + subsiden gambut). Endpoint hub, blangko, sipon,
// lahan tergenang dan master ikut dihapus bersama Portal WAD pada 2026-12-16.

public sealed record WadAirSensorValue(
    decimal? Nilai,
    string? Satuan,
    string? Lokasi,
    string? Tanggal);

public sealed record WadAirRainValue(
    decimal? CurahHujanMm,
    int? HariHujan,
    string? Tanggal,
    int PosTerbaca);

public sealed record WadAirItemDto(
    string KodeAset,
    string Wilayah,
    string Kanal,
    string NamaBangunan,
    string? UkuranDimensi,
    short? JumlahPapan,
    string JenisBangunan,
    string? StatusOperasi,
    string? DetailBukaan,
    string? KondisiFisik,
    bool PerluPerhatian,
    string? AlertLevel,
    string? TanggalLog,
    string? Minggu,
    WadAirSensorValue Tmak,
    WadAirSensorValue Tmat,
    WadAirRainValue CurahHujan,
    string? PetugasNama,
    DateTime? DicatatPada,
    bool HasFoto,
    long? FotoId,
    decimal? MukaAirCm,
    decimal? TinggiLuapanCm);

public sealed record WadAirListDto(
    int Total,
    string? LatestLogDate,
    IReadOnlyList<WadAirItemDto> Items,
    IReadOnlyList<string> Warnings);

public sealed record WadSubsidenPeriodDto(string Key, string Label);

public sealed record WadSubsidenValueDto(
    string Periode,
    decimal NilaiCm,
    decimal? DeltaCm,
    long? FotoId,
    long? Id = null,
    string? PeriodeLabel = null);

public sealed record WadSubsidenStakeDto(
    string KodePatok,
    string Wilayah,
    string Blok,
    string? LintangRaw,
    decimal? Lintang,
    string? BujurRaw,
    decimal? Bujur,
    int? TahunTanam,
    string? KedalamanGambut,
    decimal? LatestCm,
    IReadOnlyList<WadSubsidenValueDto> Values,
    long? Id = null,
    bool? Aktif = null);

public sealed record WadSubsidenAverageDto(string Periode, string Label, decimal? NilaiCm);

public sealed record WadSubsidenResponse(
    IReadOnlyList<WadSubsidenPeriodDto> Periods,
    IReadOnlyList<WadSubsidenStakeDto> Stakes,
    IReadOnlyList<WadSubsidenAverageDto> Averages,
    string Source);

public sealed record WadSubsidenStakeMasterDto(
    long Id,
    string KodePatok,
    string Wilayah,
    string Blok,
    string? LintangRaw,
    decimal? Lintang,
    string? BujurRaw,
    decimal? Bujur,
    int? TahunTanam,
    string? KedalamanGambut,
    bool Aktif,
    int JumlahPengamatan);

public sealed record WadSubsidenStakeInput(
    string? KodePatok,
    string? Wilayah,
    string? Blok,
    string? LintangRaw,
    decimal? Lintang,
    string? BujurRaw,
    decimal? Bujur,
    int? TahunTanam,
    string? KedalamanGambut,
    bool? Aktif);

public sealed record WadSubsidenObservationInput(
    string? KodePatok,
    string? Periode,
    decimal? NilaiCm);

/* =========================================================
   BANGUNAN AIR / OVERFLOW — Tahap 3
   Bentuk "lembar" meniru satu sheet Blangko Overflow.xlsx: satu baris untuk satu
   bangunan air pada satu tanggal, dengan kolom master (kanal, nama, ukuran) ikut
   turun supaya halaman dan unduhan tidak perlu menggabungkan dua permintaan.
   ========================================================= */

public sealed record WadOverflowRowDto(
    long Id,
    string KodeAset,
    string Wilayah,
    string Kanal,
    string NamaBangunan,
    string? UkuranDimensi,
    short? JumlahPapan,
    string Minggu,
    string Tanggal,
    string? StatusOperasi,
    int JumlahBuka,
    int JumlahTutup,
    decimal? MukaAirCm,
    decimal? TinggiLuapanCm,
    string? KondisiFisik,
    string? Keterangan,
    string? PetugasNama,
    string? PemeriksaNama,
    string? PenandatanganWad,
    bool HasFoto,
    long? FotoId);

public sealed record WadOverflowLembarDto(
    string? Wilayah,
    string Minggu,
    int Bulan,
    int Tahun,
    string AwalMinggu,
    string AkhirMinggu,
    int Total,
    IReadOnlyList<WadOverflowRowDto> Rows,
    IReadOnlyList<string> Warnings);

public sealed record WadOverflowLogInput(
    string KodeAset,
    string? Tanggal,
    string? StatusOperasi,
    string? DetailBukaan,
    string? KondisiFisik,
    decimal? MukaAirCm,
    decimal? TinggiLuapanCm,
    string? PetugasNama,
    string? PemeriksaNama,
    string? PenandatanganWad,
    Guid? RequestId);

public sealed record WadBuildingDto(
    long Id,
    string KodeAset,
    string Wilayah,
    string Kanal,
    string NamaBangunan,
    string? UkuranDimensi,
    short? JumlahPapan,
    string JenisBangunan,
    string? RefTmakLokasi,
    string? RefTpmatLokasi,
    bool Aktif,
    string? KondisiTerakhir,
    int SortOrder,
    int JumlahLog);

public sealed record WadBuildingInput(
    string? KodeAset,
    string? Wilayah,
    string? Kanal,
    string? NamaBangunan,
    string? UkuranDimensi,
    short? JumlahPapan,
    string? JenisBangunan,
    string? RefTmakLokasi,
    string? RefTpmatLokasi,
    bool? Aktif,
    int? SortOrder);
