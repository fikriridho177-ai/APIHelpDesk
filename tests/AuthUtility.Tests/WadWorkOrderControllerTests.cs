using System.Security.Claims;
using AuthUtility.Api.Controllers;
using AuthUtility.Api.Wad;
using AuthUtility.Application.DTOs.Security;
using AuthUtility.Application.Interfaces;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging.Abstractions;

namespace AuthUtility.Tests;

// Kontrak API pekerjaan lapangan WAD: penugasan, transisi status, verifikasi,
// idempotensi submit, versi baris, dan lingkup baca per peran.
public class WadWorkOrderControllerTests
{
    private const int Officer = 17;
    private const int OfficerB = 45;
    private const int Verifier = 31;

    private static readonly DateOnly Today = DateOnly.FromDateTime(DateTime.UtcNow.AddHours(7));

    private static AppDbContext Database() => new(new DbContextOptionsBuilder<AppDbContext>()
        .UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);

    private static UtlUser Person(int id, string name) => new()
    {
        Id = id, UserId = "U" + id, Name = name, Email = $"{id}@pkb.test", GroupId = 1, Active = true,
    };

    private static WadWorkOrdersController Controller(
        AppDbContext db,
        int asUser = Officer,
        bool read = true,
        bool create = true,
        bool update = true,
        bool approve = false,
        bool admin = false) =>
        new(db, new TestPermissions(read, create, update, approve, admin),
            NullLogger<WadWorkOrdersController>.Instance)
        {
            ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext
                {
                    User = new ClaimsPrincipal(new ClaimsIdentity(
                        new[] { new Claim(ClaimTypes.NameIdentifier, asUser.ToString()) }, "test")),
                },
            },
        };

    private static WadWorkOrderInput Input(
        string workType = WadWorkOrderType.Subsidence,
        int? assignee = Officer,
        DateOnly? due = null,
        decimal? lat = null,
        decimal? lng = null,
        int? objectId = null,
        uint? rowVersion = null) => new(
        "Pengecekan patok subsiden SG-01",
        "Baca patok dan dokumentasikan penurunan permukaan gambut.",
        workType,
        WadWorkOrderPriority.High,
        "PT RSUP",
        "KM9 PT RSUP",
        lat,
        lng,
        objectId,
        assignee,
        due,
        rowVersion);

    private static WadWorkOrder Order(
        long id,
        string status,
        int? assignee = Officer,
        DateOnly? due = null,
        string? resultType = null,
        long? resultId = null,
        string? title = null,
        string? wilayah = null,
        decimal? lat = null,
        decimal? lng = null) => new()
    {
        Id = id,
        Title = title ?? "Pekerjaan uji",
        WorkType = WadWorkOrderType.Subsidence,
        Priority = WadWorkOrderPriority.Normal,
        Status = status,
        Wilayah = wilayah ?? "PT RSUP",
        Latitude = lat,
        Longitude = lng,
        AssigneeUserId = assignee,
        AssigneeName = "Budi",
        CreatedByUserId = Verifier,
        CreatedByName = "Sari",
        DueDate = due,
        ResultType = resultType,
        ResultId = resultId,
        CreatedAt = DateTime.UtcNow,
        UpdatedAt = DateTime.UtcNow,
    };

    private static T Dto<T>(IActionResult result) => Assert.IsType<T>(Assert.IsType<OkObjectResult>(result).Value);

    private static string Message(IActionResult result) =>
        Assert.IsType<BadRequestObjectResult>(result).Value!.ToString()!;

    private static async Task<long> Seed(AppDbContext db, WadWorkOrder order, params UtlUser[] people)
    {
        db.Users.AddRange(people);
        db.WadWorkOrders.Add(order);
        await db.SaveChangesAsync();
        return order.Id;
    }

    /* ============================ PENUGASAN ============================ */

    [Fact]
    public async Task Create_DenganPenugas_LangsungDitugaskanDanAdaRiwayat()
    {
        await using var db = Database();
        db.Users.AddRange(Person(Officer, "Budi"), Person(Verifier, "Sari"));
        await db.SaveChangesAsync();

        var created = Dto<WadWorkOrderDto>(
            await Controller(db, Verifier).Create(Input(due: Today.AddDays(2)), default));

        Assert.Equal(WadWorkOrderStatus.Assigned, created.Status);
        Assert.Equal(Officer, created.AssigneeUserId);
        Assert.Equal("Budi", created.AssigneeName);
        Assert.Equal(Verifier, created.CreatedByUserId);
        Assert.Equal("Sari", created.CreatedByName);
        Assert.False(created.IsOverdue);
        Assert.Contains(WadWorkOrderStatus.InProgress, created.NextStatuses);
        Assert.Equal(
            new[] { WadWorkOrderStatus.Draft, WadWorkOrderStatus.Assigned },
            await db.WadWorkOrderHistories.OrderBy(x => x.Id).Select(x => x.ToStatus).ToListAsync());
    }

    [Fact]
    public async Task Create_TanpaPenugas_TetapDraft()
    {
        await using var db = Database();
        db.Users.Add(Person(Verifier, "Sari"));
        await db.SaveChangesAsync();

        var created = Dto<WadWorkOrderDto>(
            await Controller(db, Verifier).Create(Input(assignee: null), default));

        Assert.Equal(WadWorkOrderStatus.Draft, created.Status);
        Assert.Null(created.AssigneeUserId);
        Assert.Empty(await db.WadWorkOrderHistories
            .Where(x => x.ToStatus == WadWorkOrderStatus.Assigned).ToListAsync());
    }

    [Theory]
    [InlineData("")]
    [InlineData("KELAS")]
    public async Task Create_JenisTidakDikenal_Ditolak(string workType)
    {
        await using var db = Database();
        db.Users.Add(Person(Verifier, "Sari"));
        await db.SaveChangesAsync();

        var result = await Controller(db, Verifier).Create(Input(workType: workType), default);

        Assert.IsType<BadRequestObjectResult>(result);
        Assert.Empty(db.WadWorkOrders.Local);
    }

    [Fact]
    public async Task Create_TanpaHakBuat_Ditolak()
    {
        await using var db = Database();

        Assert.IsType<ForbidResult>(
            await Controller(db, Verifier, create: false).Create(Input(assignee: null), default));
        Assert.Empty(db.WadWorkOrders.Local);
    }

    [Fact]
    public async Task Create_ObjekTidakAda_Ditolak()
    {
        await using var db = Database();
        db.Users.Add(Person(Verifier, "Sari"));
        await db.SaveChangesAsync();

        Assert.IsType<BadRequestObjectResult>(
            await Controller(db, Verifier).Create(Input(objectId: 99, assignee: null), default));
        Assert.Empty(db.WadWorkOrders.Local);
    }

    [Fact]
    public async Task Create_DenganObjekMaster_MenyertakanKodeDanNamaObjek()
    {
        await using var db = Database();
        db.Users.AddRange(Person(Officer, "Budi"), Person(Verifier, "Sari"));
        db.WadObjects.Add(new WadObject
        {
            Id = 7, Module = WadReportModule.Peat, Code = "SG-01", Name = "Patok SG-01",
            ObjectType = "PATOK", Wilayah = "PT RSUP",
        });
        await db.SaveChangesAsync();

        var created = Dto<WadWorkOrderDto>(await Controller(db, Verifier).Create(Input(objectId: 7), default));

        Assert.Equal(7, created.ObjectId);
        Assert.Equal("SG-01", created.ObjectCode);
        Assert.Equal("Patok SG-01", created.ObjectName);
    }

    [Fact]
    public async Task Assign_PetugasTidakDikenal_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Draft, assignee: null),
            Person(Officer, "Budi"), Person(Verifier, "Sari"));

        var result = await Controller(db, Verifier)
            .Assign(id, new WadWorkOrderAssignInput(999, "dipindah", 0), default);

        Assert.IsType<BadRequestObjectResult>(result);
        Assert.Contains("Petugas", Message(result));
        Assert.Null((await db.WadWorkOrders.SingleAsync(x => x.Id == id)).AssigneeUserId);
    }

    [Fact]
    public async Task Assign_OlehPenanggungJawab_MasukDitugaskan()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Draft, assignee: null),
            Person(Officer, "Budi"), Person(Verifier, "Sari"));

        var updated = Dto<WadWorkOrderDto>(
            await Controller(db, Verifier).Assign(id, new WadWorkOrderAssignInput(Officer, "tolong dicek", 0), default));

        Assert.Equal(WadWorkOrderStatus.Assigned, updated.Status);
        Assert.Equal("Budi", updated.AssigneeName);
        var history = await db.WadWorkOrderHistories.OrderBy(x => x.Id).ToListAsync();
        Assert.Single(history);
        Assert.Equal("Sari", history[0].ActorName);
        Assert.Equal("tolong dicek", history[0].Note);
    }

    /* ============================ TRANSISI OLEH PETUGAS ============================ */

    [Fact]
    public async Task Start_OlehBukanPenugas_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Assigned, assignee: Officer), Person(OfficerB, "Joko"));

        Assert.IsType<ForbidResult>(
            await Controller(db, OfficerB).Start(id, new WadWorkOrderNoteInput(null, 0), default));
        Assert.Equal(WadWorkOrderStatus.Assigned, (await db.WadWorkOrders.SingleAsync()).Status);
    }

    [Fact]
    public async Task Start_OlehPenugas_MasukDikerjakanDanMencatatWaktu()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Assigned), Person(Officer, "Budi"));

        var started = Dto<WadWorkOrderDto>(
            await Controller(db, Officer).Start(id, new WadWorkOrderNoteInput("mulai di lapangan", 0), default));

        Assert.Equal(WadWorkOrderStatus.InProgress, started.Status);
        Assert.NotNull(started.StartedAt);
        Assert.Contains(WadWorkOrderStatus.WaitingVerification, started.NextStatuses);
    }

    [Fact]
    public async Task Submit_DariDraft_DitolakSebagaiTransisiIlegal()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Draft));

        var result = await Controller(db, Officer)
            .Submit(id, new WadWorkOrderSubmitInput(Guid.NewGuid(), null, null, null, 0), default);

        Assert.IsType<ConflictObjectResult>(result);
    }

    [Fact]
    public async Task Submit_OlehBukanPenugas_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.InProgress), Person(OfficerB, "Joko"));

        Assert.IsType<ForbidResult>(await Controller(db, OfficerB)
            .Submit(id, new WadWorkOrderSubmitInput(Guid.NewGuid(), null, null, null, 0), default));
    }

    [Fact]
    public async Task Submit_DuaKaliDenganRequestIdSama_HanyaSatuTransisi()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.InProgress), Person(Officer, "Budi"));
        db.WadOverflowLogs.Add(new WadOverflowLog
        {
            Id = 501, KodeAset = "BA-001", Minggu = "2026-W50", TanggalLog = Today, StatusOperasi = "Buka",
        });
        await db.SaveChangesAsync();
        var requestId = Guid.NewGuid();
        var controller = Controller(db, Officer);

        var first = Dto<WadWorkOrderDto>(await controller.Submit(id,
            new WadWorkOrderSubmitInput(requestId, WadWorkOrderResultType.OverflowLog, 501, "terkirim", 0), default));
        var second = Dto<WadWorkOrderDto>(await controller.Submit(id,
            new WadWorkOrderSubmitInput(requestId, WadWorkOrderResultType.OverflowLog, 501, "terkirim", 0), default));

        Assert.Equal(WadWorkOrderStatus.WaitingVerification, first.Status);
        Assert.Equal(first.Status, second.Status);
        Assert.Equal(WadWorkOrderResultType.OverflowLog, second.ResultType);
        Assert.Equal(501, second.ResultId);
        Assert.Single(await db.WadWorkOrderHistories
            .Where(x => x.ToStatus == WadWorkOrderStatus.WaitingVerification).ToListAsync());
    }

    [Fact]
    public async Task Submit_HasilMerujukBarisTidakAda_DitolakTanpaTransisi()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.InProgress), Person(Officer, "Budi"));

        var result = await Controller(db, Officer).Submit(id,
            new WadWorkOrderSubmitInput(Guid.NewGuid(), WadWorkOrderResultType.Syphon, 9001, null, 0), default);

        Assert.IsType<BadRequestObjectResult>(result);
        Assert.Contains("hasil", Message(result), StringComparison.OrdinalIgnoreCase);
        Assert.Equal(WadWorkOrderStatus.InProgress, (await db.WadWorkOrders.SingleAsync()).Status);
        Assert.Empty(await db.WadWorkOrderHistories.ToListAsync());
    }

    [Fact]
    public async Task Submit_HasilSalahTabel_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.InProgress), Person(Officer, "Budi"));
        db.WadFloodedLandObservations.Add(new WadFloodedLandObservation
        {
            Id = 700, Persil = "P-100", Tanggal = Today, Kondisi = "T",
        });
        await db.SaveChangesAsync();

        var result = await Controller(db, Officer).Submit(id,
            new WadWorkOrderSubmitInput(Guid.NewGuid(), WadWorkOrderResultType.Syphon, 700, null, 0), default);

        Assert.IsType<BadRequestObjectResult>(result);
        Assert.Equal(WadWorkOrderStatus.InProgress, (await db.WadWorkOrders.SingleAsync()).Status);
    }

    [Fact]
    public async Task Submit_HasilPaten_MenautkanTabelOperasional()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.InProgress, lat: -2.74m, lng: 104.23m),
            Person(Officer, "Budi"));
        db.WadSiponInspections.Add(new WadSiponInspection
        {
            Id = 812, Persil = "P-100", Tanggal = Today, Kondisi = "B", TmaInletCm = 12m, CreatedBy = "Budi",
        });
        await db.SaveChangesAsync();

        var submitted = Dto<WadWorkOrderDto>(await Controller(db, Officer).Submit(id,
            new WadWorkOrderSubmitInput(Guid.NewGuid(), WadWorkOrderResultType.Syphon, 812, "sifon normal", 0), default));

        Assert.Equal(WadWorkOrderStatus.WaitingVerification, submitted.Status);
        Assert.Equal(WadWorkOrderResultType.Syphon, submitted.ResultType);
        Assert.Equal(812, submitted.ResultId);
    }

    [Fact]
    public async Task Submit_HasilHanyaSebagian_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.InProgress), Person(Officer, "Budi"));

        var result = await Controller(db, Officer).Submit(
            id, new WadWorkOrderSubmitInput(Guid.NewGuid(), WadWorkOrderResultType.Subsidence, null, null, 0), default);

        Assert.IsType<BadRequestObjectResult>(result);
    }

    [Fact]
    public async Task Transisi_VersiBarisKedaluwarsa_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Assigned), Person(Officer, "Budi"));

        var result = await Controller(db, Officer).Start(id, new WadWorkOrderNoteInput(null, 7), default);

        Assert.IsType<ConflictObjectResult>(result);
        Assert.Equal(WadWorkOrderStatus.Assigned, (await db.WadWorkOrders.SingleAsync()).Status);
    }

    /* ============================ VERIFIKASI ============================ */

    [Fact]
    public async Task Verifikasi_DisetujuiOlehVerifier_MenjadiSelesai()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.WaitingVerification,
            resultType: WadWorkOrderResultType.Subsidence, resultId: 501), Person(Officer, "Budi"));

        var done = Dto<WadWorkOrderDto>(await Controller(db, Verifier, approve: true)
            .Verify(id, new WadWorkOrderVerifyInput(WadWorkOrderStatus.Done, "sesuai", 0), default));

        Assert.Equal(WadWorkOrderStatus.Done, done.Status);
        Assert.Empty(done.NextStatuses);
        Assert.Equal(Verifier, (await db.WadWorkOrders.SingleAsync(x => x.Id == id)).VerifiedByUserId);
        Assert.Equal(new[] { WadWorkOrderStatus.Done },
            await db.WadWorkOrderHistories.Select(x => x.ToStatus).ToListAsync());
    }

    [Fact]
    public async Task Verifikasi_DikembalikanTanpaAlasan_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.WaitingVerification), Person(Officer, "Budi"));

        var result = await Controller(db, Verifier, approve: true)
            .Verify(id, new WadWorkOrderVerifyInput(WadWorkOrderStatus.NeedsRevision, "  ", 0), default);

        Assert.IsType<BadRequestObjectResult>(result);
        Assert.Contains("alasan", Message(result), StringComparison.OrdinalIgnoreCase);
    }

    [Fact]
    public async Task Verifikasi_OlehPetugasTanpaHakVerifikasi_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.WaitingVerification), Person(Officer, "Budi"));

        Assert.IsType<ForbidResult>(await Controller(db, Officer, approve: false)
            .Verify(id, new WadWorkOrderVerifyInput(WadWorkOrderStatus.Done, null, 0), default));
    }

    [Fact]
    public async Task Verifikasi_BukanDariMenungguVerifikasi_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Assigned), Person(Officer, "Budi"));

        Assert.IsType<ConflictObjectResult>(await Controller(db, Verifier, approve: true)
            .Verify(id, new WadWorkOrderVerifyInput(WadWorkOrderStatus.Done, null, 0), default));
    }

    [Fact]
    public async Task PekerjaanDikembalikan_PetugasBolehMulaiLagi()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.NeedsRevision, due: Today.AddDays(-1)),
            Person(Officer, "Budi"));

        var started = Dto<WadWorkOrderDto>(
            await Controller(db, Officer).Start(id, new WadWorkOrderNoteInput("perbaiki catatan", 0), default));

        Assert.Equal(WadWorkOrderStatus.InProgress, started.Status);
        Assert.True(started.IsOverdue);
    }

    [Fact]
    public async Task StatusAkhir_TidakBisaDibatalkanLagi()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Done), Person(Officer, "Budi"));

        Assert.IsType<ConflictObjectResult>(await Controller(db, Verifier, approve: true)
            .Cancel(id, new WadWorkOrderCancelInput("salah input", 0), default));
    }

    /* ============================ LINGKUP BACA ============================ */

    [Fact]
    public async Task Detail_TanpaHakBaca_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.InProgress), Person(Officer, "Budi"));

        Assert.IsType<ForbidResult>(await Controller(db, Officer, read: false).Detail(id, default));
    }

    [Fact]
    public async Task Detail_PekerjaanMilikPetugasLain_TanpaHakVerifikasi_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.InProgress, assignee: OfficerB), Person(Officer, "Budi"));

        Assert.IsType<ForbidResult>(
            await Controller(db, Officer, update: false, approve: false).Detail(id, default));
    }

    [Fact]
    public async Task Detail_PetugasYangDitugaskan_MenerimaRiwayatLengkap()
    {
        await using var db = Database();
        var order = Order(1, WadWorkOrderStatus.WaitingVerification, due: Today);
        order.History.Add(new WadWorkOrderHistory
        {
            WorkOrderId = 1, FromStatus = WadWorkOrderStatus.Draft, ToStatus = WadWorkOrderStatus.Assigned,
            ActorUserId = Verifier, ActorName = "Sari", Note = "ditugaskan", CreatedAt = DateTime.UtcNow,
        });
        var id = await Seed(db, order, Person(Officer, "Budi"));

        var detail = Dto<WadWorkOrderDetailDto>(await Controller(db, Officer).Detail(id, default));

        Assert.Equal(WadWorkOrderStatus.WaitingVerification, detail.WorkOrder.Status);
        Assert.True(detail.WorkOrder.IsDueToday);
        Assert.Single(detail.History);
        Assert.Equal("ditugaskan", detail.History[0].Note);
    }

    [Fact]
    public async Task Detail_IdTidakAda_Mengembalikan404()
    {
        await using var db = Database();

        Assert.IsType<NotFoundResult>(await Controller(db, Verifier, approve: true).Detail(404, default));
    }

    [Fact]
    public async Task List_PetugasUmum_HanyaMelihatPekerjaannya()
    {
        await using var db = Database();
        db.Users.AddRange(Person(Officer, "Budi"), Person(OfficerB, "Joko"));
        db.WadWorkOrders.AddRange(
            Order(1, WadWorkOrderStatus.InProgress, assignee: Officer),
            Order(2, WadWorkOrderStatus.InProgress, assignee: OfficerB));
        await db.SaveChangesAsync();

        var list = Dto<WadWorkOrderListDto>(
            await Controller(db, Officer, update: false).List(null, default));

        Assert.Equal(1, list.Total);
        Assert.Equal(1, list.Items.Single().Id);
    }

    [Fact]
    public async Task List_PimpinanMelihatSemuaDanBisaMenyaringStatus()
    {
        await using var db = Database();
        db.Users.AddRange(Person(Officer, "Budi"), Person(OfficerB, "Joko"));
        db.WadWorkOrders.AddRange(
            Order(1, WadWorkOrderStatus.InProgress, assignee: Officer),
            Order(2, WadWorkOrderStatus.WaitingVerification, assignee: OfficerB),
            Order(3, WadWorkOrderStatus.Done, assignee: OfficerB));
        await db.SaveChangesAsync();

        var semua = Dto<WadWorkOrderListDto>(await Controller(db, Verifier, approve: true).List(null, default));
        var antrean = Dto<WadWorkOrderListDto>(await Controller(db, Verifier, approve: true).List(
            new WadWorkOrderQuery(Status: WadWorkOrderStatus.WaitingVerification), default));
        var selesai = Dto<WadWorkOrderListDto>(await Controller(db, Verifier, approve: true).List(
            new WadWorkOrderQuery(Page: 1, PageSize: 1, Status: WadWorkOrderStatus.Done), default));

        Assert.Equal(3, semua.Total);
        Assert.Equal(1, antrean.Total);
        Assert.Equal(1, selesai.Total);
        Assert.Single(selesai.Items);
        Assert.Equal(1, selesai.PageSize);
    }

    [Fact]
    public async Task List_PencarianMencakupJudulDanWilayah()
    {
        await using var db = Database();
        db.Users.Add(Person(Officer, "Budi"));
        db.WadWorkOrders.AddRange(
            Order(1, WadWorkOrderStatus.Assigned, title: "Pembersihan kanal primer"),
            Order(2, WadWorkOrderStatus.Assigned, title: "Pemeriksaan pintu air", wilayah: "PT KTTA"));
        await db.SaveChangesAsync();

        var hasil = Dto<WadWorkOrderListDto>(
            await Controller(db, Officer).List(new WadWorkOrderQuery(Search: "kanal"), default));

        Assert.Equal(1, hasil.Total);
        Assert.Equal(1, hasil.Items.Single().Id);
    }

    /* ============================ DASHBOARD & KOORDINAT ============================ */

    [Fact]
    public async Task Dashboard_HitungJatuhTempoHariIniDanTerlambat()
    {
        await using var db = Database();
        db.Users.Add(Person(Officer, "Budi"));
        db.WadWorkOrders.AddRange(
            Order(1, WadWorkOrderStatus.Assigned, due: Today),
            Order(2, WadWorkOrderStatus.InProgress, due: Today.AddDays(-3)),
            Order(3, WadWorkOrderStatus.WaitingVerification, due: Today.AddDays(5)),
            Order(4, WadWorkOrderStatus.NeedsRevision, due: null),
            Order(5, WadWorkOrderStatus.Done, due: Today.AddDays(-10)),
            Order(6, WadWorkOrderStatus.Cancelled, due: null));
        await db.SaveChangesAsync();

        var dash = Dto<WadWorkOrderDashboardDto>(await Controller(db, Verifier, approve: true).Dashboard(default));

        Assert.Equal(4, dash.Open);
        Assert.Equal(1, dash.DueToday);
        Assert.Equal(1, dash.Overdue);
        Assert.Equal(1, dash.WaitingVerification);
        Assert.Equal(1, dash.NeedsRevision);
        Assert.Equal(0, dash.Mine);
        Assert.Equal(4, dash.Items.Count);
        Assert.All(dash.Items, i => Assert.NotEqual(WadWorkOrderStatus.Done, i.Status));
    }

    [Fact]
    public async Task Dashboard_KoordinatTidakMenghalangiPekerjaanLain()
    {
        await using var db = Database();
        db.Users.Add(Person(Officer, "Budi"));
        db.WadWorkOrders.AddRange(
            Order(1, WadWorkOrderStatus.Assigned, lat: -0.36m, lng: 103.48m),
            Order(2, WadWorkOrderStatus.Assigned, lat: null, lng: null),
            Order(3, WadWorkOrderStatus.Assigned, lat: 1.2m, lng: null),
            Order(4, WadWorkOrderStatus.Assigned, lat: 2.5m, lng: 101.5m));
        await db.SaveChangesAsync();

        var dash = Dto<WadWorkOrderDashboardDto>(await Controller(db, Officer).Dashboard(default));

        Assert.Equal(4, dash.Open);
        Assert.Equal(4, dash.Items.Count);
        Assert.Equal(2, dash.Points.Count);
        Assert.Equal(new[] { 1L, 4L }, dash.Points.Select(p => p.Id).OrderBy(x => x).ToArray());
    }

    [Fact]
    public async Task PekerjaanTanpaKoordinat_TetapDikembalikanLengkap()
    {
        await using var db = Database();
        db.Users.Add(Person(Officer, "Budi"));
        await db.SaveChangesAsync();

        var created = Dto<WadWorkOrderDto>(
            await Controller(db, Officer).Create(Input(lat: null, lng: null, assignee: Officer), default));

        Assert.Null(created.Latitude);
        Assert.Null(created.Longitude);
        Assert.Equal(WadWorkOrderStatus.Assigned, created.Status);

        var detail = Dto<WadWorkOrderDetailDto>(await Controller(db, Officer).Detail(created.Id, default));
        Assert.Null(detail.WorkOrder.Longitude);
    }

    /* ============================ PERUBAHAN RENCANA ============================ */

    [Fact]
    public async Task Update_PadaStatusTerkunci_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.WaitingVerification), Person(OfficerB, "Joko"));

        Assert.IsType<ConflictObjectResult>(
            await Controller(db, Verifier, approve: true).Update(id, Input(assignee: OfficerB), default));
    }

    [Fact]
    public async Task Update_JudulKosong_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Assigned), Person(Officer, "Budi"));

        var result = await Controller(db, Verifier).Update(id, Input() with { Title = "   " }, default);

        Assert.IsType<BadRequestObjectResult>(result);
    }

    [Fact]
    public async Task Update_RencanaTersimpanDanNaikVersi()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Assigned), Person(OfficerB, "Joko"));

        var updated = Dto<WadWorkOrderDto>(await Controller(db, Verifier).Update(
            id, Input(assignee: OfficerB, due: Today.AddDays(1), rowVersion: 0) with { Title = "Verifikasi patok SG-04" },
            default));

        Assert.Equal("Verifikasi patok SG-04", updated.Title);
        Assert.Equal(OfficerB, updated.AssigneeUserId);
        Assert.Equal("Joko", updated.AssigneeName);
        Assert.Equal(Today.AddDays(1), updated.DueDate);
        Assert.True(updated.RowVersion > 0);
    }

    [Fact]
    public async Task Update_TanpaVersiBaris_Ditolak()
    {
        await using var db = Database();
        var id = await Seed(db, Order(1, WadWorkOrderStatus.Assigned), Person(Officer, "Budi"));

        Assert.IsType<BadRequestObjectResult>(await Controller(db, Verifier)
            .Update(id, Input() with { Title = "Tanpa versi" }, default));
    }

    private sealed class TestPermissions(
        bool read = true, bool create = true, bool update = true, bool approve = false, bool admin = false)
        : IPermissionService
    {
        public Task<bool> IsSuperAdminAsync(ClaimsPrincipal principal) => Task.FromResult(admin);

        public Task<bool> HasPermissionAsync(ClaimsPrincipal principal, string menuCode, MenuPermission permission) =>
            Task.FromResult(permission switch
            {
                MenuPermission.View or MenuPermission.Read => read,
                MenuPermission.Create => create,
                MenuPermission.Update => update,
                MenuPermission.Approve => approve,
                _ => false,
            });

        public Task<CurrentMenuPermissionDto?> GetPermissionsAsync(ClaimsPrincipal principal, string menuCode) =>
            Task.FromResult<CurrentMenuPermissionDto?>(null);
    }
}
