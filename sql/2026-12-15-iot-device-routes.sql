/* =========================================================
   2026-12-15-iot-device-routes.sql
   Pemindahan jalur menu perangkat IoT ke /iot-management/...
   Target: PostgreSQL helpdeskasd (192.168.9.7)
   Sifat: UPDATE 2 baris "UtlMenu"."Route" (DML, bukan DDL)
=========================================================

LATAR
  Portal IoT sudah berdiri sendiri: pohon "MANAGEMEN_IOT" (Id 78) punya grant
  grup sendiri dan navbar/breadcrumb sudah memisahkannya dari WAD. Dua anak
  masih memakai jalur WAD sehingga tautan portal IoT menampilkan URL "/ecs/...":
    - Id 121  WAD_ECS_PERANGKAT   Status Logger      /ecs/device-status
    - Id 137  WAD_ECS_KALIBRASI   Kalibrasi Logger   /ecs/kalibrasi

BUKTI (dibaca 2026-12-15 jam 14:5x WIB, SELECT langsung ke helpdeskasd)
  Pohon aktif di bawah 78: 79, 81, 82, 144, 121, 122, 137, 108, 107.
  121 dan 137 adalah satu-satunya anak aktif MANAGEMEN_IOT yang masih ber-route
  "/ecs/..." . Id 133/134 (anak 122) juga "/ecs/ota*" tetapi TIDAK diubah di sini
  karena frontend belum memetakan kodenya ke halaman (lihat BATAS).

ATURAN frontend yang membuat perubahan ini aman
  src/routes/MenuRouteResolver.tsx mengenali halaman dari KODE menu, bukan dari
  route ("Halaman dikenali dari KODE menu"). WAD_ECS_PERANGKAT dan
  WAD_ECS_KALIBRASI keduanya terdaftar di ECS_MENUS (src/features/ecs/ecsConfig.tsx)
  dan dipetakan lewat `...Object.fromEntries(ECS_MENUS.map(...))`, jadi path baru
  apa pun yang tidak dipakai AppRoutes akan tetap dilayani oleh resolver.
  Route lama "/ecs/device-status" dan "/ecs/kalibrasi" TETAP terdaftar dari
  ECS_MENUS, sehingga bookmark dan tautan internal WAD tidak memutus.

BATAS
  - Hanya kolom "Route" yang diubah. Code, Name, ParentId, MenuType, SortOrder,
    Active, dan seluruh baris "UtlGroupMenu" dibiarkan apa adanya.
  - Id 122 "Portal OTA" (route kosong) serta anak-anaknya 133/134 tidak disentuh:
    WAD_ECS_OTA_FIRMWARE / WAD_ECS_OTA_DEVICES tidak ada di PAGE_BY_MENU_CODE,
    jadi memindahkannya tanpa menambah registrasi frontend akan menjatuhkan
    halaman ke "Navigate to '/'". Butuh commit frontend lebih dulu.
  - Tidak ada perubahan pada tabel transaksi, sensor, atau histori.

========================================================= */

BEGIN;

SET TIME ZONE 'Asia/Jakarta';

/* ---------- SEBELUM ---------- */
SELECT "Id", "Code", "Name", "ParentId", "Route"
FROM "UtlMenu"
WHERE "Id" IN (121, 137)
ORDER BY "Id";

/* ---------- PERUBAHAN ----------
   Predikat menyertakan route lama, jadi skrip ini idempoten:
   dijalankan ulang setelah COMMIT tidak mengubah apa pun (0 row). */

UPDATE "UtlMenu"
SET "Route" = '/iot-management/status-logger',
    "UpdatedBy" = 'migration-2026-12-15',
    "UpdatedAt" = now()
WHERE "Id" = 121
  AND "Code" = 'WAD_ECS_PERANGKAT'
  AND "Route" = '/ecs/device-status';

UPDATE "UtlMenu"
SET "Route" = '/iot-management/kalibrasi',
    "UpdatedBy" = 'migration-2026-12-15',
    "UpdatedAt" = now()
WHERE "Id" = 137
  AND "Code" = 'WAD_ECS_KALIBRASI'
  AND "Route" = '/ecs/kalibrasi';

/* ---------- SESUDAH ---------- */
SELECT "Id", "Code", "Name", "ParentId", "Route", "UpdatedBy", "UpdatedAt"
FROM "UtlMenu"
WHERE "Id" IN (121, 137)
ORDER BY "Id";

/* Semua anak aktif MANAGEMEN_IOT harus sudah non-/ecs atau kosong. */
SELECT count(*) AS "anak_manajemen_iot_masih_ecs"
FROM "UtlMenu"
WHERE "ParentId" = 78
  AND "Active"
  AND "Route" LIKE '/ecs%';

COMMIT;

/* =========================================================
   ROLLBACK (jalankan bila perlu kembali ke jalur WAD)

BEGIN;
UPDATE "UtlMenu" SET "Route" = '/ecs/device-status',
       "UpdatedBy" = 'rollback-2026-12-15', "UpdatedAt" = now()
WHERE "Id" = 121 AND "Route" = '/iot-management/status-logger';
UPDATE "UtlMenu" SET "Route" = '/ecs/kalibrasi',
       "UpdatedBy" = 'rollback-2026-12-15', "UpdatedAt" = now()
WHERE "Id" = 137 AND "Route" = '/iot-management/kalibrasi';
COMMIT;
========================================================= */

/* =========================================================
   CATATAN VERIFIKASI  (2026-12-15)

   Backup     : \copy (SELECT * FROM "UtlMenu" WHERE "Id" IN (121,137))
                -> .tmp-uji/backup-utlmenu-121-137.csv, "COPY 2" (3 baris file).
   Dry-run    : sed 's/^COMMIT;$/ROLLBACK;/' lalu psql -v ON_ERROR_STOP=1
                -> EXIT 0, "UPDATE 1" dua kali, diakhiri "ROLLBACK".
   Run nyata  : psql -v ON_ERROR_STOP=1 -> EXIT 0, "UPDATE 1" dua kali, "COMMIT"
                jam 15:05:35 WIB (now() dalam transaksi ber-timezone Asia/Jakarta).
   Setelah    : 121 -> /iot-management/status-logger
                137 -> /iot-management/kalibrasi
                SELECT count(*) anak aktif 78 yang masih ber-route '/ecs%' = 0.
                Sembilan anak aktif 78 kini non-/ecs, kecuali 122 yang memang
                kosong karena berperan sebagai induk (Firmware & OTA, Perangkat OTA).
   Frontend   : tidak ada perubahan kode yang diperlukan. AppRoutes tidak memiliki
                Route eksplisit untuk kedua jalur baru (grep = 0, dan tidak ada
                wildcard 'iot-management/*'), sehingga keduanya jatuh ke
                MenuRouteResolver yang memetakan WAD_ECS_PERANGKAT dan
                WAD_ECS_KALIBRASI lewat penggabungan ECS_MENUS.
                Jalur lama /ecs/device-status dan /ecs/kalibrasi tetap terdaftar
                dari ECS_MENUS, jadi bookmark WAD tidak putus.

   BATAS yang tersisa
                Id 122 (induk), 133 /ecs/ota dan 134 /ecs/ota/perangkat belum
                dipindah: kodenya tidak ada di PAGE_BY_MENU_CODE, jadi route baru
                akan jatuh ke <Navigate to="/" /> sampai frontend mendaftarkannya.
                Efek tampilan di situs produksi belum diverifikasi lewat login
                (verifikasi hanya sampai tingkat data + pembacaan kode).
========================================================= */
