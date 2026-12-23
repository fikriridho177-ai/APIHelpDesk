-- 2026-12-23 — Membatalkan hak update/export grup 9 STAFF_WAD
--
-- Mengembalikan grup 9 ke keadaan sebelum sql/2026-12-23-wad-staff-update-export.sql:
-- CanUpdate false pada 127 dan 128, CanExport false pada 127 dan 143.
-- Baris yang dibuat skrip tersebut (bila sebelumnya belum ada) ikut dihapus.
-- Cadangan baris grup 9: .tmp-uji/backups/UtlGroupMenu-grup9-before-2026-12-23-update-export.csv

BEGIN;

\echo '=== Sebelum pembatalan ==='
SELECT m."Id" AS menu, m."Code", gm."CanUpdate" AS u, gm."CanExport" AS x
FROM "UtlGroupMenu" gm JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE gm."GroupId" = 9 AND m."Id" IN (127, 128, 143) ORDER BY m."Id";

UPDATE "UtlGroupMenu"
SET "CanUpdate" = false, "CanExport" = false
WHERE "GroupId" = 9 AND "MenuId" IN (127, 128, 143);

\echo '=== Sesudah pembatalan ==='
SELECT m."Id" AS menu, m."Code", gm."CanView" AS v, gm."CanRead" AS r, gm."CanCreate" AS c,
       gm."CanUpdate" AS u, gm."CanDelete" AS d, gm."CanApprove" AS ap, gm."CanExport" AS x
FROM "UtlGroupMenu" gm JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE gm."GroupId" = 9 AND m."Id" IN (127, 128, 143) ORDER BY m."Id";

COMMIT;

-- Pengguna STAFF_WAD perlu logout lalu login kembali sesudah pembatalan.
