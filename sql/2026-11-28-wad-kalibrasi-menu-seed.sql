-- Menu WAD: Kalibrasi Logger (UtlMenu)
-- Target database : helpdeskasd (PostgreSQL).
-- Idempotent, aman dijalankan ulang.
-- Halaman: /ecs/kalibrasi (src/features/ecs/pages/WadCalibrationPage.tsx)
-- Kode menu dipakai API /api/wad/kalibrasi (WadCalibrationController).
-- Hak default: group ADMIN mendapat semua permission; group lain lewat UI Hak Akses.

BEGIN;

-- Sequence "UtlGroupMenu" dapat tertinggal setelah restore data; selaraskan dulu
-- agar insert hak akses berikutnya tidak bentrok dengan Id yang sudah ada.
DO $$
DECLARE seq text;
BEGIN
  seq := pg_get_serial_sequence('"UtlGroupMenu"', 'Id');
  IF seq IS NOT NULL THEN
    PERFORM setval(seq, GREATEST(COALESCE((SELECT MAX("Id") FROM "UtlGroupMenu"), 1), 1), true);
  END IF;
END $$;

INSERT INTO "UtlMenu" ("ParentId", "Code", "Name", "Route", "Icon", "Description", "MenuType", "SortOrder", "Active", "CreatedBy", "CreatedAt")
SELECT parent."Id", 'WAD_ECS_KALIBRASI', 'Kalibrasi Logger',
       CASE
           WHEN NOT EXISTS (
               SELECT 1 FROM "UtlMenu" o
               WHERE o."Route" = '/ecs/kalibrasi' AND o."Active" AND o."Code" <> 'WAD_ECS_KALIBRASI'
           )
           THEN '/ecs/kalibrasi'
           ELSE NULL
       END,
       'settings',
       'Kelola SCALE, OFFSET, dan TIP_FACTOR per periode bulanan; berlaku otomatis saat data dibaca.',
       'MENU', 12, true, 'system', now()
FROM "UtlMenu" parent
WHERE parent."Code" = 'WAD'
  AND NOT EXISTS (SELECT 1 FROM "UtlMenu" m WHERE m."Code" = 'WAD_ECS_KALIBRASI');

INSERT INTO "UtlGroupMenu"
    ("GroupId", "MenuId", "CanView", "CanRead", "CanCreate", "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT g."Id", m."Id", true, true, true, true, false, false, false
FROM "UtlGroup" g
CROSS JOIN "UtlMenu" m
WHERE g."Code" = 'ADMIN'
  AND m."Code" = 'WAD_ECS_KALIBRASI'
  AND NOT EXISTS (
      SELECT 1 FROM "UtlGroupMenu" gm
      WHERE gm."GroupId" = g."Id" AND gm."MenuId" = m."Id"
  );

COMMIT;

-- Verifikasi:
--   SELECT m."Code", m."Name", m."Route", m."MenuType", m."SortOrder"
--   FROM "UtlMenu" m WHERE m."Code" = 'WAD_ECS_KALIBRASI';
