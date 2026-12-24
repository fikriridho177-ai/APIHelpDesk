-- 2026-12-24 — pindahkan akun amirul (AMIRUL SHABRI, NIK 06788, jabatan ACT. ASSISTANT WAD,
-- bagian WATER MANAGEMENT) dari grup 1 Administrator ke grup 9 Assisten WAD.
--
-- Dasar pemilihan grup (diukur dari UtlGroup + UtlGroupMenu produksi hari yang sama):
--   grup 9  "Assisten WAD"    = petugas lapangan: Create+Update+Export WAD_ECS_PENGAMATAN_AIR,
--                               Create+Update WAD_ECS_SUBSIDEN_GAMBUT, Create WAD_ECS_LAHAN_TERGENANG,
--                               Read+Export WAD_ECS_LAPORAN, Read semua modul WAD lain,
--                               Read seluruh menu Portal IoT, TANPA Master CRUD dan TANPA OTA.
--   grup 8  "Admin WAD"       = sama ditambah Create+Update pada WAD_ECS_MASTER/BANGUNAN/PATOK/PROJEK.
--   grup 7 / 14 = Senior Ast. Manager WAD / WAD Akses Penuh: CRUD penuh, approval, perangkat IoT.
-- Nama grup 9 persis menyamai jabatan, jadi itu padanan terkecil yang benar; Administrator
-- memberi 50 menu termasuk firmware/OTA dan approval laporan yang tidak dibutuhkan asisten.
--
-- UtlGroupCompany dan UtlGroupDepartment kosong untuk grup 1, 7, 8, 9, 14, jadi tidak ada
-- baris pemetaan yang perlu ikut dibuat. Setelah ini pengguna harus logout lalu login lagi
-- karena grant dibaca saat login.

BEGIN;

UPDATE "UtlUser"
   SET "GroupId"   = 9,
       "UpdatedAt" = now(),
       "UpdatedBy" = 'handover-2026-12-24'
 WHERE "UserId" = 'amirul';

-- Verifikasi: satu baris, GroupId 9, grup bernama Assisten WAD.
SELECT u."Id", u."UserId", u."Name", u."NIK", u."JabatanName", u."Bagian",
       u."GroupId", g."Name" AS "NamaGrup", u."Active"
  FROM "UtlUser" u
  LEFT JOIN "UtlGroup" g ON g."Id" = u."GroupId"
 WHERE u."UserId" = 'amirul';

COMMIT;
