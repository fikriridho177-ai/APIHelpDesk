-- 2026-12-23 — Hak akses tim WAD untuk Master Data dan Laporan
--
-- Masalah yang ditutup:
--   Menu WAD_ECS_MASTER (139), WAD_ECS_MASTER_BANGUNAN (140),
--   WAD_ECS_MASTER_PATOK (141), dan WAD_ECS_LAPORAN (143) belum memiliki
--   satu pun baris UtlGroupMenu. Hanya grup SuperAdmin (bypass IsSuperAdmin)
--   yang bisa membuka halaman itu, padahal langkah pertama panduan 4 langkah
--   di dashboard WAD menyuruh pengguna mengisi Data Master lebih dulu.
--   Menu WAD_ECS_KALIBRASI (137) juga belum dibaca grup WAD, sehingga tab
--   "Kalibrasi" pada halaman Master Data selalu tersembunyi bagi mereka.
--
-- Kebijakan flag (mengikuti pola baris yang sudah ada per grup):
--   7  MANAGER_WAD      penuh (kelola master, sahkan dan ekspor laporan)
--   14 WAD_AKSES_PENUH   penuh (sama seperti manajer)
--   8  ADMIN_WAD         buat dan ubah master tanpa hapus, ekspor laporan
--   9  STAFF_WAD         hanya baca master dan laporan (pencatat lapangan)
--   137 KALIBRASI dibuat baca saja untuk semua grup WAD: perawatan kalibrasi
--   tetap milik grup 1 ADMIN dan 10 IOT_ENGINEER.
--
-- Catatan: PermissionService.GetPermissionsAsync membaca hak saat sesi dibuat,
-- jadi grant baru hanya tampak setelah pengguna logout lalu login kembali.

BEGIN;

\echo '=== Kondisi sebelum perubahan ==='
SELECT count(*) AS total_grant FROM "UtlGroupMenu";

\copy (SELECT * FROM "UtlGroupMenu" ORDER BY "Id") TO '.tmp-uji/backups/UtlGroupMenu-before-2026-12-23-wad-team-access.csv' CSV HEADER

-- Kolom "Id" adalah GENERATED ALWAYS AS IDENTITY, tetapi migrations sebelumnya
-- menyisipkan baris dengan Id tertulis (mis. Id 584-595 pada 2026-12-16) sehingga
-- sequence berhenti di 602 sementara max("Id") sudah 622. Tanpa perbaikan ini
-- INSERT pertama menabrak UtlGroupMenu_pkey.
\echo '=== Sequence sebelum disetel ==='
SELECT (SELECT max("Id") FROM "UtlGroupMenu") AS max_id,
       (SELECT last_value FROM "UtlGroupMenu_Id_seq") AS seq_last;

SELECT setval('"UtlGroupMenu_Id_seq"', (SELECT max("Id") FROM "UtlGroupMenu"));

\echo '=== Sequence sesudah disetel ==='
SELECT (SELECT last_value FROM "UtlGroupMenu_Id_seq") AS seq_last;

-- Grup 7 dan 14 mendapat kendali penuh atas master dan laporan.
INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT g."GroupId", m."MenuId", true, true, true, true, true, true, true
FROM (VALUES (7), (14)) AS g("GroupId")
CROSS JOIN (VALUES (139), (140), (141)) AS m("MenuId")
WHERE NOT EXISTS (
    SELECT 1 FROM "UtlGroupMenu" x
    WHERE x."GroupId" = g."GroupId" AND x."MenuId" = m."MenuId"
);

INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT g."GroupId", 143, true, true, true, true, false, true, true
FROM (VALUES (7), (14)) AS g("GroupId")
WHERE NOT EXISTS (
    SELECT 1 FROM "UtlGroupMenu" x
    WHERE x."GroupId" = g."GroupId" AND x."MenuId" = 143
);

-- Grup 8 (Admin WAD): mengelola isi master, tidak menghapus, mengekspor laporan.
INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT g."GroupId", m."MenuId", true, true, true, true, false, false, true
FROM (VALUES (8)) AS g("GroupId")
CROSS JOIN (VALUES (139), (140), (141)) AS m("MenuId")
WHERE NOT EXISTS (
    SELECT 1 FROM "UtlGroupMenu" x
    WHERE x."GroupId" = g."GroupId" AND x."MenuId" = m."MenuId"
);

INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT 8, 143, true, true, false, false, false, false, true
WHERE NOT EXISTS (
    SELECT 1 FROM "UtlGroupMenu" x WHERE x."GroupId" = 8 AND x."MenuId" = 143
);

-- Grup 9 (Assisten WAD): hanya melihat master dan pratinjau laporan.
INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT g."GroupId", m."MenuId", true, true, false, false, false, false, false
FROM (VALUES (9)) AS g("GroupId")
CROSS JOIN (VALUES (139), (140), (141), (143)) AS m("MenuId")
WHERE NOT EXISTS (
    SELECT 1 FROM "UtlGroupMenu" x
    WHERE x."GroupId" = g."GroupId" AND x."MenuId" = m."MenuId"
);

-- Tab Kalibrasi pada halaman Master Data: baca saja untuk grup WAD.
-- Grup 7 dan 14 boleh mengekspor lembar kalibrasi.
INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT g."GroupId", 137, true, true, false, false, false, false, g."CanExport"
FROM (VALUES (7, true), (14, true), (8, false), (9, false)) AS g("GroupId", "CanExport")
WHERE NOT EXISTS (
    SELECT 1 FROM "UtlGroupMenu" x WHERE x."GroupId" = g."GroupId" AND x."MenuId" = 137
);

\echo '=== Matriks grant yang baru ==='
SELECT g."Code", m."Code" AS menu, gm."CanView", gm."CanRead", gm."CanCreate",
       gm."CanUpdate", gm."CanDelete", gm."CanApprove", gm."CanExport"
FROM "UtlGroupMenu" gm
JOIN "UtlGroup" g ON g."Id" = gm."GroupId"
JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE gm."MenuId" IN (137, 139, 140, 141, 143)
ORDER BY m."Id", g."Id";

\echo '=== Sisa menu aktif tanpa grant (harus kosong untuk 139-143) ==='
SELECT m."Id", m."Code", m."Name"
FROM "UtlMenu" m
LEFT JOIN "UtlGroupMenu" gm ON gm."MenuId" = m."Id" AND gm."CanRead" = true
WHERE m."Active" = true AND m."Id" IN (139, 140, 141, 143)
GROUP BY m."Id", m."Code", m."Name"
HAVING count(gm."GroupId") = 0
ORDER BY m."Id";

\echo '=== Total grant sesudah perubahan ==='
SELECT count(*) AS total_grant FROM "UtlGroupMenu";

\echo '=== Duplikat (harus nol baris) ==='
SELECT "GroupId", "MenuId", count(*) FROM "UtlGroupMenu"
GROUP BY "GroupId", "MenuId" HAVING count(*) > 1 ORDER BY 1, 2;

COMMIT;
