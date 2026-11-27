# Fase 6A — Hormon Nenas

Form `QC-HORMON-NNS` mengikuti sheet `HORMON` pada `HORMON.xls`. Dua blok, masing-masing 20 baris, mewakili satu inspeksi. Grid menerima nomor jalur, jumlah pohon sampel, jumlah pohon tidak berbunga, empat kelompok umur buah alami, serta keterangan. Sampel disimpan di `TrnQcInspSampelHormonNenas`.

View detail menjumlahkan empat kelompok umur sebagai Buah Musim. Total non-spec diasumsikan sebagai pohon tidak berbunga ditambah Buah Musim. Persentase dihitung terhadap jumlah pohon sampel. View rekap menyediakan angka per blok dan keseluruhan. Rekap gabungan memakai rasio jumlah pohon, sehingga 12 dari 40 dan 3 dari 50 menghasilkan 15 dari 90 atau 16,67%. Hitungan mentah non-spec yang melebihi jumlah pohon sampel ditolak.

Excel mengisi baris 9–28 dan 51–70 beserta rekap blok masing-masing, dengan company, wilayah, nomor inspeksi, tanggal, dan persil yang sesuai. PDF menampilkan blok kedua jika jumlah sampel melebihi 20. Tanda tangan dan watermark memakai jalur ekspor QC yang sudah ada.

## Verifikasi dan keputusan terbuka

- Siklus apply, apply ulang, guard rollback, rollback, dan apply lagi lulus pada PostgreSQL 18 lokal. Guard menolak rollback saat ada sampel atau form masih aktif. Fixture angka berjalan dalam transaksi yang di-rollback.
- Tes integrasi lokal melewati buat dan edit inspeksi, empat langkah persetujuan, penguncian setelah `APPROVED`, pemeriksaan tabel bertipe, dan rekap blok kedua. Jalur PL Nenas diuji ulang setelah kedua form berbagi penghubung grid di controller.
- Tes Node memeriksa pengisian template Excel untuk 21 sampel dan pemilihan blok pada PDF.
- Build kedua checkout frontend lulus. Tes QC frontend lulus 39/39 di checkout utama dan 21/21 di submodule. Backend mencatat 363 tes lulus dan satu kegagalan WAD yang sudah diketahui. Fixture IoT lama dikecualikan sementara karena gagal dikompilasi.
- Blangko memberi label 100–119 dan >120, sehingga perlakuan umur persis 120 perlu dikonfirmasi. Label asli dipertahankan. Blangko asli juga tidak berisi contoh angka atau rumus non-spec. Hubungan Buah Musim dan total non-spec mengikuti susunan kolom blangko dan merupakan asumsi bisnis.
- Koneksi PostgreSQL live tetap ditolak dengan error 10013. Migrasi live, aktivasi master, dan pemeriksaan browser belum dilakukan.
