-- Identitas persil WAD (tahap 1): kolom referensi MstPersil.Id pada transaksi lapangan.
-- Target: PostgreSQL helpdeskasd, schema public.
--
-- URUTAN WAJIB:
--   1) sql/2026-11-26-persil-master-sync.sql   (MstPersil + kolom koordinat MstWadObject)
--   2) sql/2026-11-26-rename-tables-mst-utl-trn.sql
--   3) skrip ini                                  (memakai nama pasca-rename TrnWadSipon/TrnWadLahanTergenang)
--
-- Aturan:
--  - Hanya menambah kolom nullable + FK + indeks. Tidak ada DROP, DELETE, atau backfill.
--  - Kolom teks "persil" tetap disimpan apa adanya; data lama dibiarkan PersilMasterId NULL.
--  - Idempotent: aman dijalankan ulang.
--  - Rollback: sql/2026-11-26-wad-persil-identity-rollback.sql.
--  - Tabel master persil TIDAK digabung dengan transaksi WAD maupun geometri GIS.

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
    RAISE EXCEPTION 'Tabel TrnWadSipon/TrnWadLahanTergenang belum ada. Jalankan sql/2026-11-26-rename-tables-mst-utl-trn.sql lebih dulu.';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relname = 'MstPersil' AND c.relkind = 'r'
  ) THEN
    RAISE EXCEPTION 'Tabel MstPersil belum ada. Jalankan sql/2026-11-26-persil-master-sync.sql lebih dulu.';
  END IF;
END $$;

ALTER TABLE "TrnWadSipon"          ADD COLUMN IF NOT EXISTS "persil_master_id" bigint;
ALTER TABLE "TrnWadLahanTergenang" ADD COLUMN IF NOT EXISTS "persil_master_id" bigint;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conrelid = '"TrnWadSipon"'::regclass AND conname = 'FK_TrnWadSipon_MstPersil'
  ) THEN
    ALTER TABLE "TrnWadSipon"
      ADD CONSTRAINT "FK_TrnWadSipon_MstPersil"
      FOREIGN KEY ("persil_master_id") REFERENCES "MstPersil" ("Id") ON DELETE RESTRICT;
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint
    WHERE conrelid = '"TrnWadLahanTergenang"'::regclass AND conname = 'FK_TrnWadLahanTergenang_MstPersil'
  ) THEN
    ALTER TABLE "TrnWadLahanTergenang"
      ADD CONSTRAINT "FK_TrnWadLahanTergenang_MstPersil"
      FOREIGN KEY ("persil_master_id") REFERENCES "MstPersil" ("Id") ON DELETE RESTRICT;
  END IF;
END $$;

CREATE INDEX IF NOT EXISTS "IX_TrnWadSipon_PersilMasterId"
  ON "TrnWadSipon" ("persil_master_id");
CREATE INDEX IF NOT EXISTS "IX_TrnWadLahanTergenang_PersilMasterId"
  ON "TrnWadLahanTergenang" ("persil_master_id");

COMMIT;

-- Verifikasi:
--   SELECT column_name, data_type, is_nullable
--   FROM information_schema.columns
--   WHERE table_name IN ('TrnWadSipon', 'TrnWadLahanTergenang') AND column_name = 'persil_master_id';
--   SELECT conname, pg_get_constraintdef(oid) FROM pg_constraint
--   WHERE conname IN ('FK_TrnWadSipon_MstPersil', 'FK_TrnWadLahanTergenang_MstPersil');
