-- 2026-12-23 — Pembatalan hak akses tim WAD untuk Master Data dan Laporan
-- Menjalankan file ini menghapus kembali baris UtlGroupMenu yang ditambahkan
-- sql/2026-12-23-wad-team-access.sql. Cadangan penuh tabel ada di
-- .tmp-uji/backups/UtlGroupMenu-before-2026-12-23-wad-team-access.csv
-- Setelah dijalankan, pengguna perlu logout lalu login agar hak berubah.

BEGIN;

\echo '=== Baris yang akan dihapus ==='
SELECT gm."Id", g."Code", m."Code" AS menu
FROM "UtlGroupMenu" gm
JOIN "UtlGroup" g ON g."Id" = gm."GroupId"
JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE (gm."GroupId", gm."MenuId") IN (
    (7, 139), (7, 140), (7, 141), (7, 143), (7, 137),
    (14, 139), (14, 140), (14, 141), (14, 143), (14, 137),
    (8, 139), (8, 140), (8, 141), (8, 143), (8, 137),
    (9, 139), (9, 140), (9, 141), (9, 143), (9, 137)
)
ORDER BY g."Id", m."Id";

DELETE FROM "UtlGroupMenu"
WHERE ("GroupId", "MenuId") IN (
    (7, 139), (7, 140), (7, 141), (7, 143), (7, 137),
    (14, 139), (14, 140), (14, 141), (14, 143), (14, 137),
    (8, 139), (8, 140), (8, 141), (8, 143), (8, 137),
    (9, 139), (9, 140), (9, 141), (9, 143), (9, 137)
);

\echo '=== Sisa baris untuk menu tersebut (harus nol) ==='
SELECT count(*) AS sisa FROM "UtlGroupMenu" WHERE "MenuId" IN (137, 139, 140, 141, 143);

COMMIT;
