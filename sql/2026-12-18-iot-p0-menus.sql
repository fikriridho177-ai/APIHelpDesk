-- ============================================================================
-- 2026-12-18 — Menu P0 Portal IoT: Kualitas, Master Data, Integrasi
-- ============================================================================
-- LATAR
--   Tiga halaman P0 sudah hidup di frontend dan backend mengizinkan kodenya:
--     /iot-management/kualitas-data  -> KUALITAS_DATA_PERINGATAN
--     /iot-management/master-data    -> MASTER_DATA_IOT
--     /iot-management/integrasi      -> INTEGRASI_SINKRONISASI
--   Sementara menu belum ada di UtlMenu, frontend memakai DASHBOARD_IOT sebagai
--   cadangan hak akses. Skrip ini mendaftarkan menu khusus agar hak akses tiap
--   halaman dapat diatur terpisah, lalu memberi CanView + CanRead kepada grup
--   yang saat ini dapat melihat/membaca DASHBOARD_IOT (menu 79).
--
-- ATURAN
--   1. Tidak mengubah atau menghapus menu/grant lama.
--   2. Id UtlMenu dan UtlGroupMenu dihitung dari max(Id)+1 karena kedua tabel
--      tidak punya sequence/default Id.
--   3. Semua INSERT idempoten: dijaga NOT EXISTS berdasarkan Code menu dan
--      pasangan GroupId + MenuId.
--   4. Halaman hanya membaca data, jadi tidak diberikan CanCreate/Update/
--      Delete/Approve/Export.
--   5. BELUM DIJALANKAN di produksi. Jalankan hanya setelah review dan backup:
--        psql -v ON_ERROR_STOP=1 -f sql/2026-12-18-iot-p0-menus.sql
--      Untuk kering jalan, ganti COMMIT menjadi ROLLBACK.

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

-- ----------------------------------------------------------------------------
-- 0. Cadangan state awal (di dalam transaksi, ikut batal bila rollback).
-- ----------------------------------------------------------------------------
CREATE TEMP TABLE _menu_backup ON COMMIT DROP AS
SELECT * FROM "UtlMenu"
WHERE "Code" IN ('KUALITAS_DATA_PERINGATAN', 'MASTER_DATA_IOT', 'INTEGRASI_SINKRONISASI');

CREATE TEMP TABLE _grant_backup ON COMMIT DROP AS
SELECT gm.* FROM "UtlGroupMenu" gm
JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE m."Code" IN ('KUALITAS_DATA_PERINGATAN', 'MASTER_DATA_IOT', 'INTEGRASI_SINKRONISASI');

SELECT 'sebelum' AS fase,
       (SELECT count(*) FROM "UtlMenu")::int AS jumlah_menu,
       (SELECT count(*) FROM "UtlGroupMenu")::int AS jumlah_grant;

-- ----------------------------------------------------------------------------
-- 1. Baris menu baru di bawah Manajemen IoT (78).
--    SortOrder: Master Data 25, Kualitas 35, Integrasi 65.
-- ----------------------------------------------------------------------------
WITH seed("Code", "Name", "Route", "Icon", "SortOrder", "Description", "Color") AS (
    VALUES
      ('MASTER_DATA_IOT', 'Master Data Perangkat', '/iot-management/master-data',
       'clipboard', 25,
       'Identitas logger, lokasi, koordinat, pengendali, sensor, dan parameter.',
       'cyan'),
      ('KUALITAS_DATA_PERINGATAN', 'Kualitas Data & Peringatan', '/iot-management/kualitas-data',
       'alert', 35,
       'Deteksi data macet, anomali sensor, kesalahan parameter, dan peringatan ambang batas.',
       'amber'),
      ('INTEGRASI_SINKRONISASI', 'Integrasi & Sinkronisasi', '/iot-management/integrasi',
       'router', 65,
       'Status MQTT/EMQX, webhook, sumber data, dan data masuk terakhir.',
       'blue')
),
missing AS (
    SELECT s.*
    FROM seed s
    WHERE EXISTS (SELECT 1 FROM "UtlMenu" WHERE "Id" = 78 AND "Code" = 'MANAGEMEN_IOT')
      AND NOT EXISTS (SELECT 1 FROM "UtlMenu" m WHERE m."Code" = s."Code")
),
numbered AS (
    SELECT m.*,
           (SELECT COALESCE(max("Id"), 0) FROM "UtlMenu")
             + row_number() OVER (ORDER BY m."SortOrder")::int AS "Id"
    FROM missing m
)
INSERT INTO "UtlMenu"
  ("Id", "ParentId", "Code", "Name", "Route", "Icon", "MenuType", "SortOrder",
   "Active", "CreatedBy", "CreatedAt", "FullName", "Description", "Color")
SELECT "Id", 78, "Code", "Name", "Route", "Icon", 'MENU', "SortOrder",
       TRUE, 'Fikri', now(), "Name", "Description", "Color"
FROM numbered
ORDER BY "SortOrder";

-- ----------------------------------------------------------------------------
-- 2. Grant ke grup yang memiliki akses DASHBOARD_IOT (79).
-- ----------------------------------------------------------------------------
CREATE TEMP TABLE _grant_baru ON COMMIT DROP AS
SELECT gm."GroupId", m."Id" AS "MenuId"
FROM "UtlGroupMenu" gm
JOIN "UtlMenu" dashboard ON dashboard."Id" = 79
JOIN "UtlMenu" m ON m."Code" IN ('MASTER_DATA_IOT', 'KUALITAS_DATA_PERINGATAN', 'INTEGRASI_SINKRONISASI')
WHERE gm."MenuId" = dashboard."Id"
  AND (gm."CanView" OR gm."CanRead")
  AND NOT EXISTS (
      SELECT 1 FROM "UtlGroupMenu" x
      WHERE x."GroupId" = gm."GroupId" AND x."MenuId" = m."Id");

INSERT INTO "UtlGroupMenu"
  ("Id", "GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate",
   "CanDelete", "CanApprove", "CanExport")
SELECT
  (SELECT COALESCE(max("Id"), 0) FROM "UtlGroupMenu")
    + (row_number() OVER (ORDER BY "GroupId", "MenuId"))::int,
  "GroupId",
  "MenuId",
  TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE
FROM _grant_baru
ORDER BY "GroupId", "MenuId";

-- ----------------------------------------------------------------------------
-- 3. Verifikasi di dalam transaksi.
-- ----------------------------------------------------------------------------
SELECT 'menu' AS fase, m."Id", m."ParentId", m."Code", m."Name", m."Route",
       m."SortOrder", m."Active"
FROM "UtlMenu" m
WHERE m."Code" IN ('KUALITAS_DATA_PERINGATAN', 'MASTER_DATA_IOT', 'INTEGRASI_SINKRONISASI')
ORDER BY m."SortOrder";

SELECT 'grant' AS fase, m."Code" AS menu, g."Id" AS group_id, g."Code" AS grup,
       gm."CanView", gm."CanRead"
FROM "UtlGroupMenu" gm
JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
JOIN "UtlGroup" g ON g."Id" = gm."GroupId"
WHERE m."Code" IN ('KUALITAS_DATA_PERINGATAN', 'MASTER_DATA_IOT', 'INTEGRASI_SINKRONISASI')
ORDER BY m."SortOrder", g."Id";

SELECT 'sesudah' AS fase,
       (SELECT count(*) FROM "UtlMenu")::int AS jumlah_menu,
       (SELECT count(*) FROM "UtlGroupMenu")::int AS jumlah_grant;

COMMIT;

-- ============================================================================
-- ROLLBACK
-- ============================================================================
-- BEGIN;
-- DELETE FROM "UtlGroupMenu" gm
-- USING "UtlMenu" m
-- WHERE gm."MenuId" = m."Id"
--   AND m."Code" IN ('KUALITAS_DATA_PERINGATAN', 'MASTER_DATA_IOT', 'INTEGRASI_SINKRONISASI');
-- DELETE FROM "UtlMenu"
-- WHERE "Code" IN ('KUALITAS_DATA_PERINGATAN', 'MASTER_DATA_IOT', 'INTEGRASI_SINKRONISASI');
-- COMMIT;
