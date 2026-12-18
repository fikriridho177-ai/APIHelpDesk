-- Snapshot atribut karyawan PKBPayroll ke tabel user helpdesk.
-- Kolom baru diisi otomatis saat input/edit user di Master User (sumber: vwMstKaryawanPkbJkt).
-- JALANKAN HANYA DI PostgreSQL HELPDESK. PKBPayroll/MyPAD tetap read-only.

ALTER TABLE "UtlUser" ADD COLUMN IF NOT EXISTS "JabatanName" varchar(150);
ALTER TABLE "UtlUser" ADD COLUMN IF NOT EXISTS "Bagian"      varchar(150);
ALTER TABLE "UtlUser" ADD COLUMN IF NOT EXISTS "Departemen"  varchar(150);
