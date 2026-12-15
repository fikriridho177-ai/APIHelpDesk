-- ============================================================================
-- 2026-12-15 — Portal IoT berdiri sendiri: re-parent menu + grant grup
-- ============================================================================
-- LATAR
--   Portal IoT (/iot-management/dashboard-iot) tidak pernah benar-benar punya
--   alur sendiri. Pohon UtlMenu "MANAGEMEN_IOT" (Id 78) dan anaknya
--   DASHBOARD_IOT (79), DAFTAR_PERANGKAT (81), MONITORING_SENSOR_VENDOR (82),
--   PRAKIRAAN-CUACA (107), PETA-MONITORING (108) TIDAK punya satu baris pun di
--   UtlGroupMenu, sehingga gerbang menu backend (ReadMenuCodes di
--   IotMonitoringController.cs:26-44 dan IotDeviceController.cs:26-44)
--   menolak semua user non-SuperAdmin. Halaman perangkat yang ada justru
--   menempel di grup WAD (Id 120): 121 Status Perangkat IoT, 122 Portal OTA &
--   Perangkat (anak 133 Firmware & OTA, 134 Manajemen Perangkat), 137
--   Kalibrasi Logger.
--
--   View ringkas vw_Iot* sudah dibuat (sql/2026-12-15-iot-portal-views.sql).
--   File ini hanya menata ulang navigasinya.
--
-- ATURAN
--   1. Kode menu TIDAK diubah. Backend mengizinkan halaman berdasar kode
--      (WAD_ECS_PERANGKAT, WAD_ECS_DEVICE_MANAGEMENT, WAD_ECS_KALIBRASI,
--      DASHBOARD_IOT), jadi yang dipindah hanya ParentId dan urutan.
--      Halaman tetap di rute lamanya; pemindahan rute dikerjakan di frontend.
--   2. Tidak ada baris yang dihapus atau dinonaktifkan. Yang lama cukup pindah
--      induk; akses grup yang sudah ada tetap berlaku.
--   3. UtlMenu.Id dan UtlGroupMenu.Id tidak punya default maupun sequence
--      (dikonfirmasi 2026-12-15: column_default kosong, tidak ada sequence
--      *menu*), jadi Id ditulis eksplisit: menu baru 144, grant mulai 557.
--   4. Tidak ada constraint unik pada (GroupId, MenuId) — kedua tabel tanpa
--      primary key — maka semua INSERT dijaga NOT EXISTS agar bisa dijalankan
--      dua kali tanpa duplikasi.
--
-- GROUPYANG DIPAKAI (UtlGroup): 1 Administrator, 2 Super Admin,
--   7 Senior Ast. Manager WAD, 8 Admin WAD, 9 Assisten WAD, 10 IoT Engineer,
--   14 WAD - Akses Penuh.
--   Grup 7/8/9/14 hanya diberi induk 78 (view+read) supaya halaman perangkat
--   yang mereka punyai hari ini tidak hilang saat pindah induk; portal IoT
--   penuh (79, 81, 82, 144, 107, 108) untuk 1, 2, 10.

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

-- ----------------------------------------------------------------------------
-- 0. Keadaan awal (pembanding verifikasi + basis rollback).
-- ----------------------------------------------------------------------------
SELECT 'sebelum' AS fase, count(*)::int AS jumlah_menu,
       (SELECT count(*) FROM "UtlGroupMenu")::int AS jumlah_grant,
       (SELECT count(*) FROM "UtlMenu" WHERE "ParentId" = 78)::int AS anak_78
FROM "UtlMenu";

CREATE TEMP TABLE _menu_backup ON COMMIT DROP AS
SELECT * FROM "UtlMenu" WHERE "Id" IN (79,81,82,107,108,121,122,134,137);

-- ----------------------------------------------------------------------------
-- 1. Pindah induk: halaman perangkat keluar dari grup WAD ke Manajemen IoT.
--    133 dan 134 ikut karena tetap anak dari 122.
-- ----------------------------------------------------------------------------
UPDATE "UtlMenu" SET "ParentId" = 78, "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" IN (121, 122, 137) AND "ParentId" = 120;

-- ----------------------------------------------------------------------------
-- 2. Nama agar tidak dobel: "Manajemen Perangkat" saat ini dipakai dua menu
--    (81 dan 134) dan "Perangkat" dipakai tiga.
-- ----------------------------------------------------------------------------
UPDATE "UtlMenu" SET "Name" = 'Perangkat & Logger', "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 81 AND "Name" <> 'Perangkat & Logger';

UPDATE "UtlMenu" SET "Name" = 'Status Logger', "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 121 AND "Name" <> 'Status Logger';

UPDATE "UtlMenu" SET "Name" = 'Portal OTA', "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 122 AND "Name" <> 'Portal OTA';

UPDATE "UtlMenu" SET "Name" = 'Perangkat OTA', "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 134 AND "Name" <> 'Perangkat OTA';

-- ----------------------------------------------------------------------------
-- 3. Menu baru: Riwayat & Mutu Data (rutenya sudah ada di frontend,
--    AppRoutes.tsx:127 -> IoTMonitoringPage, kode RIWAYAT_DATA_SENSOR sudah
--    dipetakan MenuRouteResolver.tsx).
-- ----------------------------------------------------------------------------
INSERT INTO "UtlMenu"
  ("Id", "ParentId", "Code", "Name", "Route", "Icon", "MenuType", "SortOrder",
   "Active", "CreatedBy", "CreatedAt", "FullName", "Description", "Color")
SELECT 144, 78, 'RIWAYAT_DATA_SENSOR', 'Riwayat & Mutu Data',
       '/iot-management/riwayat-data-sensor', 'history', 'MENU', 40, TRUE,
       'Fikri', now(), 'Riwayat dan mutu data sensor',
       'Deret harian per logger dan parameter, lengkap dengan nilai yang ditahan penjaga rentang.',
       'indigo'
WHERE NOT EXISTS (SELECT 1 FROM "UtlMenu" WHERE "Id" = 144 OR "Code" = 'RIWAYAT_DATA_SENSOR');

-- ----------------------------------------------------------------------------
-- 4. Urutan anak Manajemen IoT: portal dulu, lalu perangkat, lalu kalibrasi.
-- ----------------------------------------------------------------------------
UPDATE "UtlMenu" m SET "SortOrder" = v.urut, "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
FROM (VALUES
  (79, 10), (81, 20), (82, 30), (144, 40),
  (121, 50), (122, 60), (137, 70), (108, 80), (107, 90)
) AS v("Id", urut)
WHERE m."Id" = v."Id" AND m."SortOrder" <> v.urut;

-- ----------------------------------------------------------------------------
-- 5. Grant grup. Induk 78 untuk semua grup yang punya halaman perangkat,
--    sisanya untuk Administrator / Super Admin / IoT Engineer.
-- ----------------------------------------------------------------------------
CREATE TEMP TABLE _grant_baru ON COMMIT DROP AS
SELECT pair."GroupId", m."Id" AS "MenuId", fl."CanView", fl."CanRead", fl."CanCreate",
       fl."CanUpdate", fl."CanDelete", fl."CanApprove", fl."CanExport"
FROM (VALUES
  -- induk: cukup dilihat, supaya anak yang sudah di-grant tetap muncul
  (1, 78), (2, 78), (7, 78), (8, 78), (9, 78), (10, 78), (14, 78),
  -- isi portal
  (1, 79), (2, 79), (10, 79),
  (1, 81), (2, 81), (10, 81),
  (1, 82), (2, 82), (10, 82),
  (1, 144), (2, 144), (10, 144),
  (1, 107), (2, 107), (10, 107),
  (1, 108), (2, 108), (10, 108),
  -- kalibrasi selama ini hanya Administrator; IoT Engineer ikut
  (2, 137), (10, 137)
) AS pair("GroupId", "MenuId")
JOIN "UtlGroup" g ON g."Id" = pair."GroupId"
JOIN "UtlMenu" m ON m."Id" = pair."MenuId"
CROSS JOIN LATERAL (SELECT
  TRUE AS "CanView", TRUE AS "CanRead",
  (pair."GroupId" IN (1, 2, 10) AND pair."MenuId" <> 78) AS "CanCreate",
  (pair."GroupId" IN (1, 2, 10) AND pair."MenuId" <> 78) AS "CanUpdate",
  (pair."GroupId" IN (1, 2))                             AS "CanDelete",
  (pair."GroupId" IN (1, 2))                             AS "CanApprove",
  (pair."GroupId" IN (1, 2, 10) AND pair."MenuId" <> 78) AS "CanExport") fl
WHERE NOT EXISTS (
  SELECT 1 FROM "UtlGroupMenu" x
  WHERE x."GroupId" = pair."GroupId" AND x."MenuId" = pair."MenuId");

INSERT INTO "UtlGroupMenu"
  ("Id", "GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate",
   "CanDelete", "CanApprove", "CanExport")
SELECT (SELECT max("Id") FROM "UtlGroupMenu")
       + (row_number() OVER (ORDER BY "GroupId", "MenuId"))::int,
       "GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate",
       "CanDelete", "CanApprove", "CanExport"
FROM _grant_baru ORDER BY "GroupId", "MenuId";

-- ----------------------------------------------------------------------------
-- 6. Verifikasi: pohon Manajemen IoT sesudah + grant per grup.
-- ----------------------------------------------------------------------------
SELECT 'sesudah_pohon' AS fase, m."Id", m."ParentId", m."Code", m."Name", m."Route",
       m."MenuType", m."SortOrder", m."Active",
       (SELECT count(*) FROM "UtlGroupMenu" x WHERE x."MenuId" = m."Id")::int AS jumlah_grup
FROM "UtlMenu" m
WHERE m."Id" = 78 OR m."ParentId" = 78 OR m."ParentId" IN (122)
ORDER BY m."SortOrder", m."Id";

SELECT 'sesudah_grant' AS fase, g."Code" AS grup, count(*) FILTER (WHERE m."ParentId" = 78 OR m."Id" = 78)::int AS menu_iot
FROM "UtlGroupMenu" gm
JOIN "UtlGroup" g ON g."Id" = gm."GroupId"
JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
GROUP BY g."Code" ORDER BY menu_iot DESC;

SELECT 'sisa_di_wad' AS fase, m."Id", m."Code", m."Name"
FROM "UtlMenu" m WHERE m."ParentId" = 120 AND m."Code" ~* 'PERANGKAT|OTA|KALIBRASI|DEVICE'
ORDER BY m."Id";

COMMIT;

-- Set zona ikut batal saat dry-run, pasang lagi supaya laporan terbaca WIB.
SET TIME ZONE 'Asia/Jakarta';

SELECT 'pohon_akhir' AS cek, m."Id", m."Name", m."Route", m."SortOrder",
       (SELECT string_agg(g."Code", ',' ORDER BY g."Code")
          FROM "UtlGroupMenu" gm JOIN "UtlGroup" g ON g."Id" = gm."GroupId"
         WHERE gm."MenuId" = m."Id") AS grup
FROM "UtlMenu" m WHERE m."Id" = 78 OR m."ParentId" = 78 ORDER BY m."SortOrder";

-- ============================================================================
-- CATATAN VERIFIKASI
-- ============================================================================
-- KERING JALAN 2026-12-15 14:33 WIB (COMMIT; diganti ROLLBACK;), EXIT=0.
-- Sesudah rollback, laporan pohon_akhir masih menampilkan nama dan SortOrder
-- lama (81 = "Manajemen Perangkat", grup kosong untuk 79/81/82/144) sehingga
-- perubahan terbukti tidak tertinggal.
--
-- ASLI DIJALANKAN 2026-12-15 14:35 WIB, BEGIN ... COMMIT, ON_ERROR_STOP=1,
-- EXIT=0. Hasil per langkah: UPDATE 3 (pindah induk 121/122/137), 4x UPDATE 1
-- (nama), INSERT 0 1 (menu 144), UPDATE 8 (SortOrder), INSERT 0 27 (grant).
-- Total sesudah: UtlMenu 130 -> 131, UtlGroupMenu 230 -> 257, anak 78 = 11,
-- Id grant baru mulai tepat 557, dan menu induk WAD (120) yang berkode
-- PERANGKAT/OTA/KALIBRASI tersisa 0.
--
-- Pohon akhir di bawah 78 "Manajemen IoT" (urutan, grup):
--   79 Dashboard IoT 10 | 81 Perangkat & Logger 20 | 82 Monitoring Sensor 30 |
--   144 Riwayat & Mutu Data 40 | 121 Status Logger 50 | 122 Portal OTA 60 |
--   137 Kalibrasi Logger 70 | 108 Peta Monitoring 80 | 107 Prakiraan Cuaca 90.
--   79/81/82/144/107/108 -> ADMIN, IOT_ENGINEER, SuperAdmin.
--   137 -> sama ditambah akses baca; 121 -> 6 grup (termasuk MANAGER_WAD,
--   ADMIN_WAD, STAFF_WAD, WAD_AKSES_PENUH); 122 -> 4 grup; 78 -> 7 grup.
--   122 tetap induk 133 Firmware & OTA dan 134 Perangkat OTA (ikut pindah).
-- Tidak ada baris dinonaktifkan atau dihapus; 80 Vendor Logger dan 83 Logger
-- Lokal tetap Active=false dan tanpa grant (anak-anaknya 84-88 juga false),
-- jadi tidak muncul di navigasi.
--
-- Batas yang masih berlaku: kode menu tidak diubah, rute masih lama. Halaman
-- 121/122/137 tetap berada di /ecs/* sampai fase frontend memindahkannya, dan
-- TopNavbar.tsx masih menyembunyikan kode IoT sehingga menu ini belum terlihat
-- di produksi meskipun grant-nya sudah ada.

-- ============================================================================
-- ROLLBACK — kembalikan ke keadaan 2026-12-15 sebelum skrip ini.
-- ============================================================================
-- BEGIN;
-- -- grant yang ditambahkan skrip ini (Id 557.. ): hapus hanya pasangan yang dikenal
-- DELETE FROM "UtlGroupMenu"
-- WHERE ("GroupId", "MenuId") IN (
--   (1,78),(2,78),(7,78),(8,78),(9,78),(10,78),(14,78),
--   (1,79),(2,79),(10,79),(1,81),(2,81),(10,81),(1,82),(2,82),(10,82),
--   (1,144),(2,144),(10,144),(1,107),(2,107),(10,107),(1,108),(2,108),(10,108),
--   (2,137),(10,137));
-- DELETE FROM "UtlMenu" WHERE "Id" = 144 AND "Code" = 'RIWAYAT_DATA_SENSOR';
-- UPDATE "UtlMenu" SET "ParentId" = 120 WHERE "Id" IN (121,122,137);
-- UPDATE "UtlMenu" SET "Name" = 'Manajemen Perangkat'  WHERE "Id" = 81;
-- UPDATE "UtlMenu" SET "Name" = 'Status Perangkat IoT' WHERE "Id" = 121;
-- UPDATE "UtlMenu" SET "Name" = 'Portal OTA & Perangkat' WHERE "Id" = 122;
-- UPDATE "UtlMenu" SET "Name" = 'Manajemen Perangkat'  WHERE "Id" = 134;
-- UPDATE "UtlMenu" SET "SortOrder" = 1  WHERE "Id" = 79;
-- UPDATE "UtlMenu" SET "SortOrder" = 91 WHERE "Id" = 81;
-- UPDATE "UtlMenu" SET "SortOrder" = 92 WHERE "Id" = 82;
-- UPDATE "UtlMenu" SET "SortOrder" = 93 WHERE "Id" = 107;
-- UPDATE "UtlMenu" SET "SortOrder" = 94 WHERE "Id" = 108;
-- UPDATE "UtlMenu" SET "SortOrder" = 9  WHERE "Id" = 121;
-- UPDATE "UtlMenu" SET "SortOrder" = 10 WHERE "Id" = 122;
-- UPDATE "UtlMenu" SET "SortOrder" = 12 WHERE "Id" = 137;
-- COMMIT;
