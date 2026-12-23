-- 2026-12-23 — Mengisi ulang Master Patok Subsiden dari transaksi yang ada
--
-- Masalah: MstWadPatokSubsiden kosong (0 baris) sementara TrnWadSubsiden
-- menyimpan 16 baris pengamatan untuk empat kode patok (Des 2025, Mar 2026,
-- Jun 2026, Sep 2026). Tanpa baris master, tab Patok Subsiden tidak punya
-- pilihan patok sehingga periode Desember 2026 tidak dapat dicatat.
--
-- Skrip ini hanya menyalin atribut yang sudah ada di transaksi, termasuk
-- LintangRaw dan BujurRaw (teks koordinat asli catatan lapangan). Tidak ada
-- patok baru yang dikarang. Untuk setiap kode patok dipakai baris transaksi
-- terbaru supaya nilai terkini yang masuk master.
--
-- Pembatalan: hapus komentar pada blok rollback di bagian akhir file ini.

BEGIN;

\copy (SELECT * FROM "MstWadPatokSubsiden" ORDER BY "Id") TO '.tmp-uji/backups/MstWadPatokSubsiden-before-2026-12-23-seed.csv' CSV HEADER

\echo '=== Sumber dari transaksi ==='
SELECT DISTINCT ON ("kode_patok")
       "kode_patok", "wilayah", "blok", "lintang_raw", "lintang", "bujur_raw", "bujur",
       "tahun_tanam", "kedalaman_gambut"
FROM "TrnWadSubsiden"
ORDER BY "kode_patok", "created_at" DESC;

INSERT INTO "MstWadPatokSubsiden"
    ("KodePatok", "Wilayah", "Blok", "LintangRaw", "Lintang", "BujurRaw", "Bujur",
     "TahunTanam", "KedalamanGambut", "Aktif")
SELECT s."kode_patok",
       s."wilayah",
       s."blok",
       s."lintang_raw",
       s."lintang",
       s."bujur_raw",
       s."bujur",
       s."tahun_tanam",
       s."kedalaman_gambut",
       true
FROM (
    SELECT DISTINCT ON ("kode_patok")
           "kode_patok", "wilayah", "blok", "lintang_raw", "lintang", "bujur_raw", "bujur",
           "tahun_tanam", "kedalaman_gambut"
    FROM "TrnWadSubsiden"
    ORDER BY "kode_patok", "created_at" DESC
) AS s
WHERE NOT EXISTS (
    SELECT 1 FROM "MstWadPatokSubsiden" p WHERE p."KodePatok" = s."kode_patok"
);

\echo '=== Hasil ==='
SELECT "Id", "KodePatok", "Wilayah", "Blok", "TahunTanam", "KedalamanGambut",
       "LintangRaw", "Lintang", "BujurRaw", "Bujur", "Aktif"
FROM "MstWadPatokSubsiden" ORDER BY "KodePatok";

\echo '=== Transaksi yang masih belum punya master (harus nol baris) ==='
SELECT DISTINCT t."kode_patok"
FROM "TrnWadSubsiden" t
LEFT JOIN "MstWadPatokSubsiden" p ON p."KodePatok" = t."kode_patok"
WHERE p."KodePatok" IS NULL
ORDER BY 1;

COMMIT;

-- ==== ROLLBACK ====
-- Baris master yang ditambahkan skrip ini dibatalkan dengan:
-- BEGIN;
-- DELETE FROM "MstWadPatokSubsiden"
-- WHERE "KodePatok" IN (SELECT DISTINCT "kode_patok" FROM "TrnWadSubsiden");
-- COMMIT;
