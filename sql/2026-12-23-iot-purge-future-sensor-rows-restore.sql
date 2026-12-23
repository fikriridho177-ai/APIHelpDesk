-- 2026-12-23 — Mengembalikan dua baris sensor 2035 yang dibuang
--   sql/2026-12-23-iot-purge-future-sensor-rows.sql
--
-- Menyalin kembali persis seperti keadaan awal dari cadangan CSV:
--   .tmp-uji/backups/TrnLoggerRawHdr-future-2026-12-23.csv  (2 baris)
--   .tmp-uji/backups/TrnLoggerRawDtl-future-2026-12-23.csv  (4 baris)
-- Jalankan dari folder kerja APIHelpDesk karena path \copy relatif, dan hanya
-- selama belum ada baris baru yang memakai RawID/RawDtlID yang sama.

BEGIN;

\echo '=== Sebelum pemulihan (harus nol) ==='
SELECT count(*) AS header_2035 FROM "TrnLoggerRawHdr" WHERE "RawID" IN (60748, 74366);
SELECT count(*) AS rincian_2035 FROM "TrnLoggerRawDtl" WHERE "RawID" IN (60748, 74366);

\copy "TrnLoggerRawHdr" ("RawID", "LoggerID", "TanggalSensor", "ReceivedAt", "Ket", "PayloadRaw") FROM '.tmp-uji/backups/TrnLoggerRawHdr-future-2026-12-23.csv' WITH (FORMAT csv, HEADER true)
\copy "TrnLoggerRawDtl" FROM '.tmp-uji/backups/TrnLoggerRawDtl-future-2026-12-23.csv' WITH (FORMAT csv, HEADER true)

\echo '=== Sesudah pemulihan ==='
SELECT "RawID", "LoggerID", "TanggalSensor", "ReceivedAt", "Ket"
FROM "TrnLoggerRawHdr" WHERE "RawID" IN (60748, 74366) ORDER BY "RawID";
SELECT count(*) AS rincian FROM "TrnLoggerRawDtl" WHERE "RawID" IN (60748, 74366);

COMMIT;

-- Catatan: sequence "TrnLoggerRawHdr_RawID_seq" dan "TrnLoggerRawDtl_RawDtlID_seq"
-- tidak didorong maju oleh penyisipan Id tertulis. Jika nanti INSERT biasa
-- menabrak primary key karena sequence masih di bawah max(Id), jalankan:
--   SELECT setval('"TrnLoggerRawHdr_RawID_seq"', (SELECT max("RawID") FROM "TrnLoggerRawHdr"));
--   SELECT setval('"TrnLoggerRawDtl_RawDtlID_seq"', (SELECT max("RawDtlID") FROM "TrnLoggerRawDtl"));
