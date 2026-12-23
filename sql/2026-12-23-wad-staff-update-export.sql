-- 2026-12-23 — Hak koreksi dan unduh untuk grup 9 STAFF_WAD
--
-- Masalah yang ditutup:
--   STAFF_WAD sudah boleh membuat pengamatan (CanCreate pada 127 dan 128),
--   tetapi tidak punya CanUpdate sehingga salah catat di lapangan tidak dapat
--   diperbaiki tanpa ikut Admin/Manager. Unduh Blangko Resmi juga ditolak
--   karena rute /wad/pengamatan-air/lembar.xlsx mensyaratkan CanExport pada
--   menu WAD_ECS_PENGAMATAN_AIR (WadOperationsController.cs:584), dan tombol
--   unduh laporan hanya muncul bila CanExport pada WAD_ECS_LAPORAN aktif
--   (WadReportPage.tsx:229).
--
-- Yang diubah (hanya grup 9):
--   127 WAD_ECS_PENGAMATAN_AIR   CanUpdate = true, CanExport = true
--   128 WAD_ECS_SUBSIDEN_GAMBUT  CanUpdate = true
--   143 WAD_ECS_LAPORAN          CanExport = true
--
-- Yang sengaja TIDAK diubah:
--   CanDelete tetap false pada semua menu (hapus data tetap milik grup 7/8/14),
--   CanApprove tetap false (pengesahan laporan tetap milik Manajer WAD),
--   137/139/140/141 tetap baca saja (Data Master bukan wilayah pencatat),
--   129 WAD_ECS_LAHAN_TERGENANG tidak disentuh karena modulnya sudah pensiun.
--
-- Catatan: hak dibaca saat sesi dibuat, jadi tiap pengguna STAFF_WAD harus
-- logout lalu login kembali supaya perubahannya berlaku.

BEGIN;

\echo '=== Kondisi sebelum perubahan ==='
SELECT gm."Id", m."Id" AS menu, m."Code", gm."CanView" AS v, gm."CanRead" AS r,
       gm."CanCreate" AS c, gm."CanUpdate" AS u, gm."CanDelete" AS d,
       gm."CanApprove" AS ap, gm."CanExport" AS x
FROM "UtlGroupMenu" gm
JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE gm."GroupId" = 9 AND m."Id" IN (127, 128, 143)
ORDER BY m."Id";

\copy (SELECT * FROM "UtlGroupMenu" WHERE "GroupId" = 9 ORDER BY "Id") TO '.tmp-uji/backups/UtlGroupMenu-grup9-before-2026-12-23-update-export.csv' CSV HEADER

-- Sequence disetel ulang karena migrations lama pernah menyisipkan Id tertulis.
SELECT setval('"UtlGroupMenu_Id_seq"', (SELECT max("Id") FROM "UtlGroupMenu"));

-- ON CONFLICT dipakai supaya skrip ini tetap benar bila barisnya sudah ada
-- (kondisi saat ini) maupun belum.
INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
VALUES
    (9, 127, true, true, true, true,  false, false, true),
    (9, 128, true, true, true, true,  false, false, false),
    (9, 143, true, true, false, false, false, false, true)
ON CONFLICT ("GroupId", "MenuId") DO UPDATE
SET "CanUpdate" = "UtlGroupMenu"."CanUpdate" OR EXCLUDED."CanUpdate",
    "CanExport" = "UtlGroupMenu"."CanExport" OR EXCLUDED."CanExport";

\echo '=== Kondisi sesudah perubahan ==='
SELECT gm."Id", m."Id" AS menu, m."Code", gm."CanView" AS v, gm."CanRead" AS r,
       gm."CanCreate" AS c, gm."CanUpdate" AS u, gm."CanDelete" AS d,
       gm."CanApprove" AS ap, gm."CanExport" AS x
FROM "UtlGroupMenu" gm
JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE gm."GroupId" = 9 AND m."Id" IN (127, 128, 143)
ORDER BY m."Id";

\echo '=== Grup lain tidak boleh berubah (perbandingan) ==='
SELECT g."Id" AS grp, g."Code", m."Code" AS menu, gm."CanUpdate" AS u, gm."CanExport" AS x
FROM "UtlGroupMenu" gm
JOIN "UtlGroup" g ON g."Id" = gm."GroupId"
JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE m."Id" IN (127, 128, 143) AND g."Id" <> 9
ORDER BY m."Id", g."Id";

\echo '=== Flag berbahaya untuk grup 9 (harus semua false) ==='
SELECT count(*) AS delete_atau_approve_terbuka
FROM "UtlGroupMenu" gm
WHERE gm."GroupId" = 9 AND gm."MenuId" IN (127, 128, 143)
  AND (gm."CanDelete" = true OR gm."CanApprove" = true);

\echo '=== Total grant sesudah perubahan ==='
SELECT count(*) AS total_grant FROM "UtlGroupMenu";

COMMIT;
