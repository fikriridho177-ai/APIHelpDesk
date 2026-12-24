-- ============================================================================
-- 2026-12-24 — Role Portal WAD & Portal IoT dipetakan 1:1 ke jabatan Payroll
-- ============================================================================
-- SUMBER FAKTA
--   Payroll: PKBPayroll.dbo.vwMstKaryawanPkbJkt, DeptID 93 WATER MANAGEMENT
--   (PT RSUP-PKB), 13 karyawan aktif, 7 jabatan:
--     SENIOR AST MANAGER            1  Lilik                  -> MANAGER_WAD
--     ASSISTANT WATER MANAGEMENT    1  Ferdy Riwanto          -> ASSISTANT_WAD (grup 14)
--     ACT  ASSISTANT WAD            1  Amirul Shabri          -> STAFF_WAD
--     ANALIS                        1  Irfan Pradita          -> ANALIS_WAD (baru)
--     ADM                           1  Geweni Sinaga          -> ADMIN_WAD
--     PETUGAS WATER MANAGEMEN       7  Wilayah I-IV           -> PETUGAS_WM (baru)
--     PETUGAS WASTE MANAGEMENT      1  Abdul Rozak            -> PETUGAS_WASTE_MANAGEMENT (baru)
--   Struktur WAD 2027 menambahkan kotak SURVEYOR (masih Vacant) -> SURVEYOR_WAD (baru).
--
--   Grup lama bernama generik ("Assisten WAD", "WAD - Akses Penuh") sehingga tidak
--   dikenali operator ketika mencari jabatan sendiri di halaman manajemen user.
--
-- PRINSIP
--   Tangga hak: Petugas -> Act Assistant -> Assistant -> Senior Ast Manager.
--   1. Petugas lapangan menulis, tidak menghapus, tidak menyetujui.
--   2. Export pada WAD_ECS_PENGAMATAN_AIR wajib ada karena rute blangko
--      /ecs/pengamatan-air/lembar.xlsx memeriksa flag itu (WadOperationsController).
--   3. Hapus hanya pada tingkat penanggung jawab (MANAGER_WAD) dan Administrator.
--   4. Kalibrasi Logger dan kepemilikan perangkat (Portal OTA, Firmware & OTA,
--      Master Data Perangkat) tetap milik IOT_ENGINEER; grup WAD hanya membaca.
--      Pengecualian: Assistant Water Management boleh mengunduh, tidak mengubah.
--   5. Grup WAD yang selama ini tertutup dari Peta Monitoring dan Prakiraan Cuaca
--      dibukakan read. MASTER_DATA_IOT diberi hak tulis untuk IOT_ENGINEER karena
--      sebelumnya read-only untuk semua grup (termasuk Administrator), sehingga
--      perangkat pengganti tidak pernah bisa didaftarkan tanpa SuperAdmin bypass.
--   6. Menu 144 RIWAYAT_DATA_SENSOR tidak dipakai: Active=false sejak 2026-12-16
--      dan route-nya sama dengan 82 MONITORING_SENSOR_VENDOR, yang sudah read untuk
--      semua grup WAD. Isi "Riwayat & Mutu Data" tetap terjangkau lewat Data & Grafik.
--
-- KEAMANAN PERUBAHAN
--   a. Idempoten dan bersifat MENAMBAH. Baris grant yang sudah ada di-UNION dengan
--      hak lama (boolean OR), jadi tidak ada hak yang hilang diam-diam.
--   b. Satu-satunya penurunan hak yang disengaja: seluruh grant grup 14 dibangun
--      ulang dari nol (grup ini 0 pengguna). Hasilnya "Assistant Water Management"
--      kehilangan 122 Portal OTA, 133 Firmware & OTA, 134 Perangkat OTA, 23 LYN_RNA,
--      dan hak hapus pada data WAD. Dengan begitu hanya MANAGER_WAD dan ADMIN yang
--      bisa menghapus, sesuai prinsip 3.
--   c. UtlGroup.Id dan UtlGroupMenu.Id tanpa default, jadi diisi eksplisit lalu
--      UtlGroupMenu_Id_seq disamakan dengan max(Id) (kolisi sempat terjadi 2026-12-23).
--   d. Rollback: sql/2026-12-24-role-jabatan-wad-rollback.sql
-- ============================================================================

BEGIN;
SET TIME ZONE 'Asia/Jakarta';

DROP TABLE IF EXISTS _role_matrix;

CREATE TEMP TABLE _role_matrix ON COMMIT DROP AS
SELECT "GroupCode"::varchar AS "GroupCode", "MenuCode"::varchar AS "MenuCode", "Level"::varchar AS "Level"
FROM (VALUES
    -- ------------------------------------------------------------------
    -- PETUGAS WATER MANAGEMENT (Arelius, Dedy, Dhio, Rodhi, Deden, Subari, Uzzi)
    -- Mengisi blangko pengamatan harian di wilayahnya. Tidak menghapus,
    -- tidak menyetujui, tidak mengunduh laporan department.
    -- ------------------------------------------------------------------
    ('PETUGAS_WM', 'WAD', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_DASHBOARD', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_STASIUN', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_MONITOR_CH', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_KALENDER_CH', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_PETA', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_DATA_HISTORIS', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_CURAH_HUJAN', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_TMAK', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_KELEMBAPAN', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_PENGAMATAN_AIR', 'CUE'),
    ('PETUGAS_WM', 'WAD_ECS_SUBSIDEN_GAMBUT', 'CU'),
    ('PETUGAS_WM', 'WAD_ECS_LAHAN_TERGENANG', 'CU'),
    ('PETUGAS_WM', 'WAD_ECS_PEKERJAAN', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_MASTER', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_MASTER_BANGUNAN', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_MASTER_PATOK', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_LAPORAN', 'R'),
    ('PETUGAS_WM', 'MANAGEMEN_IOT', 'R'),
    ('PETUGAS_WM', 'DASHBOARD_IOT', 'R'),
    ('PETUGAS_WM', 'MONITORING_SENSOR_VENDOR', 'R'),
    ('PETUGAS_WM', 'WAD_ECS_PERANGKAT', 'R'),

    -- PETUGAS WASTE MANAGEMENT (Abdul Rozak) — hak lapangan identik.
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_DASHBOARD', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_STASIUN', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_MONITOR_CH', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_KALENDER_CH', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_PETA', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_DATA_HISTORIS', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_CURAH_HUJAN', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_TMAK', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_KELEMBAPAN', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_PENGAMATAN_AIR', 'CUE'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_SUBSIDEN_GAMBUT', 'CU'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_LAHAN_TERGENANG', 'CU'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_PEKERJAAN', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_MASTER', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_MASTER_BANGUNAN', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_MASTER_PATOK', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_LAPORAN', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'MANAGEMEN_IOT', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'DASHBOARD_IOT', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'MONITORING_SENSOR_VENDOR', 'R'),
    ('PETUGAS_WASTE_MANAGEMENT', 'WAD_ECS_PERANGKAT', 'R'),

    -- ------------------------------------------------------------------
    -- SURVEYOR (kotak Vacant di Struktur 2027, disiapkan supaya pengangkatan
    -- tidak perlu mengubah kode) — seperti petugas, ditambah pencatatan
    -- pekerjaan lapangan dan unduh lembar hasil ukur.
    -- ------------------------------------------------------------------
    ('SURVEYOR_WAD', 'WAD', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_DASHBOARD', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_STASIUN', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_MONITOR_CH', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_KALENDER_CH', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_PETA', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_DATA_HISTORIS', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_CURAH_HUJAN', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_TMAK', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_KELEMBAPAN', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_PENGAMATAN_AIR', 'CUE'),
    ('SURVEYOR_WAD', 'WAD_ECS_SUBSIDEN_GAMBUT', 'CU'),
    ('SURVEYOR_WAD', 'WAD_ECS_LAHAN_TERGENANG', 'CU'),
    ('SURVEYOR_WAD', 'WAD_ECS_PEKERJAAN', 'CUE'),
    ('SURVEYOR_WAD', 'WAD_ECS_MASTER', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_MASTER_BANGUNAN', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_MASTER_PATOK', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_LAPORAN', 'RE'),
    ('SURVEYOR_WAD', 'MANAGEMEN_IOT', 'R'),
    ('SURVEYOR_WAD', 'DASHBOARD_IOT', 'R'),
    ('SURVEYOR_WAD', 'MONITORING_SENSOR_VENDOR', 'R'),
    ('SURVEYOR_WAD', 'WAD_ECS_PERANGKAT', 'R'),
    ('SURVEYOR_WAD', 'INTEGRASI_SINKRONISASI', 'R'),

    -- ------------------------------------------------------------------
    -- ACT ASSISTANT WAD (Amirul Shabri) — koreksi + unduh.
    -- Diturunkan hanya bila sudah setara; matriks ini menaikkan flag 128/129
    -- yang sebelumnya Create-only.
    -- ------------------------------------------------------------------
    ('STAFF_WAD', 'WAD_ECS_PENGAMATAN_AIR', 'CUE'),
    ('STAFF_WAD', 'WAD_ECS_SUBSIDEN_GAMBUT', 'CUE'),
    ('STAFF_WAD', 'WAD_ECS_LAHAN_TERGENANG', 'CUE'),
    ('STAFF_WAD', 'PETA-MONITORING', 'R'),
    ('STAFF_WAD', 'PRAKIRAAN-CUACA', 'R'),

    -- ------------------------------------------------------------------
    -- ASSISTANT WATER MANAGEMENT (Ferdy Riwanto) — penanggung jawab teknis
    -- lapangan: penuh atas data WAD, master sampai approve (tanpa hapus),
    -- seluruh halaman telemetri hanya baca/unduh, tanpa kepemilikan perangkat.
    -- ------------------------------------------------------------------
    ('ASSISTANT_WAD', 'WAD', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_DASHBOARD', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_STASIUN', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_MONITOR_CH', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_KALENDER_CH', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_PETA', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_DATA_HISTORIS', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_CURAH_HUJAN', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_TMAK', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_KELEMBAPAN', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_PENGAMATAN_AIR', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_SUBSIDEN_GAMBUT', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_LAHAN_TERGENANG', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_PROJEK', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_PEKERJAAN', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_MASTER', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_MASTER_BANGUNAN', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_MASTER_PATOK', 'M'),
    ('ASSISTANT_WAD', 'WAD_ECS_LAPORAN', 'M'),
    ('ASSISTANT_WAD', 'MANAGEMEN_IOT', 'R'),
    ('ASSISTANT_WAD', 'DASHBOARD_IOT', 'R'),
    ('ASSISTANT_WAD', 'DAFTAR_PERANGKAT', 'R'),
    ('ASSISTANT_WAD', 'MASTER_DATA_IOT', 'R'),
    ('ASSISTANT_WAD', 'MONITORING_SENSOR_VENDOR', 'R'),
    ('ASSISTANT_WAD', 'KUALITAS_DATA_PERINGATAN', 'R'),
    ('ASSISTANT_WAD', 'INTEGRASI_SINKRONISASI', 'R'),
    ('ASSISTANT_WAD', 'WAD_ECS_PERANGKAT', 'RE'),
    ('ASSISTANT_WAD', 'WAD_ECS_KALIBRASI', 'RE'),
    ('ASSISTANT_WAD', 'PETA-MONITORING', 'R'),
    ('ASSISTANT_WAD', 'PRAKIRAAN-CUACA', 'R'),
    ('ASSISTANT_WAD', 'LAYANAN', 'R'),
    ('ASSISTANT_WAD', 'LYN_WAD', 'M'),
    ('ASSISTANT_WAD', 'PORTAL', 'R'),
    ('ASSISTANT_WAD', 'WGT_KATALOG', 'R'),
    ('ASSISTANT_WAD', 'SNS_APPROVAL', 'M'),

    -- ------------------------------------------------------------------
    -- ADM / ADMINISTRATOR WAD (Geweni Sinaga) — pemilik master data dan
    -- verifikator lembar, ditambah halaman telemetri baca.
    -- ------------------------------------------------------------------
    ('ADMIN_WAD', 'PETA-MONITORING', 'R'),
    ('ADMIN_WAD', 'PRAKIRAAN-CUACA', 'R'),

    -- ------------------------------------------------------------------
    -- ANALIS (Irfan Pradita) — membaca dan mengunduh di mana-mana,
    -- tidak pernah menulis. Ini yang membuat angka laporan punya pemeriksa
    -- kedua tanpa membuka hak ubah.
    -- ------------------------------------------------------------------
    ('ANALIS_WAD', 'WAD', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_DASHBOARD', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_STASIUN', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_MONITOR_CH', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_KALENDER_CH', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_PETA', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_DATA_HISTORIS', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_CURAH_HUJAN', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_TMAK', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_KELEMBAPAN', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_PENGAMATAN_AIR', 'RE'),
    ('ANALIS_WAD', 'WAD_ECS_SUBSIDEN_GAMBUT', 'RE'),
    ('ANALIS_WAD', 'WAD_ECS_LAHAN_TERGENANG', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_PROJEK', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_PEKERJAAN', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_MASTER', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_MASTER_BANGUNAN', 'RE'),
    ('ANALIS_WAD', 'WAD_ECS_MASTER_PATOK', 'RE'),
    ('ANALIS_WAD', 'WAD_ECS_LAPORAN', 'RE'),
    ('ANALIS_WAD', 'MANAGEMEN_IOT', 'R'),
    ('ANALIS_WAD', 'DASHBOARD_IOT', 'R'),
    ('ANALIS_WAD', 'MONITORING_SENSOR_VENDOR', 'RE'),
    ('ANALIS_WAD', 'KUALITAS_DATA_PERINGATAN', 'R'),
    ('ANALIS_WAD', 'INTEGRASI_SINKRONISASI', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_PERANGKAT', 'R'),
    ('ANALIS_WAD', 'WAD_ECS_KALIBRASI', 'R'),
    ('ANALIS_WAD', 'PETA-MONITORING', 'R'),
    ('ANALIS_WAD', 'PRAKIRAAN-CUACA', 'R'),

    -- ------------------------------------------------------------------
    -- SENIOR AST MANAGER (Lilik) — tetap penanggung jawab penuh; hanya
    -- ditambah tiga halaman IoT yang sebelumnya tertutup.
    -- ------------------------------------------------------------------
    ('MANAGER_WAD', 'PETA-MONITORING', 'R'),
    ('MANAGER_WAD', 'PRAKIRAAN-CUACA', 'R'),

    -- ------------------------------------------------------------------
    -- IOT_ENGINEER — satu-satunya pemilik siklus hidup perangkat.
    -- MASTER_DATA_IOT adalah perbaikan bug: sebelumnya read-only untuk semua
    -- grup sehingga perangkat baru tidak bisa didaftarkan dari portal.
    -- ------------------------------------------------------------------
    ('IOT_ENGINEER', 'MASTER_DATA_IOT', 'CUE'),
    ('IOT_ENGINEER', 'KUALITAS_DATA_PERINGATAN', 'CU')
) AS x("GroupCode", "MenuCode", "Level");

-- Semua baris matriks harus menunjuk menu aktif; kalau tidak, hentikan supaya
-- tidak ada role yang setengah jadi.
DO $$
DECLARE bad text;
BEGIN
    SELECT string_agg(x."kode", ', ' ORDER BY x."kode") INTO bad
    FROM (
        SELECT DISTINCT mr."MenuCode" AS "kode"
        FROM _role_matrix mr
        WHERE NOT EXISTS (SELECT 1 FROM "UtlMenu" m
                          WHERE m."Code" = mr."MenuCode" AND m."Active")
    ) x;
    IF bad IS NOT NULL THEN
        RAISE EXCEPTION 'Menu matriks belum ada/nonaktif: %', bad;
    END IF;
END $$;

-- ----------------------------------------------------------------------------
-- 1. Grup jabatan baru.
-- ----------------------------------------------------------------------------
WITH seed("Code", "Name", "Description") AS (
    VALUES
        ('PETUGAS_WM', 'Petugas Water Management',
         'Payroll PETUGAS WATER MANAGEMEN (Wilayah I-IV): isi blangko pengamatan air, subsiden, lahan tergenang; tanpa hapus dan tanpa approve.'),
        ('PETUGAS_WASTE_MANAGEMENT', 'Petugas Waste Management',
         'Payroll PETUGAS WASTE MANAGEMENT (GHS): hak lapangan sama dengan Petugas Water Management.'),
        ('SURVEYOR_WAD', 'Surveyor WAD',
         'Struktur WAD 2027 SURVEYOR (RSTM/GHS/RSUP): hak lapangan ditambah pencatatan pekerjaan dan unduh lembar hasil ukur.'),
        ('ANALIS_WAD', 'Analis WAD',
         'Payroll ANALIS: membaca seluruh data WAD dan telemetri serta mengunduh laporan, tanpa menulis.')
),
missing AS (
    SELECT s."Code", s."Name", s."Description"
    FROM seed s
    WHERE NOT EXISTS (SELECT 1 FROM "UtlGroup" g WHERE upper(g."Code") = upper(s."Code"))
),
numbered AS (
    SELECT (SELECT COALESCE(max("Id"), 0) FROM "UtlGroup")
             + row_number() OVER (ORDER BY s."Code")::int AS "Id",
           s."Code", s."Name", s."Description"
    FROM missing s
)
INSERT INTO "UtlGroup"
    ("Id", "Code", "Name", "Description", "IsSuperAdmin", "AllCompanies",
     "AllDepartments", "AllItemSubCategories", "Active", "CreatedBy", "CreatedAt")
SELECT "Id", "Code", "Name", "Description", false, false, false, false, true, 'role-jabatan-2026-12-24', now()
FROM numbered;

-- ----------------------------------------------------------------------------
-- 2. Nama grup disesuaikan dengan istilah payroll, dan grup akses lama
--    "WAD - Akses Penuh" (0 pengguna) diarahkan menjadi jabatan
--    ASSISTANT WATER MANAGEMENT supaya tidak ada dua role dengan hak hapus sama.
-- ----------------------------------------------------------------------------
UPDATE "UtlGroup" g
SET "Name" = x."Name", "Description" = x."Description",
    "UpdatedBy" = 'role-jabatan-2026-12-24', "UpdatedAt" = now()
FROM (VALUES
    ('MANAGER_WAD', 'Senior Ast Manager WAD',
     'Payroll SENIOR AST MANAGER: penanggung jawab WAD, satu-satunya role WAD dengan hak hapus.'),
    ('ADMIN_WAD', 'ADM Water Management',
     'Payroll ADM (Administrasi WAD): pemilik master data, verifikator lembar pengamatan, unduh laporan.'),
    ('STAFF_WAD', 'Act Assistant WAD',
     'Payroll ACT ASSISTANT WAD: input dan koreksi pengamatan, koreksi subsiden/lahan, unduh blangko dan laporan.')
) AS x("Code", "Name", "Description")
WHERE g."Code" = x."Code";

UPDATE "UtlGroup"
SET "Code" = 'ASSISTANT_WAD',
    "Name" = 'Assistant Water Management',
    "Description" = 'Payroll ASSISTANT WATER MANAGEMENT (penanggung jawab teknis lapangan, mis. Ferdy Riwanto): penuh atas data WAD, master sampai approve tanpa hapus, telemetri hanya baca/unduh, tanpa kepemilikan perangkat OTA.',
    "UpdatedBy" = 'role-jabatan-2026-12-24', "UpdatedAt" = now()
WHERE "Code" = 'WAD_AKSES_PENUH';

-- ----------------------------------------------------------------------------
-- 3. Bangun ulang grant grup ASSISTANT_WAD dari nol.
--    Grup ini dulunya "WAD - Akses Penuh" dan punya 0 pengguna, jadi seluruh barisnya
--    dibuang lalu diisi ulang persis sesuai matriks. Ini satu-satunya bagian yang
--    boleh MEMPERKECIL hak: kalau hanya di-UNION, jabatan Assistant tetap memegang
--    hapus dan kepemilikan perangkat OTA milik role lama, dan tangga haknya bocor.
--    Yang hilang: 122 Portal OTA, 133 Firmware & OTA, 134 Perangkat OTA, turun dari
--    F ke M pada data WAD (tanpa hapus), dan 23 LYN_RNA (bukan urusan WAD).
-- ----------------------------------------------------------------------------
DELETE FROM "UtlGroupMenu" gm
USING "UtlGroup" g
WHERE gm."GroupId" = g."Id" AND g."Code" = 'ASSISTANT_WAD';

-- ----------------------------------------------------------------------------
-- 4. Pasang matriks. Baris baru dibuat; baris lama di-UNION dengan hak lama
--    supaya tidak ada hak yang hilang tanpa sengaja.
-- ----------------------------------------------------------------------------
WITH target AS (
    SELECT g."Id" AS group_id, m."Id" AS menu_id,
           (mr."Level" IN ('F', 'M', 'CUE', 'CU', 'C')) AS t_create,
           (mr."Level" IN ('F', 'M', 'CUE', 'CU')) AS t_update,
           (mr."Level" = 'F') AS t_delete,
           (mr."Level" IN ('F', 'M')) AS t_approve,
           (mr."Level" IN ('F', 'M', 'CUE', 'RE')) AS t_export
    FROM _role_matrix mr
    JOIN "UtlGroup" g ON upper(g."Code") = upper(mr."GroupCode")
    JOIN "UtlMenu" m ON m."Code" = mr."MenuCode" AND m."Active"
),
resolved AS (
    SELECT t.*, gm."Id" AS existing_id
    FROM target t
    LEFT JOIN "UtlGroupMenu" gm
      ON gm."GroupId" = t.group_id AND gm."MenuId" = t.menu_id
),
missing AS (
    SELECT r.* FROM resolved r WHERE r.existing_id IS NULL
),
numbered AS (
    SELECT (SELECT COALESCE(max("Id"), 0) FROM "UtlGroupMenu")
             + row_number() OVER (ORDER BY r.group_id, r.menu_id)::int AS new_id, r.*
    FROM missing r
)
INSERT INTO "UtlGroupMenu"
    ("Id", "GroupId", "MenuId", "CanView", "CanRead", "CanCreate",
     "CanUpdate", "CanDelete", "CanApprove", "CanExport")
SELECT new_id, group_id, menu_id, true, true, t_create, t_update,
       t_delete, t_approve, t_export
FROM numbered;

WITH target AS (
    SELECT g."Id" AS group_id, m."Id" AS menu_id,
           (mr."Level" IN ('F', 'M', 'CUE', 'CU', 'C')) AS t_create,
           (mr."Level" IN ('F', 'M', 'CUE', 'CU')) AS t_update,
           (mr."Level" = 'F') AS t_delete,
           (mr."Level" IN ('F', 'M')) AS t_approve,
           (mr."Level" IN ('F', 'M', 'CUE', 'RE')) AS t_export
    FROM _role_matrix mr
    JOIN "UtlGroup" g ON upper(g."Code") = upper(mr."GroupCode")
    JOIN "UtlMenu" m ON m."Code" = mr."MenuCode" AND m."Active"
)
UPDATE "UtlGroupMenu" gm
SET "CanView" = true, "CanRead" = true,
    "CanCreate" = gm."CanCreate" OR t.t_create,
    "CanUpdate" = gm."CanUpdate" OR t.t_update,
    "CanDelete" = gm."CanDelete" OR t.t_delete,
    "CanApprove" = gm."CanApprove" OR t.t_approve,
    "CanExport" = gm."CanExport" OR t.t_export
FROM target t
WHERE gm."GroupId" = t.group_id AND gm."MenuId" = t.menu_id
  AND (gm."CanCreate"  IS DISTINCT FROM (gm."CanCreate"  OR t.t_create)
    OR gm."CanUpdate"  IS DISTINCT FROM (gm."CanUpdate"  OR t.t_update)
    OR gm."CanDelete"  IS DISTINCT FROM (gm."CanDelete"  OR t.t_delete)
    OR gm."CanApprove" IS DISTINCT FROM (gm."CanApprove" OR t.t_approve)
    OR gm."CanExport"  IS DISTINCT FROM (gm."CanExport"  OR t.t_export));

--Sequence disamakan karena Id diisi eksplisit (kolisi pernah terjadi 2026-12-23).
SELECT setval('"public"."UtlGroupMenu_Id_seq"', (SELECT max("Id") FROM "UtlGroupMenu"), true);
SELECT setval('"public"."UtlGroup_Id_seq"', (SELECT max("Id") FROM "UtlGroup"), true);

-- ----------------------------------------------------------------------------
-- 5. Verifikasi.
-- ----------------------------------------------------------------------------
SELECT g."Id", g."Code", g."Name",
       count(gm."Id") FILTER (WHERE m."Code" = 'WAD' OR m."Code" LIKE 'WAD!_%' ESCAPE '!') AS menu_wad,
       count(gm."Id") AS menu_total,
       count(*) FILTER (WHERE gm."CanCreate") AS input,
       count(*) FILTER (WHERE gm."CanUpdate") AS ubah,
       count(*) FILTER (WHERE gm."CanDelete") AS hapus,
       count(*) FILTER (WHERE gm."CanApprove") AS approve,
       count(*) FILTER (WHERE gm."CanExport") AS unduh,
       (SELECT count(*) FROM "UtlUser" u WHERE u."GroupId" = g."Id" AND u."Active") AS akun
FROM "UtlGroup" g
LEFT JOIN "UtlGroupMenu" gm ON gm."GroupId" = g."Id"
LEFT JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE g."Code" IN ('PETUGAS_WM','PETUGAS_WASTE_MANAGEMENT','SURVEYOR_WAD','STAFF_WAD',
                   'ASSISTANT_WAD','ADMIN_WAD','ANALIS_WAD','MANAGER_WAD','IOT_ENGINEER')
GROUP BY g."Id", g."Code", g."Name"
ORDER BY g."Id";

SELECT "GroupId", "MenuId", count(*) AS duplikat
FROM "UtlGroupMenu" GROUP BY 1,2 HAVING count(*) > 1;

-- Tidak ada grant yang boleh menggantung pada menu nonaktif.
SELECT count(*) AS grant_menu_nonaktif
FROM "UtlGroupMenu" gm JOIN "UtlMenu" m ON m."Id" = gm."MenuId"
WHERE NOT m."Active";

COMMIT;
