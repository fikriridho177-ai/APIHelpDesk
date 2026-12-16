-- ============================================================================
-- 2026-12-16 — Nama pintu menu Portal IoT disamakan dengan kartu portal
-- ============================================================================
-- LATAR
--   Portal IoT (/iot-management) punya tiga sumber label yang berjalan sendiri-
--   sendiri: nama di UtlMenu (dipakai navbar), daftar kartu di frontend
--   (IoTPortalChrome.tsx), dan judul halaman. Karena itu satu hal yang sama
--   muncul dengan tiga nama: menu 81 "Perangkat & Logger" tapi kartunya
--   "Manajemen Perangkat"; menu 82 "Monitoring Sensor" dan menu 144
--   "Riwayat & Mutu Data" padahal keduanya sudah digabung menjadi satu halaman
--   "Data & Grafik" di /iot-management/data-grafik.
--
--   Sisi frontend sudah diselesaikan lebih dulu (commit MyHelpDesk tanggal
--   2026-12-16): kartu, judul halaman, dan remah laman kini memakai satu daftar
--   IOT_PORTAL_LINKS. File ini hanya menyamakan isi basis data supaya navbar
--   tidak lagi menampilkan nama lama.
--
-- ATURAN
--   1. Kode menu TIDAK diubah. Backend mengizinkan halaman berdasar kode
--      (DASHBOARD_IOT, DAFTAR_PERANGKAT, MONITORING_SENSOR_VENDOR), jadi yang
--      diganti hanya Name, satu Route, dan satu flag Active.
--   2. Tidak ada baris yang dihapus. Menu 144 hanya dinonaktifkan; grant
--      UtlGroupMenu-nya dibiarkan utuh supaya bisa dihidupkan lagi tanpa
--      menata hak akses dari awal (lihat file rollback).
--   3. Menonaktifkan menu benar-benar menutup halaman: PermissionService
--      .GetPermissionsAsync meminta menu.Active, dan navigation menu juga
--      memfilter Active. Karena itu yang dinonaktifkan HANYA 144. Menu 121
--      (Status Logger) dan 137 (Kalibrasi Logger) tetap Active karena
--      halaman WadDeviceMonitoringPage dan WadCalibrationPage berpintu ke
--      kode keduanya; keduanya cukup disembunyikan dari navbar di frontend.
--   4. Route lama /iot-management/monitoring-sensor dan
--      /iot-management/riwayat-data-sensor tetap hidup sebagai redirect ke
--      data-grafik, jadi bookmark dan tautan lama tidak patah.
--   5. Baris 142 LYN_IOT (grup "IoT" di bawah Layanan) dan 122 Portal OTA
--      tidak disentuh. 142 dipakai kartu katalog divisi di portal utama
--      (KatalogWidget.tsx); 122 Route-nya kosong sehingga pintunya memang
--      kartu "Firmware & OTA", bukan dropdown.
--
-- PRASYARAT
--   Direktori backup ada: E:/git-pkb/APIHelpDesk/.tmp-uji/backups
--   Jalankan dengan ON_ERROR_STOP:
--     psql -v ON_ERROR_STOP=1 -f sql/2026-12-16-iot-menu-consistency.sql
--   Untuk kering jalan: ganti COMMIT; menjadi ROLLBACK; (baris 110).

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

-- ----------------------------------------------------------------------------
-- 0. Cadangan: CSV di luar repo + tabel sementara sebagai acuan rollback.
-- ----------------------------------------------------------------------------
\copy (SELECT "Id", "ParentId", "Code", "Name", "Route", "MenuType", "SortOrder", "Active" FROM "UtlMenu" WHERE "Id" IN (78, 81, 82, 144) ORDER BY "Id") TO 'E:/git-pkb/APIHelpDesk/.tmp-uji/backups/iot-menu-before-2026-12-16.csv' WITH (FORMAT csv, HEADER)

CREATE TEMP TABLE _menu_backup ON COMMIT DROP AS
SELECT * FROM "UtlMenu" WHERE "Id" IN (78, 81, 82, 144);

SELECT 'sebelum' AS fase, m."Id", m."Code", m."Name", m."Route", m."Active"
FROM "UtlMenu" m WHERE m."Id" IN (78, 81, 82, 144) ORDER BY m."Id";

-- ----------------------------------------------------------------------------
-- 1. Induk pohon 78: "Manajemen IoT" -> "Portal IoT".
--    Samakan dengan eyebrow hero, aria-label strip kartu, dan remah laman.
-- ----------------------------------------------------------------------------
UPDATE "UtlMenu"
SET "Name" = 'Portal IoT', "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 78 AND "Code" = 'MANAGEMEN_IOT' AND "Name" <> 'Portal IoT';

-- ----------------------------------------------------------------------------
-- 2. Menu 81: "Perangkat & Logger" -> "Manajemen Perangkat".
--    Rutenya sudah /iot-management/daftar-perangkat, tidak diubah.
-- ----------------------------------------------------------------------------
UPDATE "UtlMenu"
SET "Name" = 'Manajemen Perangkat', "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 81 AND "Code" = 'DAFTAR_PERANGKAT' AND "Name" <> 'Manajemen Perangkat';

-- ----------------------------------------------------------------------------
-- 3. Menu 82 menjadi satu-satunya pintu gabungan "Data & Grafik":
--    nama mengikuti kartu, Route mengikuti alamat kanonik halaman.
-- ----------------------------------------------------------------------------
UPDATE "UtlMenu"
SET "Name" = 'Data & Grafik',
    "Route" = '/iot-management/data-grafik',
    "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 82 AND "Code" = 'MONITORING_SENSOR_VENDOR'
  AND ("Name" <> 'Data & Grafik' OR "Route" <> '/iot-management/data-grafik');

-- ----------------------------------------------------------------------------
-- 4. Menu 144 "Riwayat & Mutu Data" berhenti sebagai pintu sendiri.
--    Isinya sudah diserap 82; kodenya tidak dipakai halaman mana pun sebagai
--    gerbang baca, jadi dinonaktifkan aman. Rutenya ikut dipindah ke alamat
--    gabungan supaya tidak ada baris yang masih menunjuk halaman mati — kalau
--    nanti diaktifkan lagi, ia mendarat di "Data & Grafik", bukan 404 frontend.
-- ----------------------------------------------------------------------------
UPDATE "UtlMenu"
SET "Active" = FALSE,
    "Route" = '/iot-management/data-grafik',
    "UpdatedBy" = 'Fikri', "UpdatedAt" = now()
WHERE "Id" = 144 AND "Code" = 'RIWAYAT_DATA_SENSOR';

-- ----------------------------------------------------------------------------
-- 5. Verifikasi dalam transaksi: pohon anak 78 sesudah perubahan.
-- ----------------------------------------------------------------------------
SELECT 'sesudah' AS fase, m."Id", m."ParentId", m."Code", m."Name", m."Route",
       m."MenuType", m."SortOrder", m."Active"
FROM "UtlMenu" m
WHERE m."Id" = 78 OR m."ParentId" = 78 OR m."ParentId" = 122
ORDER BY m."ParentId" NULLS FIRST, m."SortOrder", m."Id";

-- Yang masih mengarah ke alamat lama harus nol.
SELECT 'sisaAlamatLama' AS fase, count(*)::int AS jumlah
FROM "UtlMenu"
WHERE "Route" IN ('/iot-management/monitoring-sensor', '/iot-management/riwayat-data-sensor');

COMMIT;

-- ----------------------------------------------------------------------------
-- 6. Laporan akhir di luar transaksi.
-- ----------------------------------------------------------------------------
SET TIME ZONE 'Asia/Jakarta';

SELECT 'pohon_akhir' AS cek, m."Id", m."Name", m."Route", m."SortOrder", m."Active",
       (SELECT string_agg(g."Code", ',' ORDER BY g."Code")
          FROM "UtlGroupMenu" gm JOIN "UtlGroup" g ON g."Id" = gm."GroupId"
         WHERE gm."MenuId" = m."Id") AS grup
FROM "UtlMenu" m WHERE m."Id" = 78 OR m."ParentId" = 78 ORDER BY m."SortOrder";

-- ============================================================================
-- CATATAN VERIFIKASI
-- ============================================================================
-- KERING JALAN: SUDAH 2026-12-16 (COMMIT -> ROLLBACK, ON_ERROR_STOP=1).
--   Hasil nyata di dalam transaksi: 4 UPDATE (78, 81, 82, 144), sisaAlamatLama
--   = 0, pohon "sesudah" menunjukkan Portal IoT / Manajemen Perangkat /
--   Data & Grafik (/iot-management/data-grafik) dan 144 Active = f.
--   Setelah ROLLBACK, laporan "pohon_akhir" masih menampilkan nama lama
--   (Manajemen IoT, Perangkat & Logger, Monitoring Sensor, 144 aktif) —
--   bukti tidak ada satu baris pun yang tersimpan.
--
-- ASLI DIJALANKAN: SUDAH 2026-12-16 16:13:08 WIB (kolom UpdatedAt), ON_ERROR_STOP=1, COMMIT.
--   4 UPDATE (78, 81, 82, 144) dan sisaAlamatLama = 0. Keadaan pasca-COMMIT yang
--   dibaca dari query terpisah:
--     78  MANAGEMEN_IOT            "Portal IoT"            /iot-management               Active t
--     81  DAFTAR_PERANGKAT         "Manajemen Perangkat"   /iot-management/daftar-perangkat t
--     82  MONITORING_SENSOR_VENDOR "Data & Grafik"         /iot-management/data-grafik   t
--     144 RIWAYAT_DATA_SENSOR      "Riwayat & Mutu Data"   /iot-management/data-grafik   f
--   Kode menu sengaja tidak diubah: backend dan frontend mengunci gerbang baca
--   pada "Code", bukan "Name" maupun "Route".
--   Backup sebelum: .tmp-uji/backups/iot-menu-before-2026-12-16.csv
--   Rollback: sql/2026-12-16-iot-menu-consistency-rollback.sql
-- ============================================================================
