# GIS MyHelpDesk — audit dan rencana minimal

## Audit workspace

- Inventaris HelpDesk tanggal 26 November 2026 mencatat `MstPersil` berisi identitas/atribut persil dan sebagian koordinat titik, serta hanya ekstensi `plpgsql`. `GET /api/gis/persil` membaca master tersebut. Status database saat ini dan WebGIS GIS eksternal perlu inventaris ulang.
- `WebGisReader` memakai koneksi baca `WebGis`, katalog `app.layers` dan tabel `gis.layer_<hex>`. Pembacaan fitur mengubah geometri ke SRID 4326, sedangkan filter spasial MVT mengasumsikan geometri tabel berada di 4326. Katalog menunjukkan pola master vektor yang bisa dipakai kembali jika layer persil yang resmi ditemukan. Jalur raster juga terpisah.
- Di frontend `MapWorkspace` memasok RSUP, GHS dan RSTM dari bundel. Layer WebGIS dimuat melalui katalog/tiles. Callback publikasi memuat ulang daftar layer terbit HelpDesk. Sumber bundel tetap membaca file dan URL tile WebGIS tidak membawa revisi publikasi. Tidak ditemukan jalur GeoServer langsung dalam modul yang diperiksa.
- `TrnGisLayerEdit` menyimpan draf operasi fitur, FK tiket, payload, reviewer, catatan dan status publikasi. Submit memerlukan tiket GIS terbuka. Review dapat meminta perbaikan atau menjalankan publikasi melalui koneksi terpisah `WebGisWrite`. Tanpa konfigurasi tersebut publikasi fitur masuk `MENUNGGU_WEBGIS`. Layer baru yang diterbitkan HelpDesk mempunyai jalur konten tersendiri.
- Publisher memakai ID CREATE stabil `hd-<editId>`, mengganti geometri/atribut saat UPDATE, menghapus baris saat DELETE dan memperbarui jumlah fitur. Metadata draf dan persetujuan tidak menyediakan histori append-only geometri sebelum/sesudah. Commit PostGIS dan penyimpanan status HelpDesk terpisah. Retry DELETE setelah commit yang belum tercatat dapat gagal. Persetujuan bersamaan dan edit yang sudah kedaluwarsa perlu diuji. Publisher mengasumsikan 4326 dan tidak menjalankan pemeriksaan topologi PostGIS eksplisit.

| Kandidat | CRS | Fitur | Geometri tanpa koordinat | Kode kosong | Grup kode berulang (fitur) |
| --- | --- | ---: | ---: | ---: | ---: |
| RSUP | CRS84 | 983 | 2 | 12 | 243 (496) |
| GHS | EPSG:32648 | 367 | 2 | 1 | 49 (117) |
| RSTM | EPSG:32648 | 692 | 0 | 0 | 293 (655) |

Seluruh fitur mendeklarasikan MultiPolygon. Hitungan kode memakai atribut `Persil`, trim dan huruf kapital, serta mengecualikan kode kosong. Sebanyak 107 kode muncul di lebih dari satu file. Pengulangan dapat mewakili bagian persil yang sah. Identitas bisnis perlu dikonfirmasi untuk setiap sumber. Hitungan kosong berasal dari isi koordinat, sedangkan self-intersection memerlukan pemeriksaan topologi.

## Rencana perubahan minimal

1. Inventaris database development dengan SELECT katalog ekstensi, kolom spasial, SRID, PK dan pemetaan `app.layers`. Jika master persil yang sesuai ada, gunakan tabel dan ID stabilnya. Usulkan tabel baru hanya setelah katalog dan pemilik GIS memastikan kebutuhan itu.
2. Baca tiga kandidat ke staging sesi PostGIS. Simpan feature mentah, urutan sumber, hash file, CRS dan ID internal. Jalankan validasi geometri sebelum dan sesudah transformasi, keluarkan lokasi/alasan kegagalan serta semua kelompok duplikat. Putuskan pemetaan ID dan penanganan data bermasalah sebelum impor permanen.
3. Aktifkan sumber PostGIS per kelompok persil di development melalui katalog existing jika kontrak tabel cocok. Pertahankan akses sumber bundel saat konfigurasi PostGIS belum diaktifkan. Cegah tampilan berganda saat peralihan, dan verifikasi atribut, styling, extent, identifikasi fitur serta layer raster/vektor lain.
4. Gunakan kembali draf, tiket dan hak akses `TrnGisLayerEdit`. Validasi versi fitur dan topologi di backend. Dalam transaksi PostGIS yang sama, catat kunci publikasi unik dari edit, keadaan sebelum/sesudah serta metadata tiket/reviewer, kemudian terapkan perubahan. Pada retry, baca hasil transaksi terdahulu. Gunakan transisi review bersyarat dan bedakan keputusan approval dari keberhasilan publikasi.
5. Setelah commit, perbarui revisi layer dan sinkronkan sumber tile/GeoJSON di peta. Uji CREATE, UPDATE, DELETE, reject, retry, edit bersamaan, gagal publikasi, sesi peta yang sama, serta peta dibuka ulang. Gunakan fixture development termasuk polygon self-intersection dan titik kendali UTM.

Konfirmasi yang dibutuhkan mencakup database PostGIS development yang tersedia, katalog master dan izin, pemetaan sumber ke layer, definisi identitas/pecahan persil, serta aturan konflik atau duplikasi. Publikasi ke sistem resmi membutuhkan persetujuan tersendiri.

## Dry run import

Jalankan dari induk `APIHelpDesk` dan `MyHelpDesk` dengan Node.js dan psql. Isi parameter koneksi memakai profil atau sesi PostgreSQL development yang sudah dikonfirmasi. Gunakan akun dengan izin baca katalog dan pembuatan tabel temporer. Fungsi PostGIS harus tersedia pada search path akun tersebut.

```powershell
node --test APIHelpDesk/tools/persil-staging.test.mjs

node APIHelpDesk/tools/persil-staging.mjs `
  MyHelpDesk/src/features/webgis/assets/persil-rsup.geojson `
  MyHelpDesk/src/features/webgis/assets/persil-GHS.geojson `
  MyHelpDesk/src/features/webgis/assets/persil-rstm.geojson |
  psql -X --dbname service=gis_dev -f -
```

`gis_dev` adalah contoh nama profil libpq. Skrip menampilkan database tujuan, katalog geometri, ringkasan, kegagalan per fitur, dan grup kode berulang. Seluruh staging hidup dalam transaksi dan diakhiri rollback. ID internal unik dalam sesi. Untuk rekonsiliasi lintas sesi gunakan sumber, hash file dan ordinal fitur. Feature mentah disimpan sebagai JSON agar semua atribut dan presisi angka terbawa. CRS84 memakai urutan longitude/latitude dengan SRID 4326. UTM 48N diberi SRID 32648 sebelum transformasi ke 4326. Untuk geometri topologis yang bermasalah, laporan memuat alasan dan lokasi dari PostGIS. [ST_GeomFromGeoJSON](https://postgis.net/docs/ST_GeomFromGeoJSON.html) · [ST_Transform](https://postgis.net/docs/ST_Transform.html) · [ST_IsValidDetail](https://postgis.net/docs/ST_IsValidDetail.html)
