# Fase 7 — Monitoring QC

Halaman **Monitoring** menyediakan filter hingga 12 bulan, wilayah, komoditas, dan form. Dashboard menampilkan tren per form, rekap persil, cakupan persil pada bulan akhir, umur antrean persetujuan, dan umur serta keterlambatan temuan aktif. Daftar inspeksi lama dapat dibuka dari halaman Monitoring.

- `vwQcRekapWilayahBulanan` memakai inspeksi `APPROVED` dan `CLOSED`. Tren menghitung jumlah pembilang dibagi jumlah penyebut per form. Persentase tanpa pembagi ditampilkan kosong. Pengiriman adalah volume dan pupuk adalah deviasi bertanda. Keduanya muncul sebagai inspeksi tanpa persentase non-spec.
- `vwQcCoverage` memakai persil aktif dari enam sumber company. Persil dianggap tercakup ketika memiliki inspeksi final pada bulan tersebut. Data persil bulanan dan pengiriman dibaca dari tabel detail. Filter form tidak membatasi cakupan yang ditampilkan.
- `vwQcApprovalPending` memakai view antrean Fase 2 dan menghitung umur sejak langkah aktif dibuat. `vwQcFindingAging` menghitung umur sejak temuan dan keterlambatan dari tanggal target. Hari menggunakan zona Asia/Jakarta.
- API memerlukan akses baca dan lihat Monitoring serta hak melihat inspeksi lintas pemilik. Ekspor memerlukan hak ekspor Monitoring atau Report. Excel berisi filter, tren, rekap persil, cakupan, persil yang belum diperiksa, antrean, dan temuan. Daftar disertai penanda jika melewati 100 baris di UI atau 5.000 baris saat ekspor. Cakupan agregat dan tren tetap penuh.

## Verifikasi

Migrasi dan rollback lokal lulus pada PostgreSQL 18. Fixture dalam transaksi memeriksa rekap Hormon 16,67%, pengecualian draf atau antrean dari cakupan final, persil tanpa inspeksi pada bulan berikutnya, umur persetujuan empat hari, dan temuan terlambat dua hari. Uji controller membaca tren dan cakupan dari PostgreSQL melalui endpoint Monitoring.

Penerapan live serta pemeriksaan interaksi browser pada data perusahaan masih tertunda karena PostgreSQL tujuan menolak koneksi dari lingkungan ini. Migrasi Fase 7 mensyaratkan view Fase 2, 3, 5, dan seluruh skema Fase 6. Rollback Fase 7 hanya menghapus view dan indeks yang dibuatnya.
