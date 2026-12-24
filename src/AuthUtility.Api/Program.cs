using System.Text;
using AuthUtility.Api.Chat;
using AuthUtility.Api.Configuration;
using AuthUtility.Api.IoT;
using AuthUtility.Api.Qc;
using AuthUtility.Api.Weather;
using AuthUtility.Application.Interfaces;
using AuthUtility.Application.Security;
using AuthUtility.Domain.Entities;
using AuthUtility.Infrastructure.Data;
using AuthUtility.Infrastructure.Security;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using Microsoft.Extensions.Options;
using System.Security.Claims;

const string gisMigrationFlag = "--migrate-gis-active";
var migrateGisActive = args.Contains(gisMigrationFlag);
var builder = WebApplication.CreateBuilder(args.Where(arg => arg != gisMigrationFlag).ToArray());

builder.Services.AddWindowsService(options =>
{
    options.ServiceName = "HelpDeskAPI";
});

// builder.WebHost.UseUrls("http://127.0.0.1:5100");

builder.WebHost.UseUrls(
    builder.Configuration["ASPNETCORE_URLS"]
    ?? "http://127.0.0.1:5100"
);

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen(c =>
{
    c.AddSecurityDefinition("Bearer", new Microsoft.OpenApi.Models.OpenApiSecurityScheme
    {
        Name = "Authorization",
        Type = Microsoft.OpenApi.Models.SecuritySchemeType.Http,
        Scheme = "bearer",
        BearerFormat = "JWT",
        In = Microsoft.OpenApi.Models.ParameterLocation.Header,
        Description = "Masukkan JWT token"
    });

    c.AddSecurityRequirement(new Microsoft.OpenApi.Models.OpenApiSecurityRequirement
    {
        {
            new Microsoft.OpenApi.Models.OpenApiSecurityScheme
            {
                Reference = new Microsoft.OpenApi.Models.OpenApiReference
                {
                    Type = Microsoft.OpenApi.Models.ReferenceType.SecurityScheme,
                    Id = "Bearer"
                }
            },
            Array.Empty<string>()
        }
    });
});

// ===== Database =====
// Database HelpDesk (PostgreSQL) - baca & tulis
builder.Services.AddDbContext<AppDbContext>(options =>
    options.UseNpgsql(
        builder.Configuration.GetConnectionString("DefaultConnection")
    )
);
// Database PKBPayroll (SQL Server) - hanya dibaca
builder.Services.AddDbContext<PKBPayrollDbContext>(options =>
    options.UseSqlServer(
        SqlServerConnectionString.Get(builder.Configuration, "PKBPayrollConnection")
    )
);
// Database MyPAD & RSUPPKB (SQL Server) - hanya dibaca, master persil kelapa / nanas
builder.Services.AddDbContext<MyPADDbContext>(options =>
    options.UseSqlServer(SqlServerConnectionString.Get(builder.Configuration, "MyPADConnection")));
builder.Services.AddDbContext<RSUPPKBDbContext>(options =>
    options.UseSqlServer(SqlServerConnectionString.Get(builder.Configuration, "RSUPPKBConnection")));
builder.Services.AddScoped<IJwtTokenService, JwtTokenService>();
builder.Services.AddScoped<IPermissionService, PermissionService>();
builder.Services.AddScoped<IIotDeviceCredentialService, IotDeviceCredentialService>();
builder.Services.AddScoped<IotProvisioningService>();
builder.Services.Configure<IotDeviceOptions>(builder.Configuration.GetSection("IoT"));
builder.Services.Configure<IotFirmwareOptions>(builder.Configuration.GetSection("IoT:Firmware"));
builder.Services.Configure<AuthUtility.Api.IoT.PayloadInspectorOptions>(
    builder.Configuration.GetSection("PayloadInspector"));
builder.Services.AddSingleton<AuthUtility.Api.IoT.PayloadInspectorBroadcaster>();
builder.Services.AddScoped<IotFirmwareService>();

// Hybrid MQTT: topik rsup/wad/devices/{device_id}/... untuk status, telemetry,
// dan perintah OTA. API tetap menjadi satu-satunya penulis ke PostgreSQL.
builder.Services.Configure<IotMqttOptions>(options =>
{
    var section = builder.Configuration.GetSection("IoT:Mqtt");
    options.BrokerUrl = builder.Configuration["MQTT_BROKER_URL"] ?? section["BrokerUrl"] ?? "";
    options.Username = builder.Configuration["MQTT_USERNAME"] ?? section["Username"] ?? "";
    options.Password = builder.Configuration["MQTT_PASSWORD"] ?? section["Password"] ?? "";
    options.TopicPrefix = builder.Configuration["MQTT_TOPIC_PREFIX"] ?? section["TopicPrefix"] ?? "rsup/wad";

    // Device MQTT -> kode logger (opsional). Contoh appsettings:
    //   "IoT": { "Mqtt": { "LegacyLoggerMap": { "AWLCR-MEGA2560-001": "AWLC-PKB-001" } } }
    // atau env IOT_LEGACY_LOGGER_MAP="AWLCR-MEGA2560-001=AWLC-PKB-001;...".
    // Data sensor disimpan ke PostgreSQL (tabel TrnLoggerRawHdr/Dtl).
    foreach (var child in section.GetSection("LegacyLoggerMap").GetChildren())
    {
        if (!string.IsNullOrWhiteSpace(child.Key) && !string.IsNullOrWhiteSpace(child.Value))
            options.LegacyLoggerMap[child.Key.Trim()] = child.Value.Trim();
    }

    var legacyMap = builder.Configuration["IOT_LEGACY_LOGGER_MAP"];
    if (!string.IsNullOrWhiteSpace(legacyMap))
    {
        foreach (var pair in legacyMap.Split(';', StringSplitOptions.RemoveEmptyEntries))
        {
            var separator = pair.IndexOf('=');
            if (separator <= 0) continue;

            var deviceId = pair[..separator].Trim();
            var loggerCode = pair[(separator + 1)..].Trim();
            if (deviceId.Length > 0 && loggerCode.Length > 0)
                options.LegacyLoggerMap[deviceId] = loggerCode;
        }
    }

    // Topik vendor (LPA, Sinaubumi AWQ/AWS) yang langsung disimpan ke
    // TrnLoggerRawHdr/Dtl via LegacyLoggerDataStore.
    foreach (var child in section.GetSection("VendorTopics").GetChildren())
    {
        if (!string.IsNullOrWhiteSpace(child.Value))
            options.VendorTopics.Add(child.Value.Trim());
    }

    var vendorTopicsEnv = builder.Configuration["IOT_VENDOR_TOPICS"];
    if (!string.IsNullOrWhiteSpace(vendorTopicsEnv))
    {
        foreach (var topic in vendorTopicsEnv.Split(',', StringSplitOptions.RemoveEmptyEntries))
        {
            var trimmed = topic.Trim();
            if (trimmed.Length > 0)
                options.VendorTopics.Add(trimmed);
        }
    }
});
builder.Services.AddSingleton<IotWorkerHeartbeatRegistry>();
builder.Services.AddSingleton<MqttBridgeService>();
builder.Services.AddSingleton<IIotMqttPublisher>(sp => sp.GetRequiredService<MqttBridgeService>());
builder.Services.AddHostedService(sp => sp.GetRequiredService<MqttBridgeService>());

builder.Services.Configure<IotMqttSinkOptions>(options =>
{
    var section = builder.Configuration.GetSection("IoT:Mqtt:Sink");
    options.Username = builder.Configuration["MQTT_SINK_USERNAME"] ?? section["Username"] ?? "";
    options.Password = builder.Configuration["MQTT_SINK_PASSWORD"] ?? section["Password"] ?? "";
    var enabled = builder.Configuration["IOT_MQTT_SINK_ENABLED"] ?? section["Enabled"];
    if (!string.IsNullOrWhiteSpace(enabled))
    {
        var normalized = enabled.Trim();
        options.Enabled = !string.Equals(normalized, "false", StringComparison.OrdinalIgnoreCase)
            && normalized != "0";
    }

    var topics = new List<string>();
    foreach (var child in section.GetSection("Topics").GetChildren())
    {
        if (!string.IsNullOrWhiteSpace(child.Value))
            topics.Add(child.Value.Trim());
    }

    var envTopics = builder.Configuration["IOT_MQTT_SINK_TOPICS"];
    if (!string.IsNullOrWhiteSpace(envTopics))
    {
        foreach (var topic in envTopics.Split(',', StringSplitOptions.RemoveEmptyEntries))
        {
            var trimmed = topic.Trim();
            if (trimmed.Length > 0)
                topics.Add(trimmed);
        }
    }

    if (topics.Count > 0)
        options.Topics = topics;
});
builder.Services.AddHostedService<MqttTopicSinkService>();

// Webhook EMQX: alternatif jalur penyimpanan ketika bridge MQTT tidak aktif.
// Secret wajib diisi; endpoint menolak semua request bila kosong.
builder.Services.Configure<IotWebhookOptions>(options =>
{
    var section = builder.Configuration.GetSection("IoT:Webhook");
    options.Secret = builder.Configuration["IOT_WEBHOOK_SECRET"] ?? section["Secret"] ?? "";
});

// Beacon discovery dari ESP32 yang belum punya credential API. Registry
// disimpan di memori dan dibatasi TTL agar endpoint anonim tidak menulis DB.
builder.Services.AddSingleton(TimeProvider.System);
builder.Services.AddSingleton<IotDiscoveryRegistry>();

// Turunkan Online -> Stale -> Offline saat heartbeat berhenti, karena
// broker bisa tidak pernah mengirim LWT (bridge mati / perangkat hilang).
builder.Services.Configure<IotDeviceStatusSweepOptions>(
    builder.Configuration.GetSection("IoT:StatusSweep"));
builder.Services.AddHostedService<IotDeviceStatusSweepService>();

// Riwayat mqtt-telemetry hanya untuk inspeksi 24 jam terakhir. Baris yang lebih
// lama dihapus dari PostgreSQL.
builder.Services.Configure<IotTelemetryRetentionOptions>(
    builder.Configuration.GetSection("IoT:TelemetryRetention"));
builder.Services.AddHostedService<IotTelemetryRetentionService>();

// QC module helpers (Api/Qc). Number generator (seq atomik PostgreSQL), status engine, approval flow config.
builder.Services.AddScoped<IQcNumberSeqStore, NpgsqlQcNumberSeqStore>();
builder.Services.AddScoped<QcNumberGenerator>();
builder.Services.AddScoped<QcStatusEngine>();
builder.Services.AddScoped<QcApprovalFlow>();
builder.Services.AddScoped<AuthUtility.Api.Sensus.PersilReader>();
// QC Fase 1: master CRUD + cache persil (sumber SQL Server read-only) + sync terjadwal.
builder.Services.AddScoped<QcMasterService>();
builder.Services.AddScoped<IQcPersilSourceReader, QcPersilSourceReader>();
builder.Services.AddScoped<QcPersilSyncService>();
builder.Services.AddHostedService<QcPersilSyncHostedService>();
// Peta GIS: katalog, geometri dan tile internal dari database HelpDesk.
builder.Services.AddSingleton<AuthUtility.Api.Gis.GisLayerReader>();
// Tahap 1: sync satu arah master persil + titik TMAT dari SQL Server (hanya SELECT) ke PostgreSQL.
builder.Services.AddScoped<AuthUtility.Api.Gis.IPersilMasterSourceReader, AuthUtility.Api.Gis.SqlPersilMasterSourceReader>();
builder.Services.AddScoped<AuthUtility.Api.Gis.PersilMasterSyncService>();
builder.Services.AddHostedService<AuthUtility.Api.Gis.PersilMasterSyncHostedService>();
builder.Services.AddScoped<AuthUtility.Api.Gis.GisLayerPublisher>();
builder.Services.AddScoped<AuthUtility.Api.Gis.PersilGeomPublisher>();

// Database IoT/WAD sensor data (PostgreSQL) - data sensor ECS Monitoring (akses WAD).
// Dibaca untuk monitoring; ditulis hanya oleh ingest logger legacy
// (endpoint SaveData dan jembatan MQTT) ke tabel TrnLoggerRaw*.
// Setelah migrasi, menggunakan database PostgreSQL yang sama dengan DefaultConnection.
builder.Services.AddDbContext<MyKTTATestDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("MyKTTATestConnection")));
builder.Services.AddScoped<LegacyLoggerDataStore>();

builder.Services.AddSingleton(sp =>
{
    var dlq = new AuthUtility.Api.IoT.IngestDeadLetterQueue(
        sp.GetRequiredService<ILogger<AuthUtility.Api.IoT.IngestDeadLetterQueue>>());
    dlq.Configure(sp.GetRequiredService<IHostEnvironment>().ContentRootPath);
    return dlq;
});

builder.Services.AddScoped<
    IPasswordHasher<UtlUser>,
    PasswordHasher<UtlUser>
>();

builder.Services.Configure<WeatherOptions>(
    builder.Configuration.GetSection("Weather"));
builder.Services.AddMemoryCache();
builder.Services.AddHttpClient<WeatherService>((serviceProvider, client) =>
{
    var options = serviceProvider
        .GetRequiredService<IOptions<WeatherOptions>>()
        .Value;

    client.Timeout = TimeSpan.FromSeconds(
        Math.Clamp(options.TimeoutSeconds, 1, 60));
});

var jwtKeyValue = builder.Configuration["Jwt:Key"];
if (!JwtConfiguration.IsStrongEnough(jwtKeyValue))
{
    throw new InvalidOperationException(
        "Konfigurasi Jwt:Key wajib diisi dengan minimal 32 byte random secret.");
}

var jwtKey = Encoding.UTF8.GetBytes(jwtKeyValue!);

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidateAudience = true,
            ValidateLifetime = true,
            ValidateIssuerSigningKey = true,

            ValidIssuer = builder.Configuration["Jwt:Issuer"],
            ValidAudience = builder.Configuration["Jwt:Audience"],

            IssuerSigningKey =
                new SymmetricSecurityKey(jwtKey)
        };

        // WebSocket (SignalR) tidak bisa memakai header Authorization,
        // jadi token live chat dikirim lewat query string ?access_token=...
        options.Events = new JwtBearerEvents
        {
            OnMessageReceived = context =>
            {
                var token = context.Request.Query["access_token"];

                if (!string.IsNullOrEmpty(token) && context.HttpContext.Request.Path.StartsWithSegments("/hubs"))
                    context.Token = token;

                return Task.CompletedTask;
            },
            OnTokenValidated = async context =>
            {
                var rawUserId = context.Principal?
                    .FindFirst(ClaimTypes.NameIdentifier)?.Value;

                if (!int.TryParse(rawUserId, out var userId))
                {
                    context.Fail("Token user tidak valid.");
                    return;
                }

                using var scope = context.HttpContext.RequestServices.CreateScope();
                var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
                var user = await db.Users
                    .AsNoTracking()
                    .Where(x => x.Id == userId)
                    .Select(x => new
                    {
                        x.Active,
                        x.MustChangePassword,
                        x.LastPasswordChangedAt,
                        GroupActive = x.Group != null && x.Group.Active
                    })
                    .SingleOrDefaultAsync(context.HttpContext.RequestAborted);

                if (user == null || !user.Active || !user.GroupActive)
                {
                    context.Fail("User atau group sudah tidak aktif.");
                    return;
                }

                var tokenStamp = context.Principal?
                    .FindFirst(AuthClaimNames.PasswordChangedTicks)?.Value;
                if (!AuthTokenValidation.IsPasswordStampCurrent(user.LastPasswordChangedAt, tokenStamp))
                {
                    context.Fail("Token diterbitkan sebelum password terakhir diubah.");
                    return;
                }

                if (context.Principal?.Identity is ClaimsIdentity identity)
                {
                    foreach (var claim in identity.FindAll(AuthClaimNames.MustChangePassword).ToList())
                        identity.RemoveClaim(claim);

                    identity.AddClaim(new Claim(
                        AuthClaimNames.MustChangePassword,
                        user.MustChangePassword ? "true" : "false"));
                }
            }
        };
    });

builder.Services.AddAuthorization();

// ===== Live Chat (realtime) =====
builder.Services.AddSignalR();
builder.Services.AddSingleton<ChatPresenceTracker>();
builder.Services.AddSingleton<AuthUtility.Api.Presence.AppPresenceTracker>();

var configuredCorsOrigins = builder.Configuration
    .GetSection("Cors:Origins")
    .GetChildren()
    .Select(section => section.Value);

builder.Services.AddCors(options =>
{
    options.AddPolicy("Frontend", policy =>
    {
       FrontendCorsPolicy.Configure(policy, configuredCorsOrigins);
    });
});

var app = builder.Build();
if (migrateGisActive)
{
    await AuthUtility.Api.Gis.GisActiveLayerMigration.RunAsync(app.Services, app.Lifetime.ApplicationStopping);
    return;
}

// app.UseSwagger();
// app.UseSwaggerUI();

// if (app.Environment.IsDevelopment())
// {
//     app.UseSwagger();
//     app.UseSwaggerUI();
// }

if (app.Environment.IsDevelopment()
    || app.Environment.IsEnvironment("IoTTest"))
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

app.UseCors("Frontend");

app.UseExceptionHandler(errorApp =>
{
    errorApp.Run(async context =>
    {
        var feature = context.Features.Get<Microsoft.AspNetCore.Diagnostics.IExceptionHandlerFeature>();
        context.Response.StatusCode = StatusCodes.Status500InternalServerError;
        context.Response.ContentType = "application/json";
        var error = feature?.Error;

        app.Logger.LogError(
            error,
            "Unhandled exception. TraceId: {TraceId}",
            context.TraceIdentifier
        );

        await context.Response.WriteAsJsonAsync(new
        {
            message = "Terjadi kesalahan pada server.",
            detail = app.Environment.IsDevelopment()
                ? (error?.InnerException?.Message ?? error?.Message)
                : null,
            traceId = context.TraceIdentifier
        });
    });
});

app.UseAuthentication();
app.UseAuthorization();

// Only Sensus-generated image files are served from this upload root.
var sensusPhotoRoot = AuthUtility.Api.Sensus.SensusPhotoPolicy.Root(app.Environment);
Directory.CreateDirectory(sensusPhotoRoot);
app.UseStaticFiles(new StaticFileOptions
{
    FileProvider = new Microsoft.Extensions.FileProviders.PhysicalFileProvider(sensusPhotoRoot),
    RequestPath = "/uploads/sensus"
});

app.MapControllers();
app.MapHub<ChatHub>("/hubs/chat");
app.MapHub<AuthUtility.Api.Presence.PresenceHub>("/hubs/presence");
app.MapHub<AuthUtility.Api.IoT.PayloadInspectorHub>("/hubs/payload-inspector");

app.MapGet("/", () => Results.Redirect("/swagger"));

using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider
        .GetRequiredService<AppDbContext>();

    var hasher = scope.ServiceProvider
        .GetRequiredService<IPasswordHasher<UtlUser>>();

    if (await db.Database.CanConnectAsync())
    {
        await AuthUtility.Api.Sensus.SensusBusinessSetup.EnsureAsync(db);
        await AuthUtility.Api.Dashboards.DivisionDashboardMenuSync.EnsureAsync(db);
        await AuthUtility.Api.Presence.PresenceMenuSetup.EnsureAsync(db);
        if (await AuthUtility.Api.Sensus.SensusWebMenuSync.EnsureAsync(db))
            app.Logger.LogInformation("Menu web RNA telah disinkronkan ke UtlMenu untuk Management Menu dan Hak Akses.");

        await AuthUtility.Api.Users.UserAttributeSchema.EnsureAsync(db);

        var adminGroup = await db.Groups
            .FirstOrDefaultAsync(x => x.Code == "ADMIN");

        if (adminGroup != null)
        {
            var bootstrapUserId = builder.Configuration["BootstrapAdmin:UserId"] ?? "admin";
            var admin = await db.Users
                .FirstOrDefaultAsync(x => x.UserId == bootstrapUserId);

            var bootstrapPassword = builder.Configuration["BootstrapAdmin:Password"];

            if (admin == null && !string.IsNullOrWhiteSpace(bootstrapPassword))
            {
                var policyError = PasswordPolicy.Validate(bootstrapPassword);
                if (policyError != null)
                {
                    app.Logger.LogError(
                        "BootstrapAdmin:Password tidak memenuhi policy password: {Reason}. Admin bootstrap tidak dibuat.",
                        policyError);
                }
                else
                {
                    var u = new UtlUser
                    {
                        UserId = bootstrapUserId,
                        Name = builder.Configuration["BootstrapAdmin:Name"] ?? "Administrator",
                        Email = builder.Configuration["BootstrapAdmin:Email"] ?? "admin@local",
                        GroupId = adminGroup.Id,
                        Active = true,
                        MustChangePassword = true,
                        CreatedAt = DateTime.UtcNow
                    };

                    u.PasswordHash = hasher.HashPassword(u, bootstrapPassword);
                    db.Users.Add(u);
                    await db.SaveChangesAsync();
                }
            }
        }
    }
}

app.Run();
