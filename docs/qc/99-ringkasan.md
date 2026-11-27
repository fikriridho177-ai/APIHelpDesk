# Ringkasan QC sampai Fase 7

| Fase | Status |
|---|---|
| 1–4 | Implementasi dan laporan yang sudah ada menjadi dasar. Panen Nenas memakai detail bertipe. |
| 5 | Kebersihan Bulanan diimplementasikan dan lulus verifikasi PostgreSQL lokal. Penerapan live dan uji browser masih tertunda. |
| 6 | PL Nenas, Hormon Nenas, Pemupukan Kelapa, Panen Kelapa RSUP/RSTM, Tebas dan Sanitasi, Pupuk Tabur/Dasar/Power, Inventaris Kelapa, dan Monitoring Pengiriman Nenas terhubung ke detail bertipe dan view. Alur lokal sampai persetujuan diuji. Migrasi live dan aktivasi form baru masih tertunda. |
| 7 | Monitoring bulanan, cakupan persil, umur approval/temuan, tren, filter, dan ekspor Excel tersedia. Migrasi dan endpoint diuji lokal. |
| 8 | Di luar pekerjaan. |

## Titik lanjut rilis

Pengguna melaporkan skrip migrasi Fase 5–7 pada langkah 2 sudah dijalankan. Pemeriksaan baca-saja dari sesi Codex masih mendapat error 10013. Status skema live menunggu verifikasi dari lingkungan yang memiliki akses.

1. Pulihkan akses PostgreSQL live dari runner yang berwenang. Koneksi terakhir dari lingkungan ini ditolak dengan error 10013. Tidak ada perubahan yang dijalankan ke database tujuan.
2. Periksa status skema Fase 5 dan master versi terbaru. Terapkan migrasi Fase 5, lalu skema Fase 6 dan Fase 7 sesuai urutan dependensi. Jalankan fixture yang menutup transaksi dengan `ROLLBACK`. Uji rollback berguard di instance disposable atau salinan database karena tabel berisi transaksi harus menolak rollback.
3. Pasang API dan frontend yang cocok dengan skema. Isi Company ID PKBPayroll RSTM yang sebenarnya, sinkronkan cache persil, dan gunakan skrip aktivasi Fase 6. Verifikasi browser dari input, persetujuan, cetak, sampai Monitoring dengan hak yang sesuai.

## Konfirmasi bisnis

- Kode Excel yang bentrok, format No. ICAR, pemetaan group dan level persetujuan, cakupan afdeling atau wilayah serta target persentase.
- Company ID RSTM dan varian cetak. Angka rasio Panen Kelapa dan Pemupukan Kelapa adalah temuan per 100 pohon sampel. Penggunaan sebagai persentase pohon unik menunggu aturan bisnis.
- Perlakuan buah dengan umur tepat 120 pada Hormon Nenas, batas gulma tepat 50%, serta kode persil berulang di Excel Kebersihan Oktober. Rekap contoh tanpa pengukuran gulma dibandingkan dengan view. Contoh nonnol memakai fixture sintetis.
- Standar toleransi deviasi dosis, faktor Tebas dan Sanitasi untuk varian ketiga pada Excel, serta pemetaan tiga tanda tangan Pengiriman ke empat level workflow.
- Riwayat dengan detail JSON lama dipertahankan untuk pembacaan. Konversi massal rekaman final memerlukan persetujuan atas aturan data, khususnya bila angka hitung lama berbeda dari rumus view.

## Menambah form

Baca kolom mentah dan rumus dari blangko. Buat tabel detail bertipe, view detail/rekap, indeks, migrasi, serta rollback berguard. Sambungkan form ke header dan master persetujuan QC. Tambahkan konfigurasi grid dan pemetaan template yang sudah ada. Verifikasi angka view, input dan persetujuan, serta hasil Excel/PDF.

Laporan [Fase 5](05-kebersihan-bulanan-penyesuaian.md), [Fase 6](06-form-lanjutan.md), dan [Fase 7](07-monitoring.md) memuat rincian implementasi dan verifikasi.
