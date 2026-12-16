-- ============================================================================
-- 2026-12-16 — Rollback: cabut pintu baca Portal IoT dari grup WAD
-- Pasangan dari sql/2026-12-16-wad-groups-iot-portal.sql
-- ============================================================================
-- PERINGATAN
--   Skrip ini menghapus grant yang baru dipasang. Setelah dijalankan, grup
--   7/8/9/14 kembali seperti semula: mereka masih punya akses ke halaman lama
--   /ecs/monitoring, /ecs/data-historis dan /ecs/rain-calendar LEWAT URL, tetapi
--   karena pintunya sudah dikeluarkan dari Portal WAD di sisi frontend, para
--   pengguna WAD praktis tidak lagi bisa membuka data sensor sama sekali.
--   Kalau tujuan rollback adalah mengembalikan pintu WAD, jangan pakai file ini
--   sendirian — kembalikan juga commit frontend 2026-12-16.
--
--   Backup isi sebelum perubahan:
--     E:/git-pkb/APIHelpDesk/.tmp-uji/backups/utlgroupmenu-wad-before-2026-12-16.csv
-- ============================================================================

BEGIN;
SET TIME ZONE 'Asia/Jakarta';

DELETE FROM "UtlGroupMenu"
WHERE "GroupId" IN (7,8,9,14)
  AND "MenuId" IN (79,81,82)
  AND NOT ("CanCreate" OR "CanUpdate" OR "CanDelete" OR "CanApprove" OR "CanExport");

-- Harapannya baris ini kosong: grant lama yang kebetulan punya hak tulis tidak
-- boleh ikut terhapus oleh syarat NOT (...) di atas.
SELECT "Id", "GroupId", "MenuId", "CanRead", "CanUpdate"
FROM "UtlGroupMenu"
WHERE "GroupId" IN (7,8,9,14) AND "MenuId" IN (79,81,82);

SELECT count(*) AS total_grant_setelah_rollback FROM "UtlGroupMenu";

COMMIT;
