# Fase 6 — Form lanjutan QC

| Form | Detail bertipe dan ekspor |
|---|---|
| PL Nenas | Sampel 40 jalur, persentase luas gulma, sheet PL-AWAL. |
| Hormon Nenas | Maksimal 40 sampel, rekap non-spec per blok dan per inspeksi, sheet HORMON. |
| Pemupukan Kelapa | Maksimal 44 sampel, enam faktor non-spec, rekap per blok, sheet sheet1. |
| Panen Kelapa RSUP dan RSTM | Varian RSUP 66 sampel dan RSTM 44 sampel, view kehilangan dan sabut, rekap per blok. RSTM memakai kode master tersendiri dan Excel dari worksheet PANEN (RSTM). |
| Tebas dan Sanitasi | Dua blok 22 sampel, luas tebas dan persentase sanitasi dihitung di PostgreSQL. Bagian ketiga pada buku sumber memiliki kolom berbeda dan tetap sebagai referensi blangko. |
| Pupuk Tabur, Dasar, dan Power | Tabel detail terpisah. Dosis riil dan deviasi dihitung di PostgreSQL. Kriteria serta metadata aplikasi berada di header. |
| Inventaris Kelapa | Maksimal 50 jalur, bulan tanam, inventaris wilayah dan QC, kategori tanaman, persentase temuan bibit dihitung di PostgreSQL. |
| Pengiriman Nenas | No. IB, operator, dan jam pada header. Maksimal sepuluh baris persil dengan jumlah N1–N5. Total per baris dan inspeksi dihitung di PostgreSQL. Persil divalidasi terhadap cache aktif per sumber. |

Pembuatan dan pengubahan menggunakan header dan riwayat yang sudah ada. Form dengan transaksi JSON historis masih dapat membaca snapshot lama. Saat draf atau revisi lama disimpan dengan grid baru, baris dipindahkan ke tabel bertipe dalam transaksi. Riwayat yang sudah final tetap mengikuti snapshot aslinya.

## Asumsi bisnis

- Panen Kelapa memakai jumlah temuan buah tertinggal dan buah muda dibagi pohon sampel. Karena tidak ada total buah dipanen pada blangko, hasil dibaca sebagai butir temuan per 100 pohon. RSTM memakai kolom dipetik tertinggal dan tidak dikait sesuai label pada blangko. Company ID PKBPayroll RSTM ditetapkan lewat Master QC sebelum aktivasi.
- Tebas memakai batas luas sesuai jenis pekerjaan yang dicatat petugas. Untuk tren, pembilang non-spec adalah luas sisa tebas di atas batas. Persentase setiap faktor sanitasi memiliki pembagi jumlah pohon jalur.
- Pupuk memakai kg per ember atau drum × 1.000 ÷ (pohon per baris × jumlah baris). Deviasi bertanda adalah (riil − jadwal) ÷ jadwal × 100. Jadwal nol menghasilkan deviasi kosong. Batas deviasi yang dianggap non-spec belum ditetapkan.
- Inventaris menghitung total temuan dari tumbang, mati, stres, dan non-hybrid terhadap jumlah pohon hitungan QC. Perselisihan definisi faktor tumpang tindih harus dikonfirmasi sebelum memakai angka sebagai persentase pohon unik.
- Blangko Pengiriman memiliki tiga tempat tanda tangan. Excel memetakan tempat tersebut ke level 1, 3, dan 4. Empat level tetap tersimpan di workflow.

## Verifikasi dan rilis

Siklus migrasi, pengulangan, guard data, rollback, dan penerapan ulang diuji di PostgreSQL lokal. Uji integrasi menjalankan pembuatan, pengubahan, persetujuan empat level, penguncian setelah `APPROVED`, dan pembacaan hasil view untuk setiap form yang tersisa. Pemetaan ekspor diperiksa dengan workbook asli atau target sel patch pada Excel legacy.

Penerapan live belum dilakukan. Setelah skema siap, pasang backend dan frontend sebelum menjalankan `2026-11-23-qc-fase6-aktivasi-form.sql`. Skrip memeriksa view dan mengaktifkan versi master terbaru. RSTM hanya diaktifkan jika Company ID sudah diisi. Hentikan rilis jika bentuk data cache atau angka contoh di lokasi pengguna belum tervalidasi.
