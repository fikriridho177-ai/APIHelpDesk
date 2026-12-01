-- [RENAME 2026-11-26] Urutan wajib: jalankan skrip ini SEBELUM
-- sql/2026-11-26-rename-tables-mst-utl-trn.sql. "MstPersil" tidak berubah nama,
-- tetapi ALTER TABLE "WadObject" memakai nama pra-rilis; setelah rename statement
-- itu gagal dan seluruh transaksi dibatalkan (nama baru: MstWadObject).
-- Master persil satu sumber (Tahap 1) — sinkronisasi satu arah dari SQL Server
-- MyPAD / MyPADGHS / MyPADRSTM ke PostgreSQL helpdeskasd.
-- Pola mengikuti "MstQcPersil": kunci unik Sumber + kode. Sumber SQL Server tidak pernah ditulis.
-- Target: PostgreSQL helpdeskasd. Idempotent, aman dijalankan ulang.

BEGIN;

CREATE TABLE IF NOT EXISTS "MstPersil" (
    "Id"             bigserial PRIMARY KEY,
    "Sumber"         varchar(20)  NOT NULL,
    "KodePersil"     varchar(50)  NOT NULL,
    "PersilId"       varchar(50),
    "NamaPersil"     varchar(200),
    "Komoditas"      varchar(10)  NOT NULL,
    "KodeWilayah"    varchar(20),
    "KodeAfdeling"   varchar(20),
    "KodeDivisi"     varchar(20),
    "JenisLahan"     varchar(50),
    "LuasHa"         numeric(12,4),
    "JumlahBaris"    integer,
    "JumlahPohon"    integer,
    "TglTanam"       date,
    "Kcb"            varchar(60),
    "PemborongKode"  varchar(20),
    "PemborongNama"  varchar(100),
    "Latitude"       numeric(10,6),
    "Longitude"      numeric(10,6),
    "StatusLahan"    varchar(30),
    "Aktif"          boolean      NOT NULL DEFAULT true,
    "SyncedAt"       timestamptz  NOT NULL DEFAULT now(),
    "CreatedAt"      timestamptz  NOT NULL DEFAULT now(),
    "UpdatedAt"      timestamptz,
    CONSTRAINT "UX_MstPersil_Sumber_Kode" UNIQUE ("Sumber", "KodePersil"),
    CONSTRAINT "CK_MstPersil_Komoditas" CHECK ("Komoditas" IN ('NANAS', 'KELAPA'))
);

CREATE INDEX IF NOT EXISTS "IX_MstPersil_Kode"    ON "MstPersil" ("KodePersil");
CREATE INDEX IF NOT EXISTS "IX_MstPersil_Aktif"   ON "MstPersil" ("Sumber", "Aktif");
CREATE INDEX IF NOT EXISTS "IX_MstPersil_Wilayah" ON "MstPersil" ("Sumber", "KodeWilayah");

-- Titik TMAT hasil sync MyPAD.dbo.tblMstTmat disimpan sebagai WadObject Module='TMAT'.
-- WadObject belum punya kolom koordinat; tambah nullable agar tidak merusak data lama.
ALTER TABLE "WadObject" ADD COLUMN IF NOT EXISTS "Latitude"  numeric(10,6);
ALTER TABLE "WadObject" ADD COLUMN IF NOT EXISTS "Longitude" numeric(10,6);

COMMIT;

-- Verifikasi:
--   SELECT "Sumber", count(*), count(*) FILTER (WHERE "Aktif") AS aktif,
--          count("Latitude") AS ber_koordinat
--   FROM "MstPersil" GROUP BY 1 ORDER BY 1;
--   SELECT "Code", "Name", "Latitude", "Longitude" FROM "WadObject" WHERE "Module" = 'TMAT' ORDER BY "Code";
