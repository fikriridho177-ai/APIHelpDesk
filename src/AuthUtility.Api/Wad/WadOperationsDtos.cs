namespace AuthUtility.Api.Wad;

public sealed record WadHubLoggerSummary(
    int Total,
    int Active,
    int Online,
    int Offline,
    int Internal,
    int Vendor,
    int Parameters,
    double UptimePercent,
    DateTime? LastReadingAt);

public sealed record WadHubAttentionItem(
    string KodeAset,
    string Wilayah,
    string Kanal,
    string NamaBangunan,
    string? KondisiFisik,
    string? TanggalLog,
    string Level);

public sealed record WadHubAttention(
    int Total,
    int OfflineLoggers,
    int DamagedBuildings,
    IReadOnlyList<WadHubAttentionItem> Items);

public sealed record WadHubServices(int Active, int Total);

public sealed record WadHubCoverage(IReadOnlyList<string> Wilayah, string? LatestWeek);

public sealed record WadHubFieldSummary(
    int PengamatanUnits,
    int SubsidenStakes,
    int ActiveOfficers,
    int ReportsToday);

public sealed record WadHubDevices(int Total, string? FirmwareVersion);

public sealed record WadHubSummaryDto(
    WadHubLoggerSummary Logger,
    WadHubAttention Attention,
    WadHubServices Services,
    WadHubCoverage Coverage,
    WadHubFieldSummary Field,
    WadHubDevices Devices,
    DateTime UpdatedAt);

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

public sealed record WadOverflowLogDto(
    long Id,
    string Minggu,
    string TanggalLog,
    string StatusOperasi,
    string? DetailBukaan,
    string? KondisiFisik,
    string? PetugasNama,
    string? PemeriksaNama,
    long? FotoId,
    DateTime CreatedAt);

public sealed record WadAirHistoryDto(
    string KodeAset,
    string Wilayah,
    string Kanal,
    string NamaBangunan,
    string? UkuranDimensi,
    short? JumlahPapan,
    IReadOnlyList<WadOverflowLogDto> Items);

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

public sealed record WadSiponTemplateDto(
    IReadOnlyList<string> Fields,
    IReadOnlyList<string> KondisiOptions,
    IReadOnlyList<WadSiponChecklistItem> Checklist);

public sealed record WadSiponChecklistItem(int Nomor, string Label);

public sealed record WadSiponRecordDto(
    long Id,
    string Persil,
    decimal? Lintang,
    decimal? Bujur,
    string Tanggal,
    string Kondisi,
    decimal? TmaInletCm,
    decimal? TmaOutletCm,
    string? TanggulInlet,
    string? TanggulOutlet,
    string Komponen,
    string? Keterangan,
    string CreatedBy,
    DateTime CreatedAt,
    long? PersilMasterId);

public sealed record WadSiponResponse(
    WadSiponTemplateDto Template,
    IReadOnlyList<WadSiponRecordDto> Items);

public sealed record WadLahanTemplateDto(
    IReadOnlyList<string> Fields,
    IReadOnlyList<string> KondisiOptions,
    IReadOnlyList<string> AksesJalanOptions,
    IReadOnlyList<string> TanggulOptions);

public sealed record WadLahanRecordDto(
    long Id,
    string Persil,
    decimal? Lintang,
    decimal? Bujur,
    string Tanggal,
    string Kondisi,
    decimal? TmatCm,
    decimal? LuasHa,
    string? AksesJalan,
    string? Tanggul,
    string? Keterangan,
    string CreatedBy,
    DateTime CreatedAt,
    long? PersilMasterId);

public sealed record WadLahanResponse(
    WadLahanTemplateDto Template,
    IReadOnlyList<WadLahanRecordDto> Items);

public sealed record WadImportPreviewResponse(
    string FileName,
    int TotalBuildings,
    int TotalLogs,
    IReadOnlyList<string> Warnings,
    IReadOnlyList<WadImportBuildingPreview> Buildings);

public sealed record WadImportBuildingPreview(
    string KodeAset,
    string Kanal,
    string NamaBangunan,
    string? UkuranDimensi,
    string? Wilayah,
    bool ExistsInDb,
    int TotalLogs,
    IReadOnlyList<WadImportLogPreview> Logs);

public sealed record WadImportLogPreview(
    string TanggalLog,
    string? StatusOperasi,
    string? DetailBukaan,
    string? KondisiFisik,
    string? Keterangan);

public sealed record WadImportConfirmRequest(
    IReadOnlyList<WadImportConfirmBuilding> Buildings);

public sealed record WadImportConfirmBuilding(
    string KodeAset,
    string? Kanal,
    string? NamaBangunan,
    string? UkuranDimensi,
    string? Wilayah,
    IReadOnlyList<WadImportConfirmLog>? Logs);

public sealed record WadImportConfirmLog(
    string TanggalLog,
    string? StatusOperasi,
    string? DetailBukaan,
    string? KondisiFisik,
    string? Keterangan);

/* =========================================================
   MASTER DATA DTOs
========================================================= */

public sealed record WadBuildingDto(
    long Id,
    string KodeAset,
    string Wilayah,
    string Kanal,
    string NamaBangunan,
    string? UkuranDimensi,
    short? JumlahPapan,
    string JenisBangunan,
    bool Aktif,
    string? KondisiTerakhir,
    int SortOrder);

public sealed record WadBuildingInput(
    string KodeAset,
    string Wilayah,
    string Kanal,
    string NamaBangunan,
    string? UkuranDimensi,
    short? JumlahPapan,
    string JenisBangunan,
    bool Aktif,
    int SortOrder);

public sealed record WadBuildingList(
    IReadOnlyList<WadBuildingDto> Items,
    int Total);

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
    bool Aktif);

public sealed record WadSubsidenStakeMasterInput(
    string KodePatok,
    string Wilayah,
    string Blok,
    string? LintangRaw,
    decimal? Lintang,
    string? BujurRaw,
    decimal? Bujur,
    int? TahunTanam,
    string? KedalamanGambut,
    bool Aktif);

public sealed record WadSubsidenStakeMasterList(
    IReadOnlyList<WadSubsidenStakeMasterDto> Items,
    int Total);
