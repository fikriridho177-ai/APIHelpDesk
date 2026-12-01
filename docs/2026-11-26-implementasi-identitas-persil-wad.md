# Implementasi Identitas Persil WAD (Tahap 1) — HelpDesk-ASD

Tanggal: 26 November 2026
Lingkup: transaksi baru Sipon dan Lahan Tergenang (`TrnWadSipon`, `TrnWadLahanTergenang`) + API pencarian persil + `PersilSelect`.
Lingkungan uji: cluster PostgreSQL lokal 18.7 (127.0.0.1:55432, database `hdb_persil_e2e` / `hdb_persil_guard`), unit test backend, build frontend.
**Tidak ada migration, DDL, atau perubahan data di PostgreSQL produksi. Tidak ada perubahan WebGIS, MQTT/OTA, atau SQL Server.**

Status label: **SUDAH TERBUKTI** (bukti kode + uji), **BELUM TERVERIFIKASI** (tidak dapat diuji dari sini), **USULAN** (belum dijalankan).

---

## 1. Bukti stabilitas `MstPersil.Id` dan keunikan `(Sumber, KodePersil)`

**SUDAH TERBUKTI** — katalog database uji (replika skema snapshot produksi, pasca-rename):

| Objek | Definisi |
|---|---|
| `MstPersil.Id` | `bigint`, `PRIMARY KEY ("Id")`, `bigserial` (sequence) |
| `UX_MstPersil_Sumber_Kode` | `UNIQUE ("Sumber", "KodePersil")` |
| Indeks pendukung | `IX_MstPersil_Kode`, `IX_MstPersil_Aktif (Sumber, Aktif)`, `IX_MstPersil_Wilayah (Sumber, KodeWilayah)` |

**Mekanisme sync** (`src/AuthUtility.Api/Gis/PersilMasterSync.cs`): per sumber, baris lama dimuat lalu dipetakan `byKode` (`Sumber` + `KodePersil`, case-insensitive). Baris yang cocok di-`Apply` (Id tidak disentuh); baris baru dibuat; baris yang hilang dari sumber hanya `Aktif=false` (tidak dihapus). Tidak ada `DELETE`.

**Uji siklus (unit test, data sintetis)** — `WadPersilIdentityTests.Sync_RepeatedRuns_KeepMasterIds_AndDeactivateInsteadOfDelete`:

1. Sync #1: kode A, B → dua baris; `Id` A/B dicatat.
2. Sync #2: B berubah nama → `Id` sama, nama diperbarui.
3. Sync #3: B hilang dari sumber → `Aktif=false`, `Id` tetap.
4. Sync #4: B muncul lagi → `Id` yang sama, `Aktif=true`.
5. Duplikat baris dalam satu sumber (kode sama) digabung menjadi satu baris master (`Sync_DuplicateRowsInOneSource_ProduceSingleMasterRow`).

Catatan: unit test memakai provider InMemory (tidak menegakkan UNIQUE), sehingga keunikan `(Sumber, KodePersil)` dibuktikan dari constraint PostgreSQL pada database uji, bukan dari InMemory.

## 2. Perubahan tabel, API, dan frontend

### 2.1 Tabel (migration baru, belum dijalankan di produksi)

`sql/2026-11-26-wad-persil-identity.sql`:

| Tabel | Perubahan |
|---|---|
| `TrnWadSipon` | `persil_master_id bigint NULL` + FK `FK_TrnWadSipon_MstPersil` → `MstPersil("Id")` `ON DELETE RESTRICT` + indeks `IX_TrnWadSipon_PersilMasterId` |
| `TrnWadLahanTergenang` | `persil_master_id bigint NULL` + FK `FK_TrnWadLahanTergenang_MstPersil` + indeks `IX_TrnWadLahanTergenang_PersilMasterId` |

Prinsip yang dipegang: kolom teks `persil` **tidak dihapus/diubah**; tidak ada backfill; baris lama `persil_master_id = NULL`; master, transaksi, dan geometri GIS tetap tabel terpisah.

Rollback: `sql/2026-11-26-wad-persil-identity-rollback.sql` (arsipkan tautan non-null → drop FK → indeks → kolom; baris dan teks tetap).

Entity/mapping: `WadSiponInspection.PersilMasterId`, `WadFloodedLandObservation.PersilMasterId`, dipetakan di `AppDbContext` (`persil_master_id`, FK RESTRICT).

### 2.2 API

| Endpoint | Perubahan |
|---|---|
| `GET /api/gis/persil` | Tidak lagi menggabungkan kode ganda. Setiap kandidat `(Sumber, KodePersil)` tampil sebagai baris sendiri, urut `KodePersil` lalu `Sumber`. Bentuk respons tidak berubah (`items[]` dengan `id`, `sumber`, `kodePersil`, `komoditas`, `kodeWilayah`, `aktif`, …). `limit` kini membatasi jumlah baris kandidat, bukan kode unik. |
| `POST /api/wad/sipon`, `POST /api/wad/lahan-tergenang` | Menerima `persilMasterId` opsional. Bila ada: divalidasi harus aktif dan teks harus cocok; kode kanonis dari master disimpan. Bila tidak ada: perilaku lama dipertahankan hanya jika kandidat tunggal; kandidat >1 ditolak 400 tanpa memilih sumber. Respons record menambah `persilMasterId`. |
| `GET /api/wad/sipon`, `GET /api/wad/lahan-tergenang` | Record menambah `persilMasterId` (NULL untuk data lama). |

Logika validasi: `WadOperationsController.ResolvePersilAsync` (`WadOperationsController.cs:592`), dipakai kedua endpoint (`:492`, `:544`).

### 2.3 Frontend

| File | Perubahan |
|---|---|
| `MyHelpDesk/src/features/ecs/components/PersilSelect.tsx` | Judul opsi menampilkan **sumber · komoditas · wilayah · afdeling · luas · nonaktif**. Deteksi kode yang muncul di beberapa sumber dan menampilkan pesan "Pilih baris yang tepat dari daftar" (bukan memilih salah satu). `onPick` meneruskan `PersilMasterOption` (termasuk `id`). |
| `MyHelpDesk/src/features/ecs/pages/WadFieldLogPage.tsx` | Form Sipon & Lahan menyimpan `persilMasterId`; dikirim saat simpan; di-reset bila pengguna mengetik ulang kode. Prefill koordinat memakai `persilCoords()` (aturan butir 4). |
| `MyHelpDesk/src/features/ecs/wadOperations/types.ts` | `PersilMasterId` pada record; `persilMasterId?` pada input. |

Desain/header halaman tidak berubah; hanya tambahan metadata opsi dan pesan validasi.

## 3. Perilaku permintaan lama dan kode ambigu

Daftar konsumen yang diperiksa:

- `PersilSelect` dipakai `WadFieldLogPage` (aktif) dan `WadFieldRecordingPage` (prototipe tanpa route; hanya menyimpan draft di sesi, tidak POST).
- `gisEditApi.searchPersil` (WebGIS) **tidak dipanggil** di kode saat ini; bentuk respons tetap sama bila dipakai.
- Tidak ada konsumen backend lain yang menulis persil WAD; QC/Sensus memakai reader SQL Server sendiri (`QcPersilReader`, `PersilReader`), bukan `MstPersil`.
- Klien API eksternal di luar repo: **BELUM TERVERIFIKASI**.

| Permintaan | Perilaku baru |
|---|---|
| `persilMasterId` valid + teks cocok/kosong | Diterima; kode kanonis master disimpan; FK terisi |
| `persilMasterId` tidak ada / nonaktif | 400 "tidak ditemukan atau tidak aktif" |
| Teks ≠ kode milik ID | 400 "tidak cocok dengan ID yang dipilih" |
| Teks kode/nama cocok tepat 1 baris aktif | Diterima (kompatibel); referensi Id ikut disimpan |
| Teks cocok >1 baris (multi-sumber) | 400 menyebut jumlah/sumber; tidak ada sumber dipilih diam-diam |
| Teks tidak ada di master | 400 "tidak ada di master persil" |
| `MstPersil` kosong (belum sync) | Validasi dilewati seperti sebelumnya; teks disimpan, Id NULL |

Dampak terhadap konsumen lama: respons hanya **bertambah field**; penolakan baru hanya terjadi pada kode yang memang ambigu. Lingkungan yang menjalankan penolakan ini saat ini adalah lingkungan uji/kode, bukan produksi (belum dideploy).

## 4. Aturan prefill koordinat

`persilCoords()` di `WadFieldLogPage.tsx:46`:

- prefill hanya bila **lintang dan bujur sama-sama** tidak null;
- keduanya numerik valid, **bukan 0**, dan berada di rentang global (lintang −90…90, bujur −180…180);
- bila syarat tidak terpenuhi: **kedua kolom tidak diisi** (nilai manual yang sudah ada dibiarkan), dan muncul keterangan "Koordinat persil tidak lengkap/valid — isi manual bila perlu.";
- tidak ada bounding box wilayah baru, tidak ada penulisan ulang `MstPersil`.

Contoh data nyata yang kini tidak lagi mengisi satu sisi: `RSTM_KELAPA KI-2/B.B2` (hanya bujur).

## 5. Hasil pengujian dan keterbatasannya

| Uji | Hasil |
|---|---|
| 11 unit test baru (`WadPersilIdentityTests`) | **Lulus 11/11** — meliputi kode ganda ditolak, pilih ID menyimpan referensi, teks/ID tidak cocok, ID tidak ada/nonaktif, kode tunggal lama, master kosong, data lama tanpa ID, pencarian menampilkan semua kandidat, stabilitas ID lintas 4 siklus sync, duplikat sumber digabung |
| Full suite backend (`dotnet test -c Release`) | **372 lulus, 3 gagal (baseline pra-ada)**: `WadReportControllerTests.DeniedPermissions_StopBeforeDatabaseAndFileAccess`, `QcFindingFlowTests.FullFindingLifecycleWithStampedNotesAndVerifier`, `QcNumberingTests.FindingNumberStillIdentityBasedWithCommodityPrefix` — ketiganya tidak menyentuh perubahan ini |
| Typecheck frontend (`tsc -b`) | Bersih |
| Build frontend (`vite build`) | Sukses |
| Migration di cluster lokal | Lihat 5.1 |

### 5.1 Uji migration (database uji `hdb_persil_e2e`, snapshot pra-rename)

1. Guard: menjalankan skrip identity pada skema pra-rename → ditolak `Tabel TrnWadSipon/TrnWadLahanTergenang belum ada…` (tidak ada perubahan).
2. Urutan: `persil-master-sync` → `rename` → insert 2 `MstPersil` sintetis (kode `08-02` di `GHS_KELAPA` dan `GHS_NANAS`) → `identity` → sukses.
3. Katalog: dua kolom `bigint NULL`, dua FK `ON DELETE RESTRICT`, dua indeks.
4. FK: insert `persil_master_id=2` sukses; `999999` ditolak `violates foreign key constraint`.
5. Rollback: 0 kolom, 0 FK; baris `sipon:1:08-02`, `lahan:1:LAMA-TANPA-ID` tetap.
6. Re-apply: FK kembali; baris tetap; `persil_master_id` baris lama menjadi NULL sampai dipulihkan dari `UtlWadPersilLinkArchive` (prosedur restore ada di header skrip rollback).

Bukti mentah: `.tmp-pgtest/evidence-08-persil-identity.txt` (di-gitignore).

**Keterbatasan:** belum ada uji browser (form/pesan ambigu), belum ada uji API terhadap server berjalan, belum ada uji perangkat, dan seluruh uji memakai data sintetis. Klaim UI hanya sebatas typecheck + build.

## 6. Urutan migration rename dan identity

**Fresh install:** `2026-11-26-persil-master-sync.sql` → `2026-11-26-rename-tables-mst-utl-trn.sql` → `2026-11-26-gis-edit-staging.sql` → `2026-11-26-wad-persil-identity.sql` → deploy kode (lihat `deployment/README.md`).

**Produksi (tabel masih pra-rename):** backup → rename → verifikasi 25 tabel → `wad-persil-identity` → deploy kode baru → verifikasi.

Skrip identity memakai nama pasca-rename dan menolak berjalan bila rename belum dilakukan, sehingga tidak mungkin bertumpuk dengan rename.

## 7. Rollback dan dampaknya

`2026-11-26-wad-persil-identity-rollback.sql` menghapus FK, indeks, dan kolom `persil_master_id` pada kedua tabel. Sebelum drop, seluruh tautan non-null disalin ke `UtlWadPersilLinkArchive` (`SourceTable`, `SourceId`, `Persil`, `PersilMasterId`, `ArchivedAt`).

- Data transaksi tetap; teks `persil` tetap; data lama tanpa ID tetap terbaca.
- Tautan transaksi yang dibuat setelah migration tidak hilang dari database: tersimpan di tabel arsip dan dapat dipulihkan dengan `UPDATE ... FROM "UtlWadPersilLinkArchive"` setelah forward migration dijalankan ulang (contoh ada di header skrip rollback).
- Tabel arsip tidak dihapus otomatis; jangan drop sebelum jumlah baris yang dipulihkan diverifikasi dan pemilik data menyetujui.
- Kode baru harus ikut di-rollback bersamaan: bila kolom sudah dihapus tetapi API baru masih berjalan, POST dengan `persilMasterId` akan gagal (kolom tidak ada). Urutan aman: rollback kode → rollback migration.

## 8. File yang diubah

Backend (`E:\git-pkb\APIHelpDesk`):

- `src/AuthUtility.Domain/Entities/WadRealDataEntities.cs`
- `src/AuthUtility.Infrastructure/Data/AppDbContext.cs`
- `src/AuthUtility.Api/Controllers/WadOperationsController.cs`
- `src/AuthUtility.Api/Controllers/GisPersilController.cs`
- `src/AuthUtility.Api/Wad/WadOperationsDtos.cs`
- `sql/2026-11-26-wad-persil-identity.sql` (baru)
- `sql/2026-11-26-wad-persil-identity-rollback.sql` (baru)
- `tests/AuthUtility.Tests/WadPersilIdentityTests.cs` (baru)
- `deployment/README.md` (urutan & matriks skrip)
- `docs/struktur-database-helpdesk-gis.md` (kolom/FK target pada dua tabel)
- `docs/2026-11-26-implementasi-identitas-persil-wad.md` (laporan ini)

Frontend (`E:\git-pkb\MyHelpDesk`):

- `src/features/ecs/components/PersilSelect.tsx`
- `src/features/ecs/pages/WadFieldLogPage.tsx`
- `src/features/ecs/wadOperations/types.ts`

## 9. Status lingkungan

| Lingkungan | Status |
|---|---|
| PostgreSQL produksi | **Tidak disentuh** pada tahap ini. Rename 25 tabel dan migration identity **belum dijalankan**; skema produksi masih pra-rename sesuai audit 2026-11-26 02:52 (tidak diperiksa ulang pada tahap ini) |
| WebGIS | Tidak diubah; tidak ada publish/re-publish |
| SQL Server 192.168.9.9 | Hanya SELECT oleh kode aplikasi; tidak ada perubahan |
| MQTT/OTA | Tidak diubah; tidak ada perintah ke perangkat |
| Data demo | `IsDemo` tidak diubah |

## 10. Sisa pekerjaan (USULAN, belum dikerjakan)

1. Uji browser nyata: kode ganda muncul dua baris, pilih salah satu → tersimpan dengan ID benar; pesan ambigu dan pesan koordinat tampil.
2. Uji kontrak API terhadap server uji berjalan (bukan hanya unit test).
3. Backfill `TrnWadSipon`/`TrnWadLahanTergenang` lama — **butuh approval data terpisah**; saat ini 0 baris operasional.
4. Terapkan pola yang sama pada halaman/route baru (WATER/PEAT, laporan FLOOD) bila akan memakai persil.
5. Putuskan apakah `PersilMasterId` menjadi wajib untuk klien baru setelah masa transisi; saat ini opsional (nullable).
