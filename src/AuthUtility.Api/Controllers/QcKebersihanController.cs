using System.Security.Claims;
using AuthUtility.Api.Qc;
using AuthUtility.Api.Sensus;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Api.Controllers;

[ApiController]
[Authorize]
[Route("api/qc/kebersihan")]
public class QcKebersihanController(AppDbContext db, QcNumberGenerator numbers, QcStatusEngine engine) : ControllerBase
{
    public const string FormCode = "QC-KEBERSIHAN-NNS";
    private const string MenuCode = "QC_KEBERSIHAN";

    public record OpenPeriod(int PeriodYear, int PeriodMonth, string Sumber, string WilayahKode);
    public record Measurement(long Id, decimal? Gulma0to5Ha, decimal? Gulma5to10Ha, decimal? Gulma10to25Ha,
        decimal? Gulma25to50Ha, decimal? GulmaOver50Ha, string Grade, string WarnaDaun, string KondisiVisual, string? Keterangan,
        DateOnly? BulanTanam = null, string? Divisi = null, string? Kcb = null);
    public record Recap(string? WilayahKode, int JumlahPersil, decimal BersihHa, decimal KotorHa, decimal JumlahHa,
        decimal? PersenBersih, decimal? PersenKotor, bool IsTotal);
    public record InspectionRecap(int TotalTanaman, int TotalJalur, decimal TotalLuasHa, decimal TotalGulma0to5Ha,
        decimal TotalGulma5to10Ha, decimal TotalGulma10to25Ha, decimal TotalGulma25to50Ha, decimal TotalGulmaOver50Ha,
        decimal BersihHa, decimal KotorHa, decimal JumlahHa, decimal? PersenBersih, decimal? PersenKotor);
    public record Adjustment(string NoReferensi, DateOnly Tanggal, string PersilKode, string WilayahKode,
        string Jenis, int JumlahPohon, string Keterangan, string Sumber);
    public record AdjustmentRow(int Id, string NoReferensi, DateOnly Tanggal, string? PersilKode, string? WilayahKode,
        string Jenis, int JumlahPohon, string? Keterangan);
    public record DetailRow(long Id, int RowNo, string PersilKode, string? WilayahKode, string? Divisi, string? Kcb,
        DateOnly? BulanTanam, int? UmurTanam, long JumlahTanaman, int JumlahJalur, decimal LuasHa,
        decimal? Sph, decimal Gulma0to5Ha, decimal Gulma5to10Ha, decimal Gulma10to25Ha, decimal Gulma25to50Ha,
        decimal GulmaOver50Ha, string? Grade, string? WarnaDaun, string? KondisiVisual, string? Keterangan);

    internal static bool IsMonthly(QcInspection x) => x.Form?.Code == FormCode && x.PersilKode == null
        && IsMonthlySource(PersilReader.Find(x.PersilSumber));

    internal static Task<List<DetailRow>> ReadRowsAsync(AppDbContext db, long id, CancellationToken ct) =>
        db.Database.SqlQuery<DetailRow>($"""
            SELECT "Id", "RowNo", "PersilKode", "WilayahKode", "Divisi", "Kcb", "BulanTanam", "UmurTanam",
                   "InventarisEfektif" AS "JumlahTanaman", "JumlahJalur", "LuasHa", "Sph", "Gulma0to5Ha", "Gulma5to10Ha",
                   "Gulma10to25Ha", "Gulma25to50Ha", "GulmaOver50Ha", "Grade", "WarnaDaun", "KondisiVisual", "Keterangan"
            FROM "vwQcKebersihanDetail" WHERE "InspectionId" = {id}
            """).OrderBy(r => r.RowNo).ToListAsync(ct);

    internal static Task<InspectionRecap> ReadInspectionRecapAsync(AppDbContext db, long id, CancellationToken ct) =>
        db.Database.SqlQuery<InspectionRecap>($"""
            SELECT "TotalTanaman", "TotalJalur", "TotalLuasHa", "TotalGulma0to5Ha", "TotalGulma5to10Ha",
                   "TotalGulma10to25Ha", "TotalGulma25to50Ha", "TotalGulmaOver50Ha", "BersihHa", "KotorHa",
                   "JumlahHa", "PersenBersih", "PersenKotor"
            FROM "vwQcKebersihanRekap" WHERE "InspectionId" = {id}
            """).SingleAsync(ct);

    internal static async Task<bool> CanSubmitRowsAsync(AppDbContext db, long id, CancellationToken ct)
    {
        var rows = await ReadRowsAsync(db, id, ct);
        return rows.Count > 0 && rows.All(row => row.Grade != null && row.WarnaDaun != null && row.KondisiVisual != null);
    }

    private Task<QcAccess?> AccessAsync() =>
        QcAccess.LoadAsync(db, int.Parse(User.FindFirstValue(ClaimTypes.NameIdentifier)!));

    [HttpGet("wilayah")]
    public async Task<IActionResult> Regions(string sumber, CancellationToken ct)
    {
        var access = await AccessAsync();
        if (access == null || !access.Has(MenuCode, MenuPermission.Read)) return Forbid();
        var source = PersilReader.Find(sumber);
        if (!IsMonthlySource(source)) return BadRequest(new { message = "Pilih sumber persil nanas." });

        var regions = await db.QcPersils.AsNoTracking()
            .Where(p => p.Active && p.Sumber == source!.Key && p.WilayahKode != null && p.WilayahKode != "")
            .Select(p => p.WilayahKode).Distinct().OrderBy(x => x).ToListAsync(ct);
        return Ok(regions);
    }

    [HttpGet("rekap")]
    public async Task<IActionResult> GetRecap(int periodYear, int periodMonth, string? wilayah, CancellationToken ct)
    {
        var access = await AccessAsync();
        if (access == null || !access.Has(MenuCode, MenuPermission.Read)) return Forbid();
        if (periodYear is < 2000 or > 2100 || periodMonth is < 1 or > 12)
            return BadRequest(new { message = "Periode tidak valid." });
        var query = db.Database.SqlQuery<Recap>($"""
            SELECT "WilayahKode", "JumlahPersil", "BersihHa", "KotorHa", "JumlahHa", "PersenBersih", "PersenKotor", "IsTotal"
            FROM "vwQcKebersihanRekapWilayah"
            WHERE "PeriodYear" = {periodYear} AND "PeriodMonth" = {periodMonth}
            """);
        if (!string.IsNullOrWhiteSpace(wilayah)) query = query.Where(r => r.WilayahKode == wilayah);
        return Ok(await query.OrderBy(r => r.IsTotal).ThenBy(r => r.WilayahKode).ToListAsync(ct));
    }

    [HttpGet("penyesuaian")]
    public async Task<IActionResult> GetAdjustments(string wilayah, string sumber, CancellationToken ct)
    {
        var access = await AccessAsync();
        if (access == null || !access.Has(MenuCode, MenuPermission.Read)) return Forbid();
        var rows = await db.Database.SqlQuery<AdjustmentRow>($"""
            SELECT "Id", "NoReferensi", "Tanggal", "PersilKode", "WilayahKode", "Jenis", "JumlahPohon", "Keterangan"
            FROM "MstQcPenyesuaianPopulasi" WHERE "Active" AND "WilayahKode" = {wilayah} AND "Sumber" = {sumber}
            """).OrderByDescending(x => x.Tanggal).ThenByDescending(x => x.Id).Take(200).ToListAsync(ct);
        return Ok(rows);
    }

    [HttpPost("penyesuaian")]
    public async Task<IActionResult> AddAdjustment([FromBody] Adjustment body, CancellationToken ct)
    {
        var access = await AccessAsync();
        if (access == null || !access.Has(MenuCode, MenuPermission.Create)) return Forbid();
        var source = PersilReader.Find(body.Sumber);
        var document = body.NoReferensi.Trim();
        var parcel = body.PersilKode.Trim();
        var region = body.WilayahKode.Trim();
        var reason = body.Keterangan.Trim();
        if (!IsMonthlySource(source) || document.Length is < 1 or > 100 || parcel.Length is < 1 or > 100 ||
            region.Length is < 1 or > 50 || reason.Length is < 1 or > 300 || body.Tanggal == default ||
            body.Jenis is not ("PENAMBAHAN" or "PENGURANGAN") || body.JumlahPohon <= 0)
            return BadRequest(new { message = "Lengkapi dokumen, tanggal, persil, jumlah pohon dan alasan penyesuaian." });
        if (!await db.QcPersils.AnyAsync(p => p.Active && p.Sumber == source!.Key && p.PersilKode == parcel && p.WilayahKode == region, ct))
            return BadRequest(new { message = "Persil aktif tidak ditemukan pada cache QC untuk wilayah dan company ini." });

        await using var tx = await db.Database.BeginTransactionAsync(ct);
        await db.Database.ExecuteSqlRawAsync("SELECT pg_advisory_xact_lock(5740527)", ct);
        var inserted = await db.Database.ExecuteSqlInterpolatedAsync($"""
            INSERT INTO "MstQcPenyesuaianPopulasi"
                ("NoReferensi", "Tanggal", "PersilKode", "WilayahKode", "Jenis", "JumlahPohon", "Keterangan", "CreatedBy", "Sumber")
            SELECT {document}, {body.Tanggal}, {parcel}, {region}, {body.Jenis}, {body.JumlahPohon}, {reason}, {access.User.UserId}, {source!.Key}
            WHERE NOT EXISTS (
                SELECT 1 FROM "MstQcPenyesuaianPopulasi"
                WHERE "NoReferensi" = {document} AND "PersilKode" = {parcel} AND "WilayahKode" = {region} AND "Sumber" = {source.Key}
            )
            """, ct);
        if (inserted == 0) return Conflict(new { message = "Dokumen untuk persil ini sudah tercatat." });
        await tx.CommitAsync(ct);
        return NoContent();
    }

    [HttpPut("{id:long}/baris")]
    public async Task<IActionResult> SaveRows(long id, [FromBody] List<Measurement> rows, CancellationToken ct)
    {
        var access = await AccessAsync();
        if (access == null || !access.Has(MenuCode, MenuPermission.Update)) return Forbid();
        if (rows.Count == 0 || rows.Select(r => r.Id).Distinct().Count() != rows.Count || rows.Any(r => !ValidMeasurement(r)))
            return BadRequest(new { message = "Isi data pengukuran yang valid. Periksa grade, warna daun, kondisi visual, dan luas gulma." });

        await using var tx = await db.Database.BeginTransactionAsync(ct);
        await db.Database.ExecuteSqlInterpolatedAsync($"""SELECT "Id" FROM "TrnQcInspection" WHERE "Id" = {id} FOR UPDATE""", ct);
        var header = await db.QcInspections.Include(x => x.Form).FirstOrDefaultAsync(x => x.Id == id, ct);
        if (header == null || !IsMonthly(header) || !access.CanSee(header)) return NotFound();
        if (!access.IsOwner(header) && !access.IsSuperAdmin) return Forbid();
        if (!engine.CanEdit(header.Status))
            return Conflict(new { message = "Pengukuran terkunci pada status inspeksi ini." });

        foreach (var r in rows)
        {
            var updated = await db.Database.ExecuteSqlInterpolatedAsync($"""
                UPDATE "TrnQcKebersihanBulanan"
                SET "Gulma0to5Ha" = {r.Gulma0to5Ha}, "Gulma5to10Ha" = {r.Gulma5to10Ha},
                    "Gulma10to25Ha" = {r.Gulma10to25Ha}, "Gulma25to50Ha" = {r.Gulma25to50Ha},
                    "GulmaOver50Ha" = {r.GulmaOver50Ha}, "Grade" = {r.Grade}, "WarnaDaun" = {r.WarnaDaun},
                    "KondisiVisual" = {r.KondisiVisual}, "Keterangan" = {r.Keterangan},
                    "BulanTanam" = COALESCE("BulanTanam", {r.BulanTanam}),
                    "Divisi" = COALESCE(NULLIF(BTRIM("Divisi"), ''), NULLIF(BTRIM({r.Divisi}), '')),
                    "Kcb" = COALESCE(NULLIF(BTRIM("Kcb"), ''), NULLIF(BTRIM({r.Kcb}), ''))
                WHERE "Id" = {r.Id} AND "InspectionId" = {id}
                """, ct);
            if (updated != 1) return BadRequest(new { message = "Baris persil tidak ditemukan pada inspeksi ini." });
        }
        header.UpdatedAt = DateTime.UtcNow;
        header.UpdatedBy = access.User.UserId;
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return NoContent();
    }

    public static bool ValidMeasurement(Measurement row) =>
        row.Grade is "A" or "B" or "C" or "D" &&
        row.WarnaDaun is "H" or "AK_AM" or "K_M" &&
        row.KondisiVisual is "SEHAT" or "SEDANG" or "KURANG" or "TOKSIK" &&
        (row.Keterangan?.Length ?? 0) <= 250 &&
        (row.Divisi?.Trim().Length ?? 0) <= 50 && (row.Kcb?.Trim().Length ?? 0) <= 50 &&
        (row.BulanTanam is null || row.BulanTanam.Value.Day == 1) &&
        new[] { row.Gulma0to5Ha, row.Gulma5to10Ha, row.Gulma10to25Ha, row.Gulma25to50Ha, row.GulmaOver50Ha }
            .All(value => value is >= 0 and <= 999999999.999m && decimal.Round(value.Value, 3) == value);

    [HttpPost("periode")]
    public async Task<IActionResult> Open([FromBody] OpenPeriod body, CancellationToken ct)
    {
        var access = await AccessAsync();
        if (access == null || !access.Has(MenuCode, MenuPermission.Create)) return Forbid();
        var source = PersilReader.Find(body.Sumber);
        var wilayah = body.WilayahKode.Trim();
        if (!IsMonthlySource(source) || wilayah.Length is 0 or > 50 ||
            body.PeriodMonth is < 1 or > 12 || body.PeriodYear is < 2000 or > 2100)
            return BadRequest(new { message = "Pilih periode, sumber persil nanas, dan wilayah yang valid." });

        // Serialize generation across companies because parcel codes are unique per period.
        await using var tx = await db.Database.BeginTransactionAsync(ct);
        await db.Database.ExecuteSqlRawAsync("SELECT pg_advisory_xact_lock(5740527)", ct);

        var key = source!.Key;
        var existing = await db.QcInspections.Include(x => x.Form)
            .Where(x => x.Form!.Code == FormCode && x.PeriodYear == body.PeriodYear && x.PeriodMonth == body.PeriodMonth
                && x.PersilSumber == key && x.WilayahKode == wilayah && x.PersilKode == null)
            .OrderBy(x => x.Id).FirstOrDefaultAsync(ct);
        if (existing != null)
        {
            if (!access.CanSee(existing)) return Conflict(new { message = "Periode ini sudah dibuka oleh petugas lain." });
            return Ok(new { id = existing.Id, created = false });
        }

        var cachedParcels = await db.QcPersils.AsNoTracking()
            .Where(p => p.Active && p.Sumber == key && p.Komoditas == "NANAS" && p.WilayahKode == wilayah)
            .OrderBy(p => p.PersilKode).ThenBy(p => p.PersilId).ToListAsync(ct);
        if (cachedParcels.Count == 0)
            return BadRequest(new { message = "Cache persil nanas aktif kosong untuk wilayah ini. Jalankan sinkronisasi master QC." });

        // Baris cache dengan kode dan data pembentuk periode yang sama menghasilkan satu baris.
        var parcels = new List<QcPersil>();
        foreach (var group in cachedParcels.GroupBy(p => p.PersilKode, StringComparer.Ordinal))
        {
            if (group.Select(p => (Divisi: p.KodeDivisi ?? p.KodeAfdeling, p.Kcb,
                    BulanTanam: PlantingMonth(p), JumlahPohon: p.JumlahPohon ?? 0,
                    JumlahJalur: p.JumlahJalur ?? 0, LuasHa: p.LuasHa ?? 0)).Distinct().Skip(1).Any())
                return Conflict(new { message = $"Persil {group.Key} punya data acuan berbeda di cache {key}, wilayah {wilayah}. Periksa baris persil tersebut sebelum membuka periode." });
            parcels.Add(group.First());
        }

        var codes = parcels.Select(p => p.PersilKode).ToArray();
        var duplicate = await db.Database.SqlQuery<string>($"""
            SELECT "PersilKode" AS "Value" FROM "TrnQcKebersihanBulanan"
            WHERE "PeriodYear" = {body.PeriodYear} AND "PeriodMonth" = {body.PeriodMonth} AND "PersilKode" = ANY({codes})
            """).FirstOrDefaultAsync(ct);
        if (duplicate != null)
            return Conflict(new { message = $"Persil {duplicate} sudah masuk inspeksi kebersihan pada periode ini." });

        var form = await db.QcForms.AsNoTracking().Where(x => x.Code == FormCode && x.Active)
            .OrderByDescending(x => x.Version).FirstOrDefaultAsync(ct);
        if (form == null) return Conflict(new { message = "Master form kebersihan belum tersedia." });

        var date = new DateOnly(body.PeriodYear, body.PeriodMonth, 1);
        var inspection = new QcInspection
        {
            FormId = form.Id,
            InspectionDate = date,
            CompanyNameSnapshot = key.Split('_')[0],
            WilayahKode = wilayah,
            PersilSumber = key,
            PeriodYear = body.PeriodYear,
            PeriodMonth = body.PeriodMonth,
            Commodity = "NANAS",
            Status = QcInspectionStatus.Draft,
            CreatedBy = access.User.UserId,
            InspectionNo = await numbers.GenerateInspectionNoAsync(FormCode, wilayah, date, ct),
        };
        db.QcInspections.Add(inspection);
        await db.SaveChangesAsync(ct);

        foreach (var (parcel, index) in parcels.Select((parcel, index) => (parcel, index)))
        {
            var planting = PlantingMonth(parcel);
            await db.Database.ExecuteSqlInterpolatedAsync($"""
                INSERT INTO "TrnQcKebersihanBulanan"
                    ("InspectionId", "RowNo", "PeriodYear", "PeriodMonth", "PersilKode", "WilayahKode",
                     "Divisi", "Kcb", "BulanTanam", "JumlahTanaman", "JumlahJalur", "LuasHa")
                VALUES ({inspection.Id}, {index + 1}, {body.PeriodYear}, {body.PeriodMonth}, {parcel.PersilKode},
                        {wilayah}, {parcel.KodeDivisi ?? parcel.KodeAfdeling}, {parcel.Kcb}, {planting},
                        {parcel.JumlahPohon ?? 0}, {parcel.JumlahJalur ?? 0}, {parcel.LuasHa ?? 0})
                """, ct);
        }

        db.QcHistories.Add(new QcHistory
        {
            InspectionId = inspection.Id,
            UserId = access.UserId,
            Action = QcHistoryAction.Create,
            ToStatus = QcInspectionStatus.Draft,
            Note = "Periode kebersihan dibuka dari cache persil aktif.",
        });
        await db.SaveChangesAsync(ct);
        await tx.CommitAsync(ct);
        return Ok(new { id = inspection.Id, created = true });
    }

    private static DateOnly? PlantingMonth(QcPersil parcel) =>
        parcel.TahunTanam is >= 1 and <= 9999 && parcel.BulanTanam is >= 1 and <= 12
            ? new DateOnly(parcel.TahunTanam.Value, parcel.BulanTanam.Value, 1) : null;

    private static bool IsMonthlySource(PersilReader.Source? source) =>
        source?.ConnectionName != null && source.Komoditas == "NANAS";
}
