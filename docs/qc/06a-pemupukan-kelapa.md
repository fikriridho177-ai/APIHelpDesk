# Fase 6A — Pemupukan Kelapa

Form `QC-PEMUPUKAN-KLP` memakai sheet `sheet1` dari template `17-pemupukan-kelapa.xlsx`. Pengukuran mentah tersimpan di `TrnQcInspSampelPemupukanKelapa`. Dua blok menampung masing-masing 22 jalur. Rekap per blok dan inspeksi dibaca dari PostgreSQL.

Enam faktor yang dicatat ialah pemupukan tertinggal, pupuk menggumpal, gulma, serasah, dosis tidak sesuai atau tidak rata, dan penempatan pupuk nonstandar. Setiap faktor dibatasi oleh jumlah pohon sampel. Persentase adalah jumlah temuan per 100 pohon. Satu pohon bisa masuk beberapa faktor, sehingga hasilnya bisa melebihi 100%. Perlakuan temuan tumpang tindih menunggu konfirmasi bisnis karena blangko tidak merekam identitas pohon.

Siklus migrasi lokal dan guard data lulus. Uji controller lokal meliputi pembuatan, pengubahan, empat level persetujuan, penguncian setelah disetujui, dan pemisahan sampel dari header. Tes Excel meliputi pemetaan baris ke-23 dan rekap blok kedua. Penerapan dan aktivasi live serta uji browser masih tertunda.
