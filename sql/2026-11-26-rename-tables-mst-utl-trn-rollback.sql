-- ============================================================================
-- Rollback penyeragaman nama tabel HelpDesk-ASD (tahap 2): History, IoT, WAD,
-- MstQcNumberSeq. Jalankan HANYA bersama rollback kode yang sudah memakai nama
-- baru (entity mapping, raw SQL, dsb.).
--
-- Tabel backup IotCleanupBackup_20261124_* tidak pernah diubah dan tidak
-- dikembalikan di sini. Tidak ada view kompatibilitas yang dibuat oleh
-- migration rename ini, jadi tidak ada view yang perlu dilepas.
-- ============================================================================

BEGIN;
SET LOCAL lock_timeout = '10s';
SELECT pg_advisory_xact_lock(20261126, 2);

CREATE TEMP TABLE tmp_rollback_pairs(new_name text, old_name text) ON COMMIT DROP;

DO $$
DECLARE
  r record;
  kind "char";
BEGIN
  FOR r IN
    SELECT * FROM (VALUES
      -- Urutan: nama baru yang mengandung nama baru lain didahulukan (terpanjang dulu).
      ('TrnWadSubsidenFoto',          'trx_wad_subsiden_foto'),
      ('TrnWadOverflowLogFoto',       'trx_wad_log_overflow_foto'),
      ('TrnWadLahanTergenang',        'trx_wad_lahan_tergenang'),
      ('TrnWadOverflowLog',           'trx_wad_log_overflow'),
      ('TrnWadSubsiden',              'trx_wad_subsiden'),
      ('TrnWadSipon',                 'trx_wad_sipon'),
      ('MstWadBangunanAir',           'mst_wad_bangunan_air'),
      ('TrnWadReportPhoto',           'WadReportPhoto'),
      ('TrnWadReport',                'WadReport'),
      ('MstWadObject',                'WadObject'),
      ('TrnQcInspectionHistory',      'HistoryQcInspection'),
      ('TrnLynRequestLog',            'HistoryLynRequestLog'),
      ('TrnSnsLog',                   'HistorySnsLog'),
      ('UtlIotDeviceConfiguration',   'IotDeviceConfiguration'),
      ('UtlIotDeviceCredential',      'IotDeviceCredential'),
      ('UtlIotParameterThreshold',    'IotParameterThreshold'),
      ('TrnIotActivityEvent',         'IotActivityEvent'),
      ('MstIotDeviceAgent',           'IotDeviceAgent'),
      ('TrnIotDeviceReport',          'IotDeviceReport'),
      ('MstIotDeviceSensor',          'IotDeviceSensor'),
      ('MstIotFirmwarePackage',       'IotFirmwarePackage'),
      ('TrnIotOtaEvent',              'IotOtaEvent'),
      ('TrnIotOtaJob',                'IotOtaJob'),
      ('MstIotSensorType',            'IotSensorType'),
      ('UtlQcNumberSeq',              'MstQcNumberSeq')
    ) AS v(new_name, old_name)
  LOOP
    SELECT c.relkind INTO kind
    FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
    WHERE n.nspname = 'public' AND c.relname = r.new_name
      AND c.relkind IN ('r', 'p', 'v', 'm');

    IF kind IS NULL THEN
      IF EXISTS (
        SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE n.nspname = 'public' AND c.relname = r.old_name
          AND c.relkind IN ('r', 'p', 'v', 'm')
      ) THEN
        RAISE NOTICE 'Lewati %: sudah memakai nama %', r.new_name, r.old_name;
      ELSE
        RAISE NOTICE 'Lewati %: tidak ditemukan', r.new_name;
      END IF;
      CONTINUE;
    END IF;

    IF EXISTS (
      SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public' AND c.relname = r.old_name
        AND c.relkind IN ('r', 'p', 'v', 'm')
    ) THEN
      RAISE EXCEPTION 'Rollback dibatalkan: % dan % sama-sama ada', r.new_name, r.old_name;
    END IF;

    IF kind <> 'r' THEN
      RAISE EXCEPTION 'Objek % bertipe % dan tidak dapat di-rename otomatis', r.new_name, kind;
    END IF;

    EXECUTE format('ALTER TABLE public.%I RENAME TO %I', r.new_name, r.old_name);

    INSERT INTO tmp_rollback_pairs(new_name, old_name) VALUES (r.new_name, r.old_name);
  END LOOP;
END $$;

-- Kembalikan nama sequence/index/constraint turunan (best-effort, inverse
-- dari penggantian pada migration). Penentuan objek memakai replace():
-- hanya objek yang namanya benar-benar berubah saat nama baru diganti nama
-- lama yang di-rename (nama baru yang menjadi awalan nama baru lain, mis.
-- TrnWadOverflowLog dalam TrnWadOverflowLogFoto, sudah diproses lebih dulu
-- karena urutan terpanjang lebih dulu).
DO $$
DECLARE
  r record;
  obj record;
  old_name text;
BEGIN
  FOR r IN SELECT p.new_name, p.old_name FROM tmp_rollback_pairs p
  LOOP
    IF NOT EXISTS (
      SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public' AND c.relname = r.old_name AND c.relkind = 'r'
    ) THEN
      CONTINUE;
    END IF;

    FOR obj IN
      SELECT c.relname AS name
      FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public' AND c.relkind = 'S'
        AND position(r.new_name in c.relname) > 0
    LOOP
      old_name := replace(obj.name, r.new_name, r.old_name);
      IF old_name <> obj.name AND length(old_name) <= 63 AND to_regclass(format('public.%I', old_name)) IS NULL THEN
        EXECUTE format('ALTER SEQUENCE public.%I RENAME TO %I', obj.name, old_name);
      END IF;
    END LOOP;

    FOR obj IN
      SELECT c.relname AS name
      FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public' AND c.relkind IN ('i', 'I')
        AND position(r.new_name in c.relname) > 0
    LOOP
      old_name := replace(obj.name, r.new_name, r.old_name);
      IF old_name <> obj.name AND length(old_name) <= 63 AND to_regclass(format('public.%I', old_name)) IS NULL THEN
        EXECUTE format('ALTER INDEX public.%I RENAME TO %I', obj.name, old_name);
      END IF;
    END LOOP;

    FOR obj IN
      SELECT con.conname AS name, con.conrelid
      FROM pg_constraint con
      JOIN pg_class c ON c.oid = con.conrelid
      JOIN pg_namespace n ON n.oid = c.relnamespace
      WHERE n.nspname = 'public'
        AND position(r.new_name in con.conname) > 0
    LOOP
      old_name := replace(obj.name, r.new_name, r.old_name);
      IF old_name <> obj.name AND length(old_name) <= 63 AND NOT EXISTS (
        SELECT 1 FROM pg_constraint x WHERE x.conrelid = obj.conrelid AND x.conname = old_name
      ) THEN
        EXECUTE format('ALTER TABLE %s RENAME CONSTRAINT %I TO %I', obj.conrelid::regclass, obj.name, old_name);
      END IF;
    END LOOP;
  END LOOP;
END $$;

COMMIT;

-- ============================================================================
-- Verifikasi setelah rollback: nama tabel kembali seperti semula, mis.
--   SELECT count(*) FROM public.trx_wad_log_overflow;
--   SELECT count(*) FROM public."WadObject";
-- ============================================================================
