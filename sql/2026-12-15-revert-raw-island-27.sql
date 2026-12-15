-- Pembatalan 2026-12-15-fix-raw-island-27.sql untuk 27 baris RawID 114000-114030.
--
-- Kesimpulan "jam pengirim melompat +12 jam" salah. Bukti dari isi payload justru
-- menunjukkan baris ini memuat pembacaan SIANG 2026-12-15 10:05-10:35 WIB:
--   logger 2, RawID 114001-114029 -> SOLAR 180-495 W/m2, TEMPERATURE 32-34 C, HUMIDITY 69-76 %
--   tetangga 113994 (22:00) dan 114032 (22:40) -> SOLAR 0,0, HUMIDITY 96,0, TEMPERATURE 26,4
-- Nilai matahari 495 W/m2 mustahil terjadi pada 22:05 WIB, dan deretnya nyambung dengan
-- 114634 (12-15 10:00, SOLAR 503,7) serta 114645 (12-15 10:40, SOLAR 503,4).
--
-- Mekanisme sebenarnya (LegacyLoggerDataStore.UpsertRawHeader): kunci duplikat adalah
-- (LoggerID, TanggalSensor) dan cabang "updated" hanya menimpa Ket + PayloadRaw, tanpa
-- menyentuh TanggalSensor dan ReceivedAt. Baris lama yang masih membawa +12 jam hasil
-- bug konvensi (sensor 12-15 10:05 untuk pembacaan nyata 12-14 22:05) karena itu MENANGKAP
-- pembacaan asli 12-15 10:05-10:35 yang datang setelah deploy 10:03 WIB. payload = data
-- hari ini, TanggalSensor = juga hari ini, ReceivedAt = sisa lama 12-14 22:04.
--
-- Jadi yang benar adalah TanggalSensor = ts payload, persis keadaan sebelum skrip pulau.
-- Efek samping yang tidak bisa dipulihkan dari tabel ini: pembacaan 12-14 22:05-22:35
-- tertimpa dan hilang dari TrnLoggerRawHdr (mungkin masih ada di MyKTTATest / laporan
-- ESP32). ReceivedAt baris ini tetap mencatat waktu insert aslinya, jadi selisih
-- sensor-terima +12 jam pada 27 baris ini adalah artefak penimpaan, bukan bug baru.
--
-- Aman dipakai ulang: sesudah dibatalkan, selisih ts terhadap sensor = 0 sehingga
-- predikat +11..+13 jam tidak cocok lagi.

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

CREATE TEMP TABLE island_revert ON COMMIT DROP AS
SELECT
    R."RawID",
    R."LoggerID",
    R."TanggalSensor" AS sebelum,
    (R."PayloadRaw"::jsonb->>'ts')::timestamp AT TIME ZONE 'Asia/Jakarta' AS sesudah
FROM "TrnLoggerRawHdr" R
WHERE R."RawID" BETWEEN 114000 AND 114030
  AND R."PayloadRaw" LIKE '{%'
  AND jsonb_typeof(R."PayloadRaw"::jsonb -> 'ts') = 'string'
  -- hanya baris yang sensornya tertinggal 11-13 jam dari ts payload (hasil geseran pulau)
  AND EXTRACT(EPOCH FROM (
        (R."PayloadRaw"::jsonb->>'ts')::timestamp AT TIME ZONE 'Asia/Jakarta' - R."TanggalSensor"
      ))/3600 BETWEEN 11 AND 13
  -- jangan ciptakan duplikat (LoggerID, TanggalSensor)
  AND NOT EXISTS (
      SELECT 1 FROM "TrnLoggerRawHdr" O
      WHERE O."LoggerID" = R."LoggerID"
        AND O."RawID" NOT BETWEEN 114000 AND 114030
        AND O."TanggalSensor" = (R."PayloadRaw"::jsonb->>'ts')::timestamp AT TIME ZONE 'Asia/Jakarta'
  );

SELECT 'jumlah_target' AS langkah, count(*)::int AS jumlah FROM island_revert;

SELECT "LoggerID", count(*)::int AS jumlah,
       min(to_char(sesudah, 'YYYY-MM-DD HH24:MI')) AS tujuan_awal,
       max(to_char(sesudah, 'YYYY-MM-DD HH24:MI')) AS tujuan_akhir
FROM island_revert GROUP BY "LoggerID" ORDER BY "LoggerID";

UPDATE "TrnLoggerRawHdr" H
SET "TanggalSensor" = T.sesudah
FROM island_revert T
WHERE H."RawID" = T."RawID";

COMMIT;

-- =========================================================
-- Verifikasi
-- =========================================================
-- Sensornya sekarang harus sama dengan ts payload-nya sendiri.
SELECT 'ts_vs_sensor_gt_1menit' AS langkah, count(*)::int AS jumlah
FROM "TrnLoggerRawHdr"
WHERE "RawID" BETWEEN 114000 AND 114030
  AND "PayloadRaw" LIKE '{%' AND jsonb_typeof("PayloadRaw"::jsonb -> 'ts') = 'string'
  AND abs(EXTRACT(EPOCH FROM (
        ("PayloadRaw"::jsonb->>'ts')::timestamp AT TIME ZONE 'Asia/Jakarta' - "TanggalSensor"))) > 60;

-- Celah pagi ini harus sudah terisi: logger 1/2/3 pada 10:05-10:35 WIB.
SELECT "LoggerID", count(*)::int AS baris,
       min(to_char("TanggalSensor",'HH24:MI')) AS awal,
       max(to_char("TanggalSensor",'HH24:MI')) AS akhir
FROM "TrnLoggerRawHdr"
WHERE "TanggalSensor" >= '2026-12-15 10:04:00+07' AND "TanggalSensor" < '2026-12-15 10:36:00+07'
GROUP BY "LoggerID" ORDER BY "LoggerID";

-- Yang malam (12-14 22:00-22:59) sekarang memang bolong, konsekuensi penimpaan.
SELECT 'isi_12-14_22.00-22.59' AS langkah, count(*)::int AS jumlah
FROM "TrnLoggerRawHdr"
WHERE "TanggalSensor" >= '2026-12-14 22:00:00+07' AND "TanggalSensor" < '2026-12-14 23:00:00+07';

SELECT "RawID", "LoggerID",
       to_char("TanggalSensor", 'YYYY-MM-DD HH24:MI:SS') AS sensor,
       to_char("ReceivedAt", 'YYYY-MM-DD HH24:MI:SS') AS terima,
       "PayloadRaw"::jsonb->>'ts' AS ts,
       round(EXTRACT(EPOCH FROM ("TanggalSensor" - "ReceivedAt"))/3600, 2) AS drift_jam
FROM "TrnLoggerRawHdr"
WHERE "RawID" BETWEEN 113994 AND 114032
ORDER BY "RawID";
