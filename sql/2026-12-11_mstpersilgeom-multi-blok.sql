-- MstPersilGeom: satu kode persil boleh punya beberapa keping geometri.
--
-- Alasan: berkas GeoJSON tim GIS memuat blok yang berbeda untuk satu KodePersil
-- (RSUP dibedakan Divisi/Wilayah, RSTM dibedakan "sub persil"). Kunci lama
-- UNIQUE ("Sumber","KodePersil") membuat 681 baris saling menimpa saat impor.
--
-- Jalankan pada database helpdesk. Tabel dicadangkan lebih dulu.

BEGIN;

CREATE TABLE IF NOT EXISTS public."MstPersilGeom_bak_20261211" AS
  SELECT * FROM public."MstPersilGeom";

ALTER TABLE public."MstPersilGeom"
  ADD COLUMN IF NOT EXISTS "KodeBlok"       varchar(50) NOT NULL DEFAULT '',
  ADD COLUMN IF NOT EXISTS "BlokSeq"        integer     NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS "GeomValid"      boolean     NOT NULL DEFAULT true,
  ADD COLUMN IF NOT EXISTS "PerluDiperbaiki" boolean   NOT NULL DEFAULT false;

ALTER TABLE public."MstPersilGeom"
  ADD COLUMN IF NOT EXISTS "Kunci" text GENERATED ALWAYS AS (
    "Sumber" || '|' || "KodePersil" || '|' || COALESCE("KodeWilayah", '') || '|' ||
    COALESCE("KodeDivisi", '') || '|' || "KodeBlok" || '|' || "BlokSeq"::text
  ) STORED;

CREATE UNIQUE INDEX IF NOT EXISTS "UQ_MstPersilGeom_Kunci"
  ON public."MstPersilGeom" ("Kunci");

ALTER TABLE public."MstPersilGeom" DROP CONSTRAINT IF EXISTS "UQ_MstPersilGeom_SumberKode";

COMMIT;
