-- ============================================================================
-- Penyeragaman nama tabel HelpDesk-ASD (tahap 2): History, IoT, WAD, MstQcNumberSeq
-- Pola: Mst + Modul + Nama / Utl + Modul + Nama / Trn + Modul + Nama
-- Database target: PostgreSQL helpdeskasd, schema public.
--
-- Aturan:
--  - Rename tabel secara langsung (ALTER TABLE ... RENAME TO). Tanpa DROP,
--    tanpa CREATE ulang, tanpa memindahkan baris.
--  - Idempotent: bila nama baru sudah dipakai dan nama lama tidak ada, dilewati.
--  - Bila nama lama dan nama baru sama-sama ada, transaksi dibatalkan (RAISE).
--  - Tabel backup IotCleanupBackup_20261124_* TIDAK disentuh.
--  - Tabel WebGIS (app.layers / gis.layer_* di database terpisah) TIDAK disentuh.
--  - View VwLynRequestMonitoring dan VwQcApprovalPending tetap bekerja tanpa
--    perubahan karena PostgreSQL melacak dependensi view berdasarkan OID.
--  - Nama sequence/index/constraint turunan diganti best-effort (hanya bila nama
--    mengandung nama tabel lama persis dan panjangnya <= 63 karakter), sama
--    seperti sql/2026-11-18_rename_tables_category_prefix.sql. Default kolom
--    serial otomatis mengikuti sequence yang di-rename.
--  - Tidak ada GRANT eksplisit pada tabel-tabel ini (relacl kosong), jadi tidak
--    ada hak akses yang perlu disesuaikan.
--
-- JANGAN jalankan pada database produksi tanpa:
--   1) backup terlebih dahulu, 2) deploy kode yang memakai nama baru bersamaan,
--   3) jendela pemeliharaan (tabel dikunci ACCESS EXCLUSIVE sesaat).
-- ============================================================================

BEGIN;
SET LOCAL lock_timeout = '10s';
SELECT pg_advisory_xact_lock(20261126, 1);

CREATE TEMP TABLE tmp_renamed_pairs(old_name text, new_name text) ON COMMIT DROP;

DO $$
DECLARE
  r record;
  kind "char";
BEGIN
  FOR r IN
    SELECT * FROM (VALUES
      -- Urutan: nama yang mengandung nama lain didahulukan (terpanjang lebih dulu)
      -- agar penggantian nama turunan (sequence/index/constraint) tidak salah.
      ('trx_wad_subsiden_foto',       'TrnWadSubsidenFoto'),
      ('trx_wad_log_overflow_foto',   'TrnWadOverflowLogFoto'),
      ('trx_wad_lahan_tergenang',     'TrnWadLahanTergenang'),
      ('trx_wad_log_overflow',        'TrnWadOverflowLog'),
      ('trx_wad_subsiden',            'TrnWadSubsiden'),
      ('trx_wad_sipon',               'TrnWadSipon'),
      ('mst_wad_bangunan_air',        'MstWadBangunanAir'),
      ('WadReportPhoto',              'TrnWadReportPhoto'),
      ('WadReport',                   'TrnWadReport'),
      ('WadObject',                   'MstWadObject'),
      ('HistoryQcInspection',         'TrnQcInspectionHistory'),
      ('HistoryLynRequestLog',        'TrnLynRequestLog'),
      ('HistorySnsLog',               'TrnSnsLog'),
      ('IotDeviceConfiguration',      'UtlIotDeviceConfiguration'),
      ('IotDeviceCredential',         'UtlIotDeviceCredential'),
      ('IotParameterThreshold',       'UtlIotParameterThreshold'),
      ('IotActivityEvent',            'TrnIotActivityEvent'),
      ('IotDeviceAgent',              'MstIotDeviceAgent'),
      ('IotDeviceReport',             'TrnIotDeviceReport'),
      ('IotDeviceSensor',             'MstIotDeviceSensor'),
      ('IotFirmwarePackage',          'MstIotFirmwarePackage'),
      ('IotOtaEvent',                 'TrnIotOtaEvent'),
      ('IotOtaJob',                   'TrnIotOtaJob'),
      ('IotSensorType',               'MstIotSensorType'),
      ('MstQcNumberSeq',              'UtlQcNumberSeq')
    ) AS v(old_name, new_name)
  LOOP
    SELECT c.relkind INTO kind
    FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relname = r.old_name
      AND c.relkind IN ('r', 'p', 'v', 'm');

    IF kind IS NULL THEN
      IF EXISTS (
        SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public' AND c.relname = r.new_name
          AND c.relkind IN ('r', 'p', 'v', 'm')
      ) THEN
        RAISE NOTICE 'Lewati %: sudah memakai nama %', r.old_name, r.new_name;
      ELSE
        RAISE NOTICE 'Lewati %: tidak ditemukan', r.old_name;
      END IF;
      CONTINUE;
    END IF;

    IF EXISTS (
      SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public' AND c.relname = r.new_name
        AND c.relkind IN ('r', 'p', 'v', 'm')
    ) THEN
      RAISE EXCEPTION 'Rename dibatalkan: % dan % sama-sama ada', r.old_name, r.new_name;
    END IF;

    IF kind <> 'r' THEN
      RAISE EXCEPTION 'Objek % bertipe % dan tidak dapat di-rename otomatis', r.old_name, kind;
    END IF;

    EXECUTE format('ALTER TABLE public.%I RENAME TO %I', r.old_name, r.new_name);

    INSERT INTO tmp_renamed_pairs(old_name, new_name) VALUES (r.old_name, r.new_name);
  END LOOP;
END $$;

-- Nama sequence/index/constraint tidak ikut berubah saat tabel di-rename.
-- Ganti nama objek turunan secara best-effort agar konsisten dengan nama tabel baru.
DO $$
DECLARE
  r record;
  obj record;
  new_name text;
BEGIN
  FOR r IN SELECT p.old_name, p.new_name FROM tmp_renamed_pairs p
  LOOP
    IF NOT EXISTS (
      SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public' AND c.relname = r.new_name AND c.relkind = 'r'
    ) THEN
      CONTINUE;
    END IF;

    FOR obj IN
      SELECT c.relname AS name
      FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public' AND c.relkind = 'S'
        AND position(r.old_name in c.relname) > 0
        AND position(r.new_name in c.relname) = 0
    LOOP
      new_name := replace(obj.name, r.old_name, r.new_name);
      IF length(new_name) <= 63 AND to_regclass(format('public.%I', new_name)) IS NULL THEN
        EXECUTE format('ALTER SEQUENCE public.%I RENAME TO %I', obj.name, new_name);
      END IF;
    END LOOP;

    FOR obj IN
      SELECT c.relname AS name
      FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public' AND c.relkind IN ('i', 'I')
        AND position(r.old_name in c.relname) > 0
        AND position(r.new_name in c.relname) = 0
    LOOP
      new_name := replace(obj.name, r.old_name, r.new_name);
      IF length(new_name) <= 63 AND to_regclass(format('public.%I', new_name)) IS NULL THEN
        EXECUTE format('ALTER INDEX public.%I RENAME TO %I', obj.name, new_name);
      END IF;
    END LOOP;

    FOR obj IN
      SELECT con.conname AS name, con.conrelid
      FROM pg_constraint con
      JOIN pg_class c ON c.oid = con.conrelid
      JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public'
        AND position(r.old_name in con.conname) > 0
        AND position(r.new_name in con.conname) = 0
    LOOP
      new_name := replace(obj.name, r.old_name, r.new_name);
      IF new_name <> obj.name AND length(new_name) <= 63 AND NOT EXISTS (
        SELECT 1 FROM pg_constraint x WHERE x.conrelid = obj.conrelid AND x.conname = new_name
      ) THEN
        EXECUTE format('ALTER TABLE %s RENAME CONSTRAINT %I TO %I', obj.conrelid::regclass, obj.name, new_name);
      END IF;
    END LOOP;
  END LOOP;
END $$;

COMMIT;

-- ============================================================================
-- Verifikasi setelah menjalankan (contoh). Jumlah baris harus SAMA dengan
-- jumlah yang dicatat sebelum rename (tidak ada baris yang berpindah/hilang):
--
--   SELECT count(*) FROM public."TrnWadOverflowLog";   -- bandingkan dgn catatan sebelum rename
--   SELECT count(*) FROM public."MstWadObject";        -- idem
--   SELECT count(*) FROM public."MstIotDeviceAgent";   -- idem
--   \d public."TrnWadOverflowLog"
--   SELECT * FROM public."VwLynRequestMonitoring" LIMIT 1;   -- view tetap bekerja
--   SELECT * FROM public."VwQcApprovalPending" LIMIT 1;      -- view tetap bekerja
--
-- Rollback: jalankan sql/2026-11-26-rename-tables-mst-utl-trn-rollback.sql
-- (bersama rollback kode yang memakai nama baru).
-- ============================================================================
