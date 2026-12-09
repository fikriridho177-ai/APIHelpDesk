-- WAD Master Data: tabel MstWadPatokSubsiden + menu Master Data.
-- Target database : helpdeskasd (PostgreSQL). Idempotent, aman dijalankan ulang.
--
-- Isi:
--   1. CREATE TABLE IF NOT EXISTS "MstWadPatokSubsiden" (patok subsiden gambut).
--   2. Menu WAD_ECS_MASTER (parent), WAD_ECS_MASTER_BANGUNAN, WAD_ECS_MASTER_PATOK.

BEGIN;

/* =========================================================
   1. Tabel MstWadPatokSubsiden
========================================================= */
CREATE TABLE IF NOT EXISTS "MstWadPatokSubsiden" (
    "Id"                BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    "KodePatok"         TEXT NOT NULL,
    "Wilayah"           TEXT NOT NULL,
    "Blok"              TEXT NOT NULL,
    "LintangRaw"        TEXT,
    "Lintang"           NUMERIC(12,6),
    "BujurRaw"          TEXT,
    "Bujur"             NUMERIC(12,6),
    "TahunTanam"        INTEGER,
    "KedalamanGambut"   TEXT,
    "Aktif"             BOOLEAN NOT NULL DEFAULT true,
    "CreatedAt"         TIMESTAMPTZ NOT NULL DEFAULT now(),
    "UpdatedAt"         TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS "IX_MstWadPatokSubsiden_KodePatok"
    ON "MstWadPatokSubsiden" ("KodePatok");

/* =========================================================
   2. Menu Master Data (di bawah grup WAD)
========================================================= */
WITH wad_parent AS (
    SELECT "Id" FROM "UtlMenu" WHERE "Code" = 'WAD' LIMIT 1
)
INSERT INTO "UtlMenu" ("ParentId", "Code", "Name", "Route", "Icon", "Description", "MenuType", "SortOrder", "Active", "CreatedBy", "CreatedAt")
SELECT p."Id", x."Code", x."Name", x."Route", x."Icon", x."Description", x."MenuType", x."SortOrder", true, 'system', now()
FROM wad_parent p
CROSS JOIN (VALUES
    ('WAD_ECS_MASTER',            'Master Data',            '/ecs/master',            'database',  'Master data bangunan air dan patok subsiden.',              'GROUP', 20),
    ('WAD_ECS_MASTER_BANGUNAN',   'Master Bangunan Air',    '/ecs/master/bangunan',   'gate',      'Kelola data bangunan air (pintu air, bendungan, dll).',       'MENU',  21),
    ('WAD_ECS_MASTER_PATOK',      'Master Patok Subsiden',  '/ecs/master/patok',      'pin',       'Kelola data patok subsiden gambut.',                          'MENU',  22)
) AS x("Code", "Name", "Route", "Icon", "Description", "MenuType", "SortOrder")
WHERE x."Code" <> 'WAD_ECS_MASTER' OR NOT EXISTS (
    SELECT 1 FROM "UtlMenu" m WHERE m."Code" = 'WAD_ECS_MASTER' AND m."ParentId" = p."Id"
)
ON CONFLICT DO NOTHING;

-- Insert child menus individually to handle parent lookup
INSERT INTO "UtlMenu" ("ParentId", "Code", "Name", "Route", "Icon", "Description", "MenuType", "SortOrder", "Active", "CreatedBy", "CreatedAt")
SELECT parent."Id", 'WAD_ECS_MASTER_BANGUNAN', 'Master Bangunan Air', '/ecs/master/bangunan', 'gate',
       'Kelola data bangunan air (pintu air, bendungan, dll).', 'MENU', 21, true, 'system', now()
FROM "UtlMenu" parent WHERE parent."Code" = 'WAD_ECS_MASTER'
AND NOT EXISTS (SELECT 1 FROM "UtlMenu" m WHERE m."Code" = 'WAD_ECS_MASTER_BANGUNAN');

INSERT INTO "UtlMenu" ("ParentId", "Code", "Name", "Route", "Icon", "Description", "MenuType", "SortOrder", "Active", "CreatedBy", "CreatedAt")
SELECT parent."Id", 'WAD_ECS_MASTER_PATOK', 'Master Patok Subsiden', '/ecs/master/patok', 'pin',
       'Kelola data patok subsiden gambut.', 'MENU', 22, true, 'system', now()
FROM "UtlMenu" parent WHERE parent."Code" = 'WAD_ECS_MASTER'
AND NOT EXISTS (SELECT 1 FROM "UtlMenu" m WHERE m."Code" = 'WAD_ECS_MASTER_PATOK');

COMMIT;
