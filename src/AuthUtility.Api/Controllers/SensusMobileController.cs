using System.Data.Common;
using System.Text;
using System.Text.Json;
using AuthUtility.Api.Sensus;
using AuthUtility.Application.DTOs.Sensus;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata;
using Npgsql;

namespace AuthUtility.Api.Controllers;

// Endpoint untuk aplikasi Android (Asisten Lapangan). Login memakai /api/auth/login yang sama (JWT).
// Hak kirim = permission Create pada menu SNS_MOBILE.
//
//   GET  /api/sensus/mobile/master  -> unduh jenis sensus + parameter dan daftar sumber persil
//   GET  /api/sensus/mobile/persil?sumber=KLP&wilayah=  -> unduh persil (MyPAD / RSUPPKB) untuk offline
//   POST /api/sensus/mobile/submit  -> kirim satu sensus. ClientUuid dibuat di HP; kirim ulang dengan
//                                      ClientUuid yang sama aman (tidak dobel). Bila status REVISI, data diganti.
//   GET  /api/sensus/mobile/mine    -> status sensus milik petugas (untuk melihat catatan revisi/penolakan)
[ApiController]
[Route("api/sensus/mobile")]
[Authorize]
public class SensusMobileController(
    AppDbContext db,
    IPermissionService permissions,
    PersilReader persilReader,
    ILogger<SensusMobileController> logger
) : ControllerBase
{
    [HttpGet("master")]
    public async Task<IActionResult> GetMaster()
    {
        if (!await CanSubmit()) return Forbid();

        return Ok(new SnsMobileMasterDto(
            await SensusMasterController.QueryJenis(db, activeOnly: true),
            PersilReader.CompanySources.Values
                .Select(s => new SnsPersilSumberDto(s.Key, s.Label, s.Database, s.Komoditas))
                .ToList()));
    }

    // Persil aktif per sumber (opsional per wilayah) untuk disimpan offline di HP.
    [HttpGet("persil")]
    public async Task<IActionResult> GetPersil(string sumber, string? wilayah)
    {
        if (!await CanSubmit()) return Forbid();
        var source = PersilReader.Find(sumber);
        if (source == null) return BadRequest(new { message = "Sumber persil tidak dikenal." });

        try
        {
            var rows = await persilReader.ListSensusAsync(source, wilayah);
            var terpotong = !PersilReader.UsesRnaKelapaMaster(source) && rows.Count > PersilReader.MaxRows;
            if (terpotong) rows.RemoveAt(rows.Count - 1);
            return Ok(new { sumber = source.Key, source.Komoditas, total = rows.Count, terpotong, rows });
        }
        catch (Exception error) when (error is DbException || source.ConnectionName != null && error is InvalidOperationException)
        {
            return SensusPersilController.SourceError(logger, source, error);
        }
    }

    private static string? ResolveLocationCode(string? master, string? manual, string? existing) =>
        !string.IsNullOrWhiteSpace(master) ? master : manual is null ? existing : manual.Trim() is { Length: > 0 } code ? code : null;

    [HttpPost("submit")]
    public async Task<IActionResult> Submit(SnsMobileSubmitRequest body)
    {
        if (!await CanSubmit()) return Forbid();
        if (body.ClientUuid == Guid.Empty) return BadRequest(new { message = "ClientUuid wajib diisi." });

        var userId = SensusHelper.CurrentUserId(User);

        var existing = await db.SnsHeaders
            .Include(x => x.Details)
            .Include(x => x.HptDetails)
            .Include(x => x.Fotos)
            .FirstOrDefaultAsync(x => x.ClientUuid == body.ClientUuid);

        if (existing != null)
        {
            if (existing.PetugasUserId != userId)
                return BadRequest(new { message = "ClientUuid sudah dipakai petugas lain." });

            // Pemilik masih boleh memperbaiki sensus selama belum diproses (SUBMITTED / REVISI).
            if (existing.Status is not (SnsStatus.Submitted or SnsStatus.Revisi))
                return Ok(new SnsMobileSubmitResponse(existing.Id, existing.SensusNo, existing.ClientUuid, existing.Status, true,
                    "Sensus sudah diproses dan tidak dapat diubah."));
        }

        var jenisForm=SensusBusinessContext.Form(body.Business,existing);

        // Persil harus ada & aktif di MyPAD / RSUPPKB.
        var source = PersilReader.Find(body.PersilSumber);
        if (source == null) return BadRequest(new { message = "Sumber persil tidak dikenal." });
        if (string.IsNullOrWhiteSpace(body.PersilId)) return BadRequest(new { message = "PersilId wajib diisi." });

        var historicalIds = existing?.HptDetails.Select(x=>x.HptId).ToHashSet() ?? new HashSet<int>();
        if(existing?.JenisId is int previousId) historicalIds.Add(previousId);
        var kinds = await db.SnsJenis.AsNoTracking().Include(x=>x.Parameters).Include(x=>x.Rules)
            .Where(x=>(x.Active && (x.Komoditas=="SEMUA" || x.Komoditas==source.Komoditas)) || historicalIds.Contains(x.Id))
            .AsSplitQuery().ToListAsync();
        var isParcel = body.HptDetails != null;
        List<SnsHptInput> hptInputs;
        List<SnsJenis> selectedKinds;
        if(isParcel)
        {
            hptInputs=body.HptDetails!;
            var inputError=SensusParcelHpt.ValidateInputs(hptInputs,kinds,body.JumlahPokokSampel,historicalIds,jenisForm);
            if(inputError!=null)return BadRequest(new{message=inputError});
            if(body.Business?.JumlahJalur is null or < 0)return BadRequest(new{message="Jumlah jalur wajib diisi."});
            selectedKinds=kinds.Where(x=>hptInputs.Any(d=>d.HptId==x.Id)).ToList();
        }
        else
        {
            var legacy=kinds.FirstOrDefault(x=>(x.Active || historicalIds.Contains(x.Id)) &&
                (body.JenisId!=null?x.Id==body.JenisId:x.Code==(body.JenisCode??"").Trim().ToUpperInvariant()));
            if(legacy==null)return BadRequest(new{message="Jenis sensus tidak ditemukan / tidak aktif."});
            // An older client cannot silently discard the other observations on a parcel revision.
            if(historicalIds.Any(id=>id!=legacy.Id))return BadRequest(new{message="Revisi persil ini memuat beberapa HPT. Gunakan form sensus terbaru."});
            selectedKinds=new(){legacy};
            hptInputs=new(){new(){HptId=legacy.Id,JumlahSerangan=body.JumlahPokokTerserang}};
        }
        foreach(var kind in selectedKinds)
        {
            // Retain prior observations during revision even when Form 2 metadata later changes.
            var validationKind = historicalIds.Contains(kind.Id)
                ? new SnsJenis{Form2Enabled=true} : kind;
            var businessError=SensusBusinessContext.Validate(body.Business,validationKind,jenisForm);
            if(businessError!=null)return BadRequest(new{message=businessError});
        }

        PersilReader.Persil? persil;
        try
        {
            persil = await persilReader.FindSensusAsync(source, body.PersilId);
        }
        catch (Exception error) when (error is DbException || source.ConnectionName != null && error is InvalidOperationException)
        {
            return SensusPersilController.SourceError(logger, source, error);
        }

        if (persil == null) return BadRequest(new { message = $"Persil {body.PersilId} tidak ditemukan / tidak aktif di {source.Label}." });
        if (selectedKinds.Any(k=>k.Komoditas != "SEMUA" && k.Komoditas != source.Komoditas))
            return BadRequest(new { message = "HPT tidak berlaku untuk komoditas persil." });

        var today = DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7));
        if (body.TanggalSensus == default || body.TanggalSensus > today)
            return BadRequest(new { message = "Tanggal sensus tidak valid." });
        if (body.JumlahPokokSampel < 0 || !isParcel && (body.JumlahPokokTerserang < 0 || body.JumlahPokokTerserang > body.JumlahPokokSampel))
            return BadRequest(new { message = "Jumlah pokok terserang tidak boleh melebihi pokok sampel." });

        // Validasi & petakan detail ke parameter.
        // Form 1 only needs attack counts. Form 2 retains its master-driven detailed observations.
        var parameters = isParcel && jenisForm=="FORM1" ? new List<SnsParameter>() :
            selectedKinds.SelectMany(k=>k.Parameters).Where(p => SensusBusinessContext.ParameterFor(p,jenisForm)).ToList();
        var details = new List<SnsDetail>();

        foreach (var d in body.Details)
        {
            if(d.ParameterId==null && parameters.Count(p=>p.Code==(d.ParameterCode??"").Trim().ToUpperInvariant())>1)
                return BadRequest(new{message="Kode parameter dipakai beberapa HPT. Kirim ParameterId dari master."});
            var p = d.ParameterId != null
                ? parameters.FirstOrDefault(x => x.Id == d.ParameterId)
                : parameters.FirstOrDefault(x => x.Code == (d.ParameterCode ?? "").Trim().ToUpperInvariant());

            if (p == null) return BadRequest(new { message = $"Parameter {d.ParameterId?.ToString() ?? d.ParameterCode} tidak dikenal untuk form ini." });
            if (p.TipeData == "NUMBER" && d.NilaiAngka == null)
                return BadRequest(new { message = $"Parameter {p.Name} harus berisi angka." });
            if (p.TipeData == "OPTION" && !string.IsNullOrWhiteSpace(d.NilaiTeks) &&
                !(p.Opsi ?? "").Split(',').Select(x => x.Trim()).Contains(d.NilaiTeks.Trim(), StringComparer.OrdinalIgnoreCase))
                return BadRequest(new { message = $"Nilai {d.NilaiTeks} bukan pilihan parameter {p.Name}." });

            details.Add(new SnsDetail
            {
                ParameterId = p.Id,
                Parameter = p,
                NoPokok = d.NoPokok,
                NilaiAngka = d.NilaiAngka,
                NilaiTeks = d.NilaiTeks?.Trim()
            });
        }

        var missing = parameters.Where(p => p.Wajib && details.All(d => d.ParameterId != p.Id)).Select(p => p.Name).ToList();
        if (missing.Count > 0) return BadRequest(new { message = $"Parameter wajib belum diisi: {string.Join(", ", missing)}." });

        if ((string.IsNullOrWhiteSpace(persil.Wilayah) && body.KodeWilayah?.Trim().Length > 50) ||
            (string.IsNullOrWhiteSpace(persil.Afdeling) && body.KodeAfdeling?.Trim().Length > 50))
            return BadRequest(new { message = "Kode wilayah dan afdeling manual maksimal 50 karakter." });

        var fotos = body.Fotos
            .Where(f => !string.IsNullOrWhiteSpace(f.FileUrl))
            .Select(f => new SnsFoto
            {
                FileUrl = f.FileUrl.Trim(),
                Keterangan = f.Keterangan?.Trim(),
                Latitude = f.Latitude,
                Longitude = f.Longitude,
                TakenAt = f.TakenAt?.ToUniversalTime()
            })
            .ToList();

        try
        {
            await using var tx = db.Database.IsRelational() ? await db.Database.BeginTransactionAsync() : null;

            if (existing != null && db.Database.IsNpgsql())
            {
                // Kunci baris agar approval yang berjalan bersamaan tidak tertimpa oleh edit petugas.
                await db.SnsHeaders.FromSqlInterpolated($"SELECT * FROM \"TrnSnsHeader\" WHERE \"Id\" = {existing.Id} FOR UPDATE")
                    .AsNoTracking().ToListAsync();
                await db.Entry(existing).ReloadAsync();
                if (existing.Status is not (SnsStatus.Submitted or SnsStatus.Revisi))
                    return Ok(new SnsMobileSubmitResponse(existing.Id, existing.SensusNo, existing.ClientUuid, existing.Status, true,
                        "Sensus sudah diproses dan tidak dapat diubah."));
            }

            var header = existing ?? new SnsHeader { ClientUuid = body.ClientUuid, PetugasUserId = userId };
            var fromStatus = existing?.Status;
            var persilId = persil.PersilId ?? body.PersilId.Trim();
            var samePersil = existing != null && header.PersilSumber == source.Key && header.PersilId == persilId;
            if (existing != null && !samePersil)
                SensusBusinessContext.Apply(header,new SnsBusinessInput{JenisForm=jenisForm},null);

            header.JenisId = isParcel ? null : selectedKinds.Single().Id;
            header.PersilSumber = source.Key;
            header.PersilId = persilId;
            header.PersilKode = persil.Kode;
            header.KodeWilayah = ResolveLocationCode(persil.Wilayah, body.KodeWilayah, samePersil ? header.KodeWilayah : null);
            header.KodeAfdeling = ResolveLocationCode(persil.Afdeling, body.KodeAfdeling, samePersil ? header.KodeAfdeling : null);
            header.Komoditas = source.Komoditas;
            header.BlokId = null;
            header.TanggalSensus = body.TanggalSensus;
            header.JumlahPokokSampel = body.JumlahPokokSampel;
            // No parcel-wide unique attacked-tree count can be inferred by summing HPT counts.
            header.JumlahPokokTerserang = isParcel ? 0 : body.JumlahPokokTerserang;
            header.Latitude = body.Latitude;
            header.Longitude = body.Longitude;
            header.Catatan = body.Catatan?.Trim();
            header.DeviceInfo = body.DeviceInfo?.Trim();
            SensusBusinessContext.Apply(header,body.Business,persil.Sensus);
            header.Status = SnsStatus.Submitted;
            header.SubmittedAt = DateTime.UtcNow;

            var hptDetails=hptInputs.Select(input=>
            {
                var kind=selectedKinds.Single(x=>x.Id==input.HptId);
                var child=new SnsHptDetail{HptId=input.HptId,Hpt=kind,JumlahSerangan=input.JumlahSerangan,
                    Persentase=SensusParcelHpt.Percentage(input.JumlahSerangan,header.JumlahPokokSampel)};
                var observation=SensusParcelHpt.ForHpt(header,child);
                observation.Details=details.Where(d=>d.Parameter?.JenisId==kind.Id).ToList();
                child.HasilEvaluasi=JsonSerializer.Serialize(SensusHptEvaluation.Evaluate(observation));
                child.Hpt=null; // Master entities are read-only snapshots, never inserted with the child.
                return child;
            }).ToList();
            details.ForEach(d=>d.Parameter=null);

            if (existing != null)
            {
                db.SnsDetails.RemoveRange(existing.Details);
                db.SnsHptDetails.RemoveRange(existing.HptDetails);
                db.SnsFotos.RemoveRange(existing.Fotos);
                header.UpdatedAt = DateTime.UtcNow;
            }
            else
            {
                db.SnsHeaders.Add(header);
            }

            await db.SaveChangesAsync();

            // Nomor sensus: SNS-yyMMdd-000123
            header.SensusNo ??= $"SNS-{DateTime.UtcNow.AddHours(7):yyMMdd}-{header.Id:D6}";

            details.ForEach(x => x.HeaderId = header.Id);
            hptDetails.ForEach(x => x.HeaderId = header.Id);
            fotos.ForEach(x => x.HeaderId = header.Id);
            db.SnsDetails.AddRange(details);
            db.SnsHptDetails.AddRange(hptDetails);
            db.SnsFotos.AddRange(fotos);

            var isRevision = existing != null && fromStatus == SnsStatus.Revisi;
            db.SnsLogs.Add(new SnsLog
            {
                HeaderId = header.Id,
                UserId = userId,
                Action = existing == null ? "SUBMIT" : isRevision ? "RESUBMIT" : "EDIT",
                FromStatus = fromStatus,
                ToStatus = SnsStatus.Submitted,
                Note = existing == null ? "Dikirim dari Android." : isRevision ? "Dikirim ulang setelah revisi." : "Diperbarui petugas sebelum approval."
            });

            await db.SaveChangesAsync();
            if(tx!=null) await tx.CommitAsync();

            return Ok(new SnsMobileSubmitResponse(header.Id, header.SensusNo, header.ClientUuid, header.Status, false, "Sensus berhasil dikirim."));
        }
        catch (DbUpdateException error) when (error.InnerException is PostgresException
            { SqlState: PostgresErrorCodes.StringDataRightTruncation })
        {
            // Transaksi sudah dilepas sebelum membaca skema pada koneksi API yang sama.
            logger.LogError(error, "Nilai sensus melebihi batas kolom. Sumber {PersilSumber}.", source.Key);
            return await ExplainStringLengthError(error);
        }
    }

    private sealed record StringColumn(string ColumnName, int MaxLength);

    private async Task<IActionResult> ExplainStringLengthError(DbUpdateException error)
    {
        try
        {
            var violations = new HashSet<string>();
            foreach (var entry in error.Entries)
            {
                var table = entry.Metadata.GetTableName();
                if (table is null) continue;
                var schema = entry.Metadata.GetSchema();
                var store = StoreObjectIdentifier.Table(table, schema);
                var columns = await db.Database.SqlQuery<StringColumn>($"""
                    SELECT attname::text AS "ColumnName", atttypmod - 4 AS "MaxLength"
                    FROM pg_catalog.pg_attribute
                    WHERE attrelid = to_regclass(CASE WHEN CAST({schema} AS text) IS NULL
                        THEN quote_ident({table})
                        ELSE quote_ident({schema}) || '.' || quote_ident({table}) END)
                      AND atttypid IN ('varchar'::regtype, 'bpchar'::regtype)
                      AND atttypmod >= 4 AND attnum > 0 AND NOT attisdropped
                    """).ToDictionaryAsync(row => row.ColumnName, row => row.MaxLength);

                foreach (var property in entry.Properties)
                {
                    var column = property.Metadata.GetColumnName(store);
                    if (column is null || property.CurrentValue is not string value ||
                        !columns.TryGetValue(column, out var maxLength)) continue;
                    var length = value.EnumerateRunes().Count();
                    if (length > maxLength)
                        violations.Add($"{table}.{column} ({length} karakter, batas {maxLength})");
                }
            }

            if (violations.Count > 0)
                return StatusCode(StatusCodes.Status422UnprocessableEntity, new
                {
                    message = $"Sensus belum tersimpan. Nilai melebihi batas kolom di database {db.Database.GetDbConnection().Database}: {string.Join(", ", violations)}."
                });
        }
        catch (Exception diagnosticError) when (diagnosticError is DbException or InvalidOperationException)
        {
            logger.LogWarning(diagnosticError, "Gagal membaca batas kolom sensus.");
        }

        return StatusCode(StatusCodes.Status422UnprocessableEntity, new
        {
            message = "Sensus belum tersimpan karena salah satu nilai melebihi panjang kolom database. Periksa log API untuk detailnya."
        });
    }

    [HttpGet("mine")]
    public async Task<IActionResult> GetMine(DateOnly? dateFrom)
    {
        if (!await CanSubmit()) return Forbid();

        var userId = SensusHelper.CurrentUserId(User);
        dateFrom ??= DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7)).AddDays(-60);

        return Ok(await db.SnsHeaders.AsNoTracking()
            .Where(x => x.PetugasUserId == userId && x.TanggalSensus >= dateFrom)
            .OrderByDescending(x => x.Id)
            .Select(x => new
            {
                x.Id,
                x.SensusNo,
                x.ClientUuid,
                JenisName = x.JenisId==null ? "Sensus persil seluruh HPT" : x.Jenis!.Name,
                x.PersilSumber,
                x.PersilKode,
                x.KodeWilayah,
                x.TanggalSensus,
                x.Status,
                x.ApprovalNote,
                x.ApprovedAt
            })
            .ToListAsync());
    }

    private Task<bool> CanSubmit() => permissions.HasPermissionAsync(User, SnsMenu.Mobile, MenuPermission.Create);
}
