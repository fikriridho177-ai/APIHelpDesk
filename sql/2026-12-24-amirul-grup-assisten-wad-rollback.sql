-- Rollback untuk 2026-12-24-amirul-grup-assisten-wad.sql
-- Mengembalikan akun amirul ke grup 1 Administrator seperti sebelum perpindahan.

BEGIN;

UPDATE "UtlUser"
   SET "GroupId"   = 1,
       "UpdatedAt" = now(),
       "UpdatedBy" = 'rollback-2026-12-24'
 WHERE "UserId" = 'amirul';

SELECT u."Id", u."UserId", u."Name", u."GroupId", g."Name" AS "NamaGrup"
  FROM "UtlUser" u
  LEFT JOIN "UtlGroup" g ON g."Id" = u."GroupId"
 WHERE u."UserId" = 'amirul';

COMMIT;
