# Fix vw_WadMonTmat Parameter - 2026-12-10

**Tanggal**: 2026-12-10  
**Migration File**: `sql/2026-12-10-fix-vw-wadmonTmat-parameter.sql`  
**Status**: ✅ Applied to production

## Masalah

View `vw_WadMonTmat` sebelumnya membaca parameter yang **salah**:

```sql
-- SEBELUM (SALAH)
WHERE k."ParameterCode" IN (
    'TEMPERATURE',        -- Suhu udara
    'WATER_TEMPERATURE',  -- Suhu air
    'LPA_BOX_TEMP',       -- Suhu box LPA
    'LPA_SOIL_TEMP'       -- Suhu tanah
)
```

**Tmat = Tinggi Muka Air Tanah** (groundwater level), bukan suhu!

## Solusi

View di-recreate untuk membaca parameter yang benar:

```sql
-- SESUDAH (BENAR)
WHERE k."ParameterCode" = 'LPA_TMAT'  -- Tinggi Muka Air Tanah (cm)
```

## Parameter yang Benar

| Parameter | Nama | Satuan | Keterangan |
|-----------|------|--------|------------|
| `LPA_TMAT` | Tinggi Muka Air Tanah | cm | Groundwater level dari LPA devices |

### Parameter Lain (untuk referensi)

| Parameter | Nama | Satuan | Digunakan di |
|-----------|------|--------|--------------|
| `SOIL_MOISTURE` | Kelembapan Tanah | % | API `/api/ecs/kelembapan` |
| `LPA_SM` | Kelembapan Tanah LPA | % | (jika ada) |
| `HUMIDITY` | Kelembapan Udara | % | (jika ada) |
| `TEMPERATURE` | Suhu Udara | °C | vw_WadMonSuhu (jika dibuat) |
| `WATER_TEMPERATURE` | Suhu Air | °C | (jika ada) |
| `LPA_BOX_TEMP` | Suhu Box LPA | °C | (jika ada) |
| `LPA_SOIL_TEMP` | Suhu Tanah LPA | °C | (jika ada) |

## Data Aktual (setelah fix)

```
Total rows: 13,505
Date range: 2026-09-17 s/d 2026-12-09
Avg level: -29.50 cm (dari permukaan tanah)

Per logger:
- GHS-LPA-01:  3,071 readings, avg -30.33 cm
- RSTM-LPA-01: 3,509 readings, avg -40.95 cm
- RSUP-LPA-01: 3,487 readings, avg -24.01 cm
- RSUP-LPA-02: 3,438 readings, avg -22.65 cm
```

**Catatan**: Nilai negatif karena diukur dari permukaan tanah ke bawah (kedalaman muka air tanah).

## Cara Deploy

```bash
psql -h 192.168.9.7 -p 5432 -U adminpkb -d helpdeskasd \
  -f sql/2026-12-10-fix-vw-wadmonTmat-parameter.sql
```

## Rollback (jika perlu)

Script rollback ada di komentar bagian bawah file migration. Untuk restore view lama dengan parameter temperature:

```sql
-- WARNING: Ini akan restore view yang SALAH (membaca temperature, bukan Tmat)
DROP VIEW IF EXISTS public."vw_WadMonTmat";
CREATE OR REPLACE VIEW public."vw_WadMonTmat" AS
SELECT ...
WHERE k."ParameterCode" IN ('TEMPERATURE', 'WATER_TEMPERATURE', 'LPA_BOX_TEMP', 'LPA_SOIL_TEMP')
  AND k."NilaiKalibrasi" IS NOT NULL
  AND k."StatusKalibrasi" = 'OK';
```

## Verifikasi

```sql
-- Cek view definition
\d+ "vw_WadMonTmat"

-- Cek data
SELECT COUNT(*), MIN("Tanggal"), MAX("Tanggal"), AVG("Nilai")::numeric(10,2)
FROM "vw_WadMonTmat";

-- Cek per logger
SELECT "KodePersil", "SensorParameter", "Satuan", COUNT(*), ROUND(AVG("Nilai")::numeric, 2)
FROM "vw_WadMonTmat"
GROUP BY "KodePersil", "SensorParameter", "Satuan"
ORDER BY "KodePersil";
```

## Impact

- **API**: Tidak ada API yang langsung menggunakan view ini untuk endpoint kelembapan
  - `/api/ecs/kelembapan` sudah benar: query langsung dari `vw_WadLoggerKalibrasi` dengan filter `SOIL_MOISTURE`
- **Dashboard**: View ini mungkin digunakan di dashboard WAD untuk menampilkan data Tmat
- **Dokumentasi**: Update dokumentasi untuk memperjelas perbedaan:
  - **Tmat** = Tinggi Muka Air Tanah (LPA_TMAT, cm)
  - **Kelembapan Tanah** = Soil Moisture (SOIL_MOISTURE, %)
  - **Suhu** = Temperature (TEMPERATURE, °C)

## Lessons Learned

1. **Perbedaan parameter**:
   - Tmat (Tinggi Muka Air Tanah) ≠ Kelembapan Tanah
   - Tmat diukur dalam **cm** (kedalaman dari permukaan)
   - Kelembapan tanah diukur dalam **%** (kandungan air)

2. **Naming convention**:
   - View name harus mencerminkan parameter yang dibaca
   - Dokumentasi parameter penting untuk menghindari kebingungan

3. **Verifikasi data**:
   - Selalu cek data aktual setelah create/modify view
   - Pastikan parameter yang dibaca sesuai dengan tujuan view
