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
    long? FotoId);

public sealed record WadAirListDto(
    int Total,
    string? LatestLogDate,
    IReadOnlyList<WadAirItemDto> Items,
    IReadOnlyList<string> Warnings);

public sealed record WadSubsidenPeriodDto(string Key, string Label);

public sealed record WadSubsidenValueDto(string Periode, decimal NilaiCm, decimal? DeltaCm, long? FotoId);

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
    IReadOnlyList<WadSubsidenValueDto> Values);

public sealed record WadSubsidenAverageDto(string Periode, string Label, decimal? NilaiCm);

public sealed record WadSubsidenResponse(
    IReadOnlyList<WadSubsidenPeriodDto> Periods,
    IReadOnlyList<WadSubsidenStakeDto> Stakes,
    IReadOnlyList<WadSubsidenAverageDto> Averages,
    string Source);
