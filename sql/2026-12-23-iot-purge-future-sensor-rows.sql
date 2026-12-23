-- 2026-12-23 — Membuang dua baris sensor logger 1 yang tertanggal 2035
--
-- Masalah: dua pembacaan AWLC-PKB-001 masuk dengan tahun 2035, sembilan tahun
-- di atas jam server, sedangkan waktu diterima keduanya normal (Des 2026
-- seharusnya November 2026 pada hari yang sama jamnya):
--   RawID 60748 — TanggalSensor 2035-11-01 14:30 WIB, diterima 2026-11-01 14:30:25
--   RawID 74366 — TanggalSensor 2035-11-04 14:45 WIB, diterima 2026-11-04 14:45:21
-- Keduanya ber-Ket ULTRASONIC_INVALID, jadi tidak membawa nilai pengukuran yang
-- bernilai. Panel pemantauan dan vw_Iot* aman karena mengurutkan ReceivedAt dan
-- memotong TanggalSensor > now(), tetapi rentang historis (min/max seluruh
-- periode, sumbu grafik Data Historis, dan laporan seluruh-sejarah) ikut melebar
-- sampai 2035.
--
-- Cakupan hapus: hanya dua RawID itu. TrnLoggerRawDtl memiliki ON DELETE CASCADE
-- (TrnLoggerRawDtl_RawID_fkey) sehingga 4 baris rinciannya ikut hilang; perintah
-- DELETE rincian di bawah ditulis lebih dulu supaya jumlah yang hilang tercatat
-- jelas. Tidak ada tabel lain yang memakai kolom RawID selain kedua tabel ini.
--
-- Pencegahan: penjaga timestamp di jalur ingest ditambahkan pada commit yang
-- sama (LegacyLoggerDataStore.IsSensorTimeTooFarFuture), ditolak jika
-- TanggalSensor lebih dari 15 menit di atas jam server.

BEGIN;

\echo '=== Baris yang akan dibuang ==='
SELECT "RawID", "LoggerID", "TanggalSensor", "ReceivedAt", "Ket",
       length("PayloadRaw") AS panjang_payload
FROM "TrnLoggerRawHdr"
WHERE "RawID" IN (60748, 74366)
ORDER BY "RawID";

\echo '=== Rincian yang ikut hilang ==='
SELECT "RawDtlID", "RawID", "SensorParameterID", "RawValue", "RawText", "StatusData"
FROM "TrnLoggerRawDtl"
WHERE "RawID" IN (60748, 74366)
ORDER BY "RawID", "RawDtlID";

-- Cadangan penuh sebelum menghapus (dipakai file restore pendamping).
\copy (SELECT "RawID", "LoggerID", "TanggalSensor", "ReceivedAt", "Ket", "PayloadRaw" FROM "TrnLoggerRawHdr" WHERE "RawID" IN (60748, 74366) ORDER BY "RawID") TO '.tmp-uji/backups/TrnLoggerRawHdr-future-2026-12-23.csv' CSV HEADER
\copy (SELECT * FROM "TrnLoggerRawDtl" WHERE "RawID" IN (60748, 74366) ORDER BY "RawDtlID") TO '.tmp-uji/backups/TrnLoggerRawDtl-future-2026-12-23.csv' CSV HEADER

DELETE FROM "TrnLoggerRawDtl" WHERE "RawID" IN (60748, 74366);
DELETE FROM "TrnLoggerRawHdr" WHERE "RawID" IN (60748, 74366);

\echo '=== Sisa baris 2035 (harus nol) ==='
SELECT count(*) AS sisa_header_masa_depan
FROM "TrnLoggerRawHdr"
WHERE "TanggalSensor" > now() + interval '15 minutes';

\echo '=== Sisa rincian yatim (harus nol) ==='
SELECT count(*) AS rincian_tanpa_header
FROM "TrnLoggerRawDtl" D
LEFT JOIN "TrnLoggerRawHdr" H ON H."RawID" = D."RawID"
WHERE H."RawID" IS NULL;

\echo '=== Rentang tanggal sensor logger 1 sesudah pembersihan ==='
SELECT min("TanggalSensor") AS terdahulu, max("TanggalSensor") AS terakhir, count(*) AS jumlah_header
FROM "TrnLoggerRawHdr" WHERE "LoggerID" = 1;

COMMIT;
