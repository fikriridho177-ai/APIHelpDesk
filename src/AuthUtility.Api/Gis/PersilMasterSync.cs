using System.Data;
using System.Globalization;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Gis;

// Baris master persil hasil baca read-only dari SQL Server (sudah dibersihkan sebagian).
public sealed record PersilMasterRaw(
    string Sumber,
    string KodePersil,
    string? PersilId,
    string? NamaPersil,
    string Komoditas,
    string? KodeWilayah,
    string? KodeAfdeling,
    string? KodeDivisi,
    string? JenisLahan,
    decimal? LuasHa,
    int? JumlahBaris,
    int? JumlahPohon,
    DateOnly? TglTanam,
    string? Kcb,
    string? PemborongKode,
    string? PemborongNama,
    decimal? Latitude,
    decimal? Longitude,
    string? StatusLahan,
    bool Aktif);

public sealed record TmatPointRaw(
    int TmatId, string? PersilId, string? KodePersil, string? KodeWilayah,
    decimal? Latitude, decimal? Longitude, bool Aktif);

public interface IPersilMasterSourceReader
{
    IReadOnlyList<string> SumberKeys { get; }
    Task<IReadOnlyList<PersilMasterRaw>> ReadAsync(string sumber, CancellationToken ct = default);
    Task<IReadOnlyList<TmatPointRaw>> ReadTmatAsync(CancellationToken ct = default);
}

// Definisi sumber baca per database SQL Server. HANYA SELECT — tidak ada DML/DDL di sisi sumber.
public sealed record PersilSourceDef(
    string Key, string ConnectionName, string Table, string Komoditas,
    bool HasLatLong, bool HasNotActive, bool HasStatus);

public static class PersilMasterSources
{
    public const int MaxRows = 20000;

    public static readonly IReadOnlyList<PersilSourceDef> All =
    [
        new("MYPAD_NANAS",  "MyPADConnection",   "tblMstPersil",       "NANAS",  true,  false, false),
        new("MYPAD_KELAPA", "MyPADConnection",   "tblMstPersilKelapa", "KELAPA", true,  true,  false),
        new("GHS_NANAS",    "MyPADGHSConnection", "tblMstPersil",       "NANAS",  false, true,  false),
        new("GHS_KELAPA",   "MyPADGHSConnection", "tblMstPersilKelapa", "KELAPA", true,  true,  true),
        new("RSTM_NANAS",   "MyPADRSTMConnection", "tblMstPersil",       "NANAS",  false, true,  false),
        new("RSTM_KELAPA",  "MyPADRSTMConnection", "tblMstPersilKelapa", "KELAPA", true,  true,  true),
    ];

    public static PersilSourceDef? Find(string? key) =>
        All.FirstOrDefault(s => string.Equals(s.Key, key?.Trim(), StringComparison.OrdinalIgnoreCase));

    public static string BuildSelect(PersilSourceDef def)
    {
        var cols = new List<string>
        {
            "LTRIM(RTRIM(ISNULL(KodePersil,'')))",
            "CAST(PersilID AS varchar(50))",
            "NULLIF(LTRIM(RTRIM(ISNULL(KodeWilayah,''))),'')",
            "NULLIF(LTRIM(RTRIM(ISNULL(KodeAfdeling,''))),'')",
            "NULLIF(LTRIM(RTRIM(ISNULL(KodeDivisi,''))),'')",
            "NULLIF(LTRIM(RTRIM(ISNULL(JenisLahan,''))),'')",
            "LuasLahan",
            "JumlahBaris",
            "JumlahPohonKelapa",
            "TglTanamKelapa",
        };
        if (def.Table == "tblMstPersilKelapa")
        {
            cols.Add("NULLIF(LTRIM(RTRIM(ISNULL(KCB,''))),'')");
            cols.Add("NULLIF(LTRIM(RTRIM(ISNULL(KodePemborong,''))),'')");
            cols.Add("NULLIF(LTRIM(RTRIM(ISNULL(Pemborong,''))),'')");
            cols.Add("NULLIF(LTRIM(RTRIM(ISNULL(Persil,''))),'')");
        }
        else
        {
            cols.Add("NULL"); // Kcb
            cols.Add("NULL"); // PemborongKode
            cols.Add("NULL"); // PemborongNama
            cols.Add("NULL"); // NamaPersil
        }
        cols.Add(def.HasLatLong ? "Latitude" : "CAST(NULL AS float)");
        cols.Add(def.HasLatLong ? "Longitude" : "CAST(NULL AS float)");
        cols.Add(def.HasNotActive ? "NotActive" : "CAST(0 AS bit)");
        cols.Add(def.HasStatus ? "NULLIF(LTRIM(RTRIM(ISNULL(Status,''))),'')" : "NULL");
        cols.Add(def.Table == "tblMstPersilKelapa"
            ? "NULLIF(LTRIM(RTRIM(ISNULL(KodeSubPersil,''))),'')"
            : "NULL");

        return def.Table == "tblMstPersilKelapa"
            ? $"""
               SELECT DISTINCT TOP ({MaxRows})
                   {string.Join(", ", cols)}
               FROM dbo.{def.Table}
               WHERE KodePersil IS NOT NULL AND LTRIM(RTRIM(KodePersil)) <> ''
               """
            : $"""
               SELECT DISTINCT TOP ({MaxRows})
                   {string.Join(", ", cols)}
               FROM dbo.{def.Table}
               WHERE KodePersil IS NOT NULL AND LTRIM(RTRIM(KodePersil)) <> ''
               """;
    }
}

// Reader SQL Server murni SELECT memakai connection string per database sumber.
public sealed class SqlPersilMasterSourceReader(IConfiguration configuration) : IPersilMasterSourceReader
{
    public IReadOnlyList<string> SumberKeys => PersilMasterSources.All.Select(s => s.Key).ToList();

    public async Task<IReadOnlyList<PersilMasterRaw>> ReadAsync(string sumber, CancellationToken ct = default)
    {
        var def = PersilMasterSources.Find(sumber)
            ?? throw new ArgumentException($"Sumber persil tidak dikenal: {sumber}.");
        var connString = AuthUtility.Api.Configuration.SqlServerConnectionString.Get(configuration, def.ConnectionName)
            ?? throw new InvalidOperationException($"ConnectionStrings:{def.ConnectionName} belum diisi.");

        var list = new List<PersilMasterRaw>();
        await using var connection = new SqlConnection(connString);
        await connection.OpenAsync(ct);
        await using var command = connection.CreateCommand();
        command.CommandText = PersilMasterSources.BuildSelect(def);
        command.CommandTimeout = 120;
        await using var reader = await command.ExecuteReaderAsync(ct);

        while (await reader.ReadAsync(ct))
        {
            var kode = Str(reader.GetValue(0));
            if (string.IsNullOrEmpty(kode)) continue;

            list.Add(new PersilMasterRaw(
                def.Key, kode,
                Str(reader.GetValue(1)),
                Str(reader.GetValue(13)),
                def.Komoditas,
                Str(reader.GetValue(2)), Str(reader.GetValue(3)), Str(reader.GetValue(4)),
                Str(reader.GetValue(5)),
                Decimal(reader.GetValue(6), 4),
                Int(reader.GetValue(7)), Int(reader.GetValue(8)),
                DateValue(reader.GetValue(9)),
                Str(reader.GetValue(10)), Str(reader.GetValue(11)), Str(reader.GetValue(12)),
                Coord(reader.GetValue(14), 90), Coord(reader.GetValue(15), 180),
                TrimMax(Str(reader.GetValue(17)), 30),
                !Bool(reader.GetValue(16))));
        }
        return list;
    }

    public async Task<IReadOnlyList<TmatPointRaw>> ReadTmatAsync(CancellationToken ct = default)
    {
        var connString = AuthUtility.Api.Configuration.SqlServerConnectionString.Get(configuration, "MyPADConnection")
            ?? throw new InvalidOperationException("ConnectionStrings:MyPADConnection belum diisi.");

        const string sql = """
            SELECT t.TmatID,
                   CAST(t.PersilID AS varchar(50)),
                   NULLIF(LTRIM(RTRIM(ISNULL(p.KodePersil,''))),''),
                   NULLIF(LTRIM(RTRIM(ISNULL(p.KodeWilayah,''))),''),
                   t.koordinatX, t.koordinatY, t.Aktif
            FROM dbo.tblMstTmat t
            LEFT JOIN dbo.tblMstPersil p ON p.PersilID = t.PersilID
            """;

        var list = new List<TmatPointRaw>();
        await using var connection = new SqlConnection(connString);
        await connection.OpenAsync(ct);
        await using var command = connection.CreateCommand();
        command.CommandText = sql;
        command.CommandTimeout = 120;
        await using var reader = await command.ExecuteReaderAsync(ct);

        while (await reader.ReadAsync(ct))
        {
            list.Add(new TmatPointRaw(
                Convert.ToInt32(reader.GetValue(0)),
                Str(reader.GetValue(1)), Str(reader.GetValue(2)), Str(reader.GetValue(3)),
                // X = bujur (desimal koma), Y = lintang — 0/invalid menjadi NULL.
                CoordFromText(reader.GetValue(5), 90), CoordFromText(reader.GetValue(4), 180),
                Bool(reader.GetValue(6))));
        }
        return list;
    }

    private static string? Str(object value) =>
        value is null or DBNull ? null
        : Convert.ToString(value, CultureInfo.InvariantCulture)?.Trim() is { Length: > 0 } s ? s : null;

    private static string? TrimMax(string? value, int max) =>
        string.IsNullOrEmpty(value) ? null : (value.Length <= max ? value : value[..max].Trim());

    private static bool Bool(object value) =>
        value is not null and not DBNull && Convert.ToBoolean(value, CultureInfo.InvariantCulture);

    private static decimal? Decimal(object value, int scale) => value switch
    {
        null or DBNull => null,
        decimal m => Round(m, scale),
        double or float or int or long => Round(Convert.ToDecimal(value, CultureInfo.InvariantCulture), scale),
        _ => DecimalFromText(Convert.ToString(value, CultureInfo.InvariantCulture))
    };

    private static decimal? DecimalFromText(string? text)
    {
        if (string.IsNullOrWhiteSpace(text)) return null;
        return decimal.TryParse(text.Replace(',', '.'), NumberStyles.Float, CultureInfo.InvariantCulture, out var m)
            ? m : null;
    }

    private static decimal Round(decimal value, int scale)
    {
        try { return Math.Round(value, scale, MidpointRounding.AwayFromZero); }
        catch (OverflowException) { return value; }
    }

    private static int? Int(object value)
    {
        var m = Decimal(value, 0);
        return m == null ? null : (int)Math.Round(m.Value, MidpointRounding.AwayFromZero);
    }

    private static DateOnly? DateValue(object value) => value switch
    {
        DateTime t => DateOnly.FromDateTime(t),
        null or DBNull => null,
        _ => DateOnly.TryParse(Convert.ToString(value, CultureInfo.InvariantCulture),
            CultureInfo.InvariantCulture, DateTimeStyles.None, out var parsed) ? parsed : null
    };

    // float sumber: 0 (atau 0,0) berarti belum diisi -> NULL. Nilai di luar rentang dibuang.
    private static decimal? Coord(object value, double limit)
    {
        var m = value switch
        {
            null or DBNull => null,
            double x => (decimal)x,
            float x => (decimal)x,
            decimal dec => dec,
            _ => DecimalFromText(Convert.ToString(value, CultureInfo.InvariantCulture))
        };
        if (m == null || m.Value == 0) return null;
        if (Math.Abs(m.Value) > (decimal)limit) return null;
        return Round(m.Value, 6);
    }

    private static decimal? CoordFromText(object value, double limit) => Coord(value, limit);
}

public sealed record PersilSyncSourceResult(
    string Sumber, int Dibaca, int KodeUnik, int Baru, int Diperbarui, int Dinonaktifkan,
    int TanpaKoordinat, DateTime SyncedAt);

public sealed record TmatSyncResult(
    int Dibaca, int Baru, int Diperbarui, int Dinonaktifkan, int TanpaKoordinat, DateTime SyncedAt);

// Sinkronisasi satu arah (idempotent). SQL Server hanya dibaca; seluruh tulis ke PostgreSQL helpdeskasd.
// Aturan pembersihan: trim+distinct KodePersil (duplikat digabung, prioritas baris ber-koordinat & aktif),
// lat/lng 0 -> NULL, Aktif = NOT NotActive, Status kelapa -> StatusLahan (atribut, bukan workflow).
public class PersilMasterSyncService(AppDbContext db, IPersilMasterSourceReader source)
{
    private void EnsureHelpDeskTarget()
    {
        if (db.Database.IsRelational() && !GisHelpDeskWriteAttribute.IsTarget(db))
            throw new InvalidOperationException("Sinkronisasi GIS hanya boleh mengubah PostgreSQL helpdeskasd.");
    }

    public async Task<IReadOnlyList<PersilSyncSourceResult>> SyncAsync(
        string? sumber = null, CancellationToken ct = default)
    {
        EnsureHelpDeskTarget();
        var keys = string.IsNullOrWhiteSpace(sumber)
            ? source.SumberKeys.ToList()
            : new List<string> { sumber.Trim().ToUpperInvariant() };
        var results = new List<PersilSyncSourceResult>();
        var now = DateTime.UtcNow;

        foreach (var key in keys)
        {
            var raws = await source.ReadAsync(key, ct);
            var winners = PickWinners(raws);
            var existing = await db.PersilMasters.Where(x => x.Sumber == key).ToListAsync(ct);
            var byKode = existing.ToDictionary(x => x.KodePersil, StringComparer.OrdinalIgnoreCase);

            int baru = 0, ubah = 0, nonaktif = 0, tanpaKoordinat = 0;
            var seenKode = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

            foreach (var raw in winners)
            {
                ct.ThrowIfCancellationRequested();
                seenKode.Add(raw.KodePersil);
                if (raw.Latitude == null || raw.Longitude == null) tanpaKoordinat++;

                if (!byKode.TryGetValue(raw.KodePersil, out var row))
                {
                    row = new PersilMaster
                    {
                        Sumber = key, KodePersil = raw.KodePersil,
                        CreatedAt = now, SyncedAt = now,
                    };
                    db.PersilMasters.Add(row);
                    byKode[raw.KodePersil] = row;
                    Apply(row, raw, now);
                    baru++;
                    continue;
                }
                if (Changed(row, raw))
                {
                    Apply(row, raw, now);
                    ubah++;
                }
                else
                {
                    row.SyncedAt = now;
                }
            }

            foreach (var row in existing.Where(x => x.Aktif && !seenKode.Contains(x.KodePersil)))
            {
                row.Aktif = false;
                row.SyncedAt = now;
                row.UpdatedAt = now;
                nonaktif++;
            }

            results.Add(new PersilSyncSourceResult(key, raws.Count, winners.Count, baru, ubah, nonaktif, tanpaKoordinat, now));
        }

        await db.SaveChangesAsync(ct);
        return results;
    }

    // Satu KodePersil bisa muncul banyak baris (sub-persil / duplikat RSTM).
    // Gabungkan: utamakan baris ber-koordinat, lalu baris aktif, lalu PersilID terkecil;
    // kolom lain diambil dari nilai bukan-null pertama dalam urutan tersebut.
    private static List<PersilMasterRaw> PickWinners(IReadOnlyList<PersilMasterRaw> raws) =>
        raws.GroupBy(x => x.KodePersil, StringComparer.OrdinalIgnoreCase)
            .Select(g => g
                .OrderByDescending(x => x.Latitude != null && x.Longitude != null)
                .ThenByDescending(x => x.Aktif)
                .ThenBy(x => x.PersilId ?? "")
                .ToList())
            .Select(rows => rows.Aggregate(Merge))
            .OrderBy(x => x.KodePersil)
            .ToList();

    private static PersilMasterRaw Merge(PersilMasterRaw a, PersilMasterRaw b) => a with
    {
        PersilId = a.PersilId ?? b.PersilId,
        NamaPersil = a.NamaPersil ?? b.NamaPersil,
        KodeWilayah = a.KodeWilayah ?? b.KodeWilayah,
        KodeAfdeling = a.KodeAfdeling ?? b.KodeAfdeling,
        KodeDivisi = a.KodeDivisi ?? b.KodeDivisi,
        JenisLahan = a.JenisLahan ?? b.JenisLahan,
        LuasHa = a.LuasHa ?? b.LuasHa,
        JumlahBaris = a.JumlahBaris ?? b.JumlahBaris,
        JumlahPohon = a.JumlahPohon ?? b.JumlahPohon,
        TglTanam = a.TglTanam ?? b.TglTanam,
        Kcb = a.Kcb ?? b.Kcb,
        PemborongKode = a.PemborongKode ?? b.PemborongKode,
        PemborongNama = a.PemborongNama ?? b.PemborongNama,
        Latitude = a.Latitude ?? b.Latitude,
        Longitude = a.Longitude ?? b.Longitude,
        StatusLahan = a.StatusLahan ?? b.StatusLahan,
        Aktif = a.Aktif || b.Aktif,
    };

    private static void Apply(PersilMaster row, PersilMasterRaw raw, DateTime now)
    {
        row.PersilId = raw.PersilId;
        row.NamaPersil = raw.NamaPersil;
        row.Komoditas = raw.Komoditas;
        row.KodeWilayah = raw.KodeWilayah;
        row.KodeAfdeling = raw.KodeAfdeling;
        row.KodeDivisi = raw.KodeDivisi;
        row.JenisLahan = raw.JenisLahan;
        row.LuasHa = raw.LuasHa;
        row.JumlahBaris = raw.JumlahBaris;
        row.JumlahPohon = raw.JumlahPohon;
        row.TglTanam = raw.TglTanam;
        row.Kcb = raw.Kcb;
        row.PemborongKode = raw.PemborongKode;
        row.PemborongNama = raw.PemborongNama;
        row.Latitude = raw.Latitude;
        row.Longitude = raw.Longitude;
        row.StatusLahan = raw.StatusLahan;
        row.Aktif = raw.Aktif;
        row.SyncedAt = now;
        row.UpdatedAt = now;
    }

    private static bool Changed(PersilMaster row, PersilMasterRaw raw) =>
        row.PersilId != raw.PersilId || row.NamaPersil != raw.NamaPersil ||
        row.Komoditas != raw.Komoditas || row.KodeWilayah != raw.KodeWilayah ||
        row.KodeAfdeling != raw.KodeAfdeling || row.KodeDivisi != raw.KodeDivisi ||
        row.JenisLahan != raw.JenisLahan || row.LuasHa != raw.LuasHa ||
        row.JumlahBaris != raw.JumlahBaris || row.JumlahPohon != raw.JumlahPohon ||
        row.TglTanam != raw.TglTanam || row.Kcb != raw.Kcb ||
        row.PemborongKode != raw.PemborongKode || row.PemborongNama != raw.PemborongNama ||
        row.Latitude != raw.Latitude || row.Longitude != raw.Longitude ||
        row.StatusLahan != raw.StatusLahan || row.Aktif != raw.Aktif;

    /* ============================ TMAT -> MstWadObject ============================ */

    // Titik TMAT MyPAD -> "MstWadObject" Module='TMAT', Code='TMAT-###' (upsert by Module+Code).
    public async Task<TmatSyncResult> SyncTmatAsync(CancellationToken ct = default)
    {
        EnsureHelpDeskTarget();
        var points = await source.ReadTmatAsync(ct);
        var now = DateTime.UtcNow;
        var existing = await db.WadObjects.Where(x => x.Module == "TMAT").ToListAsync(ct);
        var byCode = existing.ToDictionary(x => x.Code, StringComparer.OrdinalIgnoreCase);

        int baru = 0, ubah = 0, nonaktif = 0, tanpaKoordinat = 0;
        var seen = new HashSet<string>(StringComparer.OrdinalIgnoreCase);

        foreach (var point in points)
        {
            ct.ThrowIfCancellationRequested();
            var code = $"TMAT-{point.TmatId:D3}";
            seen.Add(code);
            if (point.Latitude == null || point.Longitude == null) tanpaKoordinat++;

            var name = point.KodePersil == null ? $"Titik TMAT #{point.TmatId}" : $"Titik TMAT {point.KodePersil}";
            if (!byCode.TryGetValue(code, out var row))
            {
                row = new WadObject
                {
                    Module = "TMAT", Code = code, Name = name, ObjectType = "TMAT",
                    IsDemo = false, CreatedAt = now,
                };
                db.WadObjects.Add(row);
                byCode[code] = row;
                baru++;
            }
            else if (TmatChanged(row, point, name))
            {
                ubah++;
            }
            else
            {
                continue;
            }

            row.Name = name;
            row.ObjectType = "TMAT";
            row.Wilayah = point.KodeWilayah ?? "";
            row.Location = point.KodePersil == null ? null : $"Persil {point.KodePersil}";
            row.Latitude = point.Latitude;
            row.Longitude = point.Longitude;
            row.Active = point.Aktif;
        }

        foreach (var row in existing.Where(x => x.Active && !seen.Contains(x.Code)))
        {
            row.Active = false;
            nonaktif++;
        }

        await db.SaveChangesAsync(ct);
        return new TmatSyncResult(points.Count, baru, ubah, nonaktif, tanpaKoordinat, now);
    }

    private static bool TmatChanged(WadObject row, TmatPointRaw point, string name) =>
        row.Name != name || row.Wilayah != (point.KodeWilayah ?? "") ||
        row.Location != (point.KodePersil == null ? null : $"Persil {point.KodePersil}") ||
        row.Latitude != point.Latitude || row.Longitude != point.Longitude || row.Active != point.Aktif;
}
