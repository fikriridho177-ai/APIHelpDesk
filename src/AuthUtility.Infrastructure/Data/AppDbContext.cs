using AuthUtility.Domain.Entities;
using Microsoft.EntityFrameworkCore;

namespace AuthUtility.Infrastructure.Data;

public class AppDbContext : DbContext
{
    public AppDbContext(
        DbContextOptions<AppDbContext> options
    ) : base(options)
    {
    }

    public DbSet<UtlUser> Users =>
        Set<UtlUser>();

    public DbSet<RequesterUserProfile> RequesterUserProfiles => Set<RequesterUserProfile>();

    public DbSet<UtlGroup> Groups =>
        Set<UtlGroup>();

    public DbSet<UtlMenu> Menus =>
        Set<UtlMenu>();

    public DbSet<UtlGroupMenu> GroupMenus =>
        Set<UtlGroupMenu>();

    public DbSet<UtlPasswordHistory> PasswordHistories =>
        Set<UtlPasswordHistory>();

    public DbSet<MstItemSubCategory> ItemSubCategories =>
        Set<MstItemSubCategory>();

    public DbSet<UtlGroupCompany> GroupCompanies =>
        Set<UtlGroupCompany>();

    public DbSet<UtlGroupDepartment> GroupDepartments =>
        Set<UtlGroupDepartment>();

    public DbSet<UtlGroupItemSubCategory> GroupItemSubCategories =>
        Set<UtlGroupItemSubCategory>();

    public DbSet<ChatGroup> ChatGroups =>
        Set<ChatGroup>();

    public DbSet<ChatRole> ChatRoles =>
        Set<ChatRole>();

    public DbSet<ChatMember> ChatMembers =>
        Set<ChatMember>();

    public DbSet<ChatMessage> ChatMessages =>
        Set<ChatMessage>();

    public DbSet<LynRequest> LynRequests =>
        Set<LynRequest>();

    public DbSet<LynRequestLog> LynRequestLogs =>
        Set<LynRequestLog>();

    public DbSet<LynJenisPermintaan> LynJenisPermintaan =>
        Set<LynJenisPermintaan>();

    public DbSet<SnsKebun> SnsKebuns => Set<SnsKebun>();
    public DbSet<SnsAfdeling> SnsAfdelings => Set<SnsAfdeling>();
    public DbSet<SnsBlok> SnsBloks => Set<SnsBlok>();
    public DbSet<SnsJenis> SnsJenis => Set<SnsJenis>();
    public DbSet<SnsHptRule> SnsHptRules => Set<SnsHptRule>();
    public DbSet<SnsParameter> SnsParameters => Set<SnsParameter>();
    public DbSet<SnsHeader> SnsHeaders => Set<SnsHeader>();
    public DbSet<SnsDetail> SnsDetails => Set<SnsDetail>();
    public DbSet<SnsHptDetail> SnsHptDetails => Set<SnsHptDetail>();
    public DbSet<SnsFoto> SnsFotos => Set<SnsFoto>();
    public DbSet<SnsLog> SnsLogs => Set<SnsLog>();

    public DbSet<IotDeviceAgent> IotDeviceAgents => Set<IotDeviceAgent>();
    public DbSet<IotDeviceCredential> IotDeviceCredentials => Set<IotDeviceCredential>();
    public DbSet<IotDeviceReport> IotDeviceReports => Set<IotDeviceReport>();
    public DbSet<IotSensorType> IotSensorTypes => Set<IotSensorType>();
    public DbSet<IotDeviceSensor> IotDeviceSensors => Set<IotDeviceSensor>();
    public DbSet<IotDeviceConfiguration> IotDeviceConfigurations => Set<IotDeviceConfiguration>();
    public DbSet<IotFirmwarePackage> IotFirmwarePackages => Set<IotFirmwarePackage>();
    public DbSet<IotOtaJob> IotOtaJobs => Set<IotOtaJob>();
    public DbSet<IotOtaEvent> IotOtaEvents => Set<IotOtaEvent>();
    public DbSet<IotActivityEvent> IotActivityEvents => Set<IotActivityEvent>();
    public DbSet<IotDeviceAssignment> IotDeviceAssignments => Set<IotDeviceAssignment>();
    public DbSet<IotProvisioningClaim> IotProvisioningClaims => Set<IotProvisioningClaim>();

    // QC module (PostgreSQL HelpDesk — transaksi QC). Lihat 2026-11-11-qc-core-schema.sql
    public DbSet<QcForm> QcForms => Set<QcForm>();
    public DbSet<QcInspection> QcInspections => Set<QcInspection>();
    public DbSet<QcApproval> QcApprovals => Set<QcApproval>();
    public DbSet<QcFinding> QcFindings => Set<QcFinding>();
    public DbSet<QcHistory> QcHistories => Set<QcHistory>();
    public DbSet<QcFormApprovalStep> QcFormApprovalSteps => Set<QcFormApprovalStep>();
    public DbSet<QcPersil> QcPersils => Set<QcPersil>();

    // Master persil hasil sync satu arah SQL Server (read-only source). Lihat 2026-11-26-persil-master-sync.sql
    public DbSet<PersilMaster> PersilMasters => Set<PersilMaster>();

    // Staging edit layer WebGIS + approval (Tahap 2). Lihat 2026-11-26-gis-edit-staging.sql
    public DbSet<GisLayerEdit> GisLayerEdits => Set<GisLayerEdit>();
    public DbSet<WorkflowNoticeRead> WorkflowNoticeReads => Set<WorkflowNoticeRead>();

    // Master geometri persil dari import GeoJSON. Lihat 2026-12-08-persil-geom-master-no-postgis.sql
    public DbSet<MstPersilGeom> MstPersilGeoms => Set<MstPersilGeom>();
    public DbSet<QcPemborong> QcPemborong => Set<QcPemborong>();
    public DbSet<QcMandor> QcMandors => Set<QcMandor>();
    public DbSet<QcJenisPupuk> QcJenisPupuk => Set<QcJenisPupuk>();
    public DbSet<QcGrade> QcGrades => Set<QcGrade>();
    public DbSet<QcStandard> QcStandards => Set<QcStandard>();
    public DbSet<QcNumberSeq> QcNumberSeqs => Set<QcNumberSeq>();
    public DbSet<QcInspSampelPanenNenas> QcPanenNenasSamples => Set<QcInspSampelPanenNenas>();

    // Laporan lapangan WAD (PostgreSQL HelpDesk). Lihat 2026-11-16-wad-reporting.sql
    public DbSet<WadObject> WadObjects => Set<WadObject>();
    public DbSet<WadReport> WadReports => Set<WadReport>();
    public DbSet<WadReportPhoto> WadReportPhotos => Set<WadReportPhoto>();

    // Data operasional riil WAD (impor paket Helpdesk ASD).
    public DbSet<WadBuilding> WadBuildings => Set<WadBuilding>();
    public DbSet<WadOverflowLog> WadOverflowLogs => Set<WadOverflowLog>();
    public DbSet<WadOverflowLogPhoto> WadOverflowLogPhotos => Set<WadOverflowLogPhoto>();
    public DbSet<WadSubsidenObservation> WadSubsidenObservations => Set<WadSubsidenObservation>();
    public DbSet<WadSubsidenPhoto> WadSubsidenPhotos => Set<WadSubsidenPhoto>();
    public DbSet<WadSubsidenStake> WadSubsidenStakes => Set<WadSubsidenStake>();
    public DbSet<WadSiponInspection> WadSiponInspections => Set<WadSiponInspection>();
    public DbSet<WadFloodedLandObservation> WadFloodedLandObservations => Set<WadFloodedLandObservation>();
    public DbSet<WadWorkOrder> WadWorkOrders => Set<WadWorkOrder>();
    public DbSet<WadWorkOrderHistory> WadWorkOrderHistories => Set<WadWorkOrderHistory>();


    protected override void OnModelCreating(
        ModelBuilder modelBuilder
    )
    {
        base.OnModelCreating(modelBuilder);
        modelBuilder.Entity<WorkflowNoticeRead>(entity =>
        {
            entity.ToTable("TrnWorkflowNoticeRead");
            entity.HasKey(x => new { x.UserId, x.Stream, x.EventId });
        });


        /* =====================================================
           TABLE MAPPING
        ===================================================== */

        modelBuilder.Entity<UtlUser>()
            .ToTable("UtlUser");

        modelBuilder.Entity<RequesterUserProfile>(entity =>
        {
            entity.ToView("vwUtlUser");
            entity.HasKey(profile => profile.Id);
            entity.Property(profile => profile.CompanyId).HasColumnName("CompanyID");
            entity.Property(profile => profile.DeptId).HasColumnName("DeptID");
            entity.Property(profile => profile.Department).HasColumnName("Departemen");
        });

        modelBuilder.Entity<UtlUser>()
            .Property(x => x.Nik)
            .HasColumnName("NIK");

        modelBuilder.Entity<UtlUser>()
            .Property(x => x.RegNo)
            .HasColumnName("RegNo");

        modelBuilder.Entity<UtlUser>()
            .Property(x => x.DeptId)
            .HasColumnName("DeptID");

        modelBuilder.Entity<UtlUser>()
            .Property(x => x.CompanyId)
            .HasColumnName("CompanyID");

        modelBuilder.Entity<UtlUser>()
            .Property(x => x.JabatanName)
            .HasMaxLength(150);

        modelBuilder.Entity<UtlUser>()
            .Property(x => x.Bagian)
            .HasMaxLength(150);

        modelBuilder.Entity<UtlUser>()
            .Property(x => x.Departemen)
            .HasMaxLength(150);

        modelBuilder.Entity<UtlGroup>()
            .ToTable("UtlGroup");

        modelBuilder.Entity<UtlMenu>()
            .ToTable("UtlMenu");

        modelBuilder.Entity<UtlGroupMenu>()
            .ToTable("UtlGroupMenu");

        modelBuilder.Entity<UtlPasswordHistory>()
            .ToTable("UtlPasswordHistory");

        modelBuilder.Entity<MstItemSubCategory>()
            .ToTable("MstItemSubCategory");

        modelBuilder.Entity<UtlGroupCompany>()
            .ToTable("UtlGroupCompany");

        modelBuilder.Entity<UtlGroupDepartment>()
            .ToTable("UtlGroupDepartment");

        modelBuilder.Entity<UtlGroupItemSubCategory>()
            .ToTable("UtlGroupItemSubCategory");


        /* =====================================================
           USER -> GROUP
        ===================================================== */

        modelBuilder.Entity<UtlGroup>()
            .HasMany(x => x.Users)
            .WithOne(x => x.Group)
            .HasForeignKey(x => x.GroupId)
            .OnDelete(DeleteBehavior.Restrict);


        /* =====================================================
           MENU PARENT / CHILD
        ===================================================== */

        modelBuilder.Entity<UtlMenu>()
            .HasOne(x => x.Parent)
            .WithMany(x => x.Children)
            .HasForeignKey(x => x.ParentId)
            .OnDelete(DeleteBehavior.SetNull);


        /* =====================================================
           GROUP MENU
        ===================================================== */

        modelBuilder.Entity<UtlGroupMenu>()
            .HasIndex(x => new
            {
                x.GroupId,
                x.MenuId
            })
            .IsUnique();

        modelBuilder.Entity<UtlGroupMenu>()
            .HasOne(x => x.Group)
            .WithMany(x => x.GroupMenus)
            .HasForeignKey(x => x.GroupId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<UtlGroupMenu>()
            .HasOne(x => x.Menu)
            .WithMany(x => x.GroupMenus)
            .HasForeignKey(x => x.MenuId)
            .OnDelete(DeleteBehavior.Cascade);


        /* =====================================================
           PASSWORD HISTORY
        ===================================================== */

        modelBuilder.Entity<UtlPasswordHistory>()
            .HasOne(x => x.User)
            .WithMany()
            .HasForeignKey(x => x.UserId)
            .OnDelete(DeleteBehavior.Cascade);


        /* =====================================================
           GROUP COMPANY
           DATABASE PRIMARY KEY:
           GroupId + CompanyId
        ===================================================== */

        modelBuilder.Entity<UtlGroupCompany>()
            .HasKey(x => new
            {
                x.GroupId,
                x.CompanyId
            });

        modelBuilder.Entity<UtlGroupCompany>()
            .HasOne(x => x.Group)
            .WithMany(x => x.GroupCompanies)
            .HasForeignKey(x => x.GroupId)
            .OnDelete(DeleteBehavior.Cascade);

        /* =====================================================
           GROUP DEPARTMENT
           DATABASE PRIMARY KEY:
           GroupId + DepartmentId
        ===================================================== */

        modelBuilder.Entity<UtlGroupDepartment>()
            .HasKey(x => new
            {
                x.GroupId,
                x.DepartmentId
            });

        modelBuilder.Entity<UtlGroupDepartment>()
            .HasOne(x => x.Group)
            .WithMany(x => x.GroupDepartments)
            .HasForeignKey(x => x.GroupId)
            .OnDelete(DeleteBehavior.Cascade);

        /* =====================================================
           GROUP ITEM SUB CATEGORY

           Yang ini database Anda masih punya Id,
           jadi tidak diubah menjadi composite key.
        ===================================================== */

        modelBuilder.Entity<UtlGroupItemSubCategory>()
            .HasIndex(x => new
            {
                x.GroupId,
                x.ItemSubCategoryId
            })
            .IsUnique();

        modelBuilder.Entity<UtlGroupItemSubCategory>()
            .HasOne(x => x.Group)
            .WithMany(x => x.GroupItemSubCategories)
            .HasForeignKey(x => x.GroupId)
            .OnDelete(DeleteBehavior.Cascade);

        modelBuilder.Entity<UtlGroupItemSubCategory>()
            .HasOne(x => x.ItemSubCategory)
            .WithMany(x => x.GroupItemSubCategories)
            .HasForeignKey(x => x.ItemSubCategoryId)
            .OnDelete(DeleteBehavior.Cascade);


        /* =====================================================
           LIVE CHAT
           Lihat POSTGRES_LIVE_CHAT_MIGRATION.sql
        ===================================================== */

        modelBuilder.Entity<ChatGroup>(entity =>
        {
            entity.ToTable("UtlChatGroup");

            entity.HasMany(x => x.Roles)
                .WithOne()
                .HasForeignKey(x => x.GroupId)
                .OnDelete(DeleteBehavior.Cascade);

            entity.HasMany(x => x.Members)
                .WithOne()
                .HasForeignKey(x => x.GroupId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<ChatRole>(entity =>
        {
            entity.ToTable("UtlChatRole");
            entity.Property(x => x.Permissions).HasConversion<long>();
        });

        modelBuilder.Entity<ChatMember>(entity =>
        {
            entity.ToTable("UtlChatMember");
            entity.HasKey(x => new { x.GroupId, x.UserId });

            entity.HasOne(x => x.User)
                .WithMany()
                .HasForeignKey(x => x.UserId);

            entity.HasOne(x => x.Role)
                .WithMany()
                .HasForeignKey(x => x.RoleId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<ChatMessage>(entity =>
        {
            entity.ToTable("TrnChatMessage");

            entity.HasOne(x => x.Sender)
                .WithMany()
                .HasForeignKey(x => x.SenderUserId);
        });


        /* =====================================================
           LAYANAN (pengajuan)
           Lihat POSTGRES_LAYANAN_MIGRATION.sql
        ===================================================== */

        modelBuilder.Entity<LynRequest>(entity =>
        {
            entity.ToTable("TrnLynRequest");

            entity.HasOne(x => x.Menu)
                .WithMany()
                .HasForeignKey(x => x.MenuId);

            entity.HasOne(x => x.Requester)
                .WithMany()
                .HasForeignKey(x => x.RequesterUserId);

            entity.HasOne(x => x.Jenis)
                .WithMany()
                .HasForeignKey(x => x.JenisId);

            entity.HasMany(x => x.Logs)
                .WithOne()
                .HasForeignKey(x => x.RequestId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<LynJenisPermintaan>(entity =>
        {
            entity.ToTable("MstLynJenisPermintaan");

            entity.HasOne(x => x.DivisionMenu)
                .WithMany()
                .HasForeignKey(x => x.DivisionMenuId);
        });

        modelBuilder.Entity<LynRequestLog>(entity =>
        {
            entity.ToTable("TrnLynRequestLog");

            entity.HasOne(x => x.User)
                .WithMany()
                .HasForeignKey(x => x.UserId);
        });


        /* =====================================================
           SENSUS
           Lihat POSTGRES_SENSUS_MIGRATION.sql
        ===================================================== */

        modelBuilder.Entity<SnsKebun>().ToTable("MstSnsKebun");

        modelBuilder.Entity<SnsAfdeling>(entity =>
        {
            entity.ToTable("MstSnsAfdeling");
            entity.HasOne(x => x.Kebun).WithMany().HasForeignKey(x => x.KebunId);
        });

        modelBuilder.Entity<SnsBlok>(entity =>
        {
            entity.ToTable("MstSnsBlok");
            entity.HasOne(x => x.Afdeling).WithMany().HasForeignKey(x => x.AfdelingId);
        });

        modelBuilder.Entity<SnsJenis>(entity =>
        {
            entity.ToTable("MstHpt");
            entity.HasMany(x => x.Rules).WithOne().HasForeignKey(x => x.JenisId).OnDelete(DeleteBehavior.Cascade);
            entity.HasMany(x => x.Parameters)
                .WithOne()
                .HasForeignKey(x => x.JenisId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<SnsParameter>().ToTable("MstHptParameter");

        modelBuilder.Entity<SnsHptRule>(entity =>
        {
            entity.ToTable("MstHptRule");
            entity.HasIndex(x => new { x.JenisId, x.Active });
            entity.HasIndex(x => x.SeedKey).IsUnique();
            entity.Property(x => x.ThresholdValue).HasPrecision(19, 6);
        });

        modelBuilder.Entity<SnsHeader>(entity =>
        {
            entity.ToTable("TrnSnsHeader");
            entity.Property(x => x.PersilSumber).HasMaxLength(20);
            entity.Property(x => x.LuasHa).HasPrecision(18, 4);
            entity.HasOne(x => x.Jenis).WithMany().HasForeignKey(x => x.JenisId);
            entity.HasOne(x => x.Blok).WithMany().HasForeignKey(x => x.BlokId);
            entity.HasOne(x => x.Petugas).WithMany().HasForeignKey(x => x.PetugasUserId);
            entity.HasOne(x => x.ApprovedBy).WithMany().HasForeignKey(x => x.ApprovedByUserId);

            entity.HasMany(x => x.Details)
                .WithOne()
                .HasForeignKey(x => x.HeaderId)
                .OnDelete(DeleteBehavior.Cascade);

            entity.HasMany(x => x.HptDetails).WithOne().HasForeignKey(x => x.HeaderId)
                .OnDelete(DeleteBehavior.Cascade);

            entity.HasMany(x => x.Fotos)
                .WithOne()
                .HasForeignKey(x => x.HeaderId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<SnsHptDetail>(entity =>
        {
            entity.ToTable("TrnSnsHptDetail");
            entity.HasIndex(x => new { x.HeaderId, x.HptId }).IsUnique();
            entity.HasOne(x => x.Hpt).WithMany().HasForeignKey(x => x.HptId).OnDelete(DeleteBehavior.Restrict);
            entity.Property(x => x.Persentase).HasPrecision(9, 4);
        });

        modelBuilder.Entity<SnsDetail>(entity =>
        {
            entity.ToTable("TrnSnsDetail");
            entity.HasOne(x => x.Parameter).WithMany().HasForeignKey(x => x.ParameterId);
        });

        modelBuilder.Entity<SnsFoto>().ToTable("TrnSnsFoto");

        modelBuilder.Entity<SnsLog>(entity =>
        {
            entity.ToTable("TrnSnsLog");
            entity.HasOne(x => x.User).WithMany().HasForeignKey(x => x.UserId);
        });

        modelBuilder.Entity<IotDeviceAgent>(entity =>
        {
            entity.ToTable("MstIotDeviceAgent");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.DeviceId).IsUnique();
            entity.Property(x => x.DeviceId).HasMaxLength(128).IsRequired();
            entity.Property(x => x.Name).HasMaxLength(200).IsRequired();
            entity.Property(x => x.DeviceType).HasMaxLength(64).IsRequired();
            entity.Property(x => x.Platform).HasMaxLength(64).IsRequired();
            entity.Property(x => x.BoardType).HasMaxLength(128).IsRequired();
            entity.Property(x => x.BoardRevision).HasMaxLength(128).IsRequired();
            entity.Property(x => x.Location).HasMaxLength(200).IsRequired();
            entity.Property(x => x.Status).HasConversion<string>().HasMaxLength(32);
            entity.Property(x => x.CapabilitiesJson).HasColumnType("jsonb");
            entity.Property(x => x.LoggerId).HasColumnName("LoggerID");
            entity.Property(x => x.ChipId).HasMaxLength(64);
            entity.Property(x => x.MacAddress).HasMaxLength(64);
            entity.Property(x => x.OwnerType).HasMaxLength(64);
            entity.Property(x => x.OwnerId).HasMaxLength(128);
            entity.Property(x => x.OwnerLabel).HasMaxLength(200);
        });

        modelBuilder.Entity<IotDeviceAssignment>(entity =>
        {
            entity.ToTable("TrnIotDeviceAssignment");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.DeviceAgentId, x.StartedAt });
            entity.Property(x => x.OwnerType).HasMaxLength(64).IsRequired();
            entity.Property(x => x.OwnerId).HasMaxLength(128);
            entity.Property(x => x.OwnerLabel).HasMaxLength(200).IsRequired();
            entity.Property(x => x.Notes).HasMaxLength(500);
            entity.Property(x => x.CreatedBy).HasMaxLength(128);
            entity.HasOne(x => x.DeviceAgent)
                .WithMany(x => x.Assignments)
                .HasForeignKey(x => x.DeviceAgentId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<IotProvisioningClaim>(entity =>
        {
            entity.ToTable("TrnIotProvisioningClaim");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.CodePrefix).IsUnique();
            entity.HasIndex(x => new { x.DeviceAgentId, x.ExpiresAt });
            entity.Property(x => x.CodePrefix).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Salt).HasColumnType("bytea").IsRequired();
            entity.Property(x => x.CodeHash).HasColumnType("bytea").IsRequired();
            entity.Property(x => x.CreatedBy).HasMaxLength(128);
            entity.HasOne(x => x.DeviceAgent)
                .WithMany(x => x.ProvisioningClaims)
                .HasForeignKey(x => x.DeviceAgentId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<IotDeviceCredential>(entity =>
        {
            entity.ToTable("UtlIotDeviceCredential");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.KeyPrefix).IsUnique();
            entity.Property(x => x.KeyPrefix).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Salt).HasColumnType("bytea").IsRequired();
            entity.Property(x => x.KeyHash).HasColumnType("bytea").IsRequired();
            entity.HasOne(x => x.DeviceAgent)
                .WithMany(x => x.Credentials)
                .HasForeignKey(x => x.DeviceAgentId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<IotDeviceReport>(entity =>
        {
            entity.ToTable("TrnIotDeviceReport");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.DeviceAgentId, x.DeviceTimestamp });
            entity.HasIndex(x => new { x.DeviceAgentId, x.DeviceTimestamp, x.PayloadHash }).IsUnique();
            entity.Property(x => x.Kind).HasMaxLength(32).IsRequired();
            entity.Property(x => x.FirmwareVersion).HasMaxLength(128).IsRequired();
            entity.Property(x => x.PayloadJson).HasColumnType("jsonb").IsRequired();
            entity.Property(x => x.PayloadHash).HasMaxLength(128).IsRequired();
            entity.HasOne(x => x.DeviceAgent)
                .WithMany(x => x.Reports)
                .HasForeignKey(x => x.DeviceAgentId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<IotSensorType>(entity =>
        {
            entity.ToTable("MstIotSensorType");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.Code).IsUnique();
            entity.Property(x => x.Code).HasMaxLength(64).IsRequired();
            entity.Property(x => x.Name).HasMaxLength(128).IsRequired();
            entity.Property(x => x.Model).HasMaxLength(128);
            entity.Property(x => x.Protocol).HasMaxLength(64).IsRequired();
            entity.Property(x => x.Unit).HasMaxLength(64).IsRequired();
            entity.Property(x => x.ParametersJson).HasColumnType("jsonb").IsRequired();
            entity.Property(x => x.PinRequirementsJson).HasColumnType("jsonb").IsRequired();
            entity.Property(x => x.DriverKey).HasMaxLength(128).IsRequired();
        });

        modelBuilder.Entity<IotDeviceSensor>(entity =>
        {
            entity.ToTable("MstIotDeviceSensor");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.DeviceAgentId, x.Label }).IsUnique();
            entity.Property(x => x.Label).HasMaxLength(128).IsRequired();
            entity.Property(x => x.Protocol).HasMaxLength(64).IsRequired();
            entity.Property(x => x.Unit).HasMaxLength(64).IsRequired();
            entity.Property(x => x.PinMappingsJson).HasColumnType("jsonb").IsRequired();
            entity.Property(x => x.CalibrationJson).HasColumnType("jsonb");
            entity.HasOne(x => x.DeviceAgent)
                .WithMany(x => x.Sensors)
                .HasForeignKey(x => x.DeviceAgentId)
                .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(x => x.SensorType)
                .WithMany(x => x.DeviceSensors)
                .HasForeignKey(x => x.SensorTypeId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<IotDeviceConfiguration>(entity =>
        {
            entity.ToTable("UtlIotDeviceConfiguration");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.DeviceAgentId).IsUnique();
            entity.Property(x => x.DesiredJson).HasColumnType("jsonb").IsRequired();
            entity.Property(x => x.DesiredStatus).HasConversion<string>().HasMaxLength(32);
            entity.Property(x => x.ReportedJson).HasColumnType("jsonb");
            entity.Property(x => x.ReportedStatus).HasConversion<string>().HasMaxLength(32);
            entity.HasOne(x => x.DeviceAgent)
                .WithOne(x => x.Configuration)
                .HasForeignKey<IotDeviceConfiguration>(x => x.DeviceAgentId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<IotFirmwarePackage>(entity =>
        {
            entity.ToTable("MstIotFirmwarePackage");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.TargetMcu, x.Version }).IsUnique();
            entity.Property(x => x.PackageName).HasMaxLength(200).IsRequired();
            entity.Property(x => x.Version).HasMaxLength(128).IsRequired();
            entity.Property(x => x.TargetMcu).HasMaxLength(64).IsRequired();
            entity.Property(x => x.CompatibleBoardProfilesJson).HasColumnType("jsonb").IsRequired();
            entity.Property(x => x.CompatibleHardwareRevisionsJson).HasColumnType("jsonb").IsRequired();
            entity.Property(x => x.FileName).HasMaxLength(255).IsRequired();
            entity.Property(x => x.StoragePath).HasMaxLength(500).IsRequired();
            entity.Property(x => x.Sha256).HasMaxLength(128).IsRequired();
            entity.Property(x => x.SignatureStatus).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Status).HasMaxLength(32).IsRequired().HasDefaultValue("Active");
        });

        modelBuilder.Entity<IotOtaJob>(entity =>
        {
            entity.ToTable("TrnIotOtaJob");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.DeviceAgentId, x.Status });
            entity.HasIndex(x => x.JobNumber).IsUnique();
            entity.Property(x => x.JobNumber).ValueGeneratedOnAdd();
            entity.Property(x => x.Status).HasConversion<string>().HasMaxLength(32);
            entity.Property(x => x.FailureReason).HasMaxLength(2000);
            entity.Property(x => x.CurrentFirmwareVersion).HasMaxLength(128);
            entity.Property(x => x.ReportedFirmwareVersion).HasMaxLength(128);
            entity.HasOne(x => x.DeviceAgent)
                .WithMany(x => x.OtaJobs)
                .HasForeignKey(x => x.DeviceAgentId)
                .OnDelete(DeleteBehavior.Cascade);
            entity.HasOne(x => x.FirmwarePackage)
                .WithMany(x => x.OtaJobs)
                .HasForeignKey(x => x.FirmwarePackageId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        modelBuilder.Entity<IotOtaEvent>(entity =>
        {
            entity.ToTable("TrnIotOtaEvent");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.OtaJobId, x.Sequence }).IsUnique();
            entity.Property(x => x.EventType).HasConversion<string>().HasMaxLength(32);
            entity.Property(x => x.Message).HasMaxLength(2000);
            entity.Property(x => x.ReportedFirmwareVersion).HasMaxLength(128);
            entity.HasOne(x => x.OtaJob)
                .WithMany(x => x.Events)
                .HasForeignKey(x => x.OtaJobId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<IotActivityEvent>(entity =>
        {
            entity.ToTable("TrnIotActivityEvent");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.DeviceAgentId, x.OccurredAt });
            entity.Property(x => x.EventType).HasMaxLength(64).IsRequired();
            entity.Property(x => x.Message).HasMaxLength(2000).IsRequired();
            entity.Property(x => x.DetailsJson).HasColumnType("jsonb");
            entity.HasOne(x => x.DeviceAgent)
                .WithMany(x => x.ActivityEvents)
                .HasForeignKey(x => x.DeviceAgentId)
                .OnDelete(DeleteBehavior.SetNull);
        });

        /* =====================================================
           QC MODULE
           Lihat sql/2026-11-11-qc-core-schema.sql
           Konvensi: timestamptz eksplisit, jsonb, FK dinamai, index IX_...
           ===================================================== */

        // QcForm — master jenis pemeriksaan
        modelBuilder.Entity<QcForm>(entity =>
        {
            entity.ToTable("MstQcForm");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.Code, x.Version }).IsUnique();
            entity.HasIndex(x => x.ExcelCode);
            entity.Property(x => x.Code).HasMaxLength(64).IsRequired();
            entity.Property(x => x.Name).HasMaxLength(200).IsRequired();
            entity.Property(x => x.Commodity).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Pattern).HasMaxLength(2);
            entity.Property(x => x.TemplateFile).HasMaxLength(200);
            entity.Property(x => x.PrintTitle).HasMaxLength(300);
            entity.Property(x => x.ExcelCode).HasMaxLength(64);
            entity.Property(x => x.CreatedBy).HasMaxLength(100);
            entity.Property(x => x.UpdatedBy).HasMaxLength(100);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");

            entity.HasMany(x => x.ApprovalSteps)
                .WithOne(x => x.Form)
                .HasForeignKey(x => x.FormId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        // QcFormApprovalStep — alur approval per form (master)
        modelBuilder.Entity<QcFormApprovalStep>(entity =>
        {
            entity.ToTable("MstQcFormApprovalStep");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.FormId, x.Level }).IsUnique();
            entity.Property(x => x.Label).HasMaxLength(100).IsRequired();
            entity.Property(x => x.JabatanKode).HasMaxLength(64);
            entity.Property(x => x.MenuCode).HasMaxLength(64).IsRequired();
            entity.Property(x => x.CreatedBy).HasMaxLength(100);
            entity.Property(x => x.UpdatedBy).HasMaxLength(100);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
            entity.HasOne(x => x.ApproverGroup)
                .WithMany()
                .HasForeignKey(x => x.ApproverGroupId)
                .OnDelete(DeleteBehavior.SetNull);
        });

        // QcPersil — cache master persil dari SQL Server (read-only source)
        modelBuilder.Entity<QcPersil>(entity =>
        {
            entity.ToTable("MstQcPersil");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.Sumber, x.PersilId }).IsUnique();
            entity.HasIndex(x => new { x.WilayahKode, x.KodeAfdeling });
            entity.HasIndex(x => new { x.Komoditas, x.Active });
            entity.HasIndex(x => x.PersilKode);
            entity.Property(x => x.Sumber).HasMaxLength(20).IsRequired();
            entity.Property(x => x.PersilId).HasMaxLength(100).IsRequired();
            entity.Property(x => x.PersilKode).HasMaxLength(100).IsRequired();
            entity.Property(x => x.NamaPersil).HasMaxLength(200);
            entity.Property(x => x.Komoditas).HasMaxLength(32).IsRequired();
            entity.Property(x => x.WilayahKode).HasMaxLength(50);
            entity.Property(x => x.KodeDivisi).HasMaxLength(50);
            entity.Property(x => x.KodeAfdeling).HasMaxLength(50);
            entity.Property(x => x.Kcb).HasMaxLength(50);
            entity.Property(x => x.LuasHa).HasPrecision(12, 3);
            entity.Property(x => x.PemborongKode).HasMaxLength(64);
            entity.Property(x => x.PemborongNama).HasMaxLength(150);
            entity.Property(x => x.SyncedAt).HasColumnType("timestamptz");
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
        });

        // PersilMaster — master persil hasil sync satu arah MyPAD/MyPADGHS/MyPADRSTM (sumber read-only)
        modelBuilder.Entity<PersilMaster>(entity =>
        {
            entity.ToTable("MstPersil");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.Sumber, x.KodePersil }).IsUnique();
            entity.HasIndex(x => x.KodePersil);
            entity.HasIndex(x => new { x.Sumber, x.KodeWilayah });
            entity.Property(x => x.Sumber).HasMaxLength(20).IsRequired();
            entity.Property(x => x.KodePersil).HasMaxLength(50).IsRequired();
            entity.Property(x => x.PersilId).HasMaxLength(50);
            entity.Property(x => x.NamaPersil).HasMaxLength(200);
            entity.Property(x => x.Komoditas).HasMaxLength(10).IsRequired();
            entity.Property(x => x.KodeWilayah).HasMaxLength(20);
            entity.Property(x => x.KodeAfdeling).HasMaxLength(20);
            entity.Property(x => x.KodeDivisi).HasMaxLength(20);
            entity.Property(x => x.JenisLahan).HasMaxLength(50);
            entity.Property(x => x.LuasHa).HasPrecision(12, 4);
            entity.Property(x => x.Kcb).HasMaxLength(60);
            entity.Property(x => x.PemborongKode).HasMaxLength(20);
            entity.Property(x => x.PemborongNama).HasMaxLength(100);
            entity.Property(x => x.Latitude).HasPrecision(10, 6);
            entity.Property(x => x.Longitude).HasPrecision(10, 6);
            entity.Property(x => x.StatusLahan).HasMaxLength(30);
            entity.Property(x => x.SyncedAt).HasColumnType("timestamptz");
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
        });

        // GisLayerEdit — staging edit layer WebGIS dengan alur approval (helpdeskasd).
        modelBuilder.Entity<GisLayerEdit>(entity =>
        {
            entity.ToTable("TrnGisLayerEdit");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.Status);
            entity.HasIndex(x => x.LayerId);
            entity.HasIndex(x => x.TicketId);
            entity.HasIndex(x => x.CreatedByUserId);
            entity.Property(x => x.LayerName).HasMaxLength(200).IsRequired();
            entity.Property(x => x.Operation).HasMaxLength(10).IsRequired();
            entity.Property(x => x.ActionType).HasMaxLength(20).HasDefaultValue("EDIT_FEATURE");
            entity.Property(x => x.LayerType).HasMaxLength(6).HasDefaultValue("VECTOR");
            entity.Property(x => x.TargetFeatureId).HasMaxLength(100);
            entity.Property(x => x.FeatureGeojson).HasColumnType("jsonb");
            entity.Property(x => x.Properties).HasColumnType("jsonb");
            entity.Property(x => x.Status).HasMaxLength(20).IsRequired();
            entity.Property(x => x.SubmittedByName).HasMaxLength(150);
            entity.Property(x => x.ReviewedByName).HasMaxLength(150);
            entity.Property(x => x.ReviewNote).HasMaxLength(1000);
            entity.Property(x => x.PublishState).HasMaxLength(25).IsRequired();
            entity.Property(x => x.PublishNote).HasMaxLength(500);
            entity.Property(x => x.CreatedByName).HasMaxLength(150).IsRequired();
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.SubmittedAt).HasColumnType("timestamptz");
            entity.Property(x => x.ReviewedAt).HasColumnType("timestamptz");
            entity.HasOne<LynRequest>().WithMany().HasForeignKey(x => x.TicketId).OnDelete(DeleteBehavior.SetNull);
        });

        // MstPersilGeom — master geometri persil dari import GeoJSON (tanpa PostGIS).
        modelBuilder.Entity<MstPersilGeom>(entity =>
        {
            entity.ToTable("MstPersilGeom");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.Sumber);
            entity.HasIndex(x => x.KodePersil);
            // Unik pada Kunci (Sumber|KodePersil|Wilayah|Divisi|Blok|BlokSeq) — lihat 2026-12-11_mstpersilgeom-multi-blok.sql.
            // KodePersil saja tidak unik: satu persil boleh punya beberapa blok.
            entity.Property(x => x.Sumber).HasMaxLength(50).IsRequired();
            entity.Property(x => x.KodePersil).HasMaxLength(100).IsRequired();
            entity.Property(x => x.KodeBlok).HasMaxLength(50).IsRequired();
            entity.Property(x => x.PersilId).HasMaxLength(100);
            entity.Property(x => x.NamaPersil).HasMaxLength(200);
            entity.Property(x => x.Komoditas).HasMaxLength(100);
            entity.Property(x => x.KodeWilayah).HasMaxLength(50);
            entity.Property(x => x.KodeAfdeling).HasMaxLength(50);
            entity.Property(x => x.KodeDivisi).HasMaxLength(50);
            entity.Property(x => x.JenisLahan).HasMaxLength(100);
            entity.Property(x => x.LuasHa).HasPrecision(18, 4);
            entity.Property(x => x.StatusLahan).HasMaxLength(100);
            entity.Property(x => x.GeoJson).HasColumnType("jsonb");
            entity.Property(x => x.BboxWest).HasPrecision(18, 10);
            entity.Property(x => x.BboxSouth).HasPrecision(18, 10);
            entity.Property(x => x.BboxEast).HasPrecision(18, 10);
            entity.Property(x => x.BboxNorth).HasPrecision(18, 10);
            entity.Property(x => x.ImportedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
        });

        // QcPemborong — master pemborong (LOCAL / SYNC)
        modelBuilder.Entity<QcPemborong>(entity =>
        {
            entity.ToTable("MstQcPemborong");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.Kode).IsUnique();
            entity.Property(x => x.Kode).HasMaxLength(64).IsRequired();
            entity.Property(x => x.Name).HasMaxLength(150).IsRequired();
            entity.Property(x => x.WilayahKode).HasMaxLength(50);
            entity.Property(x => x.Sumber).HasMaxLength(20).IsRequired();
            entity.Property(x => x.CreatedBy).HasMaxLength(100);
            entity.Property(x => x.UpdatedBy).HasMaxLength(100);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
        });

        // QcMandor — master mandor (CRUD lokal)
        modelBuilder.Entity<QcMandor>(entity =>
        {
            entity.ToTable("MstQcMandor");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.KodeAfdeling);
            entity.Property(x => x.Name).HasMaxLength(150).IsRequired();
            entity.Property(x => x.WilayahKode).HasMaxLength(50);
            entity.Property(x => x.KodeAfdeling).HasMaxLength(50);
            entity.Property(x => x.CreatedBy).HasMaxLength(100);
            entity.Property(x => x.UpdatedBy).HasMaxLength(100);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
            entity.HasOne(x => x.Pemborong)
                .WithMany()
                .HasForeignKey(x => x.PemborongId)
                .OnDelete(DeleteBehavior.SetNull);
        });

        // QcJenisPupuk — master jenis pupuk (pola B)
        modelBuilder.Entity<QcJenisPupuk>(entity =>
        {
            entity.ToTable("MstQcJenisPupuk");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.Kode).IsUnique();
            entity.Property(x => x.Kode).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Name).HasMaxLength(100).IsRequired();
            entity.Property(x => x.Satuan).HasMaxLength(20).IsRequired();
            entity.Property(x => x.DosisJadwalGram).HasPrecision(12, 2);
            entity.Property(x => x.Komoditas).HasMaxLength(32);
            entity.Property(x => x.CreatedBy).HasMaxLength(100);
            entity.Property(x => x.UpdatedBy).HasMaxLength(100);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
        });

        // QcGrade — master grade kebersihan & pengiriman
        modelBuilder.Entity<QcGrade>(entity =>
        {
            entity.ToTable("MstQcGrade");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.Kode).IsUnique();
            entity.Property(x => x.Kode).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Name).HasMaxLength(100).IsRequired();
            entity.Property(x => x.Komoditas).HasMaxLength(32);
            entity.Property(x => x.CreatedBy).HasMaxLength(100);
            entity.Property(x => x.UpdatedBy).HasMaxLength(100);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
        });

        // QcStandard — target % per form per parameter
        modelBuilder.Entity<QcStandard>(entity =>
        {
            entity.ToTable("MstQcStandard");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.FormId, x.ParameterKey }).IsUnique();
            entity.Property(x => x.ParameterKey).HasMaxLength(64).IsRequired();
            entity.Property(x => x.TargetPercent).HasPrecision(6, 2);
            entity.Property(x => x.Operator).HasMaxLength(4).IsRequired();
            entity.Property(x => x.Keterangan).HasMaxLength(300);
            entity.Property(x => x.CreatedBy).HasMaxLength(100);
            entity.Property(x => x.UpdatedBy).HasMaxLength(100);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
        });

        // QcNumberSeq — penomoran atomik per scope
        modelBuilder.Entity<QcNumberSeq>(entity =>
        {
            entity.ToTable("UtlQcNumberSeq");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.ScopeKey).IsUnique();
            entity.Property(x => x.ScopeKey).HasMaxLength(120).IsRequired();
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
        });

        // QcInspection — satu tabel transaksi utama
        modelBuilder.Entity<QcInspection>(entity =>
        {
            entity.ToTable("TrnQcInspection");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.InspectionNo).IsUnique();
            entity.HasIndex(x => x.FormId);
            entity.HasIndex(x => x.Status);
            entity.HasIndex(x => x.CompanyId);
            entity.HasIndex(x => x.WilayahKode);
            entity.HasIndex(x => x.Commodity);
            entity.HasIndex(x => x.InspectionDate);
            entity.HasIndex(x => new { x.PeriodYear, x.PeriodMonth });
            entity.HasIndex(x => new { x.Status, x.CurrentApprovalLevel });
            entity.HasIndex(x => x.PemborongId);
            entity.HasIndex(x => x.MandorId);
            entity.HasIndex(x => x.InspectorUserId);

            entity.Property(x => x.InspectionNo).HasMaxLength(150);
            entity.Property(x => x.CompanyNameSnapshot).HasMaxLength(200);
            entity.Property(x => x.WilayahKode).HasMaxLength(50);
            entity.Property(x => x.PersilSumber).HasMaxLength(20);
            entity.Property(x => x.PersilId).HasMaxLength(100);
            entity.Property(x => x.PersilKode).HasMaxLength(100);
            entity.Property(x => x.KodeAfdeling).HasMaxLength(50);
            entity.Property(x => x.InspectorNameSnapshot).HasMaxLength(150);
            entity.Property(x => x.NoIcarLama).HasMaxLength(100);
            entity.Property(x => x.Commodity).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Status).HasMaxLength(32).IsRequired();
            entity.Property(x => x.CreatedBy).HasMaxLength(100);
            entity.Property(x => x.UpdatedBy).HasMaxLength(100);
            entity.Property(x => x.DataJson).HasColumnType("jsonb");
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.SubmittedAt).HasColumnType("timestamptz");
            entity.Property(x => x.ApprovedAt).HasColumnType("timestamptz");
            entity.Property(x => x.ClosedAt).HasColumnType("timestamptz");

            entity.HasOne(x => x.Form)
                .WithMany(x => x.Inspections)
                .HasForeignKey(x => x.FormId)
                .OnDelete(DeleteBehavior.Restrict);

            entity.HasOne(x => x.Pemborong)
                .WithMany()
                .HasForeignKey(x => x.PemborongId)
                .OnDelete(DeleteBehavior.SetNull);

            entity.HasOne(x => x.Mandor)
                .WithMany()
                .HasForeignKey(x => x.MandorId)
                .OnDelete(DeleteBehavior.SetNull);

            entity.HasOne(x => x.Inspector)
                .WithMany()
                .HasForeignKey(x => x.InspectorUserId)
                .OnDelete(DeleteBehavior.SetNull);

            entity.HasMany(x => x.Approvals)
                .WithOne(x => x.Inspection)
                .HasForeignKey(x => x.InspectionId)
                .OnDelete(DeleteBehavior.Cascade);

            entity.HasMany(x => x.Findings)
                .WithOne(x => x.Inspection)
                .HasForeignKey(x => x.InspectionId)
                .OnDelete(DeleteBehavior.Restrict);

            entity.HasMany(x => x.Histories)
                .WithOne(x => x.Inspection)
                .HasForeignKey(x => x.InspectionId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        // QcApproval — satu row per (InspectionId, Level, Revision)
        modelBuilder.Entity<QcApproval>(entity =>
        {
            entity.ToTable("TrnQcApproval");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.InspectionId, x.Level, x.Revision }).IsUnique();
            entity.HasIndex(x => x.Status);

            entity.Property(x => x.Action).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Status).HasMaxLength(32).IsRequired();
            entity.Property(x => x.ApproverNameSnapshot).HasMaxLength(150);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.ApprovedAt).HasColumnType("timestamptz");

            entity.HasOne(x => x.Inspection)
                .WithMany(x => x.Approvals)
                .HasForeignKey(x => x.InspectionId)
                .OnDelete(DeleteBehavior.Cascade);

            entity.HasOne(x => x.Approver)
                .WithMany()
                .HasForeignKey(x => x.ApproverUserId)
                .OnDelete(DeleteBehavior.SetNull);

            entity.HasOne(x => x.ApproverGroup)
                .WithMany()
                .HasForeignKey(x => x.ApproverGroupId)
                .OnDelete(DeleteBehavior.SetNull);
        });

        // QcFinding — temuan
        modelBuilder.Entity<QcFinding>(entity =>
        {
            entity.ToTable("TrnQcFinding");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.FindingNo).IsUnique();
            entity.HasIndex(x => x.InspectionId);
            entity.HasIndex(x => x.Status);
            entity.HasIndex(x => x.TargetDate);
            entity.HasIndex(x => x.Severity);

            entity.Property(x => x.FindingNo).HasMaxLength(50);
            entity.Property(x => x.Category).HasMaxLength(100);
            entity.Property(x => x.Description).IsRequired();
            entity.Property(x => x.Severity).HasMaxLength(32).IsRequired();
            entity.Property(x => x.Status).HasMaxLength(32).IsRequired();
            entity.Property(x => x.PicNameSnapshot).HasMaxLength(150);
            entity.Property(x => x.FollowUpNote);
            entity.Property(x => x.CreatedBy).HasMaxLength(100);
            entity.Property(x => x.UpdatedBy).HasMaxLength(100);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");

            entity.HasOne(x => x.Inspection)
                .WithMany(x => x.Findings)
                .HasForeignKey(x => x.InspectionId)
                .OnDelete(DeleteBehavior.Restrict);

            entity.HasOne(x => x.PicUser)
                .WithMany()
                .HasForeignKey(x => x.PicUserId)
                .OnDelete(DeleteBehavior.SetNull);

            entity.HasOne(x => x.VerifiedBy)
                .WithMany()
                .HasForeignKey(x => x.VerifiedByUserId)
                .OnDelete(DeleteBehavior.SetNull);
        });

        // QcHistory — audit trail (immutable)
        modelBuilder.Entity<QcHistory>(entity =>
        {
            entity.ToTable("TrnQcInspectionHistory");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.InspectionId, x.CreatedAt });

            entity.Property(x => x.Action).HasMaxLength(32).IsRequired();
            entity.Property(x => x.FromStatus).HasMaxLength(32);
            entity.Property(x => x.ToStatus).HasMaxLength(32);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");

            entity.HasOne(x => x.Inspection)
                .WithMany(x => x.Histories)
                .HasForeignKey(x => x.InspectionId)
                .OnDelete(DeleteBehavior.Restrict);

            entity.HasOne(x => x.User)
                .WithMany()
                .HasForeignKey(x => x.UserId)
                .OnDelete(DeleteBehavior.SetNull);
        });

        // QcInspSampelPanenNenas — detail typed Panen Nenas (Fase 3, pola A)
        modelBuilder.Entity<QcInspSampelPanenNenas>(entity =>
        {
            entity.ToTable("TrnQcInspSampelPanenNenas");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.InspectionId, x.RowNo }).IsUnique();

            entity.Property(x => x.NomorJalur).HasMaxLength(50).IsRequired();
            entity.Property(x => x.Keterangan).HasMaxLength(250);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");

            entity.HasOne(x => x.Inspection)
                .WithMany()
                .HasForeignKey(x => x.InspectionId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        // WadObject — master bangunan/patok/persil/projek WAD
        modelBuilder.Entity<WadObject>(entity =>
        {
            entity.ToTable("MstWadObject");
            entity.Property(x => x.MeasurementMethod).HasMaxLength(30);
            entity.Property(x => x.VerifyDropCm).HasPrecision(14, 3);
            entity.Property(x => x.CriticalDropCm).HasPrecision(14, 3);
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.Module, x.Code }).IsUnique();
            entity.HasIndex(x => x.Module);

            entity.Property(x => x.Module).HasMaxLength(20).IsRequired();
            entity.Property(x => x.Code).HasMaxLength(50).IsRequired();
            entity.Property(x => x.Name).HasMaxLength(200).IsRequired();
            entity.Property(x => x.ObjectType).HasMaxLength(50).IsRequired();
            entity.Property(x => x.Wilayah).HasMaxLength(100).IsRequired();
            entity.Property(x => x.Location).HasMaxLength(200);
            entity.Property(x => x.ReferenceValueCm).HasPrecision(14, 3);
            entity.Property(x => x.AreaHa).HasPrecision(12, 4);
            entity.Property(x => x.Latitude).HasPrecision(10, 6);
            entity.Property(x => x.Longitude).HasPrecision(10, 6);
            entity.Property(x => x.PicName).HasMaxLength(150);
            entity.Property(x => x.TargetQty).HasPrecision(14, 3);
            entity.Property(x => x.Unit).HasMaxLength(30);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
        });

        // WadReport — satu laporan lapangan untuk satu objek
        modelBuilder.Entity<WadReport>(entity =>
        {
            entity.ToTable("TrnWadReport");
            entity.HasIndex(x => new { x.CreatedByUserId, x.RequestId }).IsUnique();
            entity.Property(x => x.MeasurementMethod).HasMaxLength(30);
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.Module, x.ObservedDate });
            entity.HasIndex(x => x.ObjectId);

            entity.Property(x => x.Module).HasMaxLength(20).IsRequired();
            entity.Property(x => x.Condition).HasMaxLength(30);
            entity.Property(x => x.WaterLevelCm).HasPrecision(10, 2);
            entity.Property(x => x.MeasurementValue).HasPrecision(14, 3);
            entity.Property(x => x.MeasurementUnit).HasMaxLength(10);
            entity.Property(x => x.MeasuredValueCm).HasPrecision(14, 3);
            entity.Property(x => x.ReferenceValueCm).HasPrecision(14, 3);
            entity.Property(x => x.DropCm).HasPrecision(14, 3);
            entity.Property(x => x.FloodAreaHa).HasPrecision(12, 4);
            entity.Property(x => x.FloodHeightCm).HasPrecision(10, 2);
            entity.Property(x => x.WorkDescription).HasMaxLength(2000);
            entity.Property(x => x.RealizationQty).HasPrecision(14, 3);
            entity.Property(x => x.RealizationUnit).HasMaxLength(30);
            entity.Property(x => x.Constraints).HasMaxLength(2000);
            entity.Property(x => x.Notes).HasMaxLength(2000);
            entity.Property(x => x.CreatedByName).HasMaxLength(150).IsRequired();
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");

            entity.HasOne(x => x.Object)
                .WithMany()
                .HasForeignKey(x => x.ObjectId)
                .OnDelete(DeleteBehavior.Restrict);

            entity.HasMany(x => x.Photos)
                .WithOne(x => x.Report)
                .HasForeignKey(x => x.ReportId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<WadReportPhoto>(entity =>
        {
            entity.ToTable("TrnWadReportPhoto");
            entity.HasIndex(x => new { x.ReportId, x.RequestId }).IsUnique();
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.ReportId);

            entity.Property(x => x.FileUrl).HasMaxLength(500).IsRequired();
            entity.Property(x => x.Keterangan).HasMaxLength(200);
            entity.Property(x => x.Phase).HasMaxLength(20);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
        });

        modelBuilder.Entity<WadBuilding>(entity =>
        {
            entity.ToTable("MstWadBangunanAir");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.KodeAset).IsUnique();
            entity.HasIndex(x => new { x.Wilayah, x.SortOrder });
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.KodeAset).HasColumnName("kode_aset").HasMaxLength(40);
            entity.Property(x => x.Wilayah).HasColumnName("wilayah").HasMaxLength(40);
            entity.Property(x => x.Kanal).HasColumnName("kanal").HasMaxLength(150);
            entity.Property(x => x.NamaBangunan).HasColumnName("nama_bangunan").HasMaxLength(200);
            entity.Property(x => x.UkuranDimensi).HasColumnName("ukuran_dimensi").HasMaxLength(80);
            entity.Property(x => x.JumlahPapan).HasColumnName("jumlah_papan");
            entity.Property(x => x.JenisBangunan).HasColumnName("jenis_bangunan").HasMaxLength(40);
            entity.Property(x => x.RefTmakLokasi).HasColumnName("ref_tmak_lokasi").HasMaxLength(150);
            entity.Property(x => x.RefTpmatLokasi).HasColumnName("ref_tpmat_lokasi").HasMaxLength(150);
            entity.Property(x => x.Aktif).HasColumnName("aktif");
            entity.Property(x => x.KondisiTerakhir).HasColumnName("kondisi_terakhir").HasMaxLength(250);
            entity.Property(x => x.SortOrder).HasColumnName("sort_order");
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnName("updated_at").HasColumnType("timestamptz");
        });

        modelBuilder.Entity<WadOverflowLog>(entity =>
        {
            entity.ToTable("TrnWadOverflowLog");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.KodeAset, x.TanggalLog });
            entity.HasIndex(x => x.RequestId).IsUnique();
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.KodeAset).HasColumnName("kode_aset").HasMaxLength(40);
            entity.Property(x => x.Minggu).HasColumnName("minggu").HasMaxLength(5);
            entity.Property(x => x.TanggalLog).HasColumnName("tanggal_log");
            entity.Property(x => x.StatusOperasi).HasColumnName("status_operasi").HasMaxLength(10);
            entity.Property(x => x.DetailBukaan).HasColumnName("detail_bukaan").HasMaxLength(250);
            entity.Property(x => x.KondisiFisik).HasColumnName("kondisi_fisik").HasMaxLength(250);
            entity.Property(x => x.MukaAirCm).HasColumnName("muka_air_cm").HasColumnType("numeric(8,2)");
            entity.Property(x => x.TinggiLuapanCm).HasColumnName("tinggi_luapan_cm").HasColumnType("numeric(8,2)");
            entity.Property(x => x.PetugasNama).HasColumnName("petugas_nama").HasMaxLength(150);
            entity.Property(x => x.PemeriksaNama).HasColumnName("pemeriksa_nama").HasMaxLength(150);
            entity.Property(x => x.PenandatanganWad).HasColumnName("penandatangan_wad");
            entity.Property(x => x.RequestId).HasColumnName("request_id");
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamptz");
            entity.HasOne(x => x.Building)
                .WithMany(x => x.Logs)
                .HasForeignKey(x => x.KodeAset)
                .HasPrincipalKey(x => x.KodeAset)
                .OnDelete(DeleteBehavior.Cascade);
            entity.HasMany(x => x.Photos)
                .WithOne(x => x.Log)
                .HasForeignKey(x => x.LogId)
                .OnDelete(DeleteBehavior.Cascade);
        });

        modelBuilder.Entity<WadOverflowLogPhoto>(entity =>
        {
            entity.ToTable("TrnWadOverflowLogFoto");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.LogId);
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.LogId).HasColumnName("log_id");
            entity.Property(x => x.FileUrl).HasColumnName("file_url").HasMaxLength(500);
            entity.Property(x => x.Keterangan).HasColumnName("keterangan").HasMaxLength(200);
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamptz");
        });

        modelBuilder.Entity<WadSubsidenObservation>(entity =>
        {
            entity.ToTable("TrnWadSubsiden");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.KodePatok, x.Periode }).IsUnique();
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.KodePatok).HasColumnName("kode_patok").HasMaxLength(60);
            entity.Property(x => x.LintangRaw).HasColumnName("lintang_raw").HasMaxLength(40);
            entity.Property(x => x.Lintang).HasColumnName("lintang").HasPrecision(10, 6);
            entity.Property(x => x.BujurRaw).HasColumnName("bujur_raw").HasMaxLength(40);
            entity.Property(x => x.Bujur).HasColumnName("bujur").HasPrecision(10, 6);
            entity.Property(x => x.Wilayah).HasColumnName("wilayah").HasMaxLength(40);
            entity.Property(x => x.Blok).HasColumnName("blok").HasMaxLength(60);
            entity.Property(x => x.TahunTanam).HasColumnName("tahun_tanam");
            entity.Property(x => x.KedalamanGambut).HasColumnName("kedalaman_gambut").HasMaxLength(30);
            entity.Property(x => x.Periode).HasColumnName("periode").HasMaxLength(10);
            entity.Property(x => x.PeriodeLabel).HasColumnName("periode_label").HasMaxLength(40);
            entity.Property(x => x.NilaiCm).HasColumnName("nilai_cm").HasPrecision(10, 2);
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamptz");
        });

        modelBuilder.Entity<WadSubsidenPhoto>(entity =>
        {
            entity.ToTable("TrnWadSubsidenFoto");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => new { x.KodePatok, x.Periode });
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.KodePatok).HasColumnName("kode_patok").HasMaxLength(60);
            entity.Property(x => x.Periode).HasColumnName("periode").HasMaxLength(10);
            entity.Property(x => x.FileUrl).HasColumnName("file_url").HasMaxLength(500);
            entity.Property(x => x.Keterangan).HasColumnName("keterangan").HasMaxLength(200);
            entity.Property(x => x.SortOrder).HasColumnName("sort_order");
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamptz");
        });

        modelBuilder.Entity<WadSubsidenStake>(entity =>
        {
            entity.ToTable("MstWadPatokSubsiden");
            entity.HasKey(x => x.Id);
            entity.HasIndex(x => x.KodePatok).IsUnique();
            entity.Property(x => x.Id).HasColumnName("Id").ValueGeneratedOnAdd();
            entity.Property(x => x.KodePatok).HasColumnName("KodePatok").HasMaxLength(60);
            entity.Property(x => x.Wilayah).HasColumnName("Wilayah").HasMaxLength(60);
            entity.Property(x => x.Blok).HasColumnName("Blok").HasMaxLength(60);
            entity.Property(x => x.LintangRaw).HasColumnName("LintangRaw").HasMaxLength(60);
            entity.Property(x => x.Lintang).HasColumnName("Lintang").HasColumnType("numeric(12,6)");
            entity.Property(x => x.BujurRaw).HasColumnName("BujurRaw").HasMaxLength(60);
            entity.Property(x => x.Bujur).HasColumnName("Bujur").HasColumnType("numeric(12,6)");
            entity.Property(x => x.TahunTanam).HasColumnName("TahunTanam");
            entity.Property(x => x.KedalamanGambut).HasColumnName("KedalamanGambut").HasMaxLength(60);
            entity.Property(x => x.Aktif).HasColumnName("Aktif");
            entity.Property(x => x.CreatedAt).HasColumnName("CreatedAt").HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnName("UpdatedAt").HasColumnType("timestamptz");
        });

        modelBuilder.Entity<WadSiponInspection>(entity =>
        {
            entity.ToTable("TrnWadSipon");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.Persil).HasColumnName("persil").HasMaxLength(80);
            entity.Property(x => x.PersilMasterId).HasColumnName("persil_master_id");
            entity.HasIndex(x => x.PersilMasterId);
            entity.HasOne<PersilMaster>()
                .WithMany()
                .HasForeignKey(x => x.PersilMasterId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("FK_TrnWadSipon_MstPersil");
            entity.Property(x => x.Lintang).HasColumnName("lintang").HasPrecision(10, 6);
            entity.Property(x => x.Bujur).HasColumnName("bujur").HasPrecision(10, 6);
            entity.Property(x => x.Tanggal).HasColumnName("tanggal");
            entity.Property(x => x.Kondisi).HasColumnName("kondisi").HasMaxLength(4);
            entity.Property(x => x.TmaInletCm).HasColumnName("tma_inlet_cm").HasPrecision(8, 2);
            entity.Property(x => x.TmaOutletCm).HasColumnName("tma_outlet_cm").HasPrecision(8, 2);
            entity.Property(x => x.TanggulInlet).HasColumnName("tanggul_inlet").HasMaxLength(4);
            entity.Property(x => x.TanggulOutlet).HasColumnName("tanggul_outlet").HasMaxLength(4);
            entity.Property(x => x.Komponen).HasColumnName("komponen").HasColumnType("jsonb");
            entity.Property(x => x.Keterangan).HasColumnName("keterangan").HasMaxLength(1000);
            entity.Property(x => x.CreatedBy).HasColumnName("created_by").HasMaxLength(150);
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamptz");
        });

        modelBuilder.Entity<WadFloodedLandObservation>(entity =>
        {
            entity.ToTable("TrnWadLahanTergenang");
            entity.HasKey(x => x.Id);
            entity.Property(x => x.Id).HasColumnName("id");
            entity.Property(x => x.Persil).HasColumnName("persil").HasMaxLength(80);
            entity.Property(x => x.PersilMasterId).HasColumnName("persil_master_id");
            entity.HasIndex(x => x.PersilMasterId);
            entity.HasOne<PersilMaster>()
                .WithMany()
                .HasForeignKey(x => x.PersilMasterId)
                .OnDelete(DeleteBehavior.Restrict)
                .HasConstraintName("FK_TrnWadLahanTergenang_MstPersil");
            entity.Property(x => x.Lintang).HasColumnName("lintang").HasPrecision(10, 6);
            entity.Property(x => x.Bujur).HasColumnName("bujur").HasPrecision(10, 6);
            entity.Property(x => x.Tanggal).HasColumnName("tanggal");
            entity.Property(x => x.Kondisi).HasColumnName("kondisi").HasMaxLength(4);
            entity.Property(x => x.TmatCm).HasColumnName("tmat_cm").HasPrecision(8, 2);
            entity.Property(x => x.LuasHa).HasColumnName("luas_ha").HasPrecision(10, 4);
            entity.Property(x => x.AksesJalan).HasColumnName("akses_jalan").HasMaxLength(4);
            entity.Property(x => x.Tanggul).HasColumnName("tanggul").HasMaxLength(4);
            entity.Property(x => x.Keterangan).HasColumnName("keterangan").HasMaxLength(1000);
            entity.Property(x => x.CreatedBy).HasColumnName("created_by").HasMaxLength(150);
            entity.Property(x => x.CreatedAt).HasColumnName("created_at").HasColumnType("timestamptz");
        });

        // WadWorkOrder — orkestrasi pekerjaan lapangan. Hasil pencatatan tetap pada
        // tabel operasional aslinya, ditunjuk lewat ResultType/ResultId.
        modelBuilder.Entity<WadWorkOrder>(entity =>
        {
            entity.ToTable("TrnWadWorkOrder");
            entity.HasKey(x => x.Id);

            entity.Property(x => x.Title).HasMaxLength(200).IsRequired();
            entity.Property(x => x.Description).HasMaxLength(2000);
            entity.Property(x => x.WorkType).HasMaxLength(30).IsRequired();
            entity.Property(x => x.Priority).HasMaxLength(10).IsRequired();
            entity.Property(x => x.Status).HasMaxLength(30).IsRequired();
            entity.Property(x => x.Wilayah).HasMaxLength(100);
            entity.Property(x => x.LocationText).HasMaxLength(200);
            entity.Property(x => x.Latitude).HasPrecision(10, 6);
            entity.Property(x => x.Longitude).HasPrecision(10, 6);
            entity.Property(x => x.AssigneeName).HasMaxLength(150);
            entity.Property(x => x.CreatedByName).HasMaxLength(150).IsRequired();
            entity.Property(x => x.VerifiedByName).HasMaxLength(150);
            entity.Property(x => x.ReturnReason).HasMaxLength(500);
            entity.Property(x => x.ResultType).HasMaxLength(30);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.UpdatedAt).HasColumnType("timestamptz");
            entity.Property(x => x.RowVersion).HasColumnName("RowVersion").IsConcurrencyToken();

            entity.HasIndex(x => x.Status);
            entity.HasIndex(x => x.AssigneeUserId);
            entity.HasIndex(x => x.DueDate);
            entity.HasIndex(x => x.SubmitRequestId).IsUnique();
            entity.HasIndex(x => new { x.ObjectId, x.DueDate });

            entity.HasOne(x => x.Object)
                .WithMany()
                .HasForeignKey(x => x.ObjectId)
                .OnDelete(DeleteBehavior.Restrict);

            entity.HasMany(x => x.History)
                .WithOne(x => x.WorkOrder)
                .HasForeignKey(x => x.WorkOrderId)
                .OnDelete(DeleteBehavior.Restrict);
        });

        // WadWorkOrderHistory — jejak audit append-only, tanpa endpoint ubah/hapus.
        modelBuilder.Entity<WadWorkOrderHistory>(entity =>
        {
            entity.ToTable("TrnWadWorkOrderHistory");
            entity.HasKey(x => x.Id);

            entity.Property(x => x.FromStatus).HasMaxLength(30);
            entity.Property(x => x.ToStatus).HasMaxLength(30).IsRequired();
            entity.Property(x => x.ActorName).HasMaxLength(150).IsRequired();
            entity.Property(x => x.Note).HasMaxLength(500);
            entity.Property(x => x.CreatedAt).HasColumnType("timestamptz");

            entity.HasIndex(x => new { x.WorkOrderId, x.CreatedAt });
        });
    }
}
