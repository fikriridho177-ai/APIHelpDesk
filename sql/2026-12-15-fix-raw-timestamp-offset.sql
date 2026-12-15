-- Perbaikan "TrnLoggerRawHdr"."TanggalSensor" yang tertulis bergeser beberapa jam.
--
-- Penyebab: penulis mengirim waktu dinding perangkat tanpa zona sebagai parameter tanpa
-- zona, lalu PostgreSQL menafsirkannya memakai zona koneksi. Di produksi (America/New_York)
-- itu menambah 12 jam sejak 2026-12-10 09:50 WIB; jalur yang sesinya UTC menambah 7 jam.
-- Kode sudah diperbaiki (LegacyLoggerDataStore.ToSensorInstant mengirim instan +07:00),
-- jadi skrip ini hanya untuk data lama.
--
-- Acuan perbaikan adalah PayloadRaw."ts", jejak asli yang dikirim perangkat:
--   1. ts dengan penanda zona  -> instannya sudah pasti, dipakai apa adanya.
--   2. ts tanpa zona, tapi barisnya "masa depan" (sensor lebih baru dari waktu terima,
--      yang mustahil) -> dipilih tafsir (WIB atau UTC) yang tidak melampaui waktu terima
--      dan paling dekat dengannya.
-- Baris yang sudah benar (sensor <= waktu terima) tidak disentuh, jadi konvensi lama
-- sebelum 2026-12-10 tetap utuh. Predicate tidak cocok lagi setelah dijalankan, jadi
-- skrip ini aman dipakai ulang. Jalankan setelah backup.
--
-- Ukuran nyata di helpdeskasd (produksi), diukur 2026-12-15 ~09:45 WIB lewat SELECT saja:
--   95.041 baris TrnLoggerRawHdr; kedelapan logger menulis 09:30-09:45 WIB hari itu,
--   jadi ingest hidup. Yang salah hanya TanggalSensor.
--   Envelope "sensor - terima" 6 hari terakhir: 5.440 baris di +12 jam (sejak 2026-12-10
--   09:50 WIB, masih bertambah sampai pengukuran ini), 144 baris/jam di +5m..+12 jam,
--   plus jejak -10..-22 jam (sesi UTC 2026-12-09) dan -452..-464 jam (backfill 2026-12-14).
--   Target yang memenuhi predicate skrip ini: 5.270 baris (logger 1: 1.441 pada 7-12 jam,
--   logger 2/3: 1.428/1.422, logger 4/6/7/9: 240 tiap logger, logger 13: 219 - semuanya 12 jam).
--   Baris RTC yang tidak bisa dipulihkan (logger 1, sensor paling baru 2035-11-04) berada
--   di luar jendela 13 jam dan sengaja tidak disentuh; atasi lewat perintah MQTT sync_rtc.
--   Urutan yang benar: deploy perbaikan kode penulis dulu, baru jalankan skrip ini untuk
--   jendela 2026-12-10 09:50 WIB s/d saat deploy. Kalau skrip jalan lebih dulu, baris baru
--   akan langsung bergeser +12 jam lagi.

BEGIN;

CREATE TEMP TABLE tsfix_target ON COMMIT DROP AS
WITH x AS (
    SELECT
        "RawID",
        "LoggerID",
        "ReceivedAt",
        "TanggalSensor",
        NULLIF(TRIM(("PayloadRaw")::jsonb ->> 'ts'), '') AS ts_raw
    FROM "TrnLoggerRawHdr"
    WHERE "PayloadRaw" LIKE '{%'
      AND ("PayloadRaw")::jsonb ? 'ts'
),
y AS (
    SELECT
        "RawID",
        "LoggerID",
        "ReceivedAt",
        "TanggalSensor",
        ts_raw,
        CASE WHEN ts_raw ~ '([+-]\d{2}:?\d{2}|[Zz])$'
             THEN left(ts_raw, 25)::timestamptz END AS ts_zoned,
        CASE WHEN ts_raw ~ '^\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}' THEN
             (left(ts_raw, 19)::timestamp AT TIME ZONE 'Asia/Jakarta') END AS ts_wib,
        CASE WHEN ts_raw ~ '^\d{4}-\d{2}-\d{2}[ T]\d{2}:\d{2}' THEN
             (left(ts_raw, 19)::timestamp AT TIME ZONE 'UTC') END AS ts_utc
    FROM x
),
pilih AS (
    SELECT
        "RawID",
        "LoggerID",
        "TanggalSensor" AS sebelum,
        COALESCE(
            ts_zoned,
            CASE WHEN "TanggalSensor" > "ReceivedAt" + INTERVAL '15 minutes' THEN
                CASE
                    WHEN ts_wib <= "ReceivedAt" + INTERVAL '15 minutes'
                         AND (ts_utc IS NULL OR ts_utc > "ReceivedAt" + INTERVAL '15 minutes')
                        THEN ts_wib
                    WHEN ts_utc <= "ReceivedAt" + INTERVAL '15 minutes'
                         AND (ts_wib IS NULL OR ts_wib > "ReceivedAt" + INTERVAL '15 minutes')
                        THEN ts_utc
                END
            END
        ) AS sesudah
    FROM y
)
SELECT "RawID", "LoggerID", sebelum, sesudah
FROM pilih
WHERE sesudah IS NOT NULL
  AND abs(EXTRACT(EPOCH FROM (sesudah - sebelum))) >= 1
  AND abs(EXTRACT(EPOCH FROM (sesudah - sebelum))) <= 13 * 3600;

-- =========================================================
-- 1. Pratinjau
-- =========================================================
SELECT 'jumlah_target' AS langkah, count(*)::int AS jumlah FROM tsfix_target;

SELECT "LoggerID", count(*)::int AS jumlah,
       min(EXTRACT(EPOCH FROM (sesudah - sebelum))/3600)::int AS jam_min,
       max(EXTRACT(EPOCH FROM (sesudah - sebelum))/3600)::int AS jam_maks
FROM tsfix_target GROUP BY "LoggerID" ORDER BY 2 DESC;

-- =========================================================
-- 2. Header mentah
-- =========================================================
UPDATE "TrnLoggerRawHdr" H
SET "TanggalSensor" = T.sesudah
FROM tsfix_target T
WHERE H."RawID" = T."RawID";

-- =========================================================
-- 3. Status logger
-- "TrnLoggerStatus"."Tanggal" ditulis dari ts baris terakhir, jadi digeser hanya untuk
-- logger yang nilainya memang persis sama dengan header terakhir sebelum perbaikan.
-- =========================================================
WITH terakhir AS (
    SELECT "LoggerID", max("RawID") AS "RawID"
    FROM "TrnLoggerRawHdr"
    GROUP BY "LoggerID"
),
geser AS (
    SELECT S."LoggerID", T.sesudah
    FROM "TrnLoggerStatus" S
    JOIN terakhir L ON L."LoggerID" = S."LoggerID"
    JOIN tsfix_target T ON T."RawID" = L."RawID"
    WHERE T.sebelum = S."Tanggal"
)
UPDATE "TrnLoggerStatus" S
SET "Tanggal" = G.sesudah
FROM geser G
WHERE S."LoggerID" = G."LoggerID";

COMMIT;

-- =========================================================
-- 4. Verifikasi
-- =========================================================
-- Sisa baris yang masih "masa depan": jam perangkat belum disinkron, tidak ada acuan
-- benar di payload, jadi sengaja dibiarkan dan ditangani lewat penyelarasan RTC.
SELECT "LoggerID", count(*)::int AS jumlah,
       min("TanggalSensor") AS sensor_terlama, max("ReceivedAt") AS terima_terakhir
FROM "TrnLoggerRawHdr"
WHERE "TanggalSensor" > "ReceivedAt" + INTERVAL '15 minutes'
GROUP BY "LoggerID" ORDER BY 2 DESC;

-- Sebaran selisih sensor terhadap waktu terima setelah perbaikan.
SELECT "LoggerID", count(*)::int AS jumlah,
       min(EXTRACT(EPOCH FROM ("TanggalSensor" - "ReceivedAt"))/60)::int AS menit_min,
       max(EXTRACT(EPOCH FROM ("TanggalSensor" - "ReceivedAt"))/60)::int AS menit_maks
FROM "TrnLoggerRawHdr"
GROUP BY "LoggerID" ORDER BY 1;

-- =========================================================
-- 5. Catatan eksekusi
-- =========================================================
-- Dijalankan di helpdeskasd (produksi, PostgreSQL 14.20) 2026-12-15 ~10:40 WIB,
-- ON_ERROR_STOP=1, setelah pg_dump -Fc .tmp-uji/backups/helpdeskasd_pre-tsfix_2026-12-15_1040.dump
-- (9,1 MB, 809 objek, 95.065 baris TrnLoggerRawHdr sebelum update).
--   Pratinjau target 5.583 baris (bukan 5.270: baris +12 jam terus bertambah sampai
--   deploy penulis 2026-12-15 ~10:03 WIB). Logger 1/2/3 = 1.435/1.418/1.424 baris dan
--   4/6/7/9 = 240 baris masing-masing pada geseran -12 jam; logger 13 = 346 baris
--   (-12 s/d -7 jam, jejak sesi UTC). UPDATE 5583 pada header, UPDATE 0 pada status.
--   "UPDATE 0" pada TrnLoggerStatus benar: "Tanggal" sudah berada di 10:30-10:35 WIB
--   karena ditulis ulang oleh baris pasca-deploy, bukan bawaan +12 jam.
--   Sisa 29 baris masa depan: 27 di RawID 114000-114030 (diterima 12-14 22:04-22:35 WIB
--   tapi ts payload-nya sendiri 12-15 10:05-10:35) dan 2 di luar jendela 13 jam.
--   Pulau 27 baris itu tidak bisa dipulihkan dari payload (sensor == ts), jadi butuh
--   keputusan terpisah: digeser -12 jam agar kontinyu dengan tetangganya, atau dibiarkan.
-- Setelah jalan, 100% baris 12-14 00:00 s/d 12-15 10:59 WIB memiliki sensor == ts payload
-- dan 0 baris lagi yang maju 12 jam. Predicate tidak cocok lagi, skrip aman dipakai ulang.
