# Fase 5 — Kebersihan Bulanan Nanas

## Implementasi

- Menu **Kebersihan Bulanan** memilih periode, company, dan wilayah. **Buka periode** mengambil semua persil nanas aktif dari cache QC untuk sumber company dan wilayah tersebut. Permintaan ulang mengembalikan inspeksi yang sudah ada. PostgreSQL mengunci pembukaan periode selama transaksi dan menjaga keunikan tahun, bulan, dan kode persil.
- Satu header generik memegang status dan riwayat. Baris bertipe menyimpan snapshot persil dan angka pengukuran. Grid mengunci kolom master dan menyimpan hanya pengukuran yang diubah. Pengiriman pertama dan pengiriman ulang membutuhkan grade, warna daun, serta kondisi visual di seluruh baris. Alur persetujuan memakai master QC yang sudah ada.
- Penyesuaian populasi dicatat lewat dokumen, tanggal, persil, jenis penambahan atau pengurangan, jumlah pohon, dan alasan. Rekap PostgreSQL memakai dokumen yang aktif, berlaku pada akhir periode, dan tercatat saat periode dibuka. Dokumen susulan tidak mengubah snapshot lama.
- `vwQcKebersihanDetail` menghitung umur dari bulan tanam ke bulan periode serta SPH dari inventaris efektif dibagi luas. `vwQcKebersihanRekapWilayah` memberi rekap wilayah dan total dengan parameter periode melalui API. Luas bersih berasal dari kelas 0–<5 ha. Empat kelas lainnya membentuk luas kotor. Persentase kosong bila luas pengamatan nol.
- Export menggunakan kembali template Kebersihan dan pipeline tanda tangan serta watermark. Kode persil diambil per baris. Footer dan lembar rekap memakai angka dari view. Footer bergeser jika baris melebihi kapasitas badan template.

## Verifikasi lokal

- PostgreSQL 18 lokal menjalankan apply, apply ulang, penolakan rollback saat tabel detail atau master penyesuaian berisi data, rollback pada tabel kosong, dan apply lagi.
- Fixture SQL menggunakan transaksi `ROLLBACK`. Contoh tanam Mei 2025 di periode Oktober 2026 menghasilkan umur 17 bulan. Inventaris 100 dengan penambahan 25 dan pengurangan 5 menghasilkan inventaris efektif 120 serta SPH 30 pada luas 4 ha. Contoh 3 ha bersih dan 1 ha kotor menghasilkan 75% dan 25%.
- Buku asli di `docs/file/cc Kondisi Kebersihan Kebun Nanas (Oktober 2026).xls` memuat 202 baris terukur sebagai persil dan 184 kode persil unik. Kolom gulma pada 202 baris tersebut kosong. Dengan identitas uji yang dibuat unik, rekap lokal menghasilkan bersih 0 ha, kotor 0 ha, dan persentase kosong, sesuai angka rekap Excel. Label bulan pada sheet `GRAFIK` tertulis September walaupun sheet utama berjudul Oktober. Oktober diambil dari sheet utama.
- Tes export memeriksa workbook asli dengan 214 persil dan memastikan baris terakhir, footer, serta rekap masuk ke sel yang benar. Tes PDF memeriksa penempatan semua baris dan footer ketika jumlah persil melebihi ruang awal template.
- Pembacaan DTO detail dan rekap melalui EF Core diuji langsung pada PostgreSQL lokal. Build kedua checkout frontend lulus. Suite QC Node lulus 36/36 pada frontend utama dan 21/21 pada submodule. Suite backend mencatat 359 lulus dan satu kegagalan WAD yang sudah diketahui. Berkas tes IoT dikecualikan sementara dari kompilasi karena fixture lama belum memasok parameter logger pada controller.
- Suite Node lintas modul melaporkan 26 kegagalan pada checkout utama dan 14 pada submodule, seluruhnya di luar suite QC. Kategori yang muncul meliputi konfigurasi autentikasi, navigasi, IoT, kalender, WAD, dan laporan RNA. Kode modul tersebut tidak diubah pada pengerjaan Fase 5.

## Status live dan asumsi

- Migrasi live belum dijalankan. Sambungan PostgreSQL tujuan ditolak dengan error 10013 dari lingkungan kerja. Pemeriksaan browser untuk alur buka, simpan, persetujuan, dan unduh belum selesai.
- Kode yang berulang pada Excel tidak diimpor ke produksi. Perlu konfirmasi apakah kode yang identik merujuk subpersil berbeda atau baris historis yang harus digabung. Saat data cache memiliki kode ganda, pembukaan periode mengembalikan konflik sebelum membuat header. Konflik lintas company pada periode yang sama diperlakukan sama sesuai kunci unik yang ditetapkan.
- Nilai tepat 50% masih perlu konfirmasi antara label Excel `>50` dan kolom input yang mencakup 50%. Grade A–D menjadi input inspeksi. Kelas luas gulma tetap mentah dan rekap menghitung Bersih/Kotor berdasarkan kelas tersebut.
- Header wilayah dapat mencakup lebih dari satu afdeling. Kode afdeling tunggal dikosongkan. Cakupan persetujuan mengikuti perilaku master yang sudah ada sampai pemetaan cakupan wilayah dikonfirmasi.
- Penyesuaian saat ini dapat ditambah dan dilihat. Koreksi memakai dokumen pembalik baru supaya pengukuran dengan snapshot lama tetap dapat ditelusuri. Pemindahan riwayat Kebersihan lama dari JSON ke baris bertipe belum dilakukan. Riwayat lama tetap terbaca.
