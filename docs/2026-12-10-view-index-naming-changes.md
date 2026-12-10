# Database View Index & Naming Standardization

**Tanggal**: 2026-12-10  
**Migration File**: `sql/2026-12-10-iot-wad-view-indexes-and-naming.sql`

## Perubahan

### 1. Index pada Tabel Sumber

Regular view di PostgreSQL tidak bisa di-index karena hanya stored query. Solusi: tambahkan index pada tabel yang di-query view.

| Index Name | Table | Columns | Untuk View |
|------------|-------|---------|-----------|
| `idx_trnloggerrawdtl_logger_parameter_tanggal` | TrnLoggerRawDtl | LoggerId, ParameterId, TanggalSensor | vw_WadLoggerKalibrasi, monitoring views |
| `idx_trnloggerrawhdr_logger_receivedat` | TrnLoggerRawHdr | LoggerId, ReceivedAt DESC | vw_WadDashboard |
| `idx_mstsensorparameter_code` | MstSensorParameter | Code | Semua view yang join sensor parameter |
| `idx_mstkalibrasi_logger_parameter` | MstKalibrasi | LoggerId, ParameterId | vw_WadLoggerKalibrasi |
| `idx_mstlogger_code` | MstLogger | Code | Semua view yang join logger |

### 2. Standarisasi Nama View

Konvensi: `vw_<Domain><Purpose>`

| Nama Lama | Nama Baru | Alasan |
|-----------|-----------|--------|
| `vw_ECSMonCurahHujan` | `vw_WadMonCurahHujan` | Domain WAD, bukan ECS |
| `vw_ECSMonTmak` | `vw_WadMonTmak` | Domain WAD, bukan ECS |
| `vw_ECSMonTmat` | `vw_WadMonTmat` | Domain WAD, bukan ECS |
| `vw_ECSMonAllSensors` | `vw_WadMonAllSensors` | Domain WAD, bukan ECS |

### 3. Update Kode API

File yang diupdate:
- `src/AuthUtility.Api/Controllers/EcsController.cs`
- `src/AuthUtility.Api/Wad/WadHydrologyReader.cs`
- `src/AuthUtility.Api/Wad/WadMonitoringRules.cs`

Semua referensi `vw_ECSMon*` diganti menjadi `vw_WadMon*`.

## Cara Deploy

### Di Production (via DBeaver atau psql):

```bash
# Connect ke database helpdeskasd
psql -h 192.168.9.7 -p 5432 -U adminpkb -d helpdeskasd -f sql/2026-12-10-iot-wad-view-indexes-and-naming.sql
```

Atau copy-paste isi file migration ke DBeaver SQL Editor dan execute.

### Rollback (jika perlu):

Gunakan script rollback yang ada di komentar bagian bawah file migration.

## Verifikasi

Setelah migration, cek:

```sql
-- Cek index sudah terbuat
SELECT indexname, tablename 
FROM pg_indexes 
WHERE indexname LIKE 'idx_%' 
ORDER BY tablename;

-- Cek view sudah di-rename
SELECT viewname 
FROM pg_views 
WHERE viewname LIKE 'vw_WadMon%' 
ORDER BY viewname;

-- Test query performa
EXPLAIN ANALYZE 
SELECT * FROM "vw_WadMonCurahHujan" 
WHERE "TanggalSensor" >= CURRENT_DATE - INTERVAL '1 day';
```

## Expected Performance Improvement

Dengan index yang ditambahkan:
- Query monitoring dengan filter tanggal: **~5-10x lebih cepat**
- Join pada LoggerId: **~3-5x lebih cepat**
- Lookup ParameterCode: **~2-3x lebih cepat**

Estimasi berdasarkan data saat ini (634K+ records di TrnLoggerRawDtl).
