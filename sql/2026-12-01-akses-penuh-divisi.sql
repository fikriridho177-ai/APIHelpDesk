-- PostgreSQL MyHelpdesk. Jalankan setelah menu divisi dibuat.
-- Grup per divisi. Pengguna dan cakupan Company/Departemen dikelola terpisah.
BEGIN;

SELECT pg_advisory_xact_lock(20261201, 1);

CREATE TEMP TABLE division_access_seed (
    division text PRIMARY KEY,
    group_code text UNIQUE NOT NULL,
    group_name text NOT NULL,
    menu_root text NOT NULL,
    module_prefix text NOT NULL
) ON COMMIT DROP;

INSERT INTO division_access_seed VALUES
    ('RNA', 'RNA_AKSES_PENUH', 'RNA - Akses Penuh', 'LYN_RNA', 'SNS_'),
    ('QC',  'QC_AKSES_PENUH',  'QC - Akses Penuh',  'LYN_QC',  'QC_'),
    ('GIS', 'GIS_AKSES_PENUH', 'GIS - Akses Penuh', 'LYN_GIS', 'GIS_'),
    ('WAD', 'WAD_AKSES_PENUH', 'WAD - Akses Penuh', 'LYN_WAD', 'WAD_'),
    ('NAT', 'NAT_AKSES_PENUH', 'NAT - Akses Penuh', 'LYN_NAT', 'NAT_');

DO $$
DECLARE
    missing text;
BEGIN
    SELECT string_agg(seed.menu_root, ', ' ORDER BY seed.menu_root) INTO missing
    FROM division_access_seed seed
    WHERE NOT EXISTS (SELECT 1 FROM "UtlMenu" m WHERE m."Code" = seed.menu_root AND m."Active");
    IF missing IS NOT NULL THEN
        RAISE EXCEPTION 'Menu divisi belum aktif atau belum tersedia: %', missing;
    END IF;

    IF EXISTS (
        SELECT 1 FROM "UtlGroup" g JOIN division_access_seed seed ON seed.group_code = g."Code"
        WHERE g."CreatedBy" IS DISTINCT FROM 'seed-akses-divisi' OR g."IsSuperAdmin"
    ) THEN
        RAISE EXCEPTION 'Kode grup akses penuh sudah dipakai oleh grup lain. Periksa Utility > Hak Akses.';
    END IF;
END $$;

INSERT INTO "UtlGroup"
    ("Code", "Name", "Description", "IsSuperAdmin", "AllCompanies", "AllDepartments",
     "AllItemSubCategories", "Active", "CreatedBy", "CreatedAt")
SELECT seed.group_code, seed.group_name, 'Akses menu operasional divisi ' || seed.division,
       false, false, false, false, true, 'seed-akses-divisi', now()
FROM division_access_seed seed
WHERE NOT EXISTS (SELECT 1 FROM "UtlGroup" g WHERE g."Code" = seed.group_code);

WITH RECURSIVE division_tree AS (
    SELECT seed.division, m."Id", m."ParentId"
    FROM division_access_seed seed
    JOIN "UtlMenu" m ON m."Active" AND
        (m."Code" = seed.menu_root OR (seed.division = 'WAD' AND m."Code" = 'WAD'))
    UNION
    SELECT tree.division, child."Id", child."ParentId"
    FROM division_tree tree
    JOIN "UtlMenu" child ON child."ParentId" = tree."Id" AND child."Active"
    WHERE NOT EXISTS (
        SELECT 1 FROM division_access_seed other
        WHERE other.division <> tree.division AND (
            child."Code" = other.menu_root
            OR starts_with(child."Code", other.menu_root || '_')
            OR starts_with(child."Code", other.module_prefix)
            OR (other.division = 'WAD' AND child."Code" = 'WAD')
        )
    )
), owned_menu AS (
    SELECT division, "Id", "ParentId" FROM division_tree
    UNION
    SELECT seed.division, m."Id", m."ParentId"
    FROM division_access_seed seed
    JOIN "UtlMenu" m ON m."Active" AND (
        m."Code" = seed.menu_root
        OR starts_with(m."Code", seed.menu_root || '_')
        OR starts_with(m."Code", seed.module_prefix)
        OR (seed.division = 'WAD' AND m."Code" = 'WAD')
    )
), grants AS (
    SELECT division, "Id", "ParentId", true AS can_read, true AS can_write,
           true AS can_approve, true AS can_export
    FROM owned_menu
    UNION ALL
    SELECT shared.division, m."Id", m."ParentId", shared.can_read, shared.can_write,
           shared.can_approve, shared.can_export
    FROM (VALUES
        ('RNA', 'GIS_PETA',         true, false, false, false),
        ('GIS', 'PMT_MASTER_JENIS', true, true,  false, false),
        ('GIS', 'PMT_APPROVAL',     true, false, true,  false),
        ('GIS', 'PMT_MONITORING',   true, false, false, true),
        ('GIS', 'PMT_ANALISIS',     true, false, false, true),
        ('NAT', 'PMT_MONITORING',   true, false, false, true),
        ('NAT', 'PMT_ANALISIS',     true, false, false, true)
    ) AS shared(division, code, can_read, can_write, can_approve, can_export)
    JOIN "UtlMenu" m ON m."Code" = shared.code AND m."Active"
    UNION ALL
    SELECT seed.division, m."Id", m."ParentId", false, false, false, false
    FROM division_access_seed seed
    JOIN "UtlMenu" m ON m."Code" = 'WGT_KATALOG' AND m."Active"
), ancestors AS (
    SELECT division, "Id", "ParentId" FROM grants
    UNION
    SELECT a.division, parent."Id", parent."ParentId"
    FROM ancestors a
    JOIN "UtlMenu" parent ON parent."Id" = a."ParentId" AND parent."Active"
), menu_rights AS (
    SELECT division, "Id", bool_or(can_read) AS can_read, bool_or(can_write) AS can_write,
           bool_or(can_approve) AS can_approve, bool_or(can_export) AS can_export
    FROM (
        SELECT division, "Id", can_read, can_write, can_approve, can_export FROM grants
        UNION ALL
        SELECT division, "Id", false, false, false, false FROM ancestors
    ) r
    GROUP BY division, "Id"
)
INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT g."Id", r."Id", true, r.can_read, r.can_write, r.can_write, r.can_write, r.can_approve, r.can_export
FROM menu_rights r
JOIN division_access_seed seed ON seed.division = r.division
JOIN "UtlGroup" g ON g."Code" = seed.group_code
-- Pengaturan manual yang sudah ada dipertahankan ketika skrip dijalankan ulang.
ON CONFLICT ("GroupId", "MenuId") DO NOTHING;

COMMIT;
