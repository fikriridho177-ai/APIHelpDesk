-- WAD Master Persil: menu Master Persil Lahan.
-- Target database : helpdeskasd (PostgreSQL). Idempotent, aman dijalankan ulang.
--
-- Isi:
--   1. Menu WAD_ECS_MASTER_PERSIL di bawah grup WAD_ECS_MASTER.
--   2. Grant default ke SuperAdmin role.

BEGIN;

INSERT INTO "UtlMenu" ("ParentId", "Code", "Name", "Route", "Icon", "Description", "MenuType", "SortOrder", "Active", "CreatedBy", "CreatedAt")
SELECT parent."Id", 'WAD_ECS_MASTER_PERSIL', 'Master Persil Lahan', '/ecs/master/persil', 'building',
       'Kelola data persil lahan (master sync SQL Server + input manual).', 'MENU', 23, true, 'system', now()
FROM "UtlMenu" parent WHERE parent."Code" = 'WAD_ECS_MASTER'
AND NOT EXISTS (SELECT 1 FROM "UtlMenu" m WHERE m."Code" = 'WAD_ECS_MASTER_PERSIL');

COMMIT;
