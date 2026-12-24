-- ============================================================================
-- 2026-12-24 — ROLLBACK sql/2026-12-24-role-jabatan-wad.sql
-- ============================================================================
-- Mengembalikan UtlGroup dan UtlGroupMenu persis ke snapshot sebelum migration:
-- sql/backups/UtlGroup-before-role-jabatan-2026-12-24.csv     (14 grup)
-- sql/backups/UtlGroupMenu-before-role-jabatan-2026-12-24.csv (320 grant)
--
-- Cara kerja: muat snapshot ke tabel temp, lalu buang baris yang tidak ada di
-- snapshot, pulihkan flag baris yang ada, dan pulihkan Code/Name/Description grup.
-- Tidak ada baris grup lain (RNA/QC/GIS/NAT) yang ikut berubah, tetapi seluruh
-- tabel dikembalikan dari snapshot supaya hasilnya deterministik.
--
-- Jalankan dari akar repo APIHelpDesk:
--   psql -h 192.168.9.7 -p 5432 -U adminpkb -d helpdeskasd -v ON_ERROR_STOP=1 \
--        -f sql/2026-12-24-role-jabatan-wad-rollback.sql
-- ============================================================================

BEGIN;
SET TIME ZONE 'Asia/Jakarta';

CREATE TEMP TABLE _grp_snap (
    "Id" integer, "Code" varchar, "Name" varchar, "Description" varchar,
    "IsSuperAdmin" boolean, "AllCompanies" boolean, "AllDepartments" boolean,
    "Active" boolean, "CreatedBy" varchar, "CreatedAt" timestamptz,
    "UpdatedBy" varchar, "UpdatedAt" timestamptz, "AllItemSubCategories" boolean
) ON COMMIT DROP;

CREATE TEMP TABLE _gm_snap (
    "Id" integer, "GroupId" integer, "MenuId" integer,
    "CanView" boolean, "CanRead" boolean, "CanCreate" boolean,
    "CanUpdate" boolean, "CanDelete" boolean, "CanApprove" boolean,
    "CanExport" boolean
) ON COMMIT DROP;

\copy _grp_snap FROM 'sql/backups/UtlGroup-before-role-jabatan-2026-12-24.csv' WITH CSV HEADER
\copy _gm_snap FROM 'sql/backups/UtlGroupMenu-before-role-jabatan-2026-12-24.csv' WITH CSV HEADER

-- 1. Grant hasil migration (Id > snapshot) dibuang, termasuk seluruh baris
--    grup jabatan baru 16-19 dan rebuild grup ASSISTANT_WAD.
DELETE FROM "UtlGroupMenu" gm
WHERE NOT EXISTS (SELECT 1 FROM _gm_snap s WHERE s."Id" = gm."Id");

-- 2. Baris grant yang dikasih ulang oleh rebuild group 14 dapat Id baru, jadi
--    pasangan (GroupId, MenuId) yang tidak ada di snapshot ikut dibuang.
DELETE FROM "UtlGroupMenu" gm
WHERE NOT EXISTS (
    SELECT 1 FROM _gm_snap s
    WHERE s."GroupId" = gm."GroupId" AND s."MenuId" = gm."MenuId
);

-- 3. Pulihkan flag persis seperti snapshot.
UPDATE "UtlGroupMenu" gm
SET "CanView" = s."CanView", "CanRead" = s."CanRead", "CanCreate" = s."CanCreate",
    "CanUpdate" = s."CanUpdate", "CanDelete" = s."CanDelete",
    "CanApprove" = s."CanApprove", "CanExport" = s."CanExport"
FROM _gm_snap s
WHERE s."Id" = gm."Id"
  AND (gm."CanView", gm."CanRead", gm."CanCreate", gm."CanUpdate",
       gm."CanDelete", gm."CanApprove", gm."CanExport")
      IS DISTINCT FROM
      (s."CanView", s."CanRead", s."CanCreate", s."CanUpdate",
       s."CanDelete", s."CanApprove", s."CanExport");

-- 4. Grup jabatan baru dihapus.
DELETE FROM "UtlGroup" g
WHERE NOT EXISTS (SELECT 1 FROM _grp_snap s WHERE s."Id" = g."Id");

-- 5. Nama, kode, dan deskripsi grup lama dipulihkan.
UPDATE "UtlGroup" g
SET "Code" = s."Code", "Name" = s."Name", "Description" = s."Description",
    "Active" = s."Active", "IsSuperAdmin" = s."IsSuperAdmin",
    "UpdatedBy" = 'rollback-2026-12-24', "UpdatedAt" = now()
FROM _grp_snap s
WHERE s."Id" = g."Id"
  AND (g."Code", g."Name", COALESCE(g."Description", ''))
      IS DISTINCT FROM
      (s."Code", s."Name", COALESCE(s."Description", ''));

-- 6. Sequence disamakan kembali dengan max(Id).
SELECT setval('"public"."UtlGroupMenu_Id_seq"', (SELECT max("Id") FROM "UtlGroupMenu"), true);
SELECT setval('"public"."UtlGroup_Id_seq"', (SELECT max("Id") FROM "UtlGroup"), true);

-- 7. Verifikasi: harus kembali 14 grup, 320 grant, tanpa grup jabatan baru.
SELECT (SELECT count(*) FROM "UtlGroup") AS jumlah_grup,
       (SELECT count(*) FROM "UtlGroupMenu") AS jumlah_grant,
       (SELECT count(*) FROM "UtlGroup" WHERE "Code" IN
           ('PETUGAS_WM','PETUGAS_WASTE_MANAGEMENT','SURVEYOR_WAD','ANALIS_WAD','ASSISTANT_WAD'))
           AS grup_baris_sisa;

SELECT "Id", "Code", "Name" FROM "UtlGroup"
WHERE "Id" IN (7,8,9,10,14) ORDER BY "Id";

COMMIT;
