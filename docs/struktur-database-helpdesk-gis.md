# Inventaris database HelpDesk dan rancangan GIS

Pemeriksaan 26 November 2026 pada database `helpdeskasd`, menggunakan koneksi `DefaultConnection` backend dan sesi PostgreSQL read-only. Hasil adalah snapshot skema yang terlihat oleh akun koneksi; tidak ada baris bisnis, password, atau connection string yang disalin. Pemeriksaan pertama menemukan 81 tabel dasar pada schema `public`; pemeriksaan ulang 2026-11-26 02:55:43 waktu server (≈14:55 WIB) menemukan 83 tabel karena `MstPersil` dan `TrnGisLayerEdit` sudah dibuat oleh skrip bertanggal sama. Inventaris di bawah mencakup semua kolom, tipe, nullability, default/identity, primary key dan foreign key yang terdaftar, termasuk tabel backup yang ada saat pemeriksaan. View tidak termasuk dalam hitungan tabel.

> **Status pembacaan dokumen (26 November 2026).** Heading dan definisi di bawah memakai **nama target rilis** (prefiks `Mst`/`Utl`/`Trn`, PascalCase). Kondisi tiap lingkungan saat diperiksa:
>
> | Lingkungan | Waktu pemeriksaan | Nama tabel aktual | Keterangan |
> |---|---|---|---|
> | Produksi `helpdeskasd` (PostgreSQL 14.20, 192.168.9.7) | 2026-11-26 02:52:16 dan 02:55:43 waktu server (≈14:52 dan 14:55 WIB; zona server -05) | 25 tabel masih memakai nama lama; **tidak satu pun** nama baru ada | **Pra-rename.** Migration rename belum dijalankan di produksi. `MstPersil` dan `TrnGisLayerEdit` sudah ada (bukan bagian rename). |
> | Cluster uji lokal `hdb_rename_test` (PostgreSQL 18.7, 127.0.0.1:55432) | 2026-11-26 (bukti `.tmp-pgtest/evidence-01…07`) | Sebelum migration: nama lama; sesudah migration: nama baru; rollback mengembalikan nama lama; migration diterapkan ulang | Kedua kondisi (pra dan pasca) diuji dengan data sintetis, bukan data produksi |
> | Rilis mendatang | — | Nama target = heading di dokumen ini | Baru berlaku setelah migration dijalankan |
>
> Setiap heading tabel yang berubah diberi keterangan **(produksi pra-rilis: `NamaLama`)**. Bila nama berbeda antara produksi dan target, keterangan itu yang menjadi acuan.

Ekstensi yang ditemukan hanya `plpgsql` versi 1.0. **PostGIS tidak terpasang sebagai ekstensi pada database HelpDesk ini.** Koneksi database GIS eksternal `ConnectionStrings:WebGis` tidak ada dalam appsettings yang diperiksa dan tidak tersedia sebagai environment variable proses pemeriksaan; skema dan ekstensi database GIS eksternal belum dapat diverifikasi. Status proses backend lain atau konfigurasi deployment dapat berbeda. Backend menyediakan pembaca WebGIS read-only untuk `app.layers`, dengan ID layer UUID, tetapi struktur sebenarnya belum diperiksa langsung.

## Arsitektur layanan GIS saat ini

- `UtlMenu` mengelompokkan menu divisi dan hak layanan; `MstLynJenisPermintaan.DivisionMenuId` mengarah ke menu divisi. GIS menggunakan alur layanan yang sama dengan divisi lain, bukan tabel tiket GIS tersendiri.
- `TrnLynRequest` menyimpan tiket (`Id` bigint), menu (`MenuId` integer), pemohon (`RequesterUserId` integer), jenis (`JenisId` integer nullable), status, prioritas, lokasi, jadwal dan penanggung jawab. `Assignee` adalah teks, bukan FK user. Nama/identitas pemohon juga disimpan sebagai snapshot. `RequesterCompanies` merupakan teks gabungan, bukan relasi perusahaan.
- `TrnLynRequestLog` memiliki `RequestId` bigint FK ke tiket dan `UserId` integer FK ke `UtlUser`; menyimpan aksi, status sebelum/sesudah, catatan dan waktu. Baris log terhapus secara cascade bila tiket dihapus.
- `VwLynRequestMonitoring` adalah view monitoring yang menyajikan data tiket, menu, jenis, pemohon dan ringkasan log; bukan tabel transaksi. Endpoint juga membaca entitas tiket untuk keperluan aplikasi.
- `UtlUser.GroupId` terhubung ke `UtlGroup`; `UtlGroupMenu` menghubungkan grup dan menu dengan hak `CanView`, `CanRead`, `CanCreate`, `CanUpdate`, `CanDelete`, `CanApprove`, dan `CanExport`. `UtlMenu.ParentId` membentuk hierarki menu.
- Status layanan dalam kode: `BARU`, `DITERIMA`, `DIJADWALKAN`, `DIPROSES`, `MENUNGGU_INFO`, `SELESAI`, `DITOLAK`, dan `DIBATALKAN`. Aksi `ACCEPT`, `REJECT`, dan `SCHEDULE` menggunakan izin Approve; `PROCESS` dan `FINISH` menggunakan izin Update. Aksi dan transisi dicatat di `TrnLynRequestLog`. Tidak ditemukan tabel approval khusus layanan pada inventaris: approval di sini adalah aksi/perubahan status tiket, bukan sistem approval berjenjang yang berdiri sendiri. `MstQcFormApprovalStep` dan `TrnQcApproval` merupakan mekanisme modul QC, bukan otomatis approval GIS.
- Relasi yang tercantum sebagai FK adalah constraint aktual; hubungan berdasarkan kode atau teks tidak otomatis menjadi FK. Lihat inventaris untuk detail.

## Rekomendasi untuk didiskusikan

Tentukan dahulu apakah database GIS eksternal menjadi sumber utama dan apakah HelpDesk hanya membaca, mengelola atribut, atau mengelola digitasi. Jangan membuat salinan master yang dapat diedit di dua sistem tanpa aturan kepemilikan, sinkronisasi dan penanganan konflik. Integrasi WebGIS saat ini read-only. Pembagian wilayah GHS belum ada dalam GeoJSON yang diperiksa, sehingga perlu sumber resmi; kode persil saja belum terbukti unik.

Jika diputuskan data spasial dikelola di database HelpDesk, usulan berikut mengikuti pola nama `Mst`/`Trn`/`History` dan kolom PascalCase yang dominan, bukan skema yang sudah ada:

| Usulan tabel | Isi dan relasi awal |
|---|---|
| `MstGisPersil` | `Id` bigint identity PK; identitas sumber GIS, perusahaan, kode persil, wilayah/divisi nullable, status aktif, sumber dan versi; geometri terbit `geometry(MultiPolygon,4326)` bila PostGIS tersedia; metadata `CreatedAt`/`UpdatedAt`. Tentukan batas unik setelah memvalidasi identitas sumber. |
| `TrnGisPersilDraft` | `Id` bigint identity PK; `PersilId` bigint nullable FK untuk persil baru, `RequestId` bigint nullable FK ke `TrnLynRequest`, aksi, status draft, atribut dan geometri usulan, versi dasar, pembuat/pemeriksa integer FK ke `UtlUser`, waktu serta catatan. Cek versi dasar sebelum publikasi untuk mencegah overwrite perubahan lain. |
| `HistoryGisPersil` | `Id` bigint identity PK; referensi persil/draft/tiket bila tersedia, aksi, aktor/sumber, waktu, versi, snapshot atribut sebelum/sesudah `jsonb` serta geometri sebelum/sesudah atau referensi versi geometri. Tetapkan retensi, ukuran dan akses audit; hindari cascade yang menghapus sejarah. |

Tipe `integer` selaras dengan `UtlUser`, `UtlGroup`, `UtlMenu` dan jenis layanan; tipe `bigint` selaras dengan tiket dan riwayat layanan. Identitas UUID layer pada WebGIS dapat disimpan terpisah sebagai identitas sumber setelah integrasi diverifikasi; tidak perlu mengasumsikan UUID persil GIS. Pastikan ID sumber tidak dicampur dengan ID internal.

PostGIS, tipe geometri dan indeks GiST memerlukan instalasi/migrasi yang disetujui; tidak ada perubahan database dalam pemeriksaan ini. Sebelum impor, verifikasi CRS dan transformasi, validitas geometri, bentuk Polygon/MultiPolygon, duplikasi, cakupan, izin, backup dan uji rollback. Tetapkan SRID penyimpanan berdasarkan kebutuhan sebenarnya; EPSG:4326 di atas adalah usulan interoperabilitas, dan perhitungan luas/keliling perlu metode geodesik atau proyeksi yang sesuai. Jangan menyimpulkan wilayah dari lokasi atau nomor persil tanpa referensi resmi.

Urutan yang disarankan: inventaris database GIS eksternal dan kontrak akses; tentukan pemilik data serta identitas lintas sistem; cocokkan data GeoJSON dengan sumber resmi; putuskan alur digitasi/approval; rancang versi dan sinkronisasi; baru lakukan migrasi, uji integrasi dan penerapan. Jika data utama tetap di GIS eksternal, tabel HelpDesk dapat dibatasi pada draft/audit dan referensi sumber, sesuai kesepakatan.

## Inventaris tabel `public`

`identity (a)` berarti generated always; `identity (d)` berarti generated by default. Default ditampilkan dari katalog PostgreSQL. Constraint berasal dari `pg_constraint`; indeks unik dan check constraint tidak termasuk cakupan inventaris ini.

### TrnGisLayerEdit

Staging usulan perubahan layer GIS yang terhubung ke tiket layanan. Dibuat oleh `sql/2026-11-26-gis-edit-staging.sql`; nama ini tidak berubah pada rename 2026-11-26. Perubahan tidak langsung menyentuh WebGIS: status review disimpan di tabel ini dan penerbitan fisik hanya dicatat sebagai `MENUNGGU_WEBGIS` selama `ConnectionStrings:WebGisWrite` tidak diisi.

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | `nextval('"TrnGisLayerEdit_Id_seq"')` |
| TicketId | bigint | Ya | - |
| LayerId | uuid | Tidak | - |
| LayerName | character varying(200) | Tidak | - |
| Operation | character varying(10) | Tidak | - |
| TargetFeatureId | character varying(100) | Ya | - |
| FeatureGeojson | jsonb | Ya | - |
| Properties | jsonb | Ya | - |
| Status | character varying(20) | Tidak | 'DRAF' |
| SubmittedByUserId | integer | Ya | - |
| SubmittedByName | character varying(150) | Ya | - |
| SubmittedAt | timestamp with time zone | Ya | - |
| ReviewedByUserId | integer | Ya | - |
| ReviewedByName | character varying(150) | Ya | - |
| ReviewedAt | timestamp with time zone | Ya | - |
| ReviewNote | character varying(1000) | Ya | - |
| PublishState | character varying(25) | Tidak | 'NONE' |
| PublishNote | character varying(500) | Ya | - |
| CreatedByUserId | integer | Tidak | - |
| CreatedByName | character varying(150) | Tidak | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `TrnGisLayerEdit_pkey`: `PRIMARY KEY ("Id")`
- FK `TrnGisLayerEdit_TicketId_fkey`: `FOREIGN KEY ("TicketId") REFERENCES "TrnLynRequest"("Id") ON DELETE SET NULL` (diverifikasi ada di produksi)
- CHECK: `Operation IN ('CREATE','UPDATE','DELETE')`; `Status IN ('DRAF','MENUNGGU_PERIKSA','DIPUBLIKASIKAN','PERLU_PERBAIKAN')`; `PublishState IN ('NONE','PUBLISHED','MENUNGGU_WEBGIS','FAILED')`; `Operation <> 'UPDATE' OR TargetFeatureId IS NOT NULL`
- Indeks: `ix_gis_layer_edit_status (Status, CreatedAt DESC)`, `ix_gis_layer_edit_layer (LayerId)`, `ix_gis_layer_edit_ticket (TicketId)`, `ix_gis_layer_edit_owner (CreatedByUserId, Status)`
- Catatan: `SubmittedByUserId`, `ReviewedByUserId`, `CreatedByUserId` adalah integer tanpa FK eksplisit ke `UtlUser`. Di produksi tabel ini berisi 0 baris saat pemeriksaan.

### TrnLynRequestLog (produksi pra-rilis: `HistoryLynRequestLog`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| RequestId | bigint | Tidak | - |
| UserId | integer | Tidak | - |
| Action | character varying(20) | Tidak | - |
| FromStatus | character varying(20) | Ya | - |
| ToStatus | character varying(20) | Ya | - |
| Note | text | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |

- PK `TrnLynRequestLog_pkey`: `PRIMARY KEY ("Id")`
- FK `TrnLynRequestLog_RequestId_fkey`: `FOREIGN KEY ("RequestId") REFERENCES "TrnLynRequest"("Id") ON DELETE CASCADE`
- FK `TrnLynRequestLog_UserId_fkey`: `FOREIGN KEY ("UserId") REFERENCES "UtlUser"("Id")`

### TrnQcInspectionHistory (produksi pra-rilis: `HistoryQcInspection`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| InspectionId | bigint | Tidak | - |
| UserId | integer | Ya | - |
| Action | character varying(32) | Tidak | - |
| FromStatus | character varying(32) | Ya | - |
| ToStatus | character varying(32) | Ya | - |
| ApprovalLevel | integer | Ya | - |
| Note | text | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |

- PK `TrnQcInspectionHistory_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnQcInspectionHistory_TrnQcInspection`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE RESTRICT`
- FK `FK_TrnQcInspectionHistory_UtlUser`: `FOREIGN KEY ("UserId") REFERENCES "UtlUser"("Id") ON DELETE SET NULL`

### TrnSnsLog (produksi pra-rilis: `HistorySnsLog`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| HeaderId | bigint | Tidak | - |
| UserId | integer | Tidak | - |
| Action | character varying(20) | Tidak | - |
| FromStatus | character varying(20) | Ya | - |
| ToStatus | character varying(20) | Ya | - |
| Note | text | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |

- PK `TrnSnsLog_pkey`: `PRIMARY KEY ("Id")`
- FK `TrnSnsLog_HeaderId_fkey`: `FOREIGN KEY ("HeaderId") REFERENCES "TrnSnsHeader"("Id") ON DELETE CASCADE`
- FK `TrnSnsLog_UserId_fkey`: `FOREIGN KEY ("UserId") REFERENCES "UtlUser"("Id")`

### TrnIotActivityEvent (produksi pra-rilis: `IotActivityEvent`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| DeviceAgentId | uuid | Ya | - |
| EventType | character varying(64) | Tidak | - |
| Message | character varying(2000) | Tidak | - |
| DetailsJson | jsonb | Ya | - |
| OccurredAt | timestamp with time zone | Tidak | - |

- PK `TrnIotActivityEvent_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnIotActivityEvent_MstIotDeviceAgent`: `FOREIGN KEY ("DeviceAgentId") REFERENCES "MstIotDeviceAgent"("Id") ON DELETE SET NULL`

### IotCleanupBackup_20261124_Activity

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Ya | - |
| DeviceAgentId | uuid | Ya | - |
| EventType | character varying(64) | Ya | - |
| Message | character varying(2000) | Ya | - |
| DetailsJson | jsonb | Ya | - |
| OccurredAt | timestamp with time zone | Ya | - |

- Tidak ada PK/FK yang terdaftar.

### IotCleanupBackup_20261124_Configuration

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Ya | - |
| DeviceAgentId | uuid | Ya | - |
| DesiredVersion | integer | Ya | - |
| DesiredJson | jsonb | Ya | - |
| DesiredStatus | character varying(32) | Ya | - |
| DesiredUpdatedAt | timestamp with time zone | Ya | - |
| ReportedVersion | integer | Ya | - |
| ReportedJson | jsonb | Ya | - |
| ReportedStatus | character varying(32) | Ya | - |
| ReportedAt | timestamp with time zone | Ya | - |
| RejectionReason | character varying(2000) | Ya | - |

- Tidak ada PK/FK yang terdaftar.

### IotCleanupBackup_20261124_Device

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Ya | - |
| DeviceId | character varying(128) | Ya | - |
| Name | character varying(200) | Ya | - |
| DeviceType | character varying(64) | Ya | - |
| Platform | character varying(64) | Ya | - |
| BoardType | character varying(128) | Ya | - |
| BoardRevision | character varying(128) | Ya | - |
| Location | character varying(200) | Ya | - |
| Description | text | Ya | - |
| Status | character varying(32) | Ya | - |
| IsActive | boolean | Ya | - |
| LastSeenAt | timestamp with time zone | Ya | - |
| LastDeviceTimestamp | timestamp with time zone | Ya | - |
| LastFirmwareVersion | character varying(128) | Ya | - |
| LastIpAddress | character varying(64) | Ya | - |
| LastRssi | integer | Ya | - |
| LastUptimeSeconds | bigint | Ya | - |
| CapabilitiesJson | jsonb | Ya | - |
| CreatedAt | timestamp with time zone | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |
| LastBatteryVolt | double precision | Ya | - |

- Tidak ada PK/FK yang terdaftar.

### IotCleanupBackup_20261124_OtaEvent

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Ya | - |
| OtaJobId | uuid | Ya | - |
| Sequence | integer | Ya | - |
| EventType | character varying(32) | Ya | - |
| Progress | integer | Ya | - |
| Message | character varying(2000) | Ya | - |
| ReportedFirmwareVersion | character varying(128) | Ya | - |
| OccurredAt | timestamp with time zone | Ya | - |
| ReceivedAt | timestamp with time zone | Ya | - |

- Tidak ada PK/FK yang terdaftar.

### IotCleanupBackup_20261124_OtaJob

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Ya | - |
| DeviceAgentId | uuid | Ya | - |
| FirmwarePackageId | uuid | Ya | - |
| Status | character varying(32) | Ya | - |
| Progress | integer | Ya | - |
| FailureReason | character varying(2000) | Ya | - |
| CurrentFirmwareVersion | character varying(128) | Ya | - |
| ReportedFirmwareVersion | character varying(128) | Ya | - |
| RequestedAt | timestamp with time zone | Ya | - |
| LastActivityAt | timestamp with time zone | Ya | - |
| ConfirmedAt | timestamp with time zone | Ya | - |
| JobNumber | bigint | Ya | - |

- Tidak ada PK/FK yang terdaftar.

### IotCleanupBackup_20261124_Report

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Ya | - |
| DeviceAgentId | uuid | Ya | - |
| Kind | character varying(32) | Ya | - |
| DeviceTimestamp | timestamp with time zone | Ya | - |
| ReceivedAt | timestamp with time zone | Ya | - |
| FirmwareVersion | character varying(128) | Ya | - |
| PayloadJson | jsonb | Ya | - |
| PayloadHash | character varying(128) | Ya | - |

- Tidak ada PK/FK yang terdaftar.

### IotCleanupBackup_20261124_Sensor

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Ya | - |
| DeviceAgentId | uuid | Ya | - |
| SensorTypeId | uuid | Ya | - |
| Label | character varying(128) | Ya | - |
| Protocol | character varying(64) | Ya | - |
| Unit | character varying(64) | Ya | - |
| PinMappingsJson | jsonb | Ya | - |
| ReadIntervalSeconds | integer | Ya | - |
| CalibrationJson | jsonb | Ya | - |
| IsEnabled | boolean | Ya | - |
| CreatedAt | timestamp with time zone | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |

- Tidak ada PK/FK yang terdaftar.

### MstIotDeviceAgent (produksi pra-rilis: `IotDeviceAgent`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Tidak | - |
| DeviceId | character varying(128) | Tidak | - |
| Name | character varying(200) | Tidak | - |
| DeviceType | character varying(64) | Tidak | - |
| Platform | character varying(64) | Tidak | - |
| BoardType | character varying(128) | Tidak | - |
| BoardRevision | character varying(128) | Tidak | - |
| Location | character varying(200) | Tidak | - |
| Description | text | Ya | - |
| Status | character varying(32) | Tidak | - |
| IsActive | boolean | Tidak | true |
| LastSeenAt | timestamp with time zone | Ya | - |
| LastDeviceTimestamp | timestamp with time zone | Ya | - |
| LastFirmwareVersion | character varying(128) | Ya | - |
| LastIpAddress | character varying(64) | Ya | - |
| LastRssi | integer | Ya | - |
| LastUptimeSeconds | bigint | Ya | - |
| CapabilitiesJson | jsonb | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | - |
| UpdatedAt | timestamp with time zone | Tidak | - |
| LastBatteryVolt | double precision | Ya | - |

- PK `MstIotDeviceAgent_pkey`: `PRIMARY KEY ("Id")`

### UtlIotDeviceConfiguration (produksi pra-rilis: `IotDeviceConfiguration`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Tidak | - |
| DeviceAgentId | uuid | Tidak | - |
| DesiredVersion | integer | Tidak | - |
| DesiredJson | jsonb | Tidak | - |
| DesiredStatus | character varying(32) | Tidak | - |
| DesiredUpdatedAt | timestamp with time zone | Tidak | - |
| ReportedVersion | integer | Ya | - |
| ReportedJson | jsonb | Ya | - |
| ReportedStatus | character varying(32) | Ya | - |
| ReportedAt | timestamp with time zone | Ya | - |
| RejectionReason | character varying(2000) | Ya | - |

- PK `UtlIotDeviceConfiguration_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_UtlIotDeviceConfiguration_MstIotDeviceAgent`: `FOREIGN KEY ("DeviceAgentId") REFERENCES "MstIotDeviceAgent"("Id") ON DELETE CASCADE`

### UtlIotDeviceCredential (produksi pra-rilis: `IotDeviceCredential`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Tidak | - |
| DeviceAgentId | uuid | Tidak | - |
| KeyPrefix | character varying(32) | Tidak | - |
| Salt | bytea | Tidak | - |
| KeyHash | bytea | Tidak | - |
| CreatedAt | timestamp with time zone | Tidak | - |
| RevokedAt | timestamp with time zone | Ya | - |

- PK `UtlIotDeviceCredential_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_UtlIotDeviceCredential_MstIotDeviceAgent`: `FOREIGN KEY ("DeviceAgentId") REFERENCES "MstIotDeviceAgent"("Id") ON DELETE CASCADE`

### TrnIotDeviceReport (produksi pra-rilis: `IotDeviceReport`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| DeviceAgentId | uuid | Tidak | - |
| Kind | character varying(32) | Tidak | - |
| DeviceTimestamp | timestamp with time zone | Tidak | - |
| ReceivedAt | timestamp with time zone | Tidak | - |
| FirmwareVersion | character varying(128) | Tidak | - |
| PayloadJson | jsonb | Tidak | - |
| PayloadHash | character varying(128) | Tidak | - |

- PK `TrnIotDeviceReport_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnIotDeviceReport_MstIotDeviceAgent`: `FOREIGN KEY ("DeviceAgentId") REFERENCES "MstIotDeviceAgent"("Id") ON DELETE CASCADE`

### MstIotDeviceSensor (produksi pra-rilis: `IotDeviceSensor`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Tidak | - |
| DeviceAgentId | uuid | Tidak | - |
| SensorTypeId | uuid | Tidak | - |
| Label | character varying(128) | Tidak | - |
| Protocol | character varying(64) | Tidak | - |
| Unit | character varying(64) | Tidak | - |
| PinMappingsJson | jsonb | Tidak | - |
| ReadIntervalSeconds | integer | Tidak | - |
| CalibrationJson | jsonb | Ya | - |
| IsEnabled | boolean | Tidak | true |
| CreatedAt | timestamp with time zone | Tidak | - |
| UpdatedAt | timestamp with time zone | Tidak | - |

- PK `MstIotDeviceSensor_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_MstIotDeviceSensor_MstIotDeviceAgent`: `FOREIGN KEY ("DeviceAgentId") REFERENCES "MstIotDeviceAgent"("Id") ON DELETE CASCADE`
- FK `FK_MstIotDeviceSensor_MstIotSensorType`: `FOREIGN KEY ("SensorTypeId") REFERENCES "MstIotSensorType"("Id") ON DELETE RESTRICT`

### MstIotFirmwarePackage (produksi pra-rilis: `IotFirmwarePackage`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Tidak | - |
| PackageName | character varying(200) | Tidak | - |
| Version | character varying(128) | Tidak | - |
| TargetMcu | character varying(64) | Tidak | - |
| CompatibleBoardProfilesJson | jsonb | Tidak | - |
| CompatibleHardwareRevisionsJson | jsonb | Tidak | - |
| Notes | text | Ya | - |
| FileName | character varying(255) | Tidak | - |
| StoragePath | character varying(500) | Tidak | - |
| SizeBytes | bigint | Tidak | - |
| Sha256 | character varying(128) | Tidak | - |
| SignatureStatus | character varying(32) | Tidak | - |
| CreatedAt | timestamp with time zone | Tidak | - |

- PK `MstIotFirmwarePackage_pkey`: `PRIMARY KEY ("Id")`

### TrnIotOtaEvent (produksi pra-rilis: `IotOtaEvent`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| OtaJobId | uuid | Tidak | - |
| Sequence | integer | Tidak | - |
| EventType | character varying(32) | Tidak | - |
| Progress | integer | Tidak | - |
| Message | character varying(2000) | Ya | - |
| ReportedFirmwareVersion | character varying(128) | Ya | - |
| OccurredAt | timestamp with time zone | Tidak | - |
| ReceivedAt | timestamp with time zone | Tidak | - |

- PK `TrnIotOtaEvent_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnIotOtaEvent_TrnIotOtaJob`: `FOREIGN KEY ("OtaJobId") REFERENCES "TrnIotOtaJob"("Id") ON DELETE CASCADE`

### TrnIotOtaJob (produksi pra-rilis: `IotOtaJob`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Tidak | - |
| DeviceAgentId | uuid | Tidak | - |
| FirmwarePackageId | uuid | Tidak | - |
| Status | character varying(32) | Tidak | - |
| Progress | integer | Tidak | - |
| FailureReason | character varying(2000) | Ya | - |
| CurrentFirmwareVersion | character varying(128) | Ya | - |
| ReportedFirmwareVersion | character varying(128) | Ya | - |
| RequestedAt | timestamp with time zone | Tidak | - |
| LastActivityAt | timestamp with time zone | Tidak | - |
| ConfirmedAt | timestamp with time zone | Ya | - |
| JobNumber | bigint | Tidak | identity (d) |

- PK `TrnIotOtaJob_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnIotOtaJob_MstIotDeviceAgent`: `FOREIGN KEY ("DeviceAgentId") REFERENCES "MstIotDeviceAgent"("Id") ON DELETE CASCADE`
- FK `FK_TrnIotOtaJob_MstIotFirmwarePackage`: `FOREIGN KEY ("FirmwarePackageId") REFERENCES "MstIotFirmwarePackage"("Id") ON DELETE RESTRICT`

### UtlIotParameterThreshold (produksi pra-rilis: `IotParameterThreshold`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| ParameterCode | character varying(100) | Tidak | - |
| LowDanger | numeric(18,6) | Ya | - |
| LowWarning | numeric(18,6) | Ya | - |
| HighWarning | numeric(18,6) | Ya | - |
| HighDanger | numeric(18,6) | Ya | - |
| Active | boolean | Tidak | true |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Tidak | now() |
| LoggerId | integer | Tidak | - |
| Unit | character varying(50) | Ya | - |
| MeasurementWindowMinutes | integer | Ya | - |
| ReferenceSource | character varying(255) | Ya | - |

- PK `UtlIotParameterThreshold_pkey`: `PRIMARY KEY ("Id")`

### MstIotSensorType (produksi pra-rilis: `IotSensorType`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | uuid | Tidak | - |
| Code | character varying(64) | Tidak | - |
| Name | character varying(128) | Tidak | - |
| Model | character varying(128) | Ya | - |
| Protocol | character varying(64) | Tidak | - |
| Unit | character varying(64) | Tidak | - |
| ParametersJson | jsonb | Tidak | - |
| PinRequirementsJson | jsonb | Tidak | - |
| DriverKey | character varying(128) | Tidak | - |
| IsActive | boolean | Tidak | true |
| CreatedAt | timestamp with time zone | Tidak | - |
| UpdatedAt | timestamp with time zone | Tidak | - |

- PK `MstIotSensorType_pkey`: `PRIMARY KEY ("Id")`

### MstHpt

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| Code | character varying(30) | Tidak | - |
| Name | character varying(150) | Tidak | - |
| Kategori | character varying(20) | Tidak | 'HPT'::character varying |
| Komoditas | character varying(20) | Tidak | 'KELAPA'::character varying |
| MenuCode | character varying(50) | Ya | - |
| Description | text | Ya | - |
| SortOrder | integer | Tidak | 0 |
| Active | boolean | Tidak | true |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |
| Form2Enabled | boolean | Tidak | false |
| ReportGroup | text | Tidak | 'LAINNYA'::text |
| BusinessSeedVersion | integer | Tidak | 0 |

- PK `SnsJenis_pkey`: `PRIMARY KEY ("Id")`

### MstHptParameter

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| JenisId | integer | Tidak | - |
| Code | character varying(30) | Tidak | - |
| Name | character varying(150) | Tidak | - |
| Satuan | character varying(30) | Ya | - |
| TipeData | character varying(10) | Tidak | 'NUMBER'::character varying |
| Opsi | character varying(500) | Ya | - |
| Wajib | boolean | Tidak | false |
| IsIndikator | boolean | Tidak | false |
| AmbangSedang | numeric(14,4) | Ya | - |
| AmbangBerat | numeric(14,4) | Ya | - |
| SortOrder | integer | Tidak | 0 |
| Active | boolean | Tidak | true |
| FormScope | text | Tidak | 'ALL'::text |

- PK `MstHptParameter_pkey`: `PRIMARY KEY ("Id")`
- FK `MstHptParameter_JenisId_fkey`: `FOREIGN KEY ("JenisId") REFERENCES "MstHpt"("Id") ON DELETE CASCADE`

### MstHptRule

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| JenisId | integer | Tidak | - |
| ParameterCode | text | Tidak | - |
| Operator | text | Tidak | - |
| ThresholdValue | numeric(19,6) | Tidak | - |
| ThresholdUnit | text | Tidak | ''::text |
| Aggregation | text | Tidak | 'AVG'::text |
| ConditionParameterCode | text | Ya | - |
| ConditionOperator | text | Ya | - |
| ConditionValue | text | Ya | - |
| StatusLahan | text | Ya | - |
| JenisForm | text | Ya | - |
| ResultCode | text | Tidak | 'PERLU_PENGENDALIAN'::text |
| Message | text | Tidak | ''::text |
| Color | text | Tidak | 'red'::text |
| ElseMessage | text | Tidak | ''::text |
| ElseColor | text | Tidak | 'green'::text |
| Active | boolean | Tidak | true |
| SortOrder | integer | Tidak | 0 |
| SeedKey | text | Ya | - |

- PK `MstHptRule_pkey`: `PRIMARY KEY ("Id")`
- FK `MstHptRule_JenisId_fkey`: `FOREIGN KEY ("JenisId") REFERENCES "MstHpt"("Id") ON DELETE CASCADE`

### MstItemSubCategory

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| Code | character varying(50) | Tidak | - |
| Name | character varying(200) | Tidak | - |
| Active | boolean | Tidak | true |

- PK `MstItemSubCategory_pkey`: `PRIMARY KEY ("Id")`

### MstLynJenisPermintaan

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| DivisionMenuId | integer | Tidak | - |
| Code | character varying(50) | Tidak | - |
| Name | character varying(150) | Tidak | - |
| Description | character varying(500) | Ya | - |
| IsOther | boolean | Tidak | false |
| SortOrder | integer | Tidak | 0 |
| Active | boolean | Tidak | true |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstLynJenisPermintaan_pkey`: `PRIMARY KEY ("Id")`
- FK `MstLynJenisPermintaan_DivisionMenuId_fkey`: `FOREIGN KEY ("DivisionMenuId") REFERENCES "UtlMenu"("Id")`

### MstPersil

Master persil hasil sinkronisasi dari sumber SQL Server read-only (sumber GHS/MYPAD/RSTM × komoditas KELAPA/NANAS). Dibuat oleh `sql/2026-11-26-persil-master-sync.sql`; nama ini tidak berubah pada rename 2026-11-26.

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | `nextval('"MstPersil_Id_seq"')` |
| Sumber | character varying(40) | Tidak | - |
| KodePersil | character varying(60) | Tidak | - |
| PersilId | character varying(80) | Ya | - |
| NamaPersil | character varying(200) | Ya | - |
| Komoditas | character varying(20) | Tidak | - |
| KodeWilayah | character varying(40) | Ya | - |
| KodeAfdeling | character varying(40) | Ya | - |
| KodeDivisi | character varying(40) | Ya | - |
| JenisLahan | character varying(60) | Ya | - |
| LuasHa | numeric(12,4) | Ya | - |
| JumlahBaris | integer | Ya | - |
| JumlahPohon | integer | Ya | - |
| TglTanam | date | Ya | - |
| Kcb | character varying(40) | Ya | - |
| PemborongKode | character varying(40) | Ya | - |
| PemborongNama | character varying(200) | Ya | - |
| Latitude | numeric(10,6) | Ya | - |
| Longitude | numeric(10,6) | Ya | - |
| StatusLahan | character varying(40) | Ya | - |
| Aktif | boolean | Tidak | true |
| SyncedAt | timestamp with time zone | Tidak | now() |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstPersil_pkey`: `PRIMARY KEY ("Id")`
- UNIQUE `UX_MstPersil_Sumber_Kode`: `UNIQUE ("Sumber", "KodePersil")`
- CHECK `CK_MstPersil_Komoditas`: `Komoditas IN ('NANAS','KELAPA')`
- Indeks: `IX_MstPersil_Kode (KodePersil)`, `IX_MstPersil_Wilayah (Sumber, KodeWilayah)`, `IX_MstPersil_Aktif (Sumber, Aktif)`
- Catatan: keunikan hanya per `(Sumber, KodePersil)`; kode yang sama dapat muncul di beberapa sumber (di produksi terbukti 883 `KodePersil` aktif berada di lebih dari satu sumber). `Latitude`/`Longitude` adalah titik master/sinkronisasi, bukan geometri poligon, dan hanya sebagian baris yang memiliki koordinat. Tidak ada foreign key dari/ke tabel WAD atau GIS.

### MstQcForm

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"MstQcForm_Id_seq"'::regclass) |
| Code | character varying(64) | Tidak | - |
| Name | character varying(200) | Tidak | - |
| Commodity | character varying(32) | Tidak | - |
| Description | text | Ya | - |
| Active | boolean | Tidak | true |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |
| Version | integer | Tidak | 1 |
| EffectiveFrom | date | Ya | - |
| Pattern | character varying(2) | Ya | - |
| TemplateFile | character varying(200) | Ya | - |
| PrintTitle | character varying(300) | Ya | - |
| ExcelCode | character varying(64) | Ya | - |
| CompanyId | integer | Ya | - |

- PK `MstQcForm_pkey`: `PRIMARY KEY ("Id")`

### MstQcFormApprovalStep

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"MstQcFormApprovalStep_Id_seq"'::regclass) |
| FormId | integer | Tidak | - |
| Level | integer | Tidak | - |
| Label | character varying(100) | Tidak | - |
| JabatanKode | character varying(64) | Ya | - |
| ApproverGroupId | integer | Ya | - |
| MenuCode | character varying(64) | Tidak | 'QC_APPROVAL'::character varying |
| ScopeByAfdeling | boolean | Tidak | false |
| Active | boolean | Tidak | true |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |
| IsCreatorStep | boolean | Tidak | false |

- PK `MstQcFormApprovalStep_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_MstQcFormApprovalStep_MstQcForm`: `FOREIGN KEY ("FormId") REFERENCES "MstQcForm"("Id") ON DELETE RESTRICT`
- FK `FK_MstQcFormApprovalStep_UtlGroup`: `FOREIGN KEY ("ApproverGroupId") REFERENCES "UtlGroup"("Id") ON DELETE SET NULL`

### MstQcGrade

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"MstQcGrade_Id_seq"'::regclass) |
| Kode | character varying(32) | Tidak | - |
| Name | character varying(100) | Tidak | - |
| Komoditas | character varying(32) | Ya | - |
| Urutan | integer | Tidak | 0 |
| Active | boolean | Tidak | true |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstQcGrade_pkey`: `PRIMARY KEY ("Id")`

### MstQcJenisPupuk

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"MstQcJenisPupuk_Id_seq"'::regclass) |
| Kode | character varying(32) | Tidak | - |
| Name | character varying(100) | Tidak | - |
| Satuan | character varying(20) | Tidak | 'gram'::character varying |
| DosisJadwalGram | numeric(12,2) | Ya | - |
| Komoditas | character varying(32) | Ya | - |
| Active | boolean | Tidak | true |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstQcJenisPupuk_pkey`: `PRIMARY KEY ("Id")`

### MstQcMandor

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"MstQcMandor_Id_seq"'::regclass) |
| Name | character varying(150) | Tidak | - |
| WilayahKode | character varying(50) | Ya | - |
| KodeAfdeling | character varying(50) | Ya | - |
| PemborongId | integer | Ya | - |
| Active | boolean | Tidak | true |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstQcMandor_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_MstQcMandor_MstQcPemborong`: `FOREIGN KEY ("PemborongId") REFERENCES "MstQcPemborong"("Id") ON DELETE SET NULL`

### UtlQcNumberSeq (produksi pra-rilis: `MstQcNumberSeq`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"UtlQcNumberSeq_Id_seq"'::regclass) |
| ScopeKey | character varying(120) | Tidak | - |
| LastValue | integer | Tidak | 0 |
| UpdatedAt | timestamp with time zone | Tidak | now() |

- PK `UtlQcNumberSeq_pkey`: `PRIMARY KEY ("Id")`

### MstQcPemborong

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"MstQcPemborong_Id_seq"'::regclass) |
| Kode | character varying(64) | Tidak | - |
| Name | character varying(150) | Tidak | - |
| WilayahKode | character varying(50) | Ya | - |
| Sumber | character varying(20) | Tidak | 'LOCAL'::character varying |
| Active | boolean | Tidak | true |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstQcPemborong_pkey`: `PRIMARY KEY ("Id")`

### MstQcPenyesuaianPopulasi

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"MstQcPenyesuaianPopulasi_Id_seq"'::regclass) |
| NoReferensi | character varying(100) | Tidak | - |
| Tanggal | date | Tidak | - |
| PersilKode | character varying(100) | Ya | - |
| WilayahKode | character varying(50) | Ya | - |
| Jenis | character varying(20) | Tidak | - |
| JumlahPohon | integer | Tidak | 0 |
| Keterangan | character varying(300) | Ya | - |
| Active | boolean | Tidak | true |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |
| Sumber | character varying(20) | Ya | - |

- PK `MstQcPenyesuaianPopulasi_pkey`: `PRIMARY KEY ("Id")`

### MstQcPersil

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"MstQcPersil_Id_seq"'::regclass) |
| Sumber | character varying(20) | Tidak | - |
| PersilId | character varying(100) | Tidak | - |
| PersilKode | character varying(100) | Tidak | - |
| NamaPersil | character varying(200) | Ya | - |
| Komoditas | character varying(32) | Tidak | - |
| WilayahKode | character varying(50) | Ya | - |
| KodeDivisi | character varying(50) | Ya | - |
| KodeAfdeling | character varying(50) | Ya | - |
| Kcb | character varying(50) | Ya | - |
| BulanTanam | integer | Ya | - |
| TahunTanam | integer | Ya | - |
| LuasHa | numeric(12,3) | Ya | - |
| JumlahJalur | integer | Ya | - |
| JumlahPohon | integer | Ya | - |
| PemborongKode | character varying(64) | Ya | - |
| PemborongNama | character varying(150) | Ya | - |
| Active | boolean | Tidak | true |
| SyncedAt | timestamp with time zone | Tidak | now() |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstQcPersil_pkey`: `PRIMARY KEY ("Id")`

### MstQcStandard

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"MstQcStandard_Id_seq"'::regclass) |
| FormId | integer | Tidak | - |
| ParameterKey | character varying(64) | Tidak | - |
| TargetPercent | numeric(6,2) | Tidak | - |
| Operator | character varying(4) | Tidak | 'MAX'::character varying |
| Keterangan | character varying(300) | Ya | - |
| Active | boolean | Tidak | true |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstQcStandard_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_MstQcStandard_MstQcForm`: `FOREIGN KEY ("FormId") REFERENCES "MstQcForm"("Id") ON DELETE RESTRICT`

### MstSnsAfdeling

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| KebunId | integer | Tidak | - |
| Code | character varying(20) | Tidak | - |
| Name | character varying(150) | Tidak | - |
| Active | boolean | Tidak | true |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstSnsAfdeling_pkey`: `PRIMARY KEY ("Id")`
- FK `MstSnsAfdeling_KebunId_fkey`: `FOREIGN KEY ("KebunId") REFERENCES "MstSnsKebun"("Id")`

### MstSnsBlok

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| AfdelingId | integer | Tidak | - |
| Code | character varying(20) | Tidak | - |
| Name | character varying(150) | Ya | - |
| Komoditas | character varying(20) | Tidak | 'KELAPA'::character varying |
| LuasHa | numeric(10,2) | Ya | - |
| TahunTanam | integer | Ya | - |
| JumlahPokok | integer | Ya | - |
| Latitude | numeric(10,7) | Ya | - |
| Longitude | numeric(10,7) | Ya | - |
| Active | boolean | Tidak | true |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstSnsBlok_pkey`: `PRIMARY KEY ("Id")`
- FK `MstSnsBlok_AfdelingId_fkey`: `FOREIGN KEY ("AfdelingId") REFERENCES "MstSnsAfdeling"("Id")`

### MstSnsKebun

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| Code | character varying(20) | Tidak | - |
| Name | character varying(150) | Tidak | - |
| CompanyId | integer | Ya | - |
| Active | boolean | Tidak | true |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `MstSnsKebun_pkey`: `PRIMARY KEY ("Id")`

### TrnChatMessage

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| GroupId | integer | Tidak | - |
| SenderUserId | integer | Tidak | - |
| Content | text | Tidak | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| EditedAt | timestamp with time zone | Ya | - |
| DeletedAt | timestamp with time zone | Ya | - |

- PK `TrnChatMessage_pkey`: `PRIMARY KEY ("Id")`
- FK `TrnChatMessage_GroupId_fkey`: `FOREIGN KEY ("GroupId") REFERENCES "UtlChatGroup"("Id") ON DELETE CASCADE`
- FK `TrnChatMessage_SenderUserId_fkey`: `FOREIGN KEY ("SenderUserId") REFERENCES "UtlUser"("Id")`

### TrnLynRequest

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| RequestNo | character varying(30) | Ya | - |
| MenuId | integer | Tidak | - |
| RequesterUserId | integer | Tidak | - |
| RequesterDeptId | character varying(50) | Ya | - |
| RequesterCompanyId | integer | Ya | - |
| Title | character varying(200) | Tidak | - |
| Description | text | Tidak | - |
| Location | character varying(200) | Ya | - |
| NeededDate | date | Ya | - |
| Priority | character varying(10) | Tidak | 'NORMAL'::character varying |
| Status | character varying(20) | Tidak | 'BARU'::character varying |
| ScheduledAt | timestamp with time zone | Ya | - |
| Assignee | character varying(150) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |
| ClosedAt | timestamp with time zone | Ya | - |
| RequesterName | character varying(150) | Ya | - |
| RequesterPosition | character varying(100) | Ya | - |
| RequesterDepartment | character varying(150) | Ya | - |
| RequesterCompanies | character varying(300) | Ya | - |
| RequesterPhone | character varying(50) | Ya | - |
| RequesterEmail | character varying(150) | Ya | - |
| OtherType | character varying(150) | Ya | - |
| JenisId | integer | Ya | - |

- PK `TrnLynRequest_pkey`: `PRIMARY KEY ("Id")`
- FK `TrnLynRequest_JenisId_fkey`: `FOREIGN KEY ("JenisId") REFERENCES "MstLynJenisPermintaan"("Id")`
- FK `TrnLynRequest_MenuId_fkey`: `FOREIGN KEY ("MenuId") REFERENCES "UtlMenu"("Id")`
- FK `TrnLynRequest_RequesterUserId_fkey`: `FOREIGN KEY ("RequesterUserId") REFERENCES "UtlUser"("Id")`

### TrnQcApproval

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| InspectionId | bigint | Tidak | - |
| Level | integer | Tidak | - |
| ApproverUserId | integer | Ya | - |
| ApproverNameSnapshot | character varying(150) | Ya | - |
| ApproverGroupId | integer | Ya | - |
| Action | character varying(32) | Tidak | ''::character varying |
| Status | character varying(32) | Tidak | 'PENDING'::character varying |
| Comment | text | Ya | - |
| ApprovedAt | timestamp with time zone | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |
| Revision | integer | Tidak | 0 |

- PK `TrnQcApproval_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnQcApproval_TrnQcInspection`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`
- FK `FK_TrnQcApproval_UtlGroup`: `FOREIGN KEY ("ApproverGroupId") REFERENCES "UtlGroup"("Id") ON DELETE SET NULL`
- FK `FK_TrnQcApproval_UtlUser`: `FOREIGN KEY ("ApproverUserId") REFERENCES "UtlUser"("Id") ON DELETE SET NULL`

### TrnQcFinding

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| FindingNo | character varying(50) | Ya | - |
| InspectionId | bigint | Tidak | - |
| Category | character varying(100) | Ya | - |
| Description | text | Tidak | - |
| Severity | character varying(32) | Tidak | 'MINOR'::character varying |
| PicUserId | integer | Ya | - |
| PicNameSnapshot | character varying(150) | Ya | - |
| TargetDate | date | Ya | - |
| Status | character varying(32) | Tidak | 'OPEN'::character varying |
| FollowUpNote | text | Ya | - |
| VerifiedByUserId | integer | Ya | - |
| VerifiedDate | date | Ya | - |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `TrnQcFinding_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnQcFinding_PicUser`: `FOREIGN KEY ("PicUserId") REFERENCES "UtlUser"("Id") ON DELETE SET NULL`
- FK `FK_TrnQcFinding_TrnQcInspection`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE RESTRICT`
- FK `FK_TrnQcFinding_VerifiedBy`: `FOREIGN KEY ("VerifiedByUserId") REFERENCES "UtlUser"("Id") ON DELETE SET NULL`

### TrnQcInspDosisPupukDasar

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| JenisPupuk | character varying(100) | Tidak | - |
| LuasHa | numeric(12,3) | Tidak | - |
| NomorJalurSampel | character varying(50) | Tidak | - |
| KgPerEmber | numeric(12,3) | Tidak | - |
| PohonPerBaris | integer | Tidak | - |
| JumlahBaris | integer | Tidak | - |
| DosisJadwal | numeric(12,3) | Tidak | - |
| NomorJalurKontrol | character varying(50) | Ya | - |
| Keterangan | character varying(250) | Ya | - |

- PK `TrnQcInspDosisPupukDasar_pkey`: `PRIMARY KEY ("InspectionId", "RowNo")`
- FK `TrnQcInspDosisPupukDasar_InspectionId_fkey`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspDosisPupukPower

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| JenisPupuk | character varying(100) | Tidak | - |
| KgPerEmber | numeric(12,3) | Tidak | - |
| PohonPerBaris | integer | Tidak | - |
| JumlahBaris | integer | Tidak | - |
| DosisJadwal | numeric(12,3) | Tidak | - |
| NomorJalurKontrol | character varying(50) | Ya | - |
| Keterangan | character varying(250) | Ya | - |

- PK `TrnQcInspDosisPupukPower_pkey`: `PRIMARY KEY ("InspectionId", "RowNo")`
- FK `TrnQcInspDosisPupukPower_InspectionId_fkey`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspDosisPupukTabur

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| JenisPupuk | character varying(100) | Tidak | - |
| PupukDicampurKg | numeric(12,3) | Tidak | - |
| KgPerEmber | numeric(12,3) | Tidak | - |
| PohonPerBaris | integer | Tidak | - |
| JumlahBaris | integer | Tidak | - |
| DosisJadwal | numeric(12,3) | Tidak | - |
| NomorJalurKontrol | character varying(50) | Ya | - |
| Keterangan | character varying(250) | Ya | - |

- PK `TrnQcInspDosisPupukTabur_pkey`: `PRIMARY KEY ("InspectionId", "RowNo")`
- FK `TrnQcInspDosisPupukTabur_InspectionId_fkey`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspInventarisKelapa

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| JalurSampel | character varying(50) | Tidak | - |
| BulanTanam | date | Tidak | - |
| HitungWilayah | integer | Tidak | - |
| HitungQc | integer | Tidak | - |
| TanamanTm | integer | Tidak | - |
| TanamanTbm | integer | Tidak | - |
| Tumbang | integer | Tidak | - |
| Mati | integer | Tidak | - |
| Stres | integer | Tidak | - |
| NonHybrid | integer | Tidak | - |
| Keterangan | character varying(250) | Ya | - |

- PK `TrnQcInspInventarisKelapa_pkey`: `PRIMARY KEY ("InspectionId", "RowNo")`
- FK `TrnQcInspInventarisKelapa_InspectionId_fkey`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspPengirimanNenas

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| PersilKode | character varying(100) | Tidak | - |
| TkBor | integer | Tidak | - |
| TkKhl | integer | Tidak | - |
| N1 | integer | Tidak | - |
| N2 | integer | Tidak | - |
| N3 | integer | Tidak | - |
| N4 | integer | Tidak | - |
| N5 | integer | Tidak | - |
| Kcb | character varying(50) | Ya | - |
| JenisKegiatan | character varying(100) | Ya | - |
| MulaiMuat | time without time zone | Ya | - |
| SelesaiMuat | time without time zone | Ya | - |
| TindakanPreventif | character varying(250) | Ya | - |
| Keterangan | character varying(250) | Ya | - |

- PK `TrnQcInspPengirimanNenas_pkey`: `PRIMARY KEY ("InspectionId", "RowNo")`
- FK `TrnQcInspPengirimanNenas_InspectionId_fkey`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspSampelHormonNenas

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| NomorJalur | character varying(50) | Tidak | - |
| JumlahPohon | integer | Tidak | - |
| TidakBerbunga | integer | Tidak | - |
| Umur60to79 | integer | Tidak | - |
| Umur80to99 | integer | Tidak | - |
| Umur100to119 | integer | Tidak | - |
| UmurOver120 | integer | Tidak | - |
| Keterangan | character varying(250) | Ya | - |

- PK `TrnQcInspSampelHormonNenas_pkey`: `PRIMARY KEY ("InspectionId", "RowNo")`
- FK `TrnQcInspSampelHormonNenas_InspectionId_fkey`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspSampelPanenKelapa

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| JalurSampel | character varying(50) | Tidak | - |
| PohonPerJalur | integer | Tidak | - |
| BuahTertinggalBlok | integer | Tidak | - |
| BuahTertinggalPohon | integer | Tidak | - |
| BuahMudaDipanen | integer | Tidak | - |
| PeletakanSabutPohon | integer | Tidak | - |
| BuahLebih24Jam | integer | Tidak | - |
| BuahDiTepiKanal | integer | Tidak | - |
| BuahKupasTidakDitutup | integer | Tidak | - |
| PohonNormal | integer | Ya | - |
| PohonPencilPoint | integer | Ya | - |
| Catatan | character varying(250) | Ya | - |

- PK `TrnQcInspSampelPanenKelapa_pkey`: `PRIMARY KEY ("InspectionId", "RowNo")`
- FK `TrnQcInspSampelPanenKelapa_InspectionId_fkey`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspSampelPanenNenas

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| NomorJalur | character varying(50) | Tidak | - |
| JumlahPohon | integer | Tidak | 0 |
| BuahTidakDipetik | integer | Tidak | 0 |
| BuahTelahDipetik | integer | Tidak | 0 |
| BuahTerpotong | integer | Tidak | 0 |
| Keterangan | character varying(250) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |

- PK `TrnQcInspSampelPanenNenas_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnQcInspSampelPanenNenas_TrnQcInspection`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspSampelPemupukanKelapa

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| NomorJalur | character varying(50) | Tidak | - |
| JumlahPohon | integer | Tidak | - |
| TertinggalPemupukan | integer | Tidak | - |
| PupukMenggumpal | integer | Tidak | - |
| PiringanGulma | integer | Tidak | - |
| PiringanSerasah | integer | Tidak | - |
| DosisTidakRata | integer | Tidak | - |
| PenempatanNonStandar | integer | Tidak | - |
| Keterangan | character varying(250) | Ya | - |

- PK `TrnQcInspSampelPemupukanKelapa_pkey`: `PRIMARY KEY ("InspectionId", "RowNo")`
- FK `TrnQcInspSampelPemupukanKelapa_InspectionId_fkey`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspSampelPlNenas

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| NomorJalur | character varying(50) | Tidak | - |
| LuasSampelM2 | numeric(12,3) | Tidak | - |
| LuasGulmaM2 | numeric(12,3) | Tidak | - |
| BatangSisa | integer | Tidak | - |
| TunasanMahkota | integer | Tidak | - |
| JarakSampahCm | numeric(12,3) | Tidak | - |
| AlangAlangHidup | boolean | Tidak | - |
| Keterangan | character varying(250) | Ya | - |

- PK `TrnQcInspSampelPlNenas_pkey`: `PRIMARY KEY ("InspectionId", "RowNo")`
- FK `TrnQcInspSampelPlNenas_InspectionId_fkey`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspSampelTebasSanitasi

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| JalurSampel | character varying(50) | Tidak | - |
| LuasM2 | numeric(12,3) | Tidak | - |
| TebasDiAtas20Cm | numeric(12,3) | Tidak | - |
| TebasDiBawah20Cm | numeric(12,3) | Tidak | - |
| JumlahPohon | integer | Tidak | - |
| GulmaMerambatPohon | integer | Tidak | - |
| BuahBajang | integer | Tidak | - |
| KelapaTumbuh | integer | Tidak | - |
| Perdu | integer | Tidak | - |
| PelepahTandanSabut | integer | Tidak | - |
| KategoriHB | character varying(1) | Tidak | - |

- PK `TrnQcInspSampelTebasSanitasi_pkey`: `PRIMARY KEY ("InspectionId", "RowNo")`
- FK `TrnQcInspSampelTebasSanitasi_InspectionId_fkey`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnQcInspection

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| InspectionNo | character varying(150) | Ya | - |
| FormId | integer | Tidak | - |
| InspectionDate | date | Tidak | - |
| CompanyId | integer | Ya | - |
| CompanyNameSnapshot | character varying(200) | Ya | - |
| WilayahKode | character varying(50) | Ya | - |
| PersilSumber | character varying(20) | Ya | - |
| PersilId | character varying(100) | Ya | - |
| PersilKode | character varying(100) | Ya | - |
| KodeAfdeling | character varying(50) | Ya | - |
| Commodity | character varying(32) | Tidak | - |
| PeriodMonth | integer | Ya | - |
| PeriodYear | integer | Ya | - |
| Status | character varying(32) | Tidak | 'DRAFT'::character varying |
| CurrentApprovalLevel | integer | Tidak | 0 |
| DataJson | jsonb | Ya | - |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |
| SubmittedAt | timestamp with time zone | Ya | - |
| ApprovedAt | timestamp with time zone | Ya | - |
| ClosedAt | timestamp with time zone | Ya | - |
| PemborongId | integer | Ya | - |
| MandorId | integer | Ya | - |
| InspectorUserId | integer | Ya | - |
| InspectorNameSnapshot | character varying(150) | Ya | - |
| NoIcarLama | character varying(100) | Ya | - |
| Revision | integer | Tidak | 0 |

- PK `TrnQcInspection_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnQcInspection_InspectorUtlUser`: `FOREIGN KEY ("InspectorUserId") REFERENCES "UtlUser"("Id") ON DELETE SET NULL`
- FK `FK_TrnQcInspection_MstQcForm`: `FOREIGN KEY ("FormId") REFERENCES "MstQcForm"("Id") ON DELETE RESTRICT`
- FK `FK_TrnQcInspection_MstQcMandor`: `FOREIGN KEY ("MandorId") REFERENCES "MstQcMandor"("Id") ON DELETE SET NULL`
- FK `FK_TrnQcInspection_MstQcPemborong`: `FOREIGN KEY ("PemborongId") REFERENCES "MstQcPemborong"("Id") ON DELETE SET NULL`

### TrnQcKebersihanBulanan

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| InspectionId | bigint | Tidak | - |
| RowNo | integer | Tidak | - |
| PeriodYear | integer | Tidak | - |
| PeriodMonth | integer | Tidak | - |
| PersilKode | character varying(100) | Tidak | - |
| WilayahKode | character varying(50) | Ya | - |
| Divisi | character varying(50) | Ya | - |
| Kcb | character varying(50) | Ya | - |
| BulanTanam | date | Ya | - |
| JumlahTanaman | integer | Tidak | 0 |
| JumlahJalur | integer | Tidak | 0 |
| LuasHa | numeric(12,3) | Tidak | 0 |
| Gulma0to5Ha | numeric(12,3) | Tidak | 0 |
| Gulma5to10Ha | numeric(12,3) | Tidak | 0 |
| Gulma10to25Ha | numeric(12,3) | Tidak | 0 |
| Gulma25to50Ha | numeric(12,3) | Tidak | 0 |
| GulmaOver50Ha | numeric(12,3) | Tidak | 0 |
| Grade | character varying(32) | Ya | - |
| WarnaDaun | character varying(32) | Ya | - |
| KondisiVisual | character varying(32) | Ya | - |
| PenyesuaianPopulasiId | integer | Ya | - |
| NoPenyesuaian | character varying(200) | Ya | - |
| Keterangan | character varying(250) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |

- PK `TrnQcKebersihanBulanan_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnQcKebersihanBulanan_MstQcPenyesuaianPopulasi`: `FOREIGN KEY ("PenyesuaianPopulasiId") REFERENCES "MstQcPenyesuaianPopulasi"("Id") ON DELETE SET NULL`
- FK `FK_TrnQcKebersihanBulanan_TrnQcInspection`: `FOREIGN KEY ("InspectionId") REFERENCES "TrnQcInspection"("Id") ON DELETE CASCADE`

### TrnSnsDetail

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| HeaderId | bigint | Tidak | - |
| ParameterId | integer | Tidak | - |
| NoPokok | integer | Ya | - |
| NilaiAngka | numeric(14,4) | Ya | - |
| NilaiTeks | character varying(500) | Ya | - |

- PK `TrnSnsDetail_pkey`: `PRIMARY KEY ("Id")`
- FK `TrnSnsDetail_HeaderId_fkey`: `FOREIGN KEY ("HeaderId") REFERENCES "TrnSnsHeader"("Id") ON DELETE CASCADE`
- FK `TrnSnsDetail_ParameterId_fkey`: `FOREIGN KEY ("ParameterId") REFERENCES "MstHptParameter"("Id")`

### TrnSnsFoto

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| HeaderId | bigint | Tidak | - |
| FileUrl | character varying(500) | Tidak | - |
| Keterangan | character varying(200) | Ya | - |
| Latitude | numeric(10,7) | Ya | - |
| Longitude | numeric(10,7) | Ya | - |
| TakenAt | timestamp with time zone | Ya | - |

- PK `TrnSnsFoto_pkey`: `PRIMARY KEY ("Id")`
- FK `TrnSnsFoto_HeaderId_fkey`: `FOREIGN KEY ("HeaderId") REFERENCES "TrnSnsHeader"("Id") ON DELETE CASCADE`

### TrnSnsHeader

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| SensusNo | character varying(30) | Ya | - |
| ClientUuid | uuid | Tidak | - |
| JenisId | integer | Ya | - |
| BlokId | integer | Ya | - |
| TanggalSensus | date | Tidak | - |
| PetugasUserId | integer | Tidak | - |
| JumlahPokokSampel | integer | Tidak | 0 |
| JumlahPokokTerserang | integer | Tidak | 0 |
| Latitude | numeric(10,7) | Ya | - |
| Longitude | numeric(10,7) | Ya | - |
| Catatan | text | Ya | - |
| DeviceInfo | character varying(200) | Ya | - |
| Status | character varying(20) | Tidak | 'SUBMITTED'::character varying |
| SubmittedAt | timestamp with time zone | Tidak | now() |
| ApprovedByUserId | integer | Ya | - |
| ApprovedAt | timestamp with time zone | Ya | - |
| ApprovalNote | text | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |
| PersilSumber | character varying(10) | Tidak | ''::character varying |
| PersilId | character varying(100) | Tidak | ''::character varying |
| PersilKode | character varying(100) | Tidak | ''::character varying |
| KodeWilayah | character varying(50) | Ya | - |
| KodeAfdeling | character varying(50) | Ya | - |
| Komoditas | character varying(20) | Tidak | 'KELAPA'::character varying |
| JenisForm | text | Tidak | 'FORM1'::text |
| StatusLahan | text | Ya | - |
| StatusLahanSumber | text | Ya | - |
| FaseTanaman | text | Ya | - |
| LuasHa | numeric(18,4) | Ya | - |
| JumlahPokokPersil | integer | Ya | - |
| BulanTanam | text | Ya | - |
| JumlahJalur | integer | Ya | - |
| PohonMatiPetir | integer | Ya | - |
| PohonMatiHpt | integer | Ya | - |
| PohonMatiLain | integer | Ya | - |
| Pengendalian | text | Ya | - |
| MusuhAlami | text | Ya | - |
| Cuaca | text | Ya | - |

- PK `TrnSnsHeader_pkey`: `PRIMARY KEY ("Id")`
- FK `TrnSnsHeader_ApprovedByUserId_fkey`: `FOREIGN KEY ("ApprovedByUserId") REFERENCES "UtlUser"("Id")`
- FK `TrnSnsHeader_BlokId_fkey`: `FOREIGN KEY ("BlokId") REFERENCES "MstSnsBlok"("Id")`
- FK `TrnSnsHeader_JenisId_fkey`: `FOREIGN KEY ("JenisId") REFERENCES "MstHpt"("Id")`
- FK `TrnSnsHeader_PetugasUserId_fkey`: `FOREIGN KEY ("PetugasUserId") REFERENCES "UtlUser"("Id")`

### TrnSnsHptDetail

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| HeaderId | bigint | Tidak | - |
| HptId | integer | Tidak | - |
| JumlahSerangan | integer | Tidak | - |
| Persentase | numeric(9,4) | Ya | - |
| HasilEvaluasi | text | Ya | - |

- PK `TrnSnsHptDetail_pkey`: `PRIMARY KEY ("Id")`
- FK `TrnSnsHptDetail_HeaderId_fkey`: `FOREIGN KEY ("HeaderId") REFERENCES "TrnSnsHeader"("Id") ON DELETE CASCADE`
- FK `TrnSnsHptDetail_HptId_fkey`: `FOREIGN KEY ("HptId") REFERENCES "MstHpt"("Id") ON DELETE RESTRICT`

### UtlChatGroup

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| Name | character varying(100) | Tidak | - |
| Description | character varying(500) | Ya | - |
| OwnerUserId | integer | Tidak | - |
| Active | boolean | Tidak | true |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |

- PK `UtlChatGroup_pkey`: `PRIMARY KEY ("Id")`
- FK `UtlChatGroup_OwnerUserId_fkey`: `FOREIGN KEY ("OwnerUserId") REFERENCES "UtlUser"("Id")`

### UtlChatMember

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| GroupId | integer | Tidak | - |
| UserId | integer | Tidak | - |
| RoleId | integer | Tidak | - |
| LastReadMessageId | bigint | Tidak | 0 |
| JoinedAt | timestamp with time zone | Tidak | now() |

- PK `UtlChatMember_pkey`: `PRIMARY KEY ("GroupId", "UserId")`
- FK `UtlChatMember_GroupId_fkey`: `FOREIGN KEY ("GroupId") REFERENCES "UtlChatGroup"("Id") ON DELETE CASCADE`
- FK `UtlChatMember_RoleId_fkey`: `FOREIGN KEY ("RoleId") REFERENCES "UtlChatRole"("Id")`
- FK `UtlChatMember_UserId_fkey`: `FOREIGN KEY ("UserId") REFERENCES "UtlUser"("Id") ON DELETE CASCADE`

### UtlChatRole

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| GroupId | integer | Tidak | - |
| Name | character varying(50) | Tidak | - |
| Color | character varying(7) | Tidak | '#64748b'::character varying |
| Permissions | bigint | Tidak | 0 |
| Position | integer | Tidak | 0 |
| IsDefault | boolean | Tidak | false |

- PK `UtlChatRole_pkey`: `PRIMARY KEY ("Id")`
- FK `UtlChatRole_GroupId_fkey`: `FOREIGN KEY ("GroupId") REFERENCES "UtlChatGroup"("Id") ON DELETE CASCADE`

### UtlGroup

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| Code | character varying(100) | Tidak | - |
| Name | character varying(200) | Tidak | - |
| Description | character varying(500) | Ya | - |
| IsSuperAdmin | boolean | Tidak | false |
| AllCompanies | boolean | Tidak | false |
| AllDepartments | boolean | Tidak | false |
| Active | boolean | Tidak | true |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |
| AllItemSubCategories | boolean | Tidak | false |

- PK `UtlGroup_pkey`: `PRIMARY KEY ("Id")`

### UtlGroupCompany

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| GroupId | integer | Tidak | - |
| CompanyId | integer | Tidak | - |

- PK `UtlGroupCompany_pkey`: `PRIMARY KEY ("GroupId", "CompanyId")`
- FK `FK_UtlGroupCompany_Group`: `FOREIGN KEY ("GroupId") REFERENCES "UtlGroup"("Id") ON DELETE CASCADE`

### UtlGroupDepartment

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| GroupId | integer | Tidak | - |
| DepartmentId | integer | Tidak | - |

- PK `UtlGroupDepartment_pkey`: `PRIMARY KEY ("GroupId", "DepartmentId")`
- FK `FK_UtlGroupDepartment_Group`: `FOREIGN KEY ("GroupId") REFERENCES "UtlGroup"("Id") ON DELETE CASCADE`

### UtlGroupItemSubCategory

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| GroupId | integer | Tidak | - |
| ItemSubCategoryId | integer | Tidak | - |

- PK `UtlGroupItemSubCategory_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_UtlGroupItemSubCategory_Group`: `FOREIGN KEY ("GroupId") REFERENCES "UtlGroup"("Id") ON DELETE CASCADE`
- FK `FK_UtlGroupItemSubCategory_Item`: `FOREIGN KEY ("ItemSubCategoryId") REFERENCES "MstItemSubCategory"("Id") ON DELETE CASCADE`

### UtlGroupMenu

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| GroupId | integer | Tidak | - |
| MenuId | integer | Tidak | - |
| CanView | boolean | Tidak | false |
| CanRead | boolean | Tidak | false |
| CanCreate | boolean | Tidak | false |
| CanUpdate | boolean | Tidak | false |
| CanDelete | boolean | Tidak | false |
| CanApprove | boolean | Tidak | false |
| CanExport | boolean | Tidak | false |

- PK `UtlGroupMenu_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_UtlGroupMenu_Group`: `FOREIGN KEY ("GroupId") REFERENCES "UtlGroup"("Id") ON DELETE CASCADE`
- FK `FK_UtlGroupMenu_Menu`: `FOREIGN KEY ("MenuId") REFERENCES "UtlMenu"("Id") ON DELETE CASCADE`

### UtlMenu

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| ParentId | integer | Ya | - |
| Code | character varying(100) | Tidak | - |
| Name | character varying(200) | Tidak | - |
| Route | character varying(250) | Ya | - |
| Icon | character varying(100) | Ya | - |
| MenuType | character varying(30) | Tidak | 'MENU'::character varying |
| SortOrder | integer | Tidak | 0 |
| Active | boolean | Tidak | true |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |
| FullName | character varying(150) | Ya | - |
| Description | character varying(500) | Ya | - |
| Color | character varying(30) | Ya | - |

- PK `UtlMenu_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_UtlMenu_Parent`: `FOREIGN KEY ("ParentId") REFERENCES "UtlMenu"("Id") ON DELETE SET NULL`

### UtlPasswordHistory

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| UserId | integer | Tidak | - |
| PasswordHash | text | Tidak | - |
| ChangedAt | timestamp with time zone | Tidak | now() |

- PK `UtlPasswordHistory_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_UtlPasswordHistory_User`: `FOREIGN KEY ("UserId") REFERENCES "UtlUser"("Id") ON DELETE CASCADE`

### UtlUser

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | identity (d) |
| UserId | character varying(100) | Tidak | - |
| Name | character varying(200) | Tidak | - |
| Email | character varying(200) | Ya | - |
| Phone | character varying(50) | Ya | - |
| PasswordHash | text | Tidak | - |
| GroupId | integer | Tidak | - |
| Active | boolean | Tidak | true |
| MustChangePassword | boolean | Tidak | true |
| LastLoginAt | timestamp with time zone | Ya | - |
| LastPasswordChangedAt | timestamp with time zone | Ya | - |
| CreatedBy | character varying(100) | Ya | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedBy | character varying(100) | Ya | - |
| UpdatedAt | timestamp with time zone | Ya | - |
| CompanyID | integer | Ya | - |
| DeptID | character varying | Ya | - |
| NIK | character varying | Ya | - |
| RegNo | bigint | Ya | - |

- PK `UtlUser_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_UtlUser_Group`: `FOREIGN KEY ("GroupId") REFERENCES "UtlGroup"("Id")`

### MstWadObject (produksi pra-rilis: `WadObject`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | integer | Tidak | nextval('"MstWadObject_Id_seq"'::regclass) |
| Module | character varying(20) | Tidak | - |
| Code | character varying(50) | Tidak | - |
| Name | character varying(200) | Tidak | - |
| ObjectType | character varying(50) | Tidak | - |
| Wilayah | character varying(100) | Tidak | - |
| Location | character varying(200) | Ya | - |
| ReferenceValueCm | numeric(14,3) | Ya | - |
| AreaHa | numeric(12,4) | Ya | - |
| PicName | character varying(150) | Ya | - |
| StartDate | date | Ya | - |
| TargetDate | date | Ya | - |
| TargetQty | numeric(14,3) | Ya | - |
| Unit | character varying(30) | Ya | - |
| Active | boolean | Tidak | true |
| SortOrder | integer | Tidak | 0 |
| CreatedAt | timestamp with time zone | Tidak | now() |
| IsDemo | boolean | Tidak | false |
| MeasurementMethod | character varying(30) | Ya | - |
| VerifyDropCm | numeric(14,3) | Ya | - |
| CriticalDropCm | numeric(14,3) | Ya | - |

- PK `MstWadObject_pkey`: `PRIMARY KEY ("Id")`

### TrnWadReport (produksi pra-rilis: `WadReport`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| ObjectId | integer | Tidak | - |
| Module | character varying(20) | Tidak | - |
| ObservedDate | date | Tidak | - |
| ObservedTime | time without time zone | Ya | - |
| Condition | character varying(30) | Ya | - |
| WaterLevelCm | numeric(10,2) | Ya | - |
| MeasurementValue | numeric(14,3) | Ya | - |
| MeasurementUnit | character varying(10) | Ya | - |
| MeasuredValueCm | numeric(14,3) | Ya | - |
| ReferenceValueCm | numeric(14,3) | Ya | - |
| DropCm | numeric(14,3) | Ya | - |
| FloodAreaHa | numeric(12,4) | Ya | - |
| FloodHeightCm | numeric(10,2) | Ya | - |
| FloodStartDate | date | Ya | - |
| FloodDurationDays | integer | Ya | - |
| WorkDescription | character varying(2000) | Ya | - |
| RealizationQty | numeric(14,3) | Ya | - |
| RealizationUnit | character varying(30) | Ya | - |
| ProgressPercent | integer | Ya | - |
| Constraints | character varying(2000) | Ya | - |
| Notes | character varying(2000) | Ya | - |
| CreatedByUserId | integer | Tidak | - |
| CreatedByName | character varying(150) | Tidak | - |
| CreatedAt | timestamp with time zone | Tidak | now() |
| UpdatedAt | timestamp with time zone | Ya | - |
| UpdatedByUserId | integer | Ya | - |
| RequestId | uuid | Ya | - |
| MeasurementMethod | character varying(30) | Ya | - |

- PK `TrnWadReport_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnWadReport_MstWadObject`: `FOREIGN KEY ("ObjectId") REFERENCES "MstWadObject"("Id") ON DELETE RESTRICT`

### TrnWadReportPhoto (produksi pra-rilis: `WadReportPhoto`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| Id | bigint | Tidak | identity (d) |
| ReportId | bigint | Tidak | - |
| FileUrl | character varying(500) | Tidak | - |
| Keterangan | character varying(200) | Ya | - |
| Phase | character varying(20) | Ya | - |
| SortOrder | integer | Tidak | 0 |
| CreatedAt | timestamp with time zone | Tidak | now() |
| RequestId | uuid | Ya | - |

- PK `TrnWadReportPhoto_pkey`: `PRIMARY KEY ("Id")`
- FK `FK_TrnWadReportPhoto_WadReport`: `FOREIGN KEY ("ReportId") REFERENCES "TrnWadReport"("Id") ON DELETE CASCADE` (nama constraint sebagian mempertahankan nama lama; guard rename melewatkannya karena `TrnWadReport` merupakan substring dari `TrnWadReportPhoto` — definisi FK tetap mengikuti OID)

### MstWadBangunanAir (produksi pra-rilis: `mst_wad_bangunan_air`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| id | bigint | Tidak | nextval('MstWadBangunanAir_id_seq'::regclass) |
| kode_aset | character varying(40) | Tidak | - |
| wilayah | character varying(40) | Tidak | - |
| kanal | character varying(150) | Tidak | - |
| nama_bangunan | character varying(200) | Tidak | - |
| ukuran_dimensi | character varying(80) | Ya | - |
| jumlah_papan | smallint | Ya | - |
| jenis_bangunan | character varying(40) | Tidak | 'OVERFLOW'::character varying |
| ref_tmak_lokasi | character varying(150) | Ya | - |
| ref_tpmat_lokasi | character varying(150) | Ya | - |
| aktif | boolean | Tidak | true |
| kondisi_terakhir | character varying(250) | Ya | - |
| sort_order | integer | Tidak | 0 |
| created_at | timestamp with time zone | Tidak | now() |
| updated_at | timestamp with time zone | Ya | - |

- PK `MstWadBangunanAir_pkey`: `PRIMARY KEY (id)`

### TrnWadLahanTergenang (produksi pra-rilis: `trx_wad_lahan_tergenang`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| id | bigint | Tidak | nextval('TrnWadLahanTergenang_id_seq'::regclass) |
| persil | character varying(80) | Tidak | - |
| persil_master_id | bigint | Ya | FK → `MstPersil.Id` (migration identitas 2026-11-26; **belum dijalankan di produksi**) |
| lintang | numeric(10,6) | Ya | - |
| bujur | numeric(10,6) | Ya | - |
| tanggal | date | Tidak | - |
| kondisi | character varying(4) | Tidak | - |
| tmat_cm | numeric(8,2) | Ya | - |
| luas_ha | numeric(10,4) | Ya | - |
| akses_jalan | character varying(4) | Ya | - |
| tanggul | character varying(4) | Ya | - |
| keterangan | character varying(1000) | Ya | - |
| created_by | character varying(150) | Tidak | - |
| created_at | timestamp with time zone | Tidak | now() |

- PK `TrnWadLahanTergenang_pkey`: `PRIMARY KEY (id)`
- Target migration identitas: FK `FK_TrnWadLahanTergenang_MstPersil` (`persil_master_id` → `MstPersil.Id`, ON DELETE RESTRICT) + indeks `IX_TrnWadLahanTergenang_PersilMasterId`

### TrnWadOverflowLog (produksi pra-rilis: `trx_wad_log_overflow`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| id | bigint | Tidak | nextval('TrnWadOverflowLog_id_seq'::regclass) |
| kode_aset | character varying(40) | Tidak | - |
| minggu | character varying(5) | Tidak | - |
| tanggal_log | date | Tidak | - |
| status_operasi | character varying(10) | Tidak | - |
| detail_bukaan | character varying(250) | Ya | - |
| kondisi_fisik | character varying(250) | Ya | - |
| petugas_nama | character varying(150) | Ya | - |
| pemeriksa_nama | character varying(150) | Ya | - |
| request_id | uuid | Tidak | gen_random_uuid() |
| created_at | timestamp with time zone | Tidak | now() |

- PK `TrnWadOverflowLog_pkey`: `PRIMARY KEY (id)`
- FK `TrnWadOverflowLog_kode_aset_fkey`: `FOREIGN KEY (kode_aset) REFERENCES MstWadBangunanAir(kode_aset) ON DELETE CASCADE`

### TrnWadOverflowLogFoto (produksi pra-rilis: `trx_wad_log_overflow_foto`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| id | bigint | Tidak | nextval('TrnWadOverflowLogFoto_id_seq'::regclass) |
| log_id | bigint | Tidak | - |
| file_url | character varying(500) | Tidak | - |
| keterangan | character varying(200) | Ya | - |
| created_at | timestamp with time zone | Tidak | now() |

- PK `TrnWadOverflowLogFoto_pkey`: `PRIMARY KEY (id)`
- FK `TrnWadOverflowLogFoto_log_id_fkey`: `FOREIGN KEY (log_id) REFERENCES TrnWadOverflowLog(id) ON DELETE CASCADE`

### TrnWadSipon (produksi pra-rilis: `trx_wad_sipon`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| id | bigint | Tidak | nextval('TrnWadSipon_id_seq'::regclass) |
| persil | character varying(80) | Tidak | - |
| persil_master_id | bigint | Ya | FK → `MstPersil.Id` (migration identitas 2026-11-26; **belum dijalankan di produksi**) |
| lintang | numeric(10,6) | Ya | - |
| bujur | numeric(10,6) | Ya | - |
| tanggal | date | Tidak | - |
| kondisi | character varying(4) | Tidak | - |
| tma_inlet_cm | numeric(8,2) | Ya | - |
| tma_outlet_cm | numeric(8,2) | Ya | - |
| tanggul_inlet | character varying(4) | Ya | - |
| tanggul_outlet | character varying(4) | Ya | - |
| komponen | jsonb | Tidak | '[]'::jsonb |
| keterangan | character varying(1000) | Ya | - |
| created_by | character varying(150) | Tidak | - |
| created_at | timestamp with time zone | Tidak | now() |

- PK `TrnWadSipon_pkey`: `PRIMARY KEY (id)`
- Target migration identitas: FK `FK_TrnWadSipon_MstPersil` (`persil_master_id` → `MstPersil.Id`, ON DELETE RESTRICT) + indeks `IX_TrnWadSipon_PersilMasterId`

### TrnWadSubsiden (produksi pra-rilis: `trx_wad_subsiden`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| id | bigint | Tidak | nextval('TrnWadSubsiden_id_seq'::regclass) |
| kode_patok | character varying(60) | Tidak | - |
| lintang_raw | character varying(40) | Ya | - |
| lintang | numeric(10,6) | Ya | - |
| bujur_raw | character varying(40) | Ya | - |
| bujur | numeric(10,6) | Ya | - |
| wilayah | character varying(40) | Tidak | - |
| blok | character varying(60) | Tidak | - |
| tahun_tanam | integer | Ya | - |
| kedalaman_gambut | character varying(30) | Ya | - |
| periode | character varying(10) | Tidak | - |
| periode_label | character varying(40) | Tidak | - |
| nilai_cm | numeric(10,2) | Tidak | - |
| created_at | timestamp with time zone | Tidak | now() |

- PK `TrnWadSubsiden_pkey`: `PRIMARY KEY (id)`

### TrnWadSubsidenFoto (produksi pra-rilis: `trx_wad_subsiden_foto`)

| Kolom | Tipe | Nullable | Default / identitas |
|---|---|---|---|
| id | bigint | Tidak | nextval('TrnWadSubsidenFoto_id_seq'::regclass) |
| kode_patok | character varying(60) | Tidak | - |
| periode | character varying(10) | Tidak | - |
| file_url | character varying(500) | Tidak | - |
| keterangan | character varying(200) | Ya | - |
| sort_order | smallint | Tidak | 0 |
| created_at | timestamp with time zone | Tidak | now() |

- PK `TrnWadSubsidenFoto_pkey`: `PRIMARY KEY (id)`
- FK `fk_TrnWadSubsidenFoto_obs`: `FOREIGN KEY (kode_patok, periode) REFERENCES TrnWadSubsiden(kode_patok, periode) ON DELETE CASCADE`

