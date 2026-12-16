-- ============================================================================
-- 2026-12-16 — Rollback 2026-12-16-iot-menu-consistency.sql
-- ============================================================================
-- Memasang kembali nama, Route, dan flag Active persis seperti keadaan
-- sesudah sql/2026-12-15-iot-portal-menu.sql (dikonfirmasi lewat SELECT pada
-- 2026-12-16 sebelum skrip konsistensi dijalankan):
--   78  MANAGEMEN_IOT            "Manajemen IoT"       /iot-management
--   81  DAFTAR_PERANGKAT         "Perangkat & Logger"  /iot-management/daftar-perangkat
--   82  MONITORING_SENSOR_VENDOR "Monitoring Sensor"   /iot-management/monitoring-sensor
--   144 RIWAYAT_DATA_SENSOR      "Riwayat & Mutu Data" /iot-management/riwayat-data-sensor, Active
--
-- Kode, Id, SortOrder, dan grant UtlGroupMenu tidak pernah diubah oleh skrip
-- induk, jadi tidak ada yang perlu dipulihkan untuk itu.
--
-- Perlu diingat: frontend 2026-12-16 sudah menggabung halaman di
-- /iot-management/data-grafik. Kalau skrip frontend ikut di-revert, baru
-- rollback ini mengembalikan dua pintu lama secara utuh; kalau tidak, menu 82
-- yang aktif menunjuk alamat redirect dan menu 144 muncul dua kali sebagai
-- pintu ke halaman yang sama.

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

SELECT 'sebelum_rollback' AS fase, m."Id", m."Code", m."Name", m."Route", m."Active"
FROM "UtlMenu" m WHERE m."Id" IN (78, 81, 82, 144) ORDER BY m."Id";

UPDATE "UtlMenu"
SET "Name" = 'Manajemen IoT', "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 78 AND "Code" = 'MANAGEMEN_IOT';

UPDATE "UtlMenu"
SET "Name" = 'Perangkat & Logger', "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 81 AND "Code" = 'DAFTAR_PERANGKAT';

UPDATE "UtlMenu"
SET "Name" = 'Monitoring Sensor',
    "Route" = '/iot-management/monitoring-sensor',
    "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 82 AND "Code" = 'MONITORING_SENSOR_VENDOR';

UPDATE "UtlMenu"
SET "Active" = TRUE, "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 144 AND "Code" = 'RIWAYAT_DATA_SENSOR';

SELECT 'sesudah_rollback' AS fase, m."Id", m."Code", m."Name", m."Route", m."Active"
FROM "UtlMenu" m WHERE m."Id" IN (78, 81, 82, 144) ORDER BY m."Id";

COMMIT;
