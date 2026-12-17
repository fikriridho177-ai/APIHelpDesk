-- Tahap 3 modul Bangunan Air / Overflow: menyamakan TrnWadOverflowLog dengan
-- kolom Blangko Overflow.xlsx (sheet per Wilayah, header baris 6-7).
--
-- Blangko punya tiga kolom yang belum tersimpan: Muka Air, Tinggi Luapan, dan
-- blok tanda tangan ketiga (Senior Assistant Manager WAD). Selebihnya sudah ada:
-- Kanal/Nama/Ukuran/Dokumentasi diambil dari MstWadBangunanAir + TrnWadOverflowLogFoto,
-- "Jumlah buka/tutup" dihitung dari jumlah baris per (kode_aset, minggu),
-- "Keterangan" sudah menjadi detail_bukaan.
--
-- Additif murni: tidak ada DROP, DELETE, TRUNCATE, atau perubahan tipe. 5152 baris
-- lama tetap utuh dan kolom barisnya bernilai NULL, yang di UI tampil sebagai "–".

BEGIN;

ALTER TABLE "TrnWadOverflowLog"
    ADD COLUMN IF NOT EXISTS muka_air_cm      numeric(8,2),
    ADD COLUMN IF NOT EXISTS tinggi_luapan_cm numeric(8,2),
    ADD COLUMN IF NOT EXISTS penandatangan_wad text;

COMMENT ON COLUMN "TrnWadOverflowLog".muka_air_cm IS 'Kolom "Muka Air" Blangko Overflow, cm. NULL = belum diukur, bukan nol.';
COMMENT ON COLUMN "TrnWadOverflowLog".tinggi_luapan_cm IS 'Kolom "Tinggi Luapan" Blangko Overflow, cm. NULL = belum diukur, bukan nol.';
COMMENT ON COLUMN "TrnWadOverflowLog".penandatangan_wad IS 'Blok tanda tangan ketiga blangko: Senior Assistant Manager WAD.';

COMMIT;
