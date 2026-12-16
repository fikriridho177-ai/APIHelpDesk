-- ============================================================================
-- 2026-12-16 — Grup WAD diberi pintu baca ke Portal IoT
-- ============================================================================
-- LATAR
--   Pada 2026-12-16 pintu telemetri dikeluarkan dari Portal WAD (hanya sisi
--   frontend): kartu "Pengamatan Tata Air" di /ecs, tab "Ringkasan",
--   "Data Historis" dan "Kalender" di WadMonitorSubNav, serta baris Kalender di
--   navbar. Alasannya, halaman-halaman itu membaca data logger yang sama dengan
--   Portal IoT, sehingga satu angka punya dua pintu dengan aturan kalibrasi yang
--   berbeda.
--
--   Sebelum pintu itu ditutup, grup WAD masih bisa membuka data sensor lewat
--   /ecs/monitoring. Setelah pintu hilang, satu-satunya jalan resmi adalah
--   Portal IoT — tetapi grup 7/8/9/14 belum punya baris grant untuk menu 79,
--   81, dan 82. Tanpa skrip ini, pengguna WAD kehilangan seluruh tampilan sensor,
--   bukan hanya pintunya.
--
--   Hasil audit grant sebelum skrip (production helpdeskasd, 2026-12-16):
--     grup 7  punya MANAGEMEN_IOT(78) + WAD_ECS_KALENDER_CH(75) + WAD_ECS_PERANGKAT(121)
--     grup 8  sama seperti 7
--     grup 9  sama seperti 7
--     grup 14 sama seperti 7
--     grup 10 (IoT Engineer) sudah punya 78/79/81/82 dengan pola CanExport=true
--   Jadi yang kurang hanya 79 DASHBOARD_IOT, 81 DAFTAR_PERANGKAT,
--   82 MONITORING_SENSOR_VENDOR.
--
-- ATURAN
--   1. HANYA menambah baris UtlGroupMenu. Tidak ada UtlMenu yang dibuat,
--      diubah, atau dinonaktifkan; tidak ada grant lama yang disentuh.
--   2. Hak yang diberikan BACA SAJA: CanView + CanRead true, keenam flag lainnya
--      false. Grup WAD tidak diberi Create/Update/Delete/Approve/Export pada
--      halaman IoT, karena operasi perangkat (kalibrasi, OTA, payload) tetap
--      milik grup 1 dan 10.
--   3. Id dibuat eksplisit dari max("Id") + baris, karena kolom Id integer
--      WITHOUT default/sequence. row_number() dijalan-kan atas kombinasi
--      grup x menu yang benar-benar belum ada, jadi skrip ini idempoten:
--      dijalankan dua kali tidak melahirkan baris ganda.
--   4. Menu 75 (Kalender Pengamatan) tidak diberi grant baru — keempat grup
--      sudah memilikinya, jadi kalender tetap terbuka dari "Data & Grafik".
--   5. Menu 137 (Kalibrasi Logger) dan 122/133/134 (Portal OTA) sengaja TIDAK
--      diberi hak. Kalibrasi mengubah angka historis dan OTA mengirim firmware;
--      keduanya urusan tim IoT.
--   6. Setelah COMMIT, pengguna grup WAD harus logout-login lagi. Permission
--      service membaca grant saat sesi dibuat, jadi navbar tidak berubah sebelum
--      sesi baru.
--
-- PRASYARAT
--   Direktori backup ada: E:/git-pkb/APIHelpDesk/.tmp-uji/backups
--   Jalankan dengan ON_ERROR_STOP, dan keringkan dulu (COMMIT -> ROLLBACK):
--     psql -v ON_ERROR_STOP=1 -f sql/2026-12-16-wad-groups-iot-portal.sql
--   Rollback: sql/2026-12-16-wad-groups-iot-portal-rollback.sql
-- ============================================================================

BEGIN;
SET TIME ZONE 'Asia/Jakarta';

\copy (SELECT * FROM "UtlGroupMenu" WHERE "GroupId" IN (7,8,9,14) ORDER BY "Id") TO 'E:/git-pkb/APIHelpDesk/.tmp-uji/backups/utlgroupmenu-wad-before-2026-12-16.csv' WITH CSV HEADER;

-- Pasang 3 menu pintu Portal IoT ke 4 grup WAD, tanpa baris yang sudah ada.
WITH butuh(grupi, menui) AS (
    VALUES (7,79), (7,81), (7,82),
           (8,79), (8,81), (8,82),
           (9,79), (9,81), (9,82),
           (14,79), (14,81), (14,82)
),
belum AS (
    SELECT b.grupi, b.menui
    FROM butuh b
    WHERE NOT EXISTS (
        SELECT 1 FROM "UtlGroupMenu" g
        WHERE g."GroupId" = b.grupi AND g."MenuId" = b.menui
    )
),
diberi AS (
    SELECT (SELECT max("Id") FROM "UtlGroupMenu")
             + row_number() OVER (ORDER BY belum.grupi, belum.menui) AS idbaru,
           belum.grupi, belum.menui
    FROM belum
)
INSERT INTO "UtlGroupMenu" (
    "Id", "GroupId", "MenuId",
    "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport"
)
SELECT idbaru, grupi, menui,
       TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE
FROM diberi
ORDER BY idbaru;

-- ---------------------------------------------------------------
-- VERIFIKASI (baca hasil sebelum COMMIT)
-- ---------------------------------------------------------------

-- 1. Matriks grant grup WAD di subtree Portal IoT. Harapannya: 78/79/81/82
--    lengkap untuk 7/8/9/14, dan tidak ada flag tulis yang ikut TRUE.
SELECT g."Id" AS grup, g."Name" AS nama_grup, m."Id" AS menu, m."Code",
       gm."CanView", gm."CanRead",
       (gm."CanCreate" OR gm."CanUpdate" OR gm."CanDelete" OR gm."CanApprove" OR gm."CanExport") AS ada_hak_tulis
FROM "UtlGroupMenu" gm
JOIN "UtlGroup" g ON g."Id" = gm."GroupId"
JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE gm."GroupId" IN (7,8,9,14)
  AND gm."MenuId" IN (75,78,79,81,82,121)
ORDER BY g."Id", m."Id";

-- 2. Tidak boleh ada baris ganda (satu grup satu menu).
SELECT "GroupId", "MenuId", count(*) AS jumlah_baris
FROM "UtlGroupMenu"
WHERE "MenuId" IN (79,81,82)
GROUP BY "GroupId", "MenuId"
HAVING count(*) > 1;

-- 3. Jumlah baris UtlGroupMenu sesudah (sebelumnya 257 setelah skrip 2026-12-15).
SELECT count(*) AS total_grant FROM "UtlGroupMenu";

-- 4. Flag tulis pada grant lama grup WAD tidak berubah. Baseline produksi
--    (diukur 2026-12-16 saat kering jalan) = 4 baris: grup 7 dan 14 pada menu
--    121, grup 14 pada 75, satu lainnya lama. Harapkan TETAP 4 — kalau angkanya
--    berubah, skrip ini menyentuh baris yang seharusnya tidak disentuh.
SELECT count(*) AS grant_lama_berubah_hak_tulis
FROM "UtlGroupMenu" gm
WHERE gm."GroupId" IN (7,8,9,14)
  AND gm."MenuId" IN (75,78,121)
  AND (gm."CanCreate" OR gm."CanUpdate" OR gm."CanDelete" OR gm."CanApprove");

COMMIT;

-- ============================================================================
-- CATATAN VERIFIKASI
--   KERING JALAN : SUDAH 2026-12-16 (COMMIT diganti ROLLBACK, ON_ERROR_STOP=1);
--                  0 baris tertinggal setelah rollback (produksi kembali 257).
--   ASLI DIJALANKAN: SUDAH 2026-12-16, ON_ERROR_STOP=1, sampai COMMIT.
--                  12 baris masuk dengan Id 584-595; total "UtlGroupMenu"
--                  257 -> 269. Verifikasi pasca-COMMIT (query terpisah, di luar
--                  transaksi): 12 baris tepat dengan CanView+CanRead TRUE dan
--                  kelima flag lain FALSE, 0 baris ganda, hak tulis grant lama
--                  tetap 4. Peta baca per grup atas subtree 78 yang Active:
--                    7  MANAGER_WAD     78,79,81,82,121,122
--                    8  ADMIN_WAD       78,79,81,82,121
--                    9  STAFF_WAD       78,79,81,82,121
--                    14 WAD_AKSES_PENUH 78,79,81,82,121,122
--                  Backup sebelum: .tmp-uji/backups/utlgroupmenu-wad-before-2026-12-16.csv (73 baris).
--                  BELUM diverifikasi: konfirmasi visual satu akun grup 7/14
--                  bahwa "Manajemen IoT" muncul di navbar — permission service
--                  membaca grant saat sesi dibuat, jadi wajib logout-login.
-- ============================================================================
