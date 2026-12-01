-- Rollback identitas persil WAD (kebalikan sql/2026-11-26-wad-persil-identity.sql).
-- Menghapus FK, indeks, dan kolom persil_master_id. Kolom teks "persil" dan seluruh
-- baris transaksi tidak disentuh, sehingga data lama tetap terbaca.
--
-- PENTING — tautan transaksi baru:
--   Baris yang sudah menyimpan persil_master_id akan kehilangan kolomnya. Agar referensi
--   tidak hilang, skrip ini MENYALIN tautan tersebut ke "UtlWadPersilLinkArchive"
--   (SourceTable, SourceId, Persil, PersilMasterId, ArchivedAt) sebelum kolom di-drop.
--   Pemulihan setelah forward migration dijalankan ulang:
--     UPDATE "TrnWadSipon" t SET persil_master_id = a."PersilMasterId"
--       FROM "UtlWadPersilLinkArchive" a
--      WHERE a."SourceTable"='TrnWadSipon' AND a."SourceId"=t.id AND t.persil_master_id IS NULL;
--     (ulangi untuk TrnWadLahanTergenang)
--   Tabel arsip sengaja tidak dihapus oleh rollback rename (namanya tidak termasuk 25 tabel).
--
-- Hanya dijalankan pada database yang sudah memakai nama pasca-rename.

BEGIN;
SET LOCAL lock_timeout = '10s';
SELECT pg_advisory_xact_lock(20261126, 2);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relname = 'TrnWadSipon' AND c.relkind = 'r'
  ) OR NOT EXISTS (
    SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relname = 'TrnWadLahanTergenang' AND c.relkind = 'r'
  ) THEN
    RAISE EXCEPTION 'Tabel TrnWadSipon/TrnWadLahanTergenang tidak ditemukan; rollback ini hanya untuk skema pasca-rename.';
  END IF;
END $$;

CREATE TABLE IF NOT EXISTS "UtlWadPersilLinkArchive" (
  "Id"             bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  "SourceTable"    text        NOT NULL,
  "SourceId"       bigint      NOT NULL,
  "Persil"         text,
  "PersilMasterId" bigint      NOT NULL,
  "ArchivedAt"     timestamptz NOT NULL DEFAULT now()
);
CREATE UNIQUE INDEX IF NOT EXISTS "UX_UtlWadPersilLinkArchive_Source"
  ON "UtlWadPersilLinkArchive" ("SourceTable", "SourceId");

INSERT INTO "UtlWadPersilLinkArchive" ("SourceTable", "SourceId", "Persil", "PersilMasterId")
SELECT 'TrnWadSipon', id, persil, persil_master_id
FROM "TrnWadSipon"
WHERE persil_master_id IS NOT NULL
ON CONFLICT ("SourceTable", "SourceId") DO UPDATE
SET "Persil" = EXCLUDED."Persil",
    "PersilMasterId" = EXCLUDED."PersilMasterId",
    "ArchivedAt" = now();

INSERT INTO "UtlWadPersilLinkArchive" ("SourceTable", "SourceId", "Persil", "PersilMasterId")
SELECT 'TrnWadLahanTergenang', id, persil, persil_master_id
FROM "TrnWadLahanTergenang"
WHERE persil_master_id IS NOT NULL
ON CONFLICT ("SourceTable", "SourceId") DO UPDATE
SET "Persil" = EXCLUDED."Persil",
    "PersilMasterId" = EXCLUDED."PersilMasterId",
    "ArchivedAt" = now();

ALTER TABLE "TrnWadSipon"          DROP CONSTRAINT IF EXISTS "FK_TrnWadSipon_MstPersil";
ALTER TABLE "TrnWadLahanTergenang" DROP CONSTRAINT IF EXISTS "FK_TrnWadLahanTergenang_MstPersil";

DROP INDEX IF EXISTS "IX_TrnWadSipon_PersilMasterId";
DROP INDEX IF EXISTS "IX_TrnWadLahanTergenang_PersilMasterId";

ALTER TABLE "TrnWadSipon"          DROP COLUMN IF EXISTS "persil_master_id";
ALTER TABLE "TrnWadLahanTergenang" DROP COLUMN IF EXISTS "persil_master_id";

COMMIT;
