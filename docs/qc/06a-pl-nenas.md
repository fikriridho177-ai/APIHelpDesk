# Fase 6A — PL Nenas

PL Nenas memakai kode master `QC-PL-NNS` dan template `01-pl-nenas.xlsx`, sheet `PL-AWAL`. Grid yang sama dengan Panen Nenas menerima hingga 40 baris, sesuai baris 16–55 di Excel. Nomor jalur, luas sampel, luas gulma hijau, jumlah batang sisa setinggi minimal 3 cm, jumlah tunasan dan mahkota non-spec, jarak sampah, keberadaan alang-alang hidup, dan keterangan disimpan di `TrnQcInspSampelPlNenas`. Keterangan tinggi permukaan lahan dari air menjadi field header.

View detail menghitung persentase gulma. View rekap membagi total luas gulma dengan total luas sampel, sehingga hasilnya terbobot oleh luas. Contoh 5 m² gulma dari 10 m² dan 3 m² dari 30 m² menghasilkan rekap 20%. Jarak di bawah 70 cm dihitung sebagai non-spec untuk faktor jarak. Batas 70 cm berasal dari label Excel. Form asli kosong pada kolom pengukuran dan tidak memiliki rumus gabungan untuk seluruh faktor. Kriteria non-spec keseluruhan masih perlu konfirmasi.

Ekspor Excel dan PDF mengisi template lama dengan pengukuran mentah dan hasil view. Pada Excel, rekap memakai luas di E56/F56, rasio di H58, jumlah batang dan tunasan di J56/K56, rerata jarak di M57, dan jumlah baris dengan alang-alang hidup di O56. Tanda tangan dan watermark tetap mengikuti pipeline persetujuan yang ada.

## Verifikasi lokal

- PostgreSQL 18 menjalankan apply, apply ulang, penolakan rollback saat data ada, rollback saat kosong, dan apply lagi. Fixture uji berjalan dalam transaksi yang di-rollback.
- Uji integrasi lokal membuat dan mengedit inspeksi melalui controller, memeriksa bahwa sampel berada di tabel bertipe, menjalankan empat langkah persetujuan dari master, dan memeriksa penolakan edit setelah `APPROVED`.
- Tes Node memeriksa validasi input dan sel hasil pada workbook asli. Visual di browser dan penerapan di PostgreSQL live belum diverifikasi.
- Kedua build frontend lulus. Tes QC Node lulus 37/37 di checkout utama dan 21/21 di submodule. Backend mencatat 361 tes lulus dan satu kegagalan WAD yang sudah diketahui. Fixture IoT lama dikecualikan sementara karena gagal dikompilasi.

Migrasi menyiapkan tabel dan view. Master PL Nenas tetap mengikuti status aktif yang sudah ada. Aktifkan versi master yang telah ditinjau saat backend dan frontend hasil rilis siap. Rollback hanya menghapus skema detail ketika tabel kosong dan form nonaktif.
