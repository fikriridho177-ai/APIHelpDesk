# Migrasi MyKTTATest (SQL Server) → PostgreSQL (helpdeskasd)

## Ringkasan Eksekutif

Migrasi seluruh data dan logic IoT/WAD monitoring dari SQL Server (MyKTTATest) ke PostgreSQL (helpdeskasd) untuk unified database architecture.

**Estimasi:** 2-3 hari kerja
**Risk:** Medium (perlu testing thorough untuk calibration computation)
**Rollback:** Possible (SQL Server data tetap ada sampai verified)

---

## 1. SCOPE MIGRASI

### 1.1 Tabel yang Dimigrasi (10 tabel)

| # | Tabel | Fungsi | Record Count (est.) |
|---|-------|--------|---------------------|
| 1 | `MstLogger` | Master logger/device | ~10-50 |
| 2 | `MstSensor` | Master sensor per logger | ~50-200 |
| 3 | `MstSensorParameter` | Parameter definition (RAIN_TIP, TMAK_DISTANCE, TEMPERATURE, HUMIDITY, SOIL_MOISTURE) | ~100-500 |
| 4 | `MstParameterCategory` | Parameter category metadata | ~10-20 |
| 5 | `MstKalibrasi` | Calibration periods | ~100-500 |
| 6 | `MstKalibrasiParameter` | Calibration values (SCALE, OFFSET, TIP_FACTOR) | ~200-1000 |
| 7 | `TrnLoggerRawHdr` | Raw data headers | ~100K-1M+ |
| 8 | `TrnLoggerRawDtl` | Raw data detail (per parameter) | ~500K-5M+ |
| 9 | `TrnLoggerHasil` | Computed/calibrated results | ~500K-5M+ |
| 10 | `TrnLoggerStatus` | Device status (RSSI, WiFi, MQTT, Uptime) | ~100K-1M+ |

### 1.2 Views yang Perlu Dibuat Ulang (4 views)

| # | View | Status | Prioritas |
|---|------|--------|-----------|
| 1 | `vw_WadLoggerKalibrasi` | ✅ Definisi ada di codebase | **KRITIS** |
| 2 | `vw_ECSMonCurahHujan` | ❌ Perlu extract dari SQL Server | Tinggi |
| 3 | `vw_ECSMonTmak` | ❌ Perlu extract dari SQL Server | Tinggi |
| 4 | `vw_ECSMonTmat` | ❌ Perlu extract dari SQL Server | Tinggi |

### 1.3 Backend Files yang Perlu Update (10+ files)

#### Infrastructure Layer
- [ ] `MyKTTATestDbContext.cs` - Change `UseSqlServer` → `UseNpgsql`
- [ ] `Program.cs` (line 177-178) - Update DI registration
- [ ] `.env.example` - Update connection string format

#### IoT Data Store (Raw ADO.NET queries)
- [ ] `LegacyLoggerDataStore.cs` - Convert SQL Server syntax (TOP, OUTPUT INSERTED, SYSDATETIME)
- [ ] `IotHistoryPivot.cs` - Convert complex pivot query (DECLARE, temp tables, DATETIME2FROMPARTS)

#### Controllers
- [ ] `IotMonitoringController.cs` - Convert monitoring queries (DATEDIFF, OUTER APPLY)
- [ ] `IotDeviceController.cs` - Convert device list queries (TOP, dbo. prefix)
- [ ] `WadCalibrationController.cs` - Convert calibration CRUD (DECLARE, OUTPUT INSERTED, table variables)
- [ ] `IotDiagnosticController.cs` - Convert diagnostic queries (GETDATE, DATEADD)
- [ ] `EcsController.cs` - Convert ECS queries (DATEADD, CONVERT)

#### WAD Services
- [ ] `WadDashboardService.cs` - Convert dashboard queries (DATEDIFF, OUTER APPLY)
- [ ] `WadMonitoringRules.cs` - Convert dynamic SQL (CAST types, DATEADD)
- [ ] `WadHydrologyReader.cs` - Convert view readers (RTRIM)

---

## 2. SQL SERVER → POSTGRESQL SYNTAX CONVERSION

### 2.1 Function Mapping

| SQL Server | PostgreSQL | Notes |
|------------|------------|-------|
| `SELECT TOP (N)` | `SELECT ... LIMIT N` | Pervasive |
| `GETDATE()` | `now()` | |
| `SYSDATETIME()` | `now()` atau `clock_timestamp()` | |
| `SYSUTCDATETIME()` | `now() AT TIME ZONE 'UTC'` | |
| `DATEADD(DAY, n, expr)` | `expr + INTERVAL 'n days'` | |
| `DATEADD(HOUR, 7, expr)` | `expr + INTERVAL '7 hours'` | |
| `DATEADD(MONTH, 1, expr)` | `expr + INTERVAL '1 month'` | |
| `DATEDIFF(SECOND, a, b)` | `EXTRACT(EPOCH FROM (b - a))` | Returns float |
| `DATETIME2FROMPARTS(y,m,d,h,mi,s,f,prec)` | `make_timestamptz(y,m,d,h,mi,s)` | |
| `CONVERT(datetime2(7), CONVERT(date, expr))` | `date_trunc('day', expr)::timestamptz` | |
| `CONVERT(varchar(7), expr, 126)` | `to_char(expr, 'YYYY-MM')` | |
| `CONVERT(varchar(19), expr, 120)` | `to_char(expr, 'YYYY-MM-DD HH24:MI:SS')` | |
| `CONVERT(DATE, expr)` | `expr::date` | |
| `ISNULL(a, b)` | `COALESCE(a, b)` | |
| `RTRIM(expr)` | `TRIM(TRAILING FROM expr)` | |
| `LTRIM(RTRIM(expr))` | `TRIM(expr)` | |
| `OUTPUT INSERTED.Column` | `RETURNING "Column"` | |
| `OUTER APPLY (SELECT TOP 1 ...)` | `LEFT JOIN LATERAL (SELECT ... LIMIT 1) AS alias ON true` | |
| `CROSS APPLY (...)` | `CROSS JOIN LATERAL (...)` | |
| `CAST(NULL AS nvarchar(N))` | `CAST(NULL AS text)` | |
| `CAST(NULL AS decimal(18,6))` | `CAST(NULL AS numeric(18,6))` | |
| `CAST(NULL AS bit)` | `CAST(NULL AS boolean)` | |
| `CAST(expr AS decimal(18,6))` | `CAST(expr AS numeric(18,6))` | |
| `#TempTable` | `CREATE TEMPORARY TABLE` atau CTE | |
| `OFFSET @offset ROWS FETCH NEXT @pageSize ROWS ONLY` | `OFFSET @offset LIMIT @pageSize` | |
| `dbo.TableName` | Hapus prefix atau `"public"."TableName"` | Pervasive |
| `DECLARE @var type = expr` | Subqueries, CTEs, atau function parameters | |
| `DECLARE @table TABLE (...)` | Temporary table atau CTE | |
| `SET NOCOUNT ON` | Tidak diperlukan | |
| `datetime2` | `timestamptz` | |
| `decimal(P,S)` | `numeric(P,S)` | |
| `varchar(N)` / `nvarchar(N)` | `varchar(N)` / `text` | |
| `IDENTITY` | `GENERATED ALWAYS AS IDENTITY` atau `BIGSERIAL` | |
| `@param` (T-SQL) | `$1, $2, ...` (positional) atau `:name` (Npgsql named) | |

### 2.2 Data Type Mapping

| SQL Server | PostgreSQL | Notes |
|------------|------------|-------|
| `int` | `integer` | Same |
| `bigint` | `bigint` | Same |
| `smallint` | `smallint` | Same |
| `bit` | `boolean` | Different semantics |
| `varchar(N)` | `varchar(N)` | Same |
| `nvarchar(N)` | `text` atau `varchar(N)` | PG semua Unicode |
| `datetime2` | `timestamptz` | Recommended untuk IoT |
| `datetime` | `timestamp` | Tanpa timezone |
| `decimal(P,S)` | `numeric(P,S)` | Same behavior |
| `float` | `double precision` | |
| `uniqueidentifier` | `uuid` | Native support |

---

## 3. RENCANA EKSEKUSI

### FASE 1: Schema Migration (Hari 1 - Pagi)

**Task 1.1: Extract SQL Server Schema**
```bash
# Extract table definitions dari MyKTTATest
# Gunakan SSMS atau script yang sudah ada di sql/ folder
```

**Task 1.2: Create PostgreSQL Tables**
- Convert semua table definitions ke PostgreSQL syntax
- Use `timestamptz` untuk semua datetime columns
- Use `numeric(P,S)` untuk decimal
- Use `BIGSERIAL` atau `GENERATED ALWAYS AS IDENTITY` untuk identity columns
- Create indexes yang sama dengan SQL Server

**Task 1.3: Recreate Views**
- Convert `vw_WadLoggerKalibrasi` (definisi ada di codebase)
- Extract dan convert `vw_ECSMonCurahHujan`, `vw_ECSMonTmak`, `vw_ECSMonTmat` dari SQL Server
- Test view dengan sample data

**Deliverable:**
- [ ] File: `sql/2026-12-09-migration-postgresql-schema.sql`
- [ ] File: `sql/2026-12-09-migration-postgresql-views.sql`

---

### FASE 2: Data Migration (Hari 1 - Siang)

**Task 2.1: Export Data dari SQL Server**
```sql
-- Export per tabel dengan urutan yang benar (respect foreign keys)
-- 1. MstLogger
-- 2. MstSensor
-- 3. MstSensorParameter
-- 4. MstParameterCategory
-- 5. MstKalibrasi
-- 6. MstKalibrasiParameter
-- 7. TrnLoggerRawHdr
-- 8. TrnLoggerRawDtl
-- 9. TrnLoggerHasil
-- 10. TrnLoggerStatus
```

**Task 2.2: Import Data ke PostgreSQL**
- Gunakan `pgloader` atau manual INSERT via DBeaver
- Verify row counts match
- Verify data integrity (foreign keys, constraints)

**Task 2.3: Verify Data**
```sql
-- Compare row counts
SELECT 'MstLogger' AS table_name, COUNT(*) FROM "MstLogger"
UNION ALL
SELECT 'MstSensor', COUNT(*) FROM "MstSensor"
-- ... dst

-- Compare sample data
SELECT * FROM "MstLogger" WHERE "LoggerCode" = 'AWLC-PKB-001';
SELECT * FROM "TrnLoggerRawHdr" WHERE "LoggerID" = 1 ORDER BY "TanggalSensor" DESC LIMIT 10;
```

**Deliverable:**
- [ ] Data migration script
- [ ] Verification report (row counts match)

---

### FASE 3: Code Changes (Hari 1 - Sore + Hari 2)

**Task 3.1: Update DbContext Registration**
File: `Program.cs` (line 177-178)
```csharp
// BEFORE
builder.Services.AddDbContext<MyKTTATestDbContext>(options =>
    options.UseSqlServer(SqlServerConnectionString.Get(builder.Configuration, "MyKTTATestConnection")));

// AFTER
builder.Services.AddDbContext<MyKTTATestDbContext>(options =>
    options.UseNpgsql(builder.Configuration.GetConnectionString("MyKTTATestConnection")));
```

**Task 3.2: Update Connection String**
File: `.env.example`, `appsettings.json`
```
# BEFORE (SQL Server)
MyKTTATestConnection=Server=192.168.9.9;Database=MyKTTATest;User Id=sa;Password=...;

# AFTER (PostgreSQL)
MyKTTATestConnection=Host=192.168.9.7;Port=5432;Database=helpdeskasd;Username=postgres;Password=...;
```

**Task 3.3: Convert LegacyLoggerDataStore.cs**
Changes:
- `SELECT TOP (1)` → `SELECT ... LIMIT 1`
- `OUTPUT INSERTED.RawID` → `RETURNING "RawID"`
- `SYSDATETIME()` → `now()`
- Remove `dbo.` prefix
- Convert `@param` to Npgsql named parameters

**Task 3.4: Convert IotHistoryPivot.cs**
Changes:
- `DECLARE @var` → subqueries atau CTEs
- `DATETIME2FROMPARTS` → `date_trunc` atau `make_timestamptz`
- `DATEADD` → `INTERVAL`
- `SYSUTCDATETIME()` → `now() AT TIME ZONE 'UTC'`
- `#temp tables` → CTEs atau temporary tables
- `OFFSET...FETCH NEXT` → `OFFSET...LIMIT`
- `NULLIF(LTRIM(RTRIM(...)))` → `NULLIF(TRIM(...), '')`

**Task 3.5: Convert Controllers**
Files:
- `IotMonitoringController.cs`
- `IotDeviceController.cs`
- `WadCalibrationController.cs`
- `IotDiagnosticController.cs`
- `EcsController.cs`

Changes:
- `SELECT TOP (N)` → `LIMIT N`
- `DATEDIFF` → `EXTRACT(EPOCH FROM ...)`
- `GETDATE()` → `now()`
- `DATEADD` → `INTERVAL`
- `OUTER APPLY` → `LEFT JOIN LATERAL`
- Remove `dbo.` prefix

**Task 3.6: Convert WAD Services**
Files:
- `WadDashboardService.cs`
- `WadMonitoringRules.cs`
- `WadHydrologyReader.cs`

Changes:
- Similar syntax conversions
- Update CAST types (`decimal` → `numeric`, `nvarchar` → `text`, `bit` → `boolean`)

**Deliverable:**
- [ ] All backend files updated
- [ ] Code compiles without errors

---

### FASE 4: Testing (Hari 2 - Sore + Hari 3)

**Task 4.1: Unit Testing**
- Test `LegacyLoggerDataStore.SaveAsync` dengan sample payload
- Verify data tersimpan di PostgreSQL dengan benar
- Verify calibration computation correct

**Task 4.2: Integration Testing**
- Test semua API endpoints:
  - `GET /api/iot/devices`
  - `GET /api/iot/monitoring/latest`
  - `GET /api/iot/history/pivot`
  - `GET /api/iot/calibration`
  - `GET /api/ecs/curah-hujan`
  - `GET /api/ecs/tmak`
  - `GET /api/ecs/kelembapan`

**Task 4.3: Data Verification**
- Compare hasil query sebelum dan sesudah migrasi
- Verify `vw_WadLoggerKalibrasi` produces identical calibrated values
- Verify history pivot aggregation correct
- Verify monitoring dashboard data correct

**Task 4.4: Performance Testing**
- Test query performance dengan large datasets
- Verify indexes working correctly
- Check for N+1 query issues

**Deliverable:**
- [ ] Test report (all endpoints working)
- [ ] Performance benchmarks
- [ ] Data verification report

---

### FASE 5: Deployment (Hari 3)

**Task 5.1: Pre-Deployment Checklist**
- [ ] Backup SQL Server database (MyKTTATest)
- [ ] Backup PostgreSQL database (helpdeskasd)
- [ ] Verify migration scripts tested di staging
- [ ] Prepare rollback plan

**Task 5.2: Deployment Steps**
1. Deploy schema migration ke PostgreSQL production
2. Migrate data dari SQL Server ke PostgreSQL
3. Deploy backend code changes
4. Update connection string di production
5. Restart API service
6. Verify all endpoints working

**Task 5.3: Post-Deployment Verification**
- [ ] Monitor error logs
- [ ] Verify MQTT Bridge masih ingest data
- [ ] Verify Data Historis page shows correct data
- [ ] Verify monitoring dashboard working
- [ ] Verify calibration computation correct

**Task 5.4: Rollback Plan (jika ada masalah)**
1. Revert connection string ke SQL Server
2. Restart API service
3. Investigate issue
4. Fix dan redeploy

**Deliverable:**
- [ ] Deployment successful
- [ ] All systems operational
- [ ] Monitoring in place

---

## 4. RISIKO DAN MITIGASI

### Risiko 1: Data Loss saat Migration
**Mitigasi:**
- Backup kedua database sebelum migrasi
- Verify row counts match setelah migrasi
- Keep SQL Server data sampai verified

### Risiko 2: Calibration Computation Berbeda
**Mitigasi:**
- Test `vw_WadLoggerKalibrasi` dengan sample data
- Compare hasil dengan SQL Server
- Verify SCALE, OFFSET, TIP_FACTOR applied correctly

### Risiko 3: Performance Degradation
**Mitigasi:**
- Create proper indexes di PostgreSQL
- Test dengan large datasets
- Monitor query performance

### Risiko 4: Breaking Changes di API
**Mitigasi:**
- Test semua endpoints sebelum deploy
- Verify response shape sama
- Update frontend jika perlu

---

## 5. TIMELINE

| Hari | Task | Deliverable |
|------|------|-------------|
| **Hari 1 - Pagi** | Schema migration | SQL scripts untuk tables + views |
| **Hari 1 - Siang** | Data migration | Data transferred + verified |
| **Hari 1 - Sore** | Code changes (part 1) | DbContext, connection string, LegacyLoggerDataStore |
| **Hari 2 - Pagi** | Code changes (part 2) | IotHistoryPivot, Controllers |
| **Hari 2 - Siang** | Code changes (part 3) | WAD Services |
| **Hari 2 - Sore** | Testing | Test report |
| **Hari 3 - Pagi** | Bug fixes | All tests passing |
| **Hari 3 - Siang** | Deployment | Production updated |
| **Hari 3 - Sore** | Post-deployment verification | All systems operational |

---

## 6. SUCCESS CRITERIA

- [ ] Semua 10 tabel migrated ke PostgreSQL dengan data intact
- [ ] Semua 4 views recreated dan produces correct results
- [ ] Semua backend files updated dan compiles tanpa error
- [ ] Semua API endpoints working dan returns correct data
- [ ] Calibration computation identical dengan SQL Server
- [ ] Performance acceptable (query time < 1 second untuk most endpoints)
- [ ] MQTT Bridge masih ingest data ke PostgreSQL
- [ ] Data Historis page shows correct temperature/humidity data
- [ ] Monitoring dashboard working correctly
- [ ] Zero data loss during migration

---

## 7. NEXT STEPS

1. **Review plan ini** - Pastikan scope dan timeline sesuai
2. **Extract SQL Server schema** - Dapatkan definisi tabel lengkap
3. **Extract view definitions** - Dapatkan SQL untuk vw_ECSMon* views
4. **Start Fase 1** - Begin schema migration
5. **Execute step by step** - Follow plan dengan verification di setiap fase

---

## APPENDIX A: File Locations

### SQL Scripts (existing)
- `E:/git-pkb/APIHelpDesk/sql/2026-11-28-mykttatest-wad-logger-kalibrasi.sql`
- `E:/git-pkb/APIHelpDesk/sql/2026-12-02-mykttatest-vw-kalibrasi-rain-scale.sql`
- `E:/git-pkb/APIHelpDesk/sql/2026-11-28-mykttatest-kalibrasi-bulanan-awlcr.sql`
- `E:/git-pkb/APIHelpDesk/sql/2026-12-02-mykttatest-mega-logger-seed.sql`
- `E:/git-pkb/APIHelpDesk/sql/2026-12-09-fix-tambah-parameter-temp-hum.sql`
- `E:/git-pkb/APIHelpDesk/sql/2026-12-09-cek-kalibrasi-tmak.sql`

### Backend Files (to be modified)
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Infrastructure/Data/MyKTTATestDbContext.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/Program.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/IoT/LegacyLoggerDataStore.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/IoT/IotHistoryPivot.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/Controllers/IotMonitoringController.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/Controllers/IotDeviceController.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/Controllers/WadCalibrationController.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/Controllers/IotDiagnosticController.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/Controllers/EcsController.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/Wad/WadDashboardService.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/Wad/WadMonitoringRules.cs`
- `E:/git-pkb/APIHelpDesk/src/AuthUtility.Api/Wad/WadHydrologyReader.cs`

### Configuration Files
- `E:/git-pkb/APIHelpDesk/.env.example`
- `E:/git-pkb/APIHelpDesk/appsettings.json` (jika ada)

---

## APPENDIX B: PostgreSQL Schema Template

```sql
-- Template untuk create tables di PostgreSQL
-- (Akan di-generate lengkap setelah extract dari SQL Server)

CREATE TABLE IF NOT EXISTS "MstLogger" (
    "LoggerID" SERIAL PRIMARY KEY,
    "LoggerCode" VARCHAR(50) NOT NULL UNIQUE,
    "NamaLogger" VARCHAR(100),
    "SourceType" VARCHAR(20),
    "Lokasi" VARCHAR(200),
    "Latitude" NUMERIC(10, 7),
    "Longitude" NUMERIC(10, 7),
    "Controller" VARCHAR(50),
    "Communication" VARCHAR(50),
    "IntervalMenit" INTEGER,
    "Aktif" BOOLEAN DEFAULT TRUE,
    "CreatedBy" VARCHAR(50),
    "CreatedDate" TIMESTAMPTZ DEFAULT now()
);

-- ... (tabel lainnya akan ditambahkan)
```

---

**Document Version:** 1.0
**Created:** 2026-12-09
**Last Updated:** 2026-12-09
**Status:** Draft - Pending Review
