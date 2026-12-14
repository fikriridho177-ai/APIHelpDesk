-- ============================================================================
-- Portal WAD Operasional: menu "Pekerjaan Lapangan" (UtlMenu + UtlGroupMenu)
-- Target database : helpdeskasd (PostgreSQL, skema public)
-- Tanggal         : 2026-12-14
-- Spec            : docs/superpowers/specs/2026-12-14-wad-operational-portal-design.md
--
-- Satu kode menu WAD_ECS_PEKERJAAN dipakai seluruh API work order
-- (lihat WadWorkOrdersController.WorkMenu):
--   Read    -> melihat daftar, detail, dan dashboard pekerjaan
--   Create  -> membuat pekerjaan
--   Update  -> menugaskan, mengubah rencana, membatalkan
--   Approve -> memverifikasi hasil (SELESAI / PERLU_REVISI)
-- Halaman detail (/ecs/pekerjaan/:id) dan input lapangan
-- (/ecs/pekerjaan/:id/input) tidak punya menu sendiri: keduanya anak dari
-- daftar, jadi cukup hak Read. Ini menjaga halaman tetap terbuka untuk petugas
-- lapangan tanpa menambah baris menu yang tidak muncul di navigasi.
--
-- Sifat skrip: idempotent, aman dijalankan ulang.
-- ============================================================================

BEGIN;

/* =========================================================
   1. Menu di bawah grup WAD
========================================================= */
INSERT INTO "UtlMenu"
    ("ParentId", "Code", "Name", "Route", "Icon", "Description", "MenuType", "SortOrder", "Active", "CreatedBy", "CreatedAt")
SELECT parent."Id", 'WAD_ECS_PEKERJAAN', 'Pekerjaan Lapangan',
       CASE
           WHEN NOT EXISTS (
               SELECT 1 FROM "UtlMenu" o
               WHERE o."Route" = '/ecs/pekerjaan' AND o."Active" AND o."Code" <> 'WAD_ECS_PEKERJAAN'
           )
           THEN '/ecs/pekerjaan'
           ELSE NULL
       END,
       'clipboard-list',
       'Antrean tindak lanjut lapangan: penugasan, pencatatan petugas, dan verifikasi hasil.',
       'MENU', 13, true, 'system', now()
FROM "UtlMenu" parent
WHERE parent."Code" = 'WAD'
  AND NOT EXISTS (SELECT 1 FROM "UtlMenu" m WHERE m."Code" = 'WAD_ECS_PEKERJAAN');

/* =========================================================
   2. Hak akses
========================================================= */
-- 2a. ADMIN selalu lengkap; pekerjaan adalah modul tulis-baca, bukan hanya baca.
INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT g."Id", m."Id", true, true, true, true, false, true, true
FROM "UtlGroup" g
JOIN "UtlMenu" m ON m."Code" = 'WAD_ECS_PEKERJAAN'
WHERE g."Code" = 'ADMIN'
  AND NOT EXISTS (
      SELECT 1 FROM "UtlGroupMenu" gm
      WHERE gm."GroupId" = g."Id" AND gm."MenuId" = m."Id"
  );

-- 2b. Grup yang sudah melihat Pusat Layanan WAD ikut mendapat Pekerjaan Lapangan,
--     dengan hak disalin dari menu dashboard agar tidak mengarang kebijakan baru.
--     CanDelete sengaja tidak disalin: penghapusan pekerjaan tidak disediakan API.
INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT r."GroupId", child."Id",
       r."CanView", r."CanRead", r."CanCreate", r."CanUpdate", false, r."CanApprove", r."CanExport"
FROM "UtlGroupMenu" r
JOIN "UtlMenu" dash ON dash."Id" = r."MenuId" AND dash."Code" = 'WAD_ECS_DASHBOARD'
JOIN "UtlMenu" child ON child."Code" = 'WAD_ECS_PEKERJAAN'
WHERE NOT EXISTS (
    SELECT 1 FROM "UtlGroupMenu" x
    WHERE x."GroupId" = r."GroupId" AND x."MenuId" = child."Id"
);

COMMIT;

-- ============================================================================
-- Verifikasi
-- ============================================================================
--   SELECT m."Code", m."Name", m."Route", m."SortOrder", g."Code" AS grup,
--          gm."CanRead", gm."CanCreate", gm."CanUpdate", gm."CanApprove"
--   FROM "UtlMenu" m
--   LEFT JOIN "UtlGroupMenu" gm ON gm."MenuId" = m."Id"
--   LEFT JOIN "UtlGroup" g ON g."Id" = gm."GroupId"
--   WHERE m."Code" = 'WAD_ECS_PEKERJAAN';
--
-- ROLLBACK (lokal saja — menu adalah konfigurasi, bukan data operasional):
-- BEGIN;
-- DELETE FROM "UtlGroupMenu" WHERE "MenuId" IN (SELECT "Id" FROM "UtlMenu" WHERE "Code" = 'WAD_ECS_PEKERJAAN');
-- DELETE FROM "UtlMenu" WHERE "Code" = 'WAD_ECS_PEKERJAAN';
-- COMMIT;
