namespace AuthUtility.Domain.Entities;

// Master persil hasil sinkronisasi satu arah SQL Server (MyPAD/MyPADGHS/MyPADRSTM) -> PostgreSQL.
// Sumber SQL Server hanya dibaca; tabel ini hanya ditulis oleh PersilMasterSyncService.
// Pola mengikuti QcPersil (cache read-only), kunci unik: Sumber + KodePersil.
public class PersilMaster
{
    public long Id { get; set; }

    // MYPAD_NANAS | MYPAD_KELAPA | GHS_NANAS | GHS_KELAPA | RSTM_NANAS | RSTM_KELAPA
    public string Sumber { get; set; } = "";

    public string KodePersil { get; set; } = "";

    public string? PersilId { get; set; }
    public string? NamaPersil { get; set; }

    // NANAS | KELAPA
    public string Komoditas { get; set; } = "";

    public string? KodeWilayah { get; set; }
    public string? KodeAfdeling { get; set; }
    public string? KodeDivisi { get; set; }
    public string? JenisLahan { get; set; }

    public decimal? LuasHa { get; set; }
    public int? JumlahBaris { get; set; }
    public int? JumlahPohon { get; set; }
    public DateOnly? TglTanam { get; set; }
    public string? Kcb { get; set; }
    public string? PemborongKode { get; set; }
    public string? PemborongNama { get; set; }

    // 0/0 di sumber berarti belum diisi -> disimpan NULL.
    public decimal? Latitude { get; set; }
    public decimal? Longitude { get; set; }

    // Status kelapa sumber (HGU 03/04, DLM PROSES, ...) — atribut lahan, bukan workflow tiket.
    public string? StatusLahan { get; set; }

    // NOT NotActive pada sumber; tabel tanpa kolom NotActive dianggap aktif.
    public bool Aktif { get; set; } = true;

    public DateTime SyncedAt { get; set; }
    public DateTime CreatedAt { get; set; }
    public DateTime? UpdatedAt { get; set; }
}
