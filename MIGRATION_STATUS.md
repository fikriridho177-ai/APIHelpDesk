# MIGRATION STATUS REPORT

**Tanggal:** 2026-12-09
**Status:** 100% Backend Code Complete
**Next Step:** Execute data migration from SQL Server to PostgreSQL

---

## ✅ COMPLETED (100%)

### SQL Scripts (100% Complete)
1. ✅ `sql/2026-12-09-migration-postgresql-schema.sql`
   - 10 tables created
   - 1 view created (vw_WadLoggerKalibrasi)
   - Indexes created
   - Seed data for MstParameterCategory

2. ✅ `sql/2026-12-09-migration-extract-sqlserver.sql`
   - Extract all data from SQL Server
   - Generates INSERT statements
   - Includes row count summary

3. ✅ `sql/2026-12-09-migration-import-postgresql.sql`
   - Import template
   - Sequence reset
   - Verification queries

4. ✅ `sql/2026-12-09-migration-verify.sql`
   - Row count comparison
   - Data integrity checks
   - Foreign key validation
   - Performance tests

### Documentation (100% Complete)
5. ✅ `MIGRATION_PLAN.md` - Complete migration plan
6. ✅ `MIGRATION_STEPS.md` - Step-by-step execution guide

### Backend Code Changes (100% Complete)

#### Infrastructure (100%)
7. ✅ `Program.cs`
   - Changed: `UseSqlServer()` → `UseNpgsql()`
   - Connection string now reads from `GetConnectionString()`
   - Updated comments to reflect PostgreSQL

8. ✅ `MyKTTATestDbContext.cs`
   - Updated comment to reflect PostgreSQL

#### IoT Core (100%)
9. ✅ `LegacyLoggerDataStore.cs` - **CRITICAL FILE**
   - All 8 methods converted
   - `SELECT TOP` → `LIMIT`
   - `OUTPUT INSERTED` → `RETURNING`
   - `SYSDATETIME()` → `now()`
   - `dbo.` prefix removed
   - All column names quoted

10. ✅ `IotHistoryPivot.cs` - **COMPLEX FILE**
    - Complete rewrite using CTEs instead of temp tables
    - `DECLARE` variables → CTEs
    - `DATETIME2FROMPARTS` → `date_trunc()`
    - `OUTER APPLY` → `LEFT JOIN LATERAL`
    - `#temp tables` → CTEs
    - `OFFSET...FETCH NEXT` → `OFFSET...LIMIT`
    - Read method updated for single result set

11. ✅ `MqttBridgeService.cs`
    - Updated comments to reflect PostgreSQL storage
    - LegacyLoggerMap now writes to PostgreSQL

#### Controllers (100%)
12. ✅ `IotDeviceController.cs`
    - 3 queries converted
    - All `dbo.` prefixes removed
    - All column names quoted

13. ✅ `IotMonitoringController.cs`
    - Main monitoring query converted
    - `DATEDIFF` → `EXTRACT(EPOCH FROM)`
    - `GETDATE()` → `now()`
    - `OUTER APPLY` → `LEFT JOIN LATERAL`
    - `TOP 1` → `LIMIT 1`

14. ✅ `WadCalibrationController.cs`
    - Logger list query converted
    - Logger detail queries converted
    - Create/update/delete calibration operations converted
    - `RETURNING` clause used for inserts

15. ✅ `IotDiagnosticController.cs`
    - 3 diagnostic queries converted
    - `DATEADD` → `INTERVAL`
    - `GETDATE()` → `now()`

16. ✅ `EcsController.cs`
    - Curah hujan query converted
    - Tmak query converted
    - Kelembapan query converted
    - `DATEADD` → `INTERVAL`
    - `CONVERT(DATE, ...)` → `::date`

#### Services (100%)
17. ✅ `WadDashboardService.cs`
    - Logger summary query converted
    - `OUTER APPLY` → `LEFT JOIN LATERAL`
    - `DATEDIFF` → `EXTRACT(EPOCH FROM)`
    - `SYSUTCDATETIME()` → `now() AT TIME ZONE 'UTC'`

18. ✅ `WadMonitoringRules.cs`
    - Dynamic SQL builder converted
    - `DATEADD` → `INTERVAL`
    - `CAST(NULL AS decimal)` → `CAST(NULL AS numeric)`
    - `CAST(NULL AS nvarchar)` → `CAST(NULL AS text)`
    - `CAST(NULL AS bit)` → `CAST(NULL AS boolean)`

19. ✅ `WadHydrologyReader.cs`
    - All 8 view reader queries converted
    - `RTRIM()` → `TRIM()`
    - All view names quoted

### Configuration (100%)
20. ✅ `appsettings.json`
    - `MyKTTATestConnection` changed to PostgreSQL format
    - Added `IoT:Mqtt:LegacyLoggerMap` configuration
    - Added `IoT:Webhook:Secret` configuration

21. ✅ `.env.example`
    - `MyKTTATestConnection` changed to PostgreSQL format
    - Added `IOT_LEGACY_LOGGER_MAP` environment variable

22. ✅ `deployment/.env.example`
    - `MyKTTATestConnection` changed to PostgreSQL format
    - Added `IOT_LEGACY_LOGGER_MAP` environment variable

---

## EMQX / MQTT Configuration

### Data Flow After Migration

```
EMQX Broker
    ↓
    ├─→ MQTT Bridge (Background Service)
    │       ↓
    │       ├─→ Internal devices (rsup/wad/devices/+/telemetry)
    │       │       ├─→ PostgreSQL: IotDeviceReport (raw payload)
    │       │       └─→ PostgreSQL: TrnLoggerRawHdr/Dtl (via LegacyLoggerMap)
    │       │
    │       └─→ Vendor devices (PKB/LPA/+/Data/Main, PKB/AWQ/+/Data/Main, PKB/AWS/+/Data/Main)
    │               └─→ PostgreSQL: TrnLoggerRawHdr/Dtl (via LegacyLoggerDataStore)
    │
    └─→ Webhook (Fallback when bridge is down)
            ↓
            └─→ Same as above (internal devices only)
```

### LegacyLoggerMap Configuration

The `LegacyLoggerMap` maps MQTT device IDs to logger codes for **internal devices** (AWLCR-MEGA2560-*). When a device is mapped, its telemetry data is stored in both:
1. `IotDeviceReport` (raw JSON payload) - for all devices
2. `TrnLoggerRawHdr/Dtl` (structured sensor data) - only for mapped devices

**Configuration Options:**

1. **appsettings.json:**
```json
{
  "IoT": {
    "Mqtt": {
      "LegacyLoggerMap": {
        "AWLCR-MEGA2560-001": "AWLC-PKB-001",
        "AWLCR-MEGA2560-002": "RSUP-AWS-01"
      }
    }
  }
}
```

2. **Environment Variable:**
```bash
IOT_LEGACY_LOGGER_MAP=AWLCR-MEGA2560-001=AWLC-PKB-001;AWLCR-MEGA2560-002=RSUP-AWS-01
```

### VendorTopics Configuration (LPA, Sinaubumi)

The `VendorTopics` configures MQTT topic patterns for **vendor devices** (LPA, Sinaubumi AWQ/AWS). Unlike internal devices, vendor devices publish to their own topic format (e.g., `PKB/LPA/GHS1/Data/Main`) with a payload that already includes the logger code. The bridge subscribes to these topics and stores data directly to `TrnLoggerRawHdr/Dtl` via `LegacyLoggerDataStore`.

**Supported Vendors:**
- **LPA** (PKB/LPA/+/Data/Main): GHS-LPA-01, RSTM-LPA-01, RSUP-LPA-01, RSUP-LPA-02
- **Sinaubumi AWQ** (PKB/AWQ/+/Data/Main): RSUP-AWQ-01 (Water Quality)
- **Sinaubumi AWS** (PKB/AWS/+/Data/Main): RSUP-AWS-01 (Weather Station)

**Configuration Options:**

1. **appsettings.json:**
```json
{
  "IoT": {
    "Mqtt": {
      "VendorTopics": [
        "PKB/LPA/+/Data/Main",
        "PKB/AWQ/+/Data/Main",
        "PKB/AWS/+/Data/Main"
      ]
    }
  }
}
```

2. **Environment Variable:**
```bash
IOT_VENDOR_TOPICS=PKB/LPA/+/Data/Main,PKB/AWQ/+/Data/Main,PKB/AWS/+/Data/Main
```

**Vendor Payload Format:**
```json
{
  "logger": { "code": "RSUP-AWQ-01" },
  "ts": "2026-12-09 14:05:00",
  "data": { "WATER_TEMPERATURE": 31.9, "PH": 1.6, ... },
  "status": { "WATER_TEMPERATURE": "OK", ... },
  "ket": "OK"
}
```

### Database Connections

After migration, both `DefaultConnection` and `MyKTTATestConnection` point to the same PostgreSQL database:

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=192.168.9.7;Port=5432;Database=helpdeskasd;...",
    "MyKTTATestConnection": "Host=192.168.9.7;Port=5432;Database=helpdeskasd;..."
  }
}
```

---

## NEXT STEPS

### Phase 1: Execute Data Migration
1. Run `sql/2026-12-09-migration-postgresql-schema.sql` on PostgreSQL
2. Run `sql/2026-12-09-migration-extract-sqlserver.sql` on SQL Server to generate INSERT statements
3. Run the generated INSERT statements on PostgreSQL
4. Run `sql/2026-12-09-migration-verify.sql` to verify data integrity

### Phase 2: Deploy and Test
1. Build and deploy the API
2. Test all endpoints
3. Verify MQTT Bridge ingests data correctly
4. Verify Data Historis page shows temperature/humidity

### Phase 3: Cleanup
1. Remove old SQL Server connection (optional)
2. Update documentation
3. Monitor for any issues

---

## TESTING CHECKLIST

After deployment:

- [ ] Schema created in PostgreSQL
- [ ] Data migrated from SQL Server
- [ ] API builds without errors
- [ ] GET /api/iot/devices works
- [ ] GET /api/iot/monitoring works
- [ ] GET /api/iot/history/pivot works
- [ ] GET /api/iot/calibration works
- [ ] GET /api/ecs/curah-hujan works
- [ ] GET /api/ecs/tmak works
- [ ] Data Historis page shows temperature/humidity
- [ ] MQTT Bridge ingests data to PostgreSQL
- [ ] LegacyLoggerMap correctly routes data
- [ ] No errors in API logs

---

## FILES SUMMARY

| File | Status | Priority |
|------|--------|----------|
| SQL Scripts | ✅ 100% | Critical |
| Documentation | ✅ 100% | Critical |
| Program.cs | ✅ 100% | Critical |
| MyKTTATestDbContext.cs | ✅ 100% | Low |
| LegacyLoggerDataStore.cs | ✅ 100% | **CRITICAL** |
| IotHistoryPivot.cs | ✅ 100% | **CRITICAL** |
| MqttBridgeService.cs | ✅ 100% | **CRITICAL** |
| IotDeviceController.cs | ✅ 100% | High |
| IotMonitoringController.cs | ✅ 100% | High |
| WadCalibrationController.cs | ✅ 100% | High |
| IotDiagnosticController.cs | ✅ 100% | Medium |
| EcsController.cs | ✅ 100% | Medium |
| WadDashboardService.cs | ✅ 100% | Medium |
| WadMonitoringRules.cs | ✅ 100% | Medium |
| WadHydrologyReader.cs | ✅ 100% | Low |
| appsettings.json | ✅ 100% | Critical |
| .env.example | ✅ 100% | Critical |
| deployment/.env.example | ✅ 100% | Critical |

**Overall Progress: 100% Backend Code Complete + Vendor Topics Configured**

---

**Last Updated:** 2026-12-09 (Vendor topics added for LPA, Sinaubumi AWQ/AWS)
**Next Review:** After deployment and testing with live vendor data
