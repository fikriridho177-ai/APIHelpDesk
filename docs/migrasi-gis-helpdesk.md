# Migrasi layer perusahaan ke GIS HelpDesk

## Inventaris dan tujuan

| Data yang dikonsumsi HelpDesk | Sumber impor | Tujuan |
|---|---|---|
| Katalog dan tampilan layer | Layer `READY` dan terlihat pada `app.layers` | `helpdesk_gis.layers` |
| ID fitur, atribut JSON, geometri | Tabel vektor `gis.layer_*` yang tercatat pada katalog tersebut | `helpdesk_gis.features` |
| Tile raster yang sudah siap ditampilkan | PNG pada `rasters/<layer>/<artifact>/tiles` untuk raster yang tercatat di katalog | Storage HelpDesk dengan struktur relatif yang sama |
| Batas persil | Data persil aktif HelpDesk | `MstPersilGeom` |
| Bukti pengajuan dan berkas draf | Alur pengajuan HelpDesk | `TrnGisLayerEdit` |
| Layer umum hasil gambar atau impor HelpDesk | Riwayat publikasi lama atau pengajuan yang disetujui | `helpdesk_gis.layers`, `helpdesk_gis.features`, atau storage raster |

UUID layer, ID fitur, cakupan, urutan, grup, visibilitas, tipe geometri, dan JSON style dipertahankan. Impor tidak mengambil layer tersembunyi, akun, kode aplikasi WebGIS, atau file sumber raster yang tidak dibaca oleh viewer. Aset basemap dan data WAD di luar GIS mengikuti jalur masing-masing.

Endpoint katalog, tile, dan editor tetap memakai rute `/api/gis` yang sudah dipakai frontend. Runtime membaca database HelpDesk melalui `ConnectionStrings:DefaultConnection`. Tile raster yang sudah ada dapat dibaca melalui `Gis:StorageRoot` atau `Gis__StorageRoot`. GeoTIFF unggahan baru dan preview disimpan di database. Izin menu Peta GIS tetap berlaku.

PostGIS tetap diperlukan untuk tile vektor. Operasi unggah dan konversi yang sebelumnya membutuhkan GDAL tetap memakai GDAL dari PATH server HelpDesk atau `Gis__GdalBinPath`. Arahkan pengaturan itu ke instalasi GDAL mandiri bila sebelumnya menunjuk ke folder proyek WebGIS.

Edit persil memakai `MstPersilGeom`. Edit objek layer impor masuk ke `TrnGisLayerEdit`, lalu pembaruan objek dan pencatatan hasil approval berjalan dalam transaksi HelpDesk. Persetujuan layer umum baru mengisi katalog dan fitur aktif HelpDesk. Persetujuan raster menyimpan GeoTIFF dan preview di PostgreSQL serta menautkannya dari metadata katalog. Peta memuat ulang katalog setelah hasil publikasi berhasil dan memakai versi tile dari waktu pembaruan layer. Tile vektor difilter menurut cakupan dan indeks spasial, dengan cache privat berdurasi pendek untuk tile berversi.

## Sumber perusahaan dan batas akses

Gunakan koneksi baca untuk inventaris sumber perusahaan dan metadata raster yang sudah tersedia. Semua perubahan data migrasi dilakukan pada PostgreSQL `helpdeskasd`. MyPAD, WebGIS, serta direktori raster lama dipakai sebagai sumber baca. Skrip transfer storage lama tersimpan untuk referensi riwayat migrasi.

## Status verifikasi workspace

- Kode dan skrip migrasi disiapkan. Inventaris database aktual, backup produksi, pemindahan data, dan jumlah layer atau fitur produksi masih tertahan akses. Konfigurasi sumber hanya berisi placeholder dan PostgreSQL HelpDesk yang dikonfigurasi tidak dapat dijangkau dari workspace ini.
- 26 tes GIS backend dan 10 tes GIS/WAD frontend lulus. Pemeriksaan TypeScript lulus. Verifikasi tile PostGIS, raster aktual dan penerimaan WAD di lingkungan migrasi masih diperlukan.
- Tiga tes backend `WadMonitoringRulesTests` masih gagal pada ekspektasi SQL monitoring TMAT, status online, dan view curah hujan. File implementasi dan tes tersebut berada di luar perubahan migrasi ini.


## Cutover penyimpanan aktif HelpDesk

Bagian ini berlaku untuk layer yang sebelumnya dipublikasikan melalui menu GIS HelpDesk dan masih dibaca dari `TrnGisLayerEdit`. Jalankan cutover sebelum versi frontend yang membaca katalog tunggal diaktifkan.

1. Jalankan [DDL GIS internal](../sql/2026-12-14-helpdesk-gis.sql) jika skema `helpdesk_gis` belum ada. Jalankan juga migrasi [workflow](../sql/2026-12-15-gis-workflow-notices-and-point-batches.sql) dan [laporan](../sql/2026-12-16-gis-reporting-reads.sql) pada PostgreSQL yang sama, sesuai versi database aktif.
2. Tahan sementara approval, publikasi, dan pekerjaan impor. Ambil backup PostgreSQL HelpDesk lengkap, termasuk large object PostgreSQL. Simpan laporan [audit GIS](../sql/2026-12-16-gis-active-audit.sql) sebelum migrasi.
3. Dengan konfigurasi database dan direktori storage yang sama seperti proses API, jalankan executable API dalam mode migrasi. Contoh dari direktori aplikasi yang akan dipasang:

   ```powershell
   dotnet .\AuthUtility.Api.dll --migrate-gis-active
   ```

   Migrasi memakai ID layer asli dan mempertahankan ID fitur yang sudah dipakai editor. Katalog aktif, fitur vektor, dan penunjuk raster dicatat dalam satu transaksi. GeoTIFF dan preview disimpan sebagai large object di PostgreSQL `helpdeskasd`. Metadata katalog menyimpan referensinya. Jika transaksi gagal, perubahan fitur, katalog, dan large object dibatalkan bersama. Migrasi ulang melewati layer yang sudah masuk katalog. Konflik ID dengan layer lain membatalkan transaksi. Riwayat lama dipertahankan untuk audit dan pemulihan.

4. Jalankan audit kembali. Cocokkan jumlah fitur dan raster, periksa laporan geometri kosong/invalid, lalu cek atribut dan geometri sampel melalui API. Bandingkan tampilan, legenda, warna, kategori, dan akses baca. Pada lingkungan uji, lakukan satu tambah dan satu pembaruan GeoJSON/SHP di layer yang sama, impor persil ke masing-masing Company, publikasi satu titik dari pengajuan batch, serta publikasi GeoTIFF. Uji juga akses Peta GIS tanpa koneksi WebGIS lama.
5. Layer poligon lama dengan nama Persil yang dibuat di jalur umum perlu dicocokkan dengan Company, kode, wilayah, divisi, dan blok sebelum dikonsolidasikan ke `MstPersilGeom`. Audit menandainya untuk pemeriksaan. Migrasi mempertahankan layer lama itu di katalog umum sehingga data tetap dapat diperiksa dan tidak salah digabung.

Untuk pembaruan vektor umum, pakai `Feature.id` pada GeoJSON atau kolom `feature_id` pada SHP. Ekspor SHP GIS menyertakan kolom itu untuk impor ulang. Mode **Tambah objek** menerbitkan ID baru. **Tambah atau perbarui** memperbarui objek yang cocok dengan ID di layer tujuan. Untuk persil, pencocokan memakai Company dari layer, kode, wilayah, blok, dan divisi jika tersedia. Bila ada beberapa kandidat, isi `properties.Id` dengan ID baris tujuan. Impor satu file persil diterapkan dalam satu transaksi dan membatalkan semua perubahan bila salah satu objek gagal. GeoTIFF yang ditujukan ke layer raster existing mengganti konten raster setelah approval dan mempertahankan ID serta foldernya.
