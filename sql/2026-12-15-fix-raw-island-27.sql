-- Perbaikan lanjutan 2026-12-15-fix-raw-timestamp-offset.sql: 27 baris "pulau" di
-- RawID 114000-114030 (diterima 2026-12-14 22:04-22:35 WIB, TanggalSensor 12-15 10:05-10:35).
--
-- TIDAK LAGI VALID - sudah dijalankan 2026-12-15 ~10:46 WIB lalu DIBATALKAN oleh
-- 2026-12-15-revert-raw-island-27.sql di hari yang sama. Asumsi dasarnya (jam pengirim
-- melompat +12 jam) terbantahkan oleh isi payload: SOLAR 180-495 W/m2 dan TEMPERATURE
-- 32-34 C pada jam yang seharusnya 22:05 malam. Jangan dijalankan lagi.
--
-- Skrip utama tidak menyentuh baris ini karena acuan PayloadRaw."ts" justru SAMA dengan
-- nilai tersimpan (selisih < 5 detik): jam sumber data yang melompat +12 jam selama ~31 menit,
-- bukan konvensi penulisan zona yang salah. Buktinya kontinyuitas di sekitarnya:
--   RawID 113992 logger 1 -> sensor 12-14 22:00 WIB (teima 21:59)  : normal
--   RawID 114000 logger 1 -> sensor 12-15 10:05 WIB (terima 22:04) : pulau
--   RawID 114031 logger 1 -> sensor 12-14 22:40 WIB (terima 22:39) : normal
-- Jadi nilai yang benar = yang tersimpan dikurangi 12 jam; ia mengisi celah 22:05-22:35
-- tanpa membuat duplikat instans (dicek NOT EXISTS di bawah, hasil 0 bentrok).
--
-- Aman dipakai ulang: sesudah digeser, predikat "+11 jam s/d +13 jam terhadap waktu terima"
-- tidak cocok lagi sehingga target menjadi 0 baris.
--
-- Prasyarat: backup.Dump tabel: pg_dump -t 'public."TrnLoggerRawHdr"' --format=custom
-- dan salinan nilai lama .tmp-uji/backups/island27_before_YYYY-MM-DD.csv.
-- Jalankan setelah 2026-12-15-fix-raw-timestamp-offset.sql, bukan sebelumnya.

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

CREATE TEMP TABLE island_fix ON COMMIT DROP AS
SELECT
    R."RawID",
    R."LoggerID",
    R."TanggalSensor" AS sebelum,
    R."TanggalSensor" - INTERVAL '12 hours' AS sesudah
FROM "TrnLoggerRawHdr" R
WHERE R."RawID" BETWEEN 114000 AND 114030
  AND R."TanggalSensor" > R."ReceivedAt" + INTERVAL '11 hours'
  AND R."TanggalSensor" < R."ReceivedAt" + INTERVAL '13 hours'
  -- nilai lama memang identik dengan ts payload: tidak ada acuan lain yang bisa dipakai
  AND abs(EXTRACT(EPOCH FROM (R."TanggalSensor"
      - NULLIF(R."PayloadRaw"::jsonb->>'ts', '')::timestamp))) < 5
  -- jangan geser kalau instans tujuannya sudah dipakai baris lain pada logger yang sama
  AND NOT EXISTS (
      SELECT 1 FROM "TrnLoggerRawHdr" O
      WHERE O."LoggerID" = R."LoggerID"
        AND O."RawID" NOT BETWEEN 114000 AND 114030
        AND O."TanggalSensor" = R."TanggalSensor" - INTERVAL '12 hours'
  );

-- =========================================================
-- 1. Pratinjau
-- =========================================================
SELECT 'jumlah_target' AS langkah, count(*)::int AS jumlah FROM island_fix;

SELECT "LoggerID", count(*)::int AS jumlah,
       min(to_char(sebelum, 'YYYY-MM-DD HH24:MI')) AS lama_paling_awal,
       max(to_char(sesudah, 'YYYY-MM-DD HH24:MI')) AS tujuan_paling_baru
FROM island_fix GROUP BY "LoggerID" ORDER BY "LoggerID";

-- =========================================================
-- 2. Geser 12 jam ke belakang
-- =========================================================
UPDATE "TrnLoggerRawHdr" H
SET "TanggalSensor" = T.sesudah
FROM island_fix T
WHERE H."RawID" = T."RawID";

COMMIT;

-- =========================================================
-- 3. Verifikasi
-- =========================================================
-- Tidak boleh ada lagi baris +11..+13 jam, dan jumlah target sekarang harus 0.
SELECT 'sisa_band_11_13j' AS langkah, count(*)::int AS jumlah
FROM "TrnLoggerRawHdr"
WHERE EXTRACT(EPOCH FROM ("TanggalSensor" - "ReceivedAt"))/3600 BETWEEN 11 AND 13;

-- Baris "masa depan" total setelah perbaikan pulau (harus tinggal 2 jejak RTC 2035).
SELECT 'sisa_masa_depan' AS langkah, count(*)::int AS jumlah
FROM "TrnLoggerRawHdr"
WHERE "TanggalSensor" > "ReceivedAt" + INTERVAL '15 minutes';

-- Kontinyuitas: jendela yang sama sekali baca, urut RawID, sesi WIB.
SELECT "RawID", "LoggerID",
       to_char("TanggalSensor", 'YYYY-MM-DD HH24:MI:SS') AS sensor,
       to_char("ReceivedAt", 'YYYY-MM-DD HH24:MI:SS') AS terima,
       round(EXTRACT(EPOCH FROM ("TanggalSensor" - "ReceivedAt"))/60, 1) AS selisih_menit
FROM "TrnLoggerRawHdr"
WHERE "RawID" BETWEEN 113990 AND 114060 AND "LoggerID" IN (1, 2)
ORDER BY "RawID";

-- Tidak boleh ada baris ganda pada (LoggerID, TanggalSensor) di jendela yang ditambal.
SELECT "LoggerID", to_char("TanggalSensor", 'YYYY-MM-DD HH24:MI:SS') AS sensor, count(*)::int AS jumlah
FROM "TrnLoggerRawHdr"
WHERE "TanggalSensor" >= '2026-12-14 22:00:00+07'
  AND "TanggalSensor" <  '2026-12-14 23:00:00+07'
GROUP BY "LoggerID", "TanggalSensor"
HAVING count(*) > 1
ORDER BY 1, 2;
