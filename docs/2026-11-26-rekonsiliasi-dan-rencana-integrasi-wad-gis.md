# Rekonsiliasi Data dan Rencana Integrasi GIS–WAD (HelpDesk-ASD)

Tanggal: 26 November 2026
Database diperiksa: PostgreSQL produksi `helpdeskasd` (192.168.9.7:5432, schema `public`) — **read-only** (`default_transaction_read_only=on`), waktu kueri 2026-11-26 03:09:20–03:09:40 waktu server (zona -05; ≈15:09 WIB). SQL Server 192.168.9.9 hanya dibaca kode aplikasi; tidak ada kueri tulis.

Status label yang dipakai: **SUDAH TERBUKTI** (ada bukti kueri/kode), **BELUM TERVERIFIKASI** (tidak dapat diperiksa dari sini), **USULAN** (rancangan, belum ada di aplikasi).

---

## 1. Rekonsiliasi jumlah WAD Object

### 1.1 Hasil (produksi, 2026-11-26 03:09:20 -05)

| Metrik | Jumlah |
|---|---|
| Total `WadObject` | **169** (semua `Active=true`) |
| `IsDemo=true` | **63** |
| `IsDemo=false` | **106** |

Rincian `Module` × `ObjectType` × `IsDemo`:

| Module | ObjectType | IsDemo | Baris | Sifat |
|---|---|---|---|---|
| FLOOD | PERSIL | true | 7 | demo |
| PEAT | PATOK | true | 10 | demo |
| PROJECT | PROYEK | true | 10 | demo |
| TMAT | TMAT | false | 106 | riil (sync MyPAD, semua berkoordinat) |
| WATER | GORONG_GORONG | true | 15 | demo |
| WATER | PINTU_AIR | true | 13 | demo |
| WATER | SIFON | true | 8 | demo |

`WadReport`: 7 baris, **seluruhnya** menunjuk objek `IsDemo=true`; `WadReportPhoto`: 5 baris.

### 1.2 Penyebab selisih 169 vs 63

- **169 adalah jumlah total baris** tabel `WadObject`.
- **63 adalah subset** `WHERE "IsDemo" = true` — bukan filter halaman, bukan tabel lain, dan bukan angka yang saling bertentangan.
- Selisih 106 = baris `Module='TMAT'` (`IsDemo=false`) hasil sinkronisasi titik TMAT dari MyPAD.
- Angka WATER yang benar adalah **36 total** = 15 gorong-gorong + 13 pintu air + 8 sifon (ketiganya `ObjectType` berbeda di dalam `Module='WATER'`).

### 1.3 Kueri

```sql
SELECT "Module", "ObjectType", "IsDemo", count(*)
FROM "WadObject" GROUP BY 1,2,3 ORDER BY 1,2,3;

SELECT count(*) FILTER (WHERE "IsDemo")  AS demo,
       count(*) FILTER (WHERE NOT "IsDemo") AS riil
FROM "WadObject";

SELECT count(*) FROM "WadReport" r
JOIN "WadObject" o ON o."Id" = r."ObjectId" WHERE o."IsDemo";
```

Tidak ada perubahan `IsDemo` atau objek produksi yang dilakukan.

---

## 2. Rekonsiliasi koordinat MstPersil

### 2.1 Definisi yang dipakai

| Istilah | Definisi | Nilai |
|---|---|---|
| Total persil | seluruh baris `MstPersil` | **2.880** |
| Lintang & bujur tersedia | `Latitude IS NOT NULL AND Longitude IS NOT NULL` | **913** |
| Hanya lintang | `Latitude IS NOT NULL AND Longitude IS NULL` | **0** |
| Hanya bujur | `Latitude IS NULL AND Longitude IS NOT NULL` | **1** |
| Tidak ada koordinat | keduanya `NULL` | **1.966** |
| Koordinat 0 | `Latitude=0 OR Longitude=0` | **0** |
| 0,0 persis | keduanya 0 | **0** |
| Dalam rentang global | lintang −90…90 dan bujur −180…180 | **913** (semua baris berkoordinat) |
| Di luar rentang global | di luar batas di atas | **0** |
| Anomali menurut aturan aplikasi | lihat 2.3 | **1** (hanya bujur) |
| "Valid" (2.509) | **baris `Aktif=true`** — bukan definisi koordinat | **2.509** |
| Dapat dipakai di peta menurut aturan aplikasi | lihat 2.3 | **tidak ada aturan peta**; untuk prefill formulir: 913 baris (882 aktif) |

Jadi angka 913 dan 2.509 mengukur hal berbeda: **913 = jumlah baris dengan pasangan koordinat lengkap; 2.509 = jumlah baris aktif**. Bukan dua versi angka yang sama.

### 2.2 Rincian per sumber

| Sumber | Total | Aktif | Punya lat+lng | Aktif & lat+lng | Aktif & lat+lng & ≠0 & dalam rentang |
|---|---|---|---|---|---|
| GHS_KELAPA | 160 | 160 | 2 | 2 | 2 |
| GHS_NANAS | 161 | 158 | 0 | 0 | 0 |
| MYPAD_KELAPA | 652 | 620 | 503 | 497 | 497 |
| MYPAD_NANAS | 815 | 815 | 0 | 0 | 0 |
| RSTM_KELAPA | 730 | 440 | 408 | 383 | 383 |
| RSTM_NANAS | 362 | 316 | 0 | 0 | 0 |
| **Total** | **2.880** | **2.509** | **913** | **882** | **882** |

Rentang aktual (bukan aturan baru, hanya deskripsi data): lintang 0,212500–0,500399; bujur 103,177941–103,560294. **Tidak ada bounding box yang ditetapkan sebagai aturan produksi.**

Satu baris anomali koordinat: `Sumber=RSTM_KELAPA`, `KodePersil=KI-2/B.B2`, `Komoditas=KELAPA`, `KodeWilayah=KIN2`, `Aktif=true`, hanya `Longitude` terisi.

### 2.3 Aturan aplikasi yang benar-benar diterapkan

- **Tidak ada halaman yang memplot `MstPersil` sebagai layer peta.** Peta WebGIS memakai layer dari `/api/gis` (database WebGIS eksternal), bukan `MstPersil`.
- `MstPersil` dipakai untuk: (a) dropdown `PersilSelect`; (b) prefill formulir Sipon/Lahan (`WadFieldLogPage.tsx:120` dan `:304`): `lintang` diisi bila `p.latitude != null`, `bujur` bila `p.longitude != null` — **tanpa** cek pasangan, nol, atau rentang. Artinya baris anomali di atas akan mengisi bujur saja.
- `GET /api/gis/persil` mengembalikan `latitude`/`longitude` apa adanya; tidak ada validasi koordinat di server.
- Tidak ada CHECK constraint koordinat di database (hanya CHECK `Komoditas`).

Kesimpulan status: **SUDAH TERBUKTI** untuk hitungan; **BELUM TERVERIFIKASI** untuk "layer persil di peta" karena tidak ada implementasinya; **USULAN** untuk aturan validasi koordinat (pasangan lengkap, ≠0, dalam rentang, plus laporan anomali) sebelum `MstPersil` dipakai di peta.

### 2.4 Kueri

```sql
SELECT count(*) total,
       count(*) FILTER (WHERE "Latitude" IS NOT NULL AND "Longitude" IS NOT NULL) both_coords,
       count(*) FILTER (WHERE "Latitude" IS NOT NULL AND "Longitude" IS NULL) only_lat,
       count(*) FILTER (WHERE "Latitude" IS NULL AND "Longitude" IS NOT NULL) only_lng,
       count(*) FILTER (WHERE "Latitude" IS NULL AND "Longitude" IS NULL) neither,
       count(*) FILTER (WHERE "Latitude"=0 OR "Longitude"=0) any_zero
FROM "MstPersil";

SELECT count(*) FILTER (WHERE "Latitude" IS NOT NULL AND "Longitude" IS NOT NULL
       AND "Latitude" BETWEEN -90 AND 90 AND "Longitude" BETWEEN -180 AND 180) in_range,
       count(*) FILTER (WHERE "Latitude" IS NOT NULL AND "Longitude" IS NOT NULL
       AND ("Latitude" NOT BETWEEN -90 AND 90 OR "Longitude" NOT BETWEEN -180 AND 180)) out_of_range
FROM "MstPersil";
```

---

## 3. Identitas persil

### 3.1 Arti angka 883

- **883 = jumlah `KodePersil` unik (distinct) yang aktif dan muncul di lebih dari satu `Sumber`.** Bukan jumlah baris dan bukan jumlah kelompok wilayah.
- Baris yang terlibat: **1.769 baris aktif**. Bila baris nonaktif disertakan: 1.107 kode / 2.217 baris.
- Kombinasi sumber (kode aktif):

| Kombinasi sumber | Jumlah kode |
|---|---|
| MYPAD_KELAPA + MYPAD_NANAS | 616 |
| GHS_KELAPA + GHS_NANAS | 153 |
| RSTM_KELAPA + RSTM_NANAS | 111 |
| GHS_KELAPA + GHS_NANAS + RSTM_NANAS | 3 |

Pola utama: kode yang sama dipakai untuk komoditas berbeda (KELAPA vs NANAS) dalam satu kebun/sumber yang sama. **44 kode** yang berulang juga memiliki `KodeWilayah` berbeda antar baris — inilah kasus paling berisiko.

Contoh aman (tanpa data pribadi): kode `08-02`, `09-03`, `09-04` masing-masing muncul sebagai `GHS_KELAPA` dan `GHS_NANAS`, wilayah `DIV 01`, tanpa koordinat.

### 3.2 Bagaimana sistem memilih saat kode sama

| Titik | Perilaku aktual | Bukti |
|---|---|---|
| `GET /api/gis/persil` | Ambil kandidat (maks `limit×6`), lalu **group by `KodePersil`** dan pilih satu baris: prioritas **ber-koordinat → aktif → `Sumber` alfabetis**. Satu kode tampil sekali; sumber yang kalah tidak terlihat di UI. | `GisPersilController.List` (`GisPersilController.cs:28-77`) |
| `PersilSelect` | Hanya menampilkan `KodePersil — NamaPersil` + wilayah/komoditas/luas; mengirim **teks kode** ke formulir. Tidak mengirim `Sumber` atau `Id`. | `PersilSelect.tsx`, `searchPersilMaster` → `/gis/persil` |
| `PersilValidAsync` (POST Sipon/Lahan) | Cocokkan `KodePersil` **atau** `PersilId` **atau** `NamaPersil` (case-insensitive) di antara baris `Aktif`; **tidak** memakai `Sumber`; bila `MstPersil` kosong validasi dilewati. | `WadOperationsController.cs:586-594` |

Konsekuensi: saat kode ambigu, API hanya tahu "ada minimal satu baris cocok" — tidak tahu baris mana yang dimaksud pengguna. Hari ini dampaknya nol karena `TrnWadSipon` dan `TrnWadLahanTergenang` masih 0 baris.

### 3.3 Apakah sudah ada ID unik stabil?

- **Ya untuk baris master**: `MstPersil.Id bigint` (PK, sequence) unik; constraint `UX_MstPersil_Sumber_Kode` menjamin `(Sumber, KodePersil)` unik. **SUDAH TERBUKTI** dari katalog.
- Stabilitas: `PersilMasterSync` melakukan upsert per `(Sumber, KodePersil)` terhadap baris yang sudah ada (`byKode` dictionary) — `Id` tidak diganti selama kode sama; baris yang hilang dari sumber dinonaktifkan, bukan dihapus. **SUDAH TERBUKTI dari kode**; belum diuji langsung dengan dua siklus sync nyata.
- **Belum ada** kolom identitas persil di tabel WAD operasional. `trx_wad_sipon` dan `trx_wad_lahan_tergenang` hanya punya `persil varchar` (+ `lintang`/`bujur` snapshot), tanpa `sumber`/`persil_id`.

### 3.4 Usulan tautan yang tidak ambigu (USULAN — belum diimplementasikan)

1. **Kunci kanonis = `(Sumber, KodePersil)`**; `MstPersil.Id` menjadi surrogate key yang dipakai lintas modul.
2. API persil mengembalikan `Id` + `Sumber`; `PersilSelect` menampilkan sumber/komoditas sebagai pembeda dan mengirim `PersilMasterId` (bukan teks).
3. `PersilValidAsync` divalidasi berdasarkan `PersilMasterId`; bila masih menerima teks, wajib menyertakan `Sumber` ketika kode ambigu (atau menolak dengan pesan "kode dipakai N sumber").
4. Pada `TrnWadSipon`/`TrnWadLahanTergenang` dan `MstWadObject` (modul PERSIL): tambahkan `PersilMasterId bigint NULL` + `PersilSumber varchar NULL` — tahap 1 tanpa FK, tanpa backfill otomatis.
5. Jangan menggabungkan master, menghapus duplikat, atau mengisi data lama pada tahap audit. Backfill hanya setelah pemilik data menyetujui aturan prioritas (mis. koordinat > aktif > sumber baku).

---

## 4. Pemetaan data WAD

### 4.1 Matriks fitur

| Fitur / halaman | Operasional atau demo | Tabel aktual produksi (pra-rilis → target) | Endpoint | Komponen frontend | Status route | Keterangan |
|---|---|---|---|---|---|---|
| Pusat Layanan WAD `/ecs` | Campuran: kartu operasional + menu | `TrnWadOverflowLog`, `MstWadBangunanAir`, `TrnWadSubsiden`, `MstIotDeviceAgent`, `UtlMenu` + SQL Server logger | `GET /api/wad/summary` | `OverviewPage` | Ada (`WAD_ECS_DASHBOARD`) | Kartu lapangan riil; kartu "laporan WAD" hanya muncul lewat modul (lihat bawah) |
| Monitoring air & curah hujan `/ecs/monitoring`, `/ecs/curahhujan`, `/ecs/tmak` | Operasional (SQL Server) | **SQL Server MyKTTATest** (`dbo.MstLogger`, `TrnLoggerRawHdr`, `vwLoggerDataDetail`) | `GET /api/wad/monitoring` | `StasiunMonitoringPage` → `WadSensorOverviewPage` | Ada | Bukan tabel PostgreSQL; tidak terkena rename |
| Kalender pengamatan `/ecs/rain-calendar` | Operasional (SQL Server) | sama | `GET /api/wad/monitoring` | `IoTRainCalendarPage` | Ada (`WAD_ECS_KALENDER_CH`) | Data historis logger |
| Riwayat data `/ecs/data-historis` | Operasional (SQL Server) + tab manual | sama | `GET /api/wad/monitoring` | `DataHistorisPage`, `WadManualHistoryPage` | Ada | Menu ganda: ada baris `_WAD_ECS_DATA_HISTORIS` (route) dan `WAD_ECS_DATA_HISTORIS` (tanpa route) — **perlu dibersihkan (USULAN)** |
| Peta pemantauan WAD `/ecs/map` | Operasional IoT | `MstIotDeviceAgent`, `TrnIotDeviceReport`, `UtlIotDeviceConfiguration`, `MstIotDeviceSensor` | `GET /api/iot/...` | `PetaPage` → `IoTMapMonitoringPage` | Ada | Menampilkan perangkat IoT, **bukan** objek WAD/persil |
| Pengamatan air / overflow `/ecs/pengamatan-air` | Operasional | `trx_wad_log_overflow`, `trx_wad_log_overflow_foto`, `mst_wad_bangunan_air` | `GET /api/wad/pengamatan-air`, `…/riwayat`, `POST …/log`, foto | `WadWaterObservationPage` | Ada | 5.152 log, 736 foto, 17 bangunan |
| Sipon & Lahan Tergenang `/ecs/catatan-lapangan` | Operasional (UI) | `trx_wad_sipon`, `trx_wad_lahan_tergenang` | `GET/POST /api/wad/sipon`, `/lahan-tergenang` | `WadFieldLogPage`, `PersilSelect` | Ada | 0 baris; persil = teks + validasi aplikasi |
| Subsiden `/ecs/subsiden` | Operasional | `trx_wad_subsiden`, `trx_wad_subsiden_foto` | `GET /api/wad/subsiden`, foto | `WadPeatSubsidencePage` | Ada | 16 observasi, 12 foto |
| Laporan FLOOD `/ecs/lahan-tergenang` | **Demo** | `WadObject`(FLOOD), `WadReport`, `WadReportPhoto` | `GET /api/wad/objects`, CRUD `/api/wad/reports`, foto | `WadFloodedLandPage` → `WadReportingPage` | Ada | 7 objek & 2 laporan semuanya demo |
| Laporan PROJECT `/ecs/projek` | **Demo** | sama | sama | `WadProjectPage` → `WadReportingPage` | Ada | 10 objek & 3 laporan demo |
| Laporan WATER | **Demo (tabel)** / belum ada halaman | `WadObject`(WATER), `WadReport` | sama (`module=WATER`) | `WadReportingPage` mendukung modul, **tidak ada route** | **Belum ada route** | 36 objek demo; 1 laporan WATER (objek demo) |
| Laporan PEAT | **Demo (tabel)** / belum ada halaman | `WadObject`(PEAT), `WadReport` | sama (`module=PEAT`) | sama | **Belum ada route** | 10 objek demo; 1 laporan PEAT (objek demo) |
| Status perangkat `/ecs/device-status` | Operasional IoT | `MstIotDeviceAgent`, `TrnIotDeviceReport` | `GET /api/iot/...` | `WadDeviceMonitoringPage` | Ada | — |
| Portal OTA `/ecs/ota`, `/ecs/ota/perangkat` | Operasional OTA | `MstIotFirmwarePackage`, `TrnIotOtaJob`, `TrnIotOtaEvent`, `UtlIotDeviceCredential`, `UtlIotDeviceConfiguration` | `GET/POST /api/iot/ota/...` | `WadOtaPortalPage`, `WadDeviceManagementPage` | Ada | Menu `WAD_ECS_DEVICE_MANAGEMENT` tanpa route sendiri di DB; route ada di `WAD_ECS_OTA_DEVICES` |
| Prototipe tidak dirutekan: `WadWaterMonitoringPage`, `WadWaterCalendarPage`, `WadWaterMapPage`, `WadFieldRecordingPage` | Demo in-memory | tidak ada | tidak ada | — | **Tidak punya route** | Adapter `adapters/curahHujan|tmak|tmat` menyimpan draft hanya di sesi; jangan dianggap fitur produksi |

### 4.2 Data mirip di dua jalur

| Konsep | Jalur operasional (riil) | Jalur laporan umum (demo) | Cara halaman membaca |
|---|---|---|---|
| Genangan/overflow | `TrnWadOverflowLog` (mingguan, per bangunan) | `TrnWadReport` modul FLOOD | Operasional: `/api/wad/pengamatan-air`; laporan: `/api/wad/reports?module=FLOOD` |
| Tinggi air kanal/tanah | SQL Server `vwLoggerDataDetail` + logger | `TrnWadReport` modul WATER/PEAT | Monitoring: `/api/wad/monitoring`; laporan: `/api/wad/reports` |
| Subsiden | `TrnWadSubsiden` per patok/periode | `TrnWadReport` modul PEAT (objek PATOK demo) | Halaman subsiden: `/api/wad/subsiden`; laporan PEAT belum berhalaman |
| Persil | `MstPersil` (master) + kolom teks di sipon/lahan | `MstWadObject` PERSIL (7 demo) | Dropdown `/api/gis/persil`; objek demo via `/api/wad/objects` |
| Peta | Peta IoT (`/api/iot`) | Peta WebGIS (`/api/gis`, eksternal) | Dua penyedia peta berbeda; tidak ada peta persil HelpDesk |

---

## 5. Pemetaan GIS dan WAD

### 5.1 Hubungan yang SUDAH TERBUKTI

- `TrnGisLayerEdit.TicketId → TrnLynRequest.Id` (FK, `ON DELETE SET NULL`) — usulan perubahan layer terhubung ke tiket layanan.
- `TrnGisLayerEdit` menyimpan `LayerId` (UUID dari WebGIS), `LayerName`, `Operation`, `FeatureGeojson`, `Properties`, `Status` (DRAF/MENUNGGU_PERIKSA/DIPUBLIKASIKAN/PERLU_PERBAIKAN), `PublishState` (NONE/PUBLISHED/MENUNGGU_WEBGIS/FAILED). Produksi: 0 baris.
- `MstPersil` adalah master persil (2.880 baris) yang diisi sync satu arah dari SQL Server; tidak ada geometri.
- `MstWadObject` modul TMAT berisi 106 titik hasil sync MyPAD (`/api/gis/tmat/sync`), berkoordinat, terpisah dari `MstPersil`.
- WAD operasional tidak menyentuh tabel GIS: overflow/subsiden/sipon/lahan tidak menulis `TrnGisLayerEdit` maupun layer WebGIS.
- WebGIS hanya dibaca: `GET /api/gis/status|layers|tiles|raster`; `WebGisWrite` tidak diisi → publish fisik tidak terjadi.

### 5.2 Hubungan yang BELUM ADA / BELUM TERVERIFIKASI

| Hubungan | Status | Catatan |
|---|---|---|
| `MstPersil` ↔ layer GIS (poligon) | **BELUM TERVERIFIKASI** | Tidak ada kolom geometri/layer ID di `MstPersil`; pemetaan kode persil ke fitur WebGIS belum didefinisikan; database WebGIS tidak diperiksa |
| `MstPersil` ↔ WAD operasional | Hanya validasi aplikasi | Tanpa FK; kode ambigu lintas sumber (butir 3) |
| `MstWadObject` PERSIL ↔ `MstPersil` | Tidak ada | 7 objek FLOOD demo tidak cocok dengan master |
| `MstWadObject` TMAT ↔ `MstPersil` | Tidak ada | Titik TMAT punya lokasi sendiri, bukan persil |
| Objek WAD ↔ perangkat IoT | Tidak ada | Tidak ada FK/kolom; peta WAD menampilkan perangkat IoT secara terpisah |
| Pengamatan WAD ↔ lokasi persil | Parsial | Sipon/lahan menyimpan `persil` + snapshot `lintang`/`bujur` dari form (bisa berasal dari prefill master); overflow/subsiden tidak menyimpan persil |
| Layer GIS ↔ tiket | Terbukti (FK) | Alur approval ada, tetapi tanpa data uji |

Tidak ada asumsi PostGIS di `helpdeskasd` (ekstensi hanya `plpgsql`), dan tidak ada asumsi struktur database WebGIS.

---

## 6. Rencana kerja (belum implementasi produksi)

Urutan direkomendasikan agar identitas persil beres sebelum halaman baru dan dashboard "riil" dinyalakan. Setiap langkah menyertakan dampak, dependensi, dan kriteria selesai.

### A. Perbaikan & verifikasi di lingkungan uji

| # | Langkah | Dampak | Dependensi | Kriteria selesai |
|---|---|---|---|---|
| A1 | Jalankan `tools/PersilSyncRunner` dua kali berturut-turut ke cluster uji (sumber SQL Server tetap read-only) | Tidak ada di produksi; menguji upsert & stabilitas `Id` | Akses SQL Server read-only untuk runner; cluster uji | Laporan per sumber sama pada kedua run; `Id` tidak berubah; baris hilang menjadi nonaktif (bukan terhapus) |
| A2 | Skrip laporan kualitas data read-only (koordinat anomali, kode ganda, multi-wilayah) di cluster uji | Nol dampak produksi | A1 (opsional) | Output sama dengan angka butir 2–3 |
| A3 | Uji regresi backend/frontend + uji API persil (`/api/gis/persil` prioritas dedup) | Nol dampak produksi | Build saat ini | Test suite sama dengan baseline (3 kegagalan pra-ada) dan uji baru lulus |
| A4 | Tambah unit test aturan koordinat (pasangan lengkap, ≠0, rentang) | Kode uji saja | Keputusan aturan (butir 2.3) | Test merah sebelum implementasi, hijau setelah |

### B. Rancangan identitas persil & hubungan WAD/GIS (USULAN)

| # | Langkah | Dampak | Dependensi | Kriteria selesai |
|---|---|---|---|---|
| B1 | Tetapkan `(Sumber, KodePersil)` sebagai identitas bisnis dan `MstPersil.Id` sebagai kunci teknis | Kontrak API berubah (menambah `Id`/`Sumber`) | Persetujuan pemilik data persil | Dokumen kontrak disetujui; tidak ada konsumen yang memakai teks kode saja |
| B2 | Migrasi bertahap kolom nullable `PersilMasterId`/`PersilSumber` pada `TrnWadSipon`, `TrnWadLahanTergenang`, `MstWadObject` (tanpa FK dulu) | Skema bertambah; kode lama tetap jalan | B1 | Migrasi idempotent di cluster uji; kolom kosong; rollback tersedia |
| B3 | Ubah `PersilSelect`/API agar mengirim `PersilMasterId`; tampilkan sumber/komoditas pembeda; tolak kode ambigu tanpa `Sumber` | UI/API berubah — di luar batas audit, perlu rilis terpisah | B2 | Uji: pilih kode ganda → baris tepat tersimpan; kode tak dikenal ditolak |
| B4 | Backfill data lama (sipon/lahan/objek FLOOD) dengan aturan prioritas yang disetujui | Data berubah — **butuh approval terpisah** | B2, B3, data operasional terkumpul | 100% baris operasional terpetakan ke satu `PersilMasterId`; laporan baris tak terpetakan nol |
| B5 | (Opsional) FK `PersilMasterId` setelah backfill | Integritas DB | B4 | FK aktif; uji hapus/ubah master tidak merusak data operasional |

### C. Halaman & route WAD yang perlu dilengkapi

| # | Langkah | Dampak | Dependensi | Kriteria selesai |
|---|---|---|---|---|
| C1 | Tambah route + menu + permission untuk laporan WATER dan PEAT (mis. `/ecs/water`, `/ecs/peat`) | Menu/UI berubah; `WadReportingPage` sudah mendukung modul | Keputusan produk; objek riil (bukan demo) | Halaman dapat dibuka dengan izin yang benar; filter objek berjalan |
| C2 | Bersihkan menu ganda `_WAD_ECS_DATA_HISTORIS` dan `WAD_ECS_DEVICE_MANAGEMENT` tanpa route | Data menu berubah; **bukan DDL tabel** | Verifikasi hak akses | Tidak ada menu tanpa route; audit izin tidak berubah diam-diam |
| C3 | Putuskan nasib 4 halaman prototipe demo (hapus atau sambungkan ke API riil) | Kode frontend berubah | Kontrak data observasi manual | Tidak ada halaman demo yang tampil sebagai produksi |
| C4 | Ganti penanda "Demo" hanya setelah objek `IsDemo=false` tersedia | Label UI berubah | Data riil tersedia | Kartu laporan tidak menampilkan angka demo sebagai capaian |

### D. Dashboard & peta dengan data sebenarnya

| # | Langkah | Dampak | Dependensi | Kriteria selesai |
|---|---|---|---|---|
| D1 | Tetapkan definisi resmi setiap kartu (angka, tanggal acuan, filter wilayah, izin) dan satukan sumber | Query/dokumentasi | Definisi pemilik produk | Setiap angka dapat direproduksi dengan satu query read-only |
| D2 | Peta operasional WAD: tampilkan 17 bangunan (butuh kolom koordinat — **belum ada**) atau hanya perangkat IoT seperti sekarang | Skema/UI berubah jika menambah koordinat bangunan | Keputusan sumber koordinat resmi | Titik yang tampil 100% berkoordinat valid; tidak ada tebakan lokasi |
| D3 | Lapisan titik `MstPersil` (913 baris) di peta — opsional | UI berubah | Butir 2.3 aturan validasi | Hanya baris pasangan lengkap & dalam rentang yang tampil; anomali dilaporkan |
| D4 | Verifikasi layer/poligon WebGIS bersama Tim GIS (jumlah layer, kunci persil, status publish) | Tidak ada perubahan data | Akses/konfirmasi Tim GIS | Inventaris layer disepakati; kartu GIS tidak menampilkan angka sebelum itu |

### E. Pengujian terintegrasi

| # | Langkah | Dampak | Dependensi | Kriteria selesai |
|---|---|---|---|---|
| E1 | Uji alur: pilih persil → simpan sipon/lahan → baca kembali → cocokkan `MstPersil.Id` | Data uji di cluster uji | B1–B3 | Semua kasus ganda/ambigu/tidak dikenal berperilaku benar |
| E2 | Uji halaman riil (WAD, monitoring, OTA) di browser dengan env uji | Tidak ada produksi | Deploy env uji | Bukti screenshot/log disertakan; klaim hanya untuk yang dijalankan |
| E3 | Smoke MQTT/OTA di env uji (perangkat/lokal) | Tidak ada perubahan firmware | Broker uji | Status/telemetry/OTA event tercatat; tanpa uji perangkat fisik jika tidak tersedia → BELUM TERVERIFIKASI |
| E4 | Uji beban ringan `/api/wad/summary` dan `/api/gis/persil` (2.880 baris) | — | Data uji | Waktu respons wajar; jumlah baris konsisten |

### F. Rilis rename + kode kompatibel

| # | Langkah | Dampak | Dependensi | Kriteria selesai |
|---|---|---|---|---|
| F1 | Rilis rename 25 tabel (migration + kode baru) sesuai laporan audit tabel | Downtime singkat; wajib code+schema bersamaan | Approval rilis, backup | Row count 25 tabel identik; 2 view jalan; smoke WAD/IoT/QC |
| F2 | Rilis identitas persil tahap 1 (kolom nullable, API `Id`/`Sumber`) | Skema bertambah | F1, B1–B3 | Migrasi idempotent; kode lama tetap membaca teks |
| F3 | Rilis halaman/route baru (C) setelah data riil tersedia | Menu/UI | F2 | Halaman hanya menampilkan data non-demo |
| F4 | Backfill (B4) sebagai rilis terpisah dengan persetujuan data | Data berubah | F2, data lapangan | Laporan rekonsiliasi bersih; rollback data disiapkan |

Urutan aman: **A → F1 → B1–B3/F2 → C → D → E berjalan paralel sejak A → B4/F4 terakhir**. F1 tidak boleh menunggu B/C karena rename adalah prasyarat teknis kode saat ini; sebaliknya B tidak boleh mendahului F1 agar tidak ada dua perubahan skema yang bertumpuk.

---

## 7. Batasan & konfirmasi

- Seluruh kueri produksi berjalan read-only; tidak ada migration, skrip historis, DDL, atau perubahan data di produksi.
- SQL Server 192.168.9.9 hanya SELECT (oleh kode aplikasi); tidak ada perubahan.
- Tidak ada perubahan `IsDemo`, penghapusan data, penggabungan tabel, atau publish WebGIS.
- Tidak ada perubahan MQTT, OTA, UI, API, atau alur bisnis selama audit ini.
- Tidak ada kredensial/rahasia yang ditampilkan; angka `IotDeviceCredential` tidak dibaca isinya.
- Klaim browser/perangkat hanya berlaku bila benar-benar dijalankan; saat ini belum ada pengujian browser/perangkat untuk rencana ini.

### Daftar kueri read-only yang dipakai

1. `WadObject`: total/aktif, `Module × ObjectType × IsDemo`, laporan & foto demo.
2. `MstPersil`: total, pasangan koordinat, hanya satu sisi, nol, rentang global, per sumber, min/max.
3. Duplikasi `KodePersil`: kode aktif ganda, baris terlibat, kombinasi sumber, kode multi-wilayah, contoh baris.
4. Baris anomali koordinat (`Latitude IS NULL AND Longitude IS NOT NULL`).
5. Kolom `trx_wad_sipon`/`trx_wad_lahan_tergenang`.
6. `UtlMenu` untuk route `/ecs/%` dan `/gis/%`.
