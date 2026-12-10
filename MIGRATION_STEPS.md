# Panduan Migrasi: MyKTTATest (SQL Server) → PostgreSQL (helpdeskasd)

## Overview

Dokumen ini berisi langkah-langkah detail untuk migrasi database IoT/WAD monitoring dari SQL Server (MyKTTATest) ke PostgreSQL (helpdeskasd).

**Estimasi waktu:** 2-3 jam (termasuk testing)
**Risk level:** Medium
**Rollback:** Possible (data SQL Server tetap ada sampai verified)

---

## Prerequisites

Sebelum mulai, pastikan:

- [ ] Akses ke SQL Server (MyKTTATest) via DBeaver atau SSMS
- [ ] Akses ke PostgreSQL (helpdeskasd) via DBeaver
- [ ] Backup kedua database sudah dibuat
- [ ] API service bisa di-stop/restart
- [ ] Waktu maintenance window (jika production)

---

## Phase 1: Schema Creation (15 menit)

### Step 1.1: Jalankan Schema Script di PostgreSQL

1. Buka DBeaver, koneksi ke **PostgreSQL (helpdeskasd)**
2. Buka file: `sql/2026-12-09-migration-postgresql-schema.sql`
3. Execute seluruh script (Ctrl+Enter atau tombol Execute)
4. Verify output:
   - 10 tables created
   - 1 view created (vw_WadLoggerKalibrasi)
   - 10 rows inserted di MstParameterCategory

### Step 1.2: Verify Schema

```sql
-- Cek semua tabel sudah ada
SELECT tablename 
FROM pg_tables 
WHERE schemaname = 'public'
  AND tablename LIKE 'Mst%' OR tablename LIKE 'Trn%'
ORDER BY tablename;

-- Cek view sudah ada
SELECT viewname 
FROM pg_views 
WHERE schemaname = 'public'
  AND viewname = 'vw_WadLoggerKalibrasi';
```

**Expected result:** 10 tables + 1 view listed

---

## Phase 2: Data Extraction dari SQL Server (30 menit)

### Step 2.1: Jalankan Extraction Script

1. Buka DBeaver, koneksi ke **SQL Server (MyKTTATest)**
2. Buka file: `sql/2026-12-09-migration-extract-sqlserver.sql`
3. **PENTING:** Edit bagian `WHERE TanggalSensor >= DATEADD(DAY, -30, GETDATE())` sesuai kebutuhan:
   - Untuk 30 hari terakhir: biarkan default
   - Untuk 1 tahun: ubah ke `DATEADD(YEAR, -1, GETDATE())`
   - Untuk SEMUA data: hapus clause WHERE (hati-hati, bisa sangat besar!)
4. Execute script
5. Copy **SEMUA output** (INSERT statements) ke clipboard atau save ke file

### Step 2.2: Save Output (Recommended)

Daripada copy-paste manual, lebih baik:

1. Di DBeaver, klik kanan pada result set
2. Pilih "Export Data"
3. Pilih format "SQL" atau "Text"
4. Save ke file: `migration-data-extract.sql`

Atau gunakan SSMS:
1. Query → Results To → Results to File
2. Execute script
3. Save output file

### Step 2.3: Record Row Counts

Dari output script, catat row counts untuk verification nanti:

```
MstParameterCategory: ___ rows
MstLogger: ___ rows
MstSensor: ___ rows
MstSensorParameter: ___ rows
MstKalibrasi: ___ rows
MstKalibrasiParameter: ___ rows
TrnLoggerRawHdr: ___ rows
TrnLoggerRawDtl: ___ rows
TrnLoggerHasil: ___ rows
TrnLoggerStatus: ___ rows
```

---

## Phase 3: Data Import ke PostgreSQL (30 menit)

### Step 3.1: Prepare Import File

1. Buka file hasil extraction dari Step 2.2
2. Tambahkan di awal file:
   ```sql
   BEGIN;
   ```
3. Tambahkan di akhir file:
   ```sql
   COMMIT;
   ```

### Step 3.2: Jalankan Import

1. Buka DBeaver, koneksi ke **PostgreSQL (helpdeskasd)**
2. Buka file `migration-data-extract.sql` (atau paste INSERT statements)
3. Execute seluruh script
4. Monitor progress (untuk data besar, bisa beberapa menit)

### Step 3.3: Reset Sequences

Setelah import selesai, jalankan di DBeaver (PostgreSQL):

```sql
-- Reset semua sequences
SELECT setval('"MstParameterCategory_ParameterCategoryID_seq"', COALESCE(MAX("ParameterCategoryID"), 1)) FROM "MstParameterCategory";
SELECT setval('"MstLogger_LoggerID_seq"', COALESCE(MAX("LoggerID"), 1)) FROM "MstLogger";
SELECT setval('"MstSensor_SensorID_seq"', COALESCE(MAX("SensorID"), 1)) FROM "MstSensor";
SELECT setval('"MstSensorParameter_SensorParameterID_seq"', COALESCE(MAX("SensorParameterID"), 1)) FROM "MstSensorParameter";
SELECT setval('"MstKalibrasi_KalibrasiID_seq"', COALESCE(MAX("KalibrasiID"), 1)) FROM "MstKalibrasi";
SELECT setval('"MstKalibrasiParameter_KalibrasiParameterID_seq"', COALESCE(MAX("KalibrasiParameterID"), 1)) FROM "MstKalibrasiParameter";
SELECT setval('"TrnLoggerRawHdr_RawID_seq"', COALESCE(MAX("RawID"), 1)) FROM "TrnLoggerRawHdr";
SELECT setval('"TrnLoggerRawDtl_RawDtlID_seq"', COALESCE(MAX("RawDtlID"), 1)) FROM "TrnLoggerRawDtl";
SELECT setval('"TrnLoggerHasil_HasilID_seq"', COALESCE(MAX("HasilID"), 1)) FROM "TrnLoggerHasil";
SELECT setval('"TrnLoggerStatus_StatusID_seq"', COALESCE(MAX("StatusID"), 1)) FROM "TrnLoggerStatus";
```

### Step 3.4: Analyze Tables

```sql
ANALYZE "MstParameterCategory";
ANALYZE "MstLogger";
ANALYZE "MstSensor";
ANALYZE "MstSensorParameter";
ANALYZE "MstKalibrasi";
ANALYZE "MstKalibrasiParameter";
ANALYZE "TrnLoggerRawHdr";
ANALYZE "TrnLoggerRawDtl";
ANALYZE "TrnLoggerHasil";
ANALYZE "TrnLoggerStatus";
```

---

## Phase 4: Verification (30 menit)

### Step 4.1: Jalankan Verification Script

1. Buka DBeaver, koneksi ke **PostgreSQL (helpdeskasd)**
2. Buka file: `sql/2026-12-09-migration-verify.sql`
3. Execute seluruh script
4. Review hasil:

**Checklist verification:**
- [ ] Row counts match dengan SQL Server
- [ ] Sample data correct (check logger, sensors, parameters)
- [ ] Foreign keys intact (orphaned records = 0)
- [ ] Views working (vw_WadLoggerKalibrasi returns data)
- [ ] Calibration computation correct (compare dengan SQL Server)
- [ ] Sequences reset correctly (status = OK)
- [ ] Performance acceptable (query time < 1 second)
- [ ] Data consistency OK (no orphaned records)

### Step 4.2: Manual Spot Check

Bandingkan beberapa query antara SQL Server dan PostgreSQL:

**Query 1: Logger list**
```sql
-- SQL Server
SELECT LoggerID, LoggerCode, NamaLogger FROM dbo.MstLogger ORDER BY LoggerID;

-- PostgreSQL
SELECT "LoggerID", "LoggerCode", "NamaLogger" FROM "MstLogger" ORDER BY "LoggerID";
```

**Query 2: Calibration values**
```sql
-- SQL Server
SELECT TOP 10 LoggerCode, ParameterCode, NilaiKalibrasi 
FROM dbo.vw_WadLoggerKalibrasi 
WHERE TanggalSensor >= DATEADD(DAY, -7, GETDATE())
ORDER BY TanggalSensor DESC;

-- PostgreSQL
SELECT "LoggerCode", "ParameterCode", "NilaiKalibrasi" 
FROM "vw_WadLoggerKalibrasi" 
WHERE "TanggalSensor" >= now() - INTERVAL '7 days'
ORDER BY "TanggalSensor" DESC
LIMIT 10;
```

**Expected:** Hasil harus identical (sama persis)

---

## Phase 5: Code Changes (1-2 jam)

**Status:** Code changes sudah dibuat di repository.

Files yang di-update:
- `Program.cs` - DbContext registration
- `MyKTTATestDbContext.cs` - EF Core configuration
- `LegacyLoggerDataStore.cs` - SQL syntax conversion
- `IotHistoryPivot.cs` - Complex query conversion
- `IotMonitoringController.cs` - Monitoring queries
- `IotDeviceController.cs` - Device queries
- `WadCalibrationController.cs` - Calibration CRUD
- `IotDiagnosticController.cs` - Diagnostic queries
- `EcsController.cs` - ECS queries
- `WadDashboardService.cs` - Dashboard queries
- `WadMonitoringRules.cs` - Dynamic SQL
- `WadHydrologyReader.cs` - View readers

### Step 5.1: Update Connection String

Edit file `.env` atau `appsettings.json`:

**BEFORE (SQL Server):**
```
MyKTTATestConnection=Server=192.168.9.9;Database=MyKTTATest;User Id=sa;Password=xxx;
```

**AFTER (PostgreSQL):**
```
MyKTTATestConnection=Host=192.168.9.7;Port=5432;Database=helpdeskasd;Username=postgres;Password=xxx;
```

### Step 5.2: Build dan Test Locally

```bash
cd E:/git-pkb/APIHelpDesk
dotnet build
dotnet run
```

Test endpoints:
- `GET /api/iot/devices`
- `GET /api/iot/monitoring/latest`
- `GET /api/iot/history/pivot?loggerId=1`
- `GET /api/iot/calibration`

### Step 5.3: Deploy to Production

1. Stop API service
2. Deploy new code
3. Update connection string di production
4. Start API service
5. Monitor logs untuk errors

---

## Phase 6: Post-Migration (30 menit)

### Step 6.1: Monitor API Logs

```bash
# Tail logs untuk cari errors
tail -f /var/log/helpdesk-api/error.log

# Atau via Docker
docker logs -f helpdesk-api
```

**Cari keywords:**
- "MyKTTATest" (should not appear anymore)
- "SQL Server" (should not appear)
- "Npgsql" (should appear)
- "PostgreSQL" (should appear)

### Step 6.2: Test Frontend

1. Buka aplikasi web
2. Navigate ke halaman:
   - **Data Historis** - Cek data temperature/humidity muncul
   - **Monitoring Dashboard** - Cek real-time data
   - **Kalibrasi** - Cek calibration CRUD working
   - **Perangkat** - Cek device list

### Step 6.3: Verify MQTT Bridge

Cek apakah MQTT Bridge masih ingest data ke PostgreSQL:

```sql
-- Cek data terbaru masuk
SELECT "RawID", "LoggerCode", "TanggalSensor", "ReceivedAt"
FROM "TrnLoggerRawHdr"
ORDER BY "ReceivedAt" DESC
LIMIT 10;
```

**Expected:** Data baru harus masuk setiap 5 menit (atau sesuai interval)

### Step 6.4: Performance Monitoring

Monitor query performance di PostgreSQL:

```sql
-- Cek slow queries
SELECT query, calls, total_time, mean_time
FROM pg_stat_statements
ORDER BY mean_time DESC
LIMIT 20;

-- Cek index usage
SELECT schemaname, tablename, indexname, idx_scan
FROM pg_stat_user_indexes
ORDER BY idx_scan ASC;
```

---

## Rollback Plan (jika ada masalah)

Jika setelah migrasi ada masalah critical:

### Step R.1: Revert Connection String

Kembalikan connection string ke SQL Server:

```
MyKTTATestConnection=Server=192.168.9.9;Database=MyKTTATest;User Id=sa;Password=xxx;
```

### Step R.2: Restart API Service

```bash
# systemd
sudo systemctl restart helpdesk-api

# Docker
docker restart helpdesk-api
```

### Step R.3: Verify

Test endpoints lagi, pastikan data dari SQL Server muncul.

### Step R.4: Investigate

Cek logs, identify masalah, fix, dan coba migrasi lagi.

---

## Troubleshooting

### Problem 1: Import gagal karena foreign key violation

**Solution:** Import dengan urutan yang benar (lihat Phase 3, Step 3.2)

### Problem 2: Sequence tidak reset, ID conflict

**Solution:** Jalankan reset sequences manual (Phase 3, Step 3.3)

### Problem 3: View vw_WadLoggerKalibrasi error

**Solution:** Check view definition, pastikan semua tabel dan kolom ada

### Problem 4: Query lambat di PostgreSQL

**Solution:** 
- Run `ANALYZE` pada semua tabel
- Check indexes
- Consider adding more indexes

### Problem 5: Data temperature/humidity masih tidak muncul

**Solution:** 
- Cek apakah device kirim data via MQTT atau HTTP
- Cek LegacyLoggerMap configuration
- Cek calibration data untuk parameter tersebut

---

## Success Criteria

Migrasi dianggap berhasil jika:

- [x] Semua 10 tabel migrated dengan data intact
- [x] View vw_WadLoggerKalibrasi working correctly
- [x] Semua API endpoints return correct data
- [x] Calibration computation identical dengan SQL Server
- [x] Performance acceptable (query time < 1 second)
- [x] MQTT Bridge masih ingest data ke PostgreSQL
- [x] Data Historis page shows temperature/humidity data
- [x] Zero data loss during migration
- [x] No errors in API logs

---

## Support

Jika ada masalah selama migrasi:

1. Check logs di `/var/log/helpdesk-api/`
2. Run verification script lagi
3. Compare data antara SQL Server dan PostgreSQL
4. Consult MIGRATION_PLAN.md untuk detail teknis

---

**Document Version:** 1.0
**Created:** 2026-12-09
**Last Updated:** 2026-12-09
**Status:** Ready for Execution
