# Rekonsiliasi Audit Penyeragaman Tabel + Verifikasi Keterhubungan Data GIS–WAD

Tanggal: 26 November 2026
Cakupan: database PostgreSQL `helpdeskasd` (production 192.168.9.7:5432), SQL Server 192.168.9.9 (legacy, read-only), cluster uji lokal, repository `APIHelpDesk` + `MyHelpDesk`, portal OTA PHP, legacy APImyECS, worktree git.

Dokumen ini menggantikan laporan 26 November sebelumnya dan memuat 12 keluaran yang diminta. Tidak ada password, connection string, token, hash kredensial, atau rahasia lain di dokumen ini. Nilai `IotDeviceCredential` tidak pernah dibaca isinya; yang dilaporkan hanya jumlah baris.

---

## 1. Ringkasan rekonsiliasi

- Rename 25 tabel ke `Mst`/`Utl`/`Trn` PascalCase **konsisten** antara migration, kode backend, tools, dokumentasi inventaris, dan panduan deployment. Tidak ada referensi nama tabel lama yang tersisa di `src/` maupun `tools/` (verifikasi grep 26 November 2026).
- **Produksi masih berada pada kondisi pra-rename**: seluruh 25 nama lama ada, tidak satu pun nama baru ada (diverifikasi read-only 2026-11-26 02:52:16 dan 02:55:43 waktu server). Migration belum dijalankan di produksi.
- Cluster uji (PostgreSQL 18.7, 127.0.0.1:55432) sudah melewati forward → verifikasi → rollback → re-apply. Jumlah baris 24/24 identik; `IotDeviceCredential` diuji terpisah dengan data sintetis (butir 4).
- Skrip historis yang memakai nama lama kini berlabel jelas dan dipetakan kompatibilitasnya (butir 3). Tidak ada skrip baru yang menghasilkan struktur duplikat.
- Keterhubungan GIS–WAD: satu relasi FK terbukti (`TrnGisLayerEdit → TrnLynRequest`); keterkaitan WAD ke `MstPersil` hanya validasi aplikasi dan belum ada FK; objek WAD umum (`MstWadObject` modul FLOOD/PEAT/PROJECT/WATER) di produksi **seluruhnya demo**, sedangkan data WAD operasional (overflow, subsiden) riil. Tidak ada relasi WAD↔perangkat IoT.
- Kode produksi dan skema wajib dirilis bersamaan dalam satu jendela maintenance (butir 10). Belum ada langkah produksi yang dijalankan.

## 2. Nama tabel aktual per lingkungan + waktu pemeriksaan

| Lingkungan | Waktu pemeriksaan | Kondisi aktual | Sumber bukti |
|---|---|---|---|
| Produksi PostgreSQL 14.20, db `helpdeskasd`, schema `public`, host 192.168.9.7:5432 | 2026-11-26 02:52:16 dan 02:55:43 waktu server (zona server -05; ≈14:52 dan 14:55 WIB) | **83 tabel dasar.** 25 tabel masih bernama lama (`HistoryLynRequestLog`, `IotDeviceAgent`, `WadObject`, `trx_wad_log_overflow`, …); **0 nama baru**. `MstPersil` (2.880 baris) dan `TrnGisLayerEdit` (0 baris) sudah ada. 39 view, 7 tabel backup. | Kueri katalog read-only (`default_transaction_read_only=on`) |
| Cluster uji PostgreSQL 18.7, 127.0.0.1:55432, db `hdb_rename_test` | 2026-11-26, 15:00–15:01 WIB | Sebelum migration: 25 nama lama. Sesudah migration: 25 nama baru, 0 nama lama. Rollback: kembali ke nama lama. Re-apply: nama baru lagi. Jumlah baris identik 24/24. | `.tmp-pgtest/evidence-01…07` (ter-gitignore) |
| SQL Server 192.168.9.9 (legacy master) | Tidak ada perubahan; hanya SELECT | Skema tidak disentuh. Tabel yang dibaca kode: `dbo.MstLogger`, `dbo.TrnLoggerRawHdr`, `dbo.vwLoggerDataDetail` dan view monitoring curah-hujan/TMAK/TMAT. Nama-nama ini **tidak** termasuk rename. | Kode `WadMonitoringController`/`WadDashboardService` |
| WebGIS/PostGIS Tim GIS (eksternal) | BELUM TERVERIFIKASI | Tidak diakses untuk inventaris; tidak ada perubahan. Jumlah layer/poligon aktual tidak dapat dipastikan dari sisi HelpDesk. | — |

Dokumentasi inventaris `docs/struktur-database-helpdesk-gis.md` kini memakai **nama target rilis** dan diberi banner status yang membedakan: kondisi produksi saat diperiksa (pra-rename), cluster uji sebelum/sesudah migration, dan nama target. Setiap heading yang berubah diberi keterangan `(produksi pra-rilis: <NamaLama>)` — 25 heading. Dua bagian baru ditambahkan: `MstPersil` dan `TrnGisLayerEdit`. Hitungan tabel dikoreksi 81 → 83 (81 adalah hitungan pemeriksaan pertama, sebelum kedua tabel itu dibuat pada 26 November).

## 3. Status skrip historis + kompatibilitas

Matriks lengkap ada di `deployment/README.md` bagian **Historical SQL scripts and rename compatibility**. Ringkasnya:

| Skrip | Perilaku sebelum rename | Perilaku sesudah rename |
|---|---|---|
| `2026-11-07-iot-ota-control-plane.sql` | Valid | **Hanya pra-rename.** `CREATE TABLE IF NOT EXISTS` membuat tabel lama duplikat yang kosong |
| `2026-11-11-qc-core-schema.sql` | Valid | **Hanya pra-rename.** Duplikat `HistoryQcInspection` |
| `2026-11-16-wad-reporting.sql` | Valid | **Hanya pra-rename.** Duplikat `WadObject`/`WadReport`/`WadReportPhoto` |
| `2026-11-17-wad-real-data.sql` | Valid (DDL + seed) | **Hanya pra-rename.** Membuat ulang tabel snake_case lama |
| `2026-11-17-iot-mqtt-bridge.sql` | Valid | **Hanya pra-rename.** GAGAL: relation does not exist (`IotOtaJob`, `IotDeviceAgent`) |
| `2026-11-18_monitoring_views.sql` | Valid | **Hanya pra-rename.** GAGAL: `HistoryLynRequestLog` tidak ada |
| `2026-11-19-iot-test-device-cleanup.sql` | Valid | **Hanya pra-rename.** GAGAL: relation lama tidak ada |
| `2026-11-19-qc-foundation.sql` | Valid | **Hanya pra-rename.** Membuat `MstQcNumberSeq` duplikat di samping `UtlQcNumberSeq` |
| `2026-11-19-qc-foundation-rollback.sql` | Valid | **Hanya pra-rename.** Tidak menyentuh `UtlQcNumberSeq`; bukan rollback pasca-rename |
| `2026-11-19-qc-fase2-workflow.sql` | Valid | **Hanya pra-rename.** GAGAL pada `HistoryQcInspection` |
| `2026-11-23-rename-device-type-awlcr-esp32.sql` | Valid | **Hanya pra-rename.** GAGAL pada `IotDeviceAgent` |
| `2026-11-26-persil-master-sync.sql` | Valid — **wajib sebelum rename** | **Sebagian tidak kompatibel.** `MstPersil` aman, tetapi `ALTER TABLE "WadObject"` gagal dan transaksi dibatalkan |
| `2026-11-26-gis-edit-staging.sql` | Valid | **Kompatibel keduanya** (nama sudah final) |
| `wad-reporting-demo-fixture.sql` | Demo/uji saja | Demo/uji saja; target tabel lama |
| `contoh_sensus_rna_ulat_api.sql` | Contoh | Contoh; harus diganti `TrnSnsLog` bila dipakai |
| `2026-11-18_rename_tables_category_prefix.sql` + rollback | Historis (sudah diterapkan) | **Jangan dijalankan ulang** |

Urutan instalasi baru: skrip historis kronologis → `2026-11-26-persil-master-sync.sql` → `sql/2026-11-26-rename-tables-mst-utl-trn.sql` → `2026-11-26-gis-edit-staging.sql` → deploy kode baru. Upgrade produksi: **tidak menjalankan skrip historis apa pun**; cukup backup → forward rename → verifikasi → deploy kode.

Semua skrip di atas kini memiliki header `-- [RENAME 2026-11-26] …` yang menjelaskan nama lama, nama baru, dan mode kegagalan. Tidak ada perubahan perilaku SQL selain komentar. Tidak ada skrip historis yang dijalankan pada produksi selama audit ini.

**Arti label `[RENAME 2026-11-26]`:** penanda audit tanggal 26 November 2026 bahwa file sudah ditinjau terhadap rename Mst/Utl/Trn. Label **bukan** tanda "sudah dijalankan" dan **bukan** izin menjalankan ulang; keputusan tetap mengikuti kolom pra/sesudah-rename.

**Skrip yang benar-benar diperlukan menurut kondisi schema (verifikasi read-only 2026-11-26):**

| Kondisi schema | Jalankan | Jangan jalankan |
|---|---|---|
| Database kosong (instalasi baru) | DDL/seed historis kronologis → `persil-master-sync` → `rename-tables` → `gis-edit-staging` → `wad-persil-identity` | `*.rollback.sql`, fixture demo, contoh query |
| Produksi saat ini: 25 nama lama; `MstPersil` + `TrnGisLayerEdit` sudah ada | `rename-tables` (verifikasi row count) → `wad-persil-identity`; pastikan dua objek yang sudah ada identik, jangan buat ulang | Semua skrip historis; `persil-master-sync` sebelum rename (ALTER `WadObject` gagal) |
| Pasca-rename, sebelum kolom identitas | `wad-persil-identity` saja | `persil-master-sync`; rename ulang |
| Pasca-kolom identitas | Tidak ada migration; deploy kode yang cocok | Rollback hanya dengan rencana arsip tautan (butir 10) |

## 4. Uji IotDeviceCredential dengan data sintetis (cluster uji)

Bukti lengkap: `.tmp-pgtest/evidence-07-credential-rename.txt`. Database: `hdb_rename_test` @127.0.0.1:55432 (PostgreSQL 18.7), bukan produksi. Data sintetis: 1 agen `SYNTH-RENAME-0001`, 2 kredensial dengan salt/hash bytea buatan (`SYNTH-A` aktif, `SYNTH-B` revoked). Tidak ada nilai produksi yang disalin atau ditampilkan.

| Langkah | Hasil |
|---|---|
| Sebelum rename (nama lama) | 2 kredensial; join ke agen = 2 |
| Uji negatif FK (DeviceAgentId acak) | DITOLAK oleh `FK_IotDeviceCredential_IotDeviceAgent` |
| Setelah forward rename | `UtlIotDeviceCredential` ada, `IotDeviceCredential` hilang; 2 baris utuh (panjang Salt 16, KeyHash 32, status revoked sama); FK menjadi `FK_UtlIotDeviceCredential_MstIotDeviceAgent`; 3 indeks ikut rename; join ke `MstIotDeviceAgent` = 2 |
| Uji negatif FK setelah rename | DITOLAK oleh `FK_UtlIotDeviceCredential_MstIotDeviceAgent` |
| Rollback | 2 baris utuh; FK kembali `FK_IotDeviceCredential_IotDeviceAgent` |
| Re-apply | 2 baris utuh; state akhir = pasca-rename |

Yang tetap **belum terbukti**: data produksi tidak pernah disalin (hash kredensial produksi tidak dibaca), sehingga tidak ada uji dengan baris produksi. Rename tabel produksi diverifikasi lewat katalog (nama ada, jumlah baris 2) tanpa membaca isi. Klaim yang boleh: rename mempertahankan baris, FK, dan indeks pada data sintetis; klaim yang tidak boleh: "kredensial produksi sudah diuji".

## 5. Peta halaman / API / tabel / relasi WAD

### 5.1 WAD operasional (data riil)

| Halaman/fitur | Komponen frontend | Endpoint/service | Tabel aktual (target) | Fungsi data | Relasi | Status |
|---|---|---|---|---|---|---|
| Pengamatan Air (overflow) `/ecs/pengamatan-air` | `WadWaterObservationPage`; `wadOperations/api.ts` | `GET /api/wad/pengamatan-air`, `GET …/{kodeAset}/riwayat`, `POST …/log`, `GET …/foto/{id}` | `MstWadBangunanAir`, `TrnWadOverflowLog`, `TrnWadOverflowLogFoto` | Master bangunan 17 baris; log mingguan 5.152 baris; foto 736 baris | `TrnWadOverflowLog.KodeAset → MstWadBangunanAir(KodeAset)` FK; foto → log FK cascade | SUDAH ADA (riil) |
| Subsiden Gambut `/ecs/subsiden` | `WadPeatSubsidencePage` | `GET /api/wad/subsiden`, `GET /api/wad/subsiden/foto/{id}` | `TrnWadSubsiden` (16), `TrnWadSubsidenFoto` (12) | Observasi penurunan patok per periode | Foto → observasi via `(KodePatok, Periode)` FK komposit | SUDAH ADA (riil; master patok diturunkan dari observasi, tidak ada tabel patok terpisah) |
| Catatan Lapangan `/ecs/catatan-lapangan` (tab Sipon, Lahan) | `WadFieldLogPage`, `PersilSelect` | `GET/POST /api/wad/sipon`, `GET/POST /api/wad/lahan-tergenang` | `TrnWadSipon`, `TrnWadLahanTergenang` | Catatan kondisi sipon dan lahan tergenang | `persil` varchar bebas, divalidasi aplikasi ke `MstPersil` | SUDAH ADA (UI), tabel masih **0 baris** |
| Monitoring air/curah hujan `/ecs/monitoring`, `/ecs/curahhujan`, `/ecs/tmak`, `/ecs/data-historis`, `/ecs/rain-calendar` | `StasiunMonitoringPage` → `WadSensorOverviewPage`, `WadManualHistoryPage`, `IoTRainCalendarPage` | `GET /api/wad/monitoring` (parameter `curah-hujan`/`tmak`/`tmat`) | **SQL Server MyKTTATest** (`dbo.MstLogger`, `dbo.TrnLoggerRawHdr`, `dbo.vwLoggerDataDetail`), bukan PostgreSQL | Data observasi harian/jam dari logger legacy | Hanya baca; tidak ada tabel PostgreSQL | SUDAH ADA (riil, read-only) |
| Peta Pemantauan `/ecs/map` | `PetaPage` → `IoTMapMonitoringPage` | `GET /api/iot/...` | `MstIotDeviceAgent`, `TrnIotDeviceReport`, `UtlIotDeviceConfiguration`, `MstIotDeviceSensor` | Titik perangkat IoT dan nilai sensor | — | SUDAH ADA (IoT) |
| Dashboard `/ecs` (hub WAD) | `OverviewPage` | `GET /api/wad/summary` | Lihat butir 7 | Ringkasan hub | — | SUDAH ADA |

### 5.2 Laporan WAD umum (modul) — data demo

| Halaman/fitur | Komponen | Endpoint | Tabel | Status |
|---|---|---|---|---|
| Lahan Tergenang `/ecs/lahan-tergenang` (modul FLOOD) | `WadFloodedLandPage` → `WadReportingPage module="FLOOD"`, `WadReportFormDialog`, `WadPhotoPicker` | `GET /api/wad/objects`, `GET/POST/PUT /api/wad/reports`, foto | `MstWadObject`, `TrnWadReport`, `TrnWadReportPhoto` | **SEBAGIAN** — UI/API berjalan; 7 objek FLOOD di produksi semuanya demo (`DEMO-P`, `P-101…P-106`, wilayah "Demo - Afdeling …"), 7 laporan seluruhnya menunjuk objek demo |
| Projek WAD `/ecs/projek` (modul PROJECT) | `WadProjectPage` → `WadReportingPage module="PROJECT"` | sama | sama | **SEBAGIAN** — UI berjalan; 10 objek PROJECT semuanya demo, 3 laporan demo |
| Modul WATER dan PEAT (laporan) | didukung `WadReportingPage` | sama (`module=WATER/PEAT`) | sama | **BELUM ADA halaman** — tidak ada route; objek WATER 36 dan PEAT 10 di produksi semuanya demo |
| Halaman observasi prototipe: `WadWaterMonitoringPage`, `WadWaterCalendarPage`, `WadWaterMapPage`, `WadFieldRecordingPage` | adapter demo in-memory (`adapters/*`) | tidak ada endpoint tulis | tidak ada | **BELUM ADA di produksi** — tidak dirutekan; simpanan manual hanya "sesi demo pengujian" |

Catatan penting: `MstWadObject` berisi 169 baris = 106 TMAT riil (hasil sync MyPAD, semua berkoordinat) + 63 objek demo (7 FLOOD, 10 PEAT, 10 PROJECT, 36 WATER). Jadi modul laporan umum saat ini **belum berisi data operasional riil**; data riil WAD berada di tabel operasional 5.1.

### 5.3 Tumpang tindih dan rekomendasi (tanpa merge/migrasi data)

Ada tiga representasi identitas persil yang hidup berdampingan:

1. `MstPersil` — master hasil sync 6 sumber (2.880 baris), unik per `(Sumber, KodePersil)`.
2. `MstWadObject` modul `PERSIL` — objek laporan umum; di produksi hanya 7 baris demo.
3. Kolom teks `persil` di `TrnWadSipon`/`TrnWadLahanTergenang` — divalidasi aplikasi (`PersilValidAsync`), tanpa FK/Sumber.

Rekomendasi (belum dikerjakan): tetapkan identitas kanonis `(Sumber, KodePersil)` sebagai kunci lintas modul; tambahkan kolom `PersilSumber`/`KodePersil` bertipe sama pada tabel operasional saat ada kebutuhan tulis; perlakukan `MstWadObject` PERSIL sebagai katalog objek laporan, bukan salinan master persil. Jangan menggabungkan tabel, memindahkan data, atau menambah FK tanpa keputusan pemilik data.

## 6. Relasi aktual persil–WAD–GIS–IoT

| Relasi | Jenis | Bukti | Status |
|---|---|---|---|
| `TrnGisLayerEdit.TicketId → TrnLynRequest.Id` | FK nyata, `ON DELETE SET NULL` | `TrnGisLayerEdit_TicketId_fkey` di katalog produksi | **Terbukti** |
| `TrnWadOverflowLog.KodeAset → MstWadBangunanAir.KodeAset` | FK nyata, cascade | Katalog cluster uji + DDL | **Terbukti** |
| `TrnWadReport.ObjectId → MstWadObject.Id`; `TrnWadReportPhoto.ReportId → TrnWadReport.Id` | FK nyata | Katalog cluster uji + `AppDbContext` | **Terbukti** |
| `TrnWadSubsidenFoto (KodePatok, Periode) → TrnWadSubsiden` | FK komposit | Katalog + DDL | **Terbukti** |
| `TrnWadSipon.persil` / `TrnWadLahanTergenang.persil` → `MstPersil` | **Validasi aplikasi saja** | `PersilValidAsync` (WadOperationsController): cocokkan `KodePersil` ATAU `PersilId` ATAU `NamaPersil` (case-insensitive) di antara baris `Aktif`; **dilewati** bila `MstPersil` kosong; tidak membedakan `Sumber` | **Belum FK**; rawan ambigu |
| `MstWadObject` modul PERSIL → `MstPersil` | Tidak ada relasi/kolom | 7 objek FLOOD: 0 cocok ke `MstPersil`, 7 tidak cocok (semua demo) | **Tidak terhubung** |
| `MstPersil` ↔ geometri/poligon GIS | Tidak ada di HelpDesk | 2.880 baris, 2.509 aktif; 913 baris punya koordinat titik (882 di antaranya aktif) — `Latitude`/`Longitude` master/sinkronisasi, bukan poligon; PostGIS tidak terpasang di HelpDesk | **Belum terbukti**; poligon aktual hanya di WebGIS (tidak diverifikasi) |
| `MstPersil` ↔ `MstQcPersil` | Tidak ada FK; master terpisah | Katalog | Terpisah (modul QC punya cache persil sendiri) |
| WAD ↔ perangkat IoT | Tidak ada FK/kolom penghubung | Katalog + kode | **Tidak ada relasi** |
| `MstWadObject` TMAT (106 titik) ↔ IoT/logging | Tidak ada FK | Titik hasil sync MyPAD, koordinat hanya untuk peta | Tidak terhubung langsung |

Angka kecocokan persil (SELECT read-only produksi): **883 `KodePersil` aktif muncul di lebih dari satu sumber** — artinya pencocokan berbasis kode saja tidak unik lintas sumber. Untuk baris operasional saat ini dampaknya nol karena `TrnWadSipon` dan `TrnWadLahanTergenang` masih 0 baris. `TrnGisLayerEdit` juga 0 baris, sehingga alur tiket→staging→approval belum memiliki data uji nyata.

Konfirmasi arah data: observasi WAD **tidak** mengubah poligon GIS; perubahan layer hanya melalui `TrnGisLayerEdit` (DRAF → MENUNGGU_PERIKSA → DIPUBLIKASIKAN/PERLU_PERBAIKAN) dan penerbitan fisik ke WebGIS belum aktif (`WebGisWrite` kosong → `PublishState='MENUNGGU_WEBGIS'`).

## 7. Sumber data kartu dashboard

### 7.1 Hub WAD (`/ecs`, `GET /api/wad/summary` → `WadDashboardService`)

| Kartu/metrik | Definisi | Sumber | Data riil/sampel |
|---|---|---|---|
| Perhatian (total, offline, kondisi) | `offline logger + jumlah bangunan kondisi berisiko` | SQL Server `dbo.MstLogger`/`TrnLoggerRawHdr` (offline jika `AgeSeconds > IntervalMenit×2`); `TrnWadOverflowLog` terbaru per `kode_aset` + `MstWadBangunanAir` | Riil: 17 bangunan, 5.152 log; logger mengikuti data SQL Server |
| Layanan aktif/total | Menu `WAD`/`WAD_*` bertipe MENU; aktif = punya route | `UtlMenu` (PostgreSQL) | Riil (mengikuti seed menu) |
| Cakupan wilayah + minggu terakhir | Wilayah bangunan aktif; `Minggu` log terbaru | `MstWadBangunanAir`, `TrnWadOverflowLog` | Riil |
| Ringkasan lapangan | Unit pengamatan (bangunan aktif), patok subsiden (distinct), petugas aktif 30 hari (relatif tanggal log terbaru), laporan hari ini (WIB) | `MstWadBangunanAir`, `TrnWadSubsiden`, `TrnWadOverflowLog` | Riil (17 unit, 16 observasi, 5.152 log) |
| Perangkat | Jumlah agen IoT + firmware dominan | `MstIotDeviceAgent` | Riil: 2 agen |

Kartu "laporan WAD" pada halaman modul (`/ecs/lahan-tergenang`, `/ecs/projek`) memakai `TrnWadReport` dan saat ini sepenuhnya demo (butir 5.2) — jangan ditampilkan sebagai capaian operasional.

### 7.2 Dashboard/Peta GIS

| Kartu | Sumber | Status |
|---|---|---|
| Layer, tile, status WebGIS | `GET /api/gis/...` → WebGIS eksternal read-only (`GisController`, publisher tidak aktif) | **BELUM TERVERIFIKASI** — jumlah poligon/layer aktual tidak dapat dipastikan dari HelpDesk |
| Persil master | `MstPersil` | 2.880 baris; 2.509 aktif; 913 punya koordinat titik |
| Persil dengan relasi geometri | — | **BELUM TERVERIFIKASI** (WebGIS tidak diakses) |
| Poligon aktual di layer GIS | — | **BELUM TERVERIFIKASI**; jangan menyatakan 2.880 persil = 2.880 poligon |
| Status perubahan layer | `TrnGisLayerEdit` | 0 baris: DRAF 0, MENUNGGU_PERIKSA 0, DIPUBLIKASIKAN 0, menunggu WebGIS 0, PUBLISHED 0 |
| WAD terhubung/tidak ke persil | WAD operasional via teks persil (0 baris); objek FLOOD 7 tidak cocok | 0 terhubung, 7 tidak cocok (demo) |

## 8. Ketidakcocokan, risiko, dan hal yang belum terverifikasi

1. **Dokumentasi inventaris sempat tertinggal**: semula 81 tabel dan tanpa `MstPersil`/`TrnGisLayerEdit`. Sudah dikoreksi (83 tabel, banner status, 25 anotasi, 2 bagian baru).
2. **Panduan deployment lama** tidak menandai skrip yang hanya valid pra-rename. Sudah diperbaiki + header per skrip.
3. **`2026-11-26-persil-master-sync.sql` tidak kompatibel pasca-rename** pada `ALTER TABLE "WadObject"` — harus dijalankan sebelum migration (didokumentasikan; tidak diubah isinya).
4. **Laporan WAD umum seluruhnya demo** di produksi; jangan diklaim sebagai data operasional.
5. **Pencocokan persil ambigu**: 883 kode aktif ganda lintas sumber; validasi aplikasi tidak memakai `Sumber`. Berisiko saat tabel operasional mulai diisi.
6. **Tidak ada FK WAD/GIS → `MstPersil`**; relasi hanya aplikasi.
7. **Koordinat `MstPersil` bukan geometri**; tidak ada PostGIS di HelpDesk.
8. **WebGIS tidak dapat diverifikasi** (layer, poligon, publish state); integrasi belum dikonfirmasi dengan Tim GIS.
9. **`.worktrees/iot-threshold-config`** (branch `feat/iot-threshold-config`) masih memetakan `ToTable("IotParameterThreshold")` dan entity terkait; setelah rename ia akan gagal. Perlu penyesuaian saat digabung (tidak diubah sekarang).
10. **`IotDeviceCredential` produksi tidak diuji isinya** (hanya jumlah); uji memakai data sintetis.
11. **Konsumen luar repository** (BI, query manual, alat pihak ketiga) tidak dapat diinventaris dari kode — status BELUM TERVERIFIKASI. Pemindaian share Z (`APIMyAISGHS`, `APIMyAISRSTM`, `APIMyECS`, `HelpDesk`, `iot-ota`) dengan filter php/sql/json/js/cs **tidak menemukan** referensi nama tabel yang di-rename.
12. **Tidak ada pengujian browser/MQTT/firmware nyata** untuk perubahan ini; verifikasi terbatas pada build, tes otomatis, katalog database, dan uji cluster.
13. **Zona waktu server produksi -05** sementara aplikasi memakai WIB (UTC+7) di beberapa metrik "hari ini"; bukan akibat rename, tetapi perlu diingat saat membandingkan timestamp.

## 9. Build dan tes yang benar-benar dijalankan

Dijalankan 26 November 2026 pada repository:

- `dotnet build -c Release` (AuthUtility.sln) → **0 error** (11 warning pra-ada: konfigurasi solution + nullable QC).
- `dotnet build tools/WadDataImport -c Release` → 0 error; `tools/PersilSyncRunner -c Release` → 0 error.
- `dotnet test tests/AuthUtility.Tests -c Release` → **361 lulus / 3 gagal / 364**. Ketiga kegagalan adalah baseline pra-perubahan:
  - `QcNumberingTests.FindingNumberStillIdentityBasedWithCommodityPrefix` (format `QC-KELAPA-F-` vs `QC-KLP-F-`)
  - `QcFindingFlowTests.FullFindingLifecycleWithStampedNotesAndVerifier` (akar masalah sama)
  - `WadReportControllerTests.DeniedPermissions_StopBeforeDatabaseAndFileAccess` (ForbidResult vs NotFoundObjectResult)
- `dotnet test … --filter "FullyQualifiedName~Iot"` → **72/72 lulus**.
- Frontend: `npx tsc -b` bersih; `npm run build` sukses (warning ukuran chunk bawaan).
- Sejak build di atas, hanya komentar SQL, dokumentasi, dan label skrip yang berubah — tidak ada perubahan kode yang memerlukan build ulang.
- Uji database: cluster uji (forward, verifikasi, rollback, re-apply, 24/24 row count, 2 view queryable) + drill kredensial sintetis (butir 4).

## 10. Rencana rilis dan rollback (belum dijalankan di produksi)

Kode dan skema saling terikat: kode baru hanya mengenal nama baru; kode lama hanya mengenal nama lama.

1. Tetapkan jendela maintenance dan **backup** `pg_dump` database `helpdeskasd` + catat row count 25 tabel + backup volume foto WAD/firmware.
2. Bekukan penulisan singkat (stop/scale Backend) agar tidak ada ingest MQTT/OTA atau tulis WAD selama rename.
3. Verifikasi objek yang sudah ada di produksi (`MstPersil` 2.880 baris, `TrnGisLayerEdit` 0 baris) memang hasil skrip yang disetujui; jalankan hanya skrip yang belum diterapkan.
4. Jalankan `sql/2026-11-26-rename-tables-mst-utl-trn.sql` (satu transaksi, advisory lock, `lock_timeout`).
5. Jalankan `sql/2026-11-26-wad-persil-identity.sql` setelah rename (kolom nullable, tanpa backfill).
6. Verifikasi: 25 nama baru ada, 0 nama lama; row count identik; `VwLynRequestMonitoring` dan `VwQcApprovalPending` queryable; kolom `persil_master_id` ada dan seluruh baris lama NULL.
7. Deploy Backend + Frontend versi baru (commit yang sama dengan audit ini) dalam jendela yang sama.
8. Smoke test: login; halaman WAD overflow/subsiden/foto; `GET /api/wad/summary`; penomoran QC (buat 1 draft); log tiket; status perangkat + telemetry/OTA; ingest MQTT bridge; webhook EMQX (bila dipakai); sinkronisasi persil manual; satu transaksi Sipon dengan persil master.
9. Rollback bila gagal, **kode lebih dulu** lalu skrip: `wad-persil-identity-rollback.sql` (mengarsipkan tautan non-null ke `UtlWadPersilLinkArchive` sebelum drop kolom) → `rename-tables-mst-utl-trn-rollback.sql` → deploy ulang commit sebelumnya → smoke test lama. Skrip rollback historis **bukan** pengganti.
10. Bila tautan persil akan dipulihkan kemudian: jalankan ulang `wad-persil-identity.sql`, lalu `UPDATE ... FROM "UtlWadPersilLinkArchive"` (contoh di header rollback), dan verifikasi jumlah baris yang dipulihkan = jumlah arsip per tabel. Jangan hapus tabel arsip sebelum verifikasi dan persetujuan pemilik data.

Semua langkah di atas adalah rencana; **tidak ada yang dieksekusi pada produksi**.

## 11. File yang diubah

Migration:
- `sql/2026-11-26-rename-tables-mst-utl-trn.sql` (forward, idempotent, advisory lock)
- `sql/2026-11-26-rename-tables-mst-utl-trn-rollback.sql` (rollback lengkap)

Kode backend (hanya string nama tabel; nama kelas/DTO/API tetap):
- `src/AuthUtility.Infrastructure/Data/AppDbContext.cs` — 24 `ToTable(...)`
- `src/AuthUtility.Api/Wad/WadDashboardService.cs` — raw SQL `FROM "TrnWadOverflowLog"`
- `src/AuthUtility.Api/Controllers/WadOperationsController.cs` — 4 cabang `latestLogSql`
- `src/AuthUtility.Api/Qc/QcNumberSeqStore.cs` — `"UtlQcNumberSeq"`
- `src/AuthUtility.Api/Qc/QcNumberGenerator.cs` — komentar
- `src/AuthUtility.Api/Gis/PersilMasterSync.cs` — komentar
- `tools/WadDataImport/Program.cs` — raw SQL
- `tools/PersilSyncRunner/Program.cs` — teks output

Frontend:
- `MyHelpDesk/src/features/ecs/wadOperations/types.ts` — komentar

Dokumentasi (sesi ini):
- `docs/struktur-database-helpdesk-gis.md` — banner status lingkungan, 25 anotasi nama pra-rilis, bagian `MstPersil` dan `TrnGisLayerEdit`, koreksi 81 → 83 tabel
- `deployment/README.md` — label pra-rename pada seksi WAD reporting dan MQTT bridge; matriks kompatibilitas skrip; urutan instalasi baru vs upgrade
- `docs/2026-11-26-laporan-rename-tabel.md` — dokumen ini

Label komentar (tanpa perubahan SQL) pada: `2026-11-07-iot-ota-control-plane.sql`, `2026-11-11-qc-core-schema.sql`, `2026-11-16-wad-reporting.sql`, `2026-11-17-wad-real-data.sql`, `2026-11-17-iot-mqtt-bridge.sql`, `2026-11-18_monitoring_views.sql`, `2026-11-19-iot-test-device-cleanup.sql`, `2026-11-19-qc-foundation.sql`, `2026-11-19-qc-foundation-rollback.sql`, `2026-11-19-qc-fase2-workflow.sql`, `2026-11-23-rename-device-type-awlcr-esp32.sql`, `2026-11-26-persil-master-sync.sql`, `wad-reporting-demo-fixture.sql`, `contoh_sensus_rna_ulat_api.sql`.

Bukti uji (tidak di-commit, ter-gitignore): `.tmp-pgtest/evidence-01…07`, skrip patch dokumen/label di folder yang sama.

## 12. Konfirmasi batas pekerjaan

- **SQL Server 192.168.9.9**: hanya SELECT. Tidak ada INSERT/UPDATE/DELETE/MERGE/DDL/EXEC tulis, tidak ada perubahan data master.
- **PostgreSQL produksi**: seluruh kueri memakai sesi read-only (`default_transaction_read_only=on`). Tidak ada migration, rollback, DDL, atau perubahan data di produksi. Tidak ada skrip historis yang dijalankan di produksi.
- **Tidak ada** penggabungan/penghapusan/pembuatan ulang tabel; tidak ada perubahan header/UI/UX/API/alur bisnis; MQTT, OTA, dan sinkronisasi persil tidak diganggu.
- **WebGIS/PostGIS**: tidak disentuh — tidak ada perubahan `gis.layer_*`, kredensial, hak akses, atau konfigurasi publish; `WebGisWrite` tidak diaktifkan; tidak ada publish/re-publish/pemrosesan antrean.
- **Rahasia**: tidak ada password, connection string, token, atau hash kredensial yang disalin ke kode, migration, laporan, atau output percakapan; kredensial diambil runtime ke variabel lingkungan dan tidak dicetak.
- Informasi yang tidak dapat diperiksa ditandai **BELUM TERVERIFIKASI**, tanpa asumsi.
