-- ============================================================================
-- Portal WAD Operasional: tabel TrnWadWorkOrder + TrnWadWorkOrderHistory
-- Target database : helpdeskasd (PostgreSQL, skema public)
-- Tanggal         : 2026-12-14
-- Spec            : docs/superpowers/specs/2026-12-14-wad-operational-portal-design.md
--
-- Desain:
--   Work order hanya mengorkestrasi pekerjaan (siapa, apa, kapan, status).
--   Nilai lapangan tetap pada tabel operasional yang sudah ada
--   (TrnWadReport, MstWadBangunanAir, TrnWadSubsiden, TrnWadSipon,
--   TrnWadLahanTergenang, TrnWadOverflowLog) dan ditunjuk lewat
--   "ResultType"/"ResultId", sehingga tidak ada duplikasi data.
--
-- Sifat skrip: idempotent, aman dijalankan ulang. Kalau tabel sudah ada tapi
-- kolomnya tidak lengkap (skema parsial dari percobaan sebelumnya), skrip
-- berhenti dengan error, bukan menciptakan tabel kedua yang berbeda bentuk.
-- ============================================================================

BEGIN;

/* =========================================================
   0. Perbaikan kolom untuk tabel yang dibuat versi skrip
      sebelumnya (RowVersion dipakai sebagai optimistic lock).
========================================================= */
ALTER TABLE IF EXISTS "TrnWadWorkOrder"
    ADD COLUMN IF NOT EXISTS "RowVersion" BIGINT NOT NULL DEFAULT 0;

/* =========================================================
   0b. Penjaga skema parsial
========================================================= */
DO $$
DECLARE
    expected_cols text[] := ARRAY[
        'Id','Title','Description','WorkType','Priority','Status','Wilayah',
        'LocationText','Latitude','Longitude','ObjectId','AssigneeUserId','AssigneeName',
        'CreatedByUserId','CreatedByName','DueDate','StartedAt','SubmittedAt','VerifiedAt',
        'VerifiedByUserId','VerifiedByName','ReturnReason','ResultType','ResultId',
        'SubmitRequestId','RowVersion','CreatedAt','UpdatedAt'
    ];
    missing text;
BEGIN
    IF to_regclass('public."TrnWadWorkOrder"') IS NOT NULL THEN
        SELECT string_agg(c, ', ' ORDER BY c) INTO missing
        FROM unnest(expected_cols) AS c
        WHERE NOT EXISTS (
            SELECT 1 FROM information_schema.columns
            WHERE table_schema = 'public'
              AND table_name = 'TrnWadWorkOrder'
              AND column_name = c
        );

        IF missing IS NOT NULL THEN
            RAISE EXCEPTION
                'TrnWadWorkOrder sudah ada tetapi kolom berikut hilang: %', missing
                USING HINT = 'Periksa kondisi DB sebelum menjalankan skrip ini lagi.';
        END IF;
    END IF;
END $$;

/* =========================================================
   1. TrnWadWorkOrder
========================================================= */
CREATE TABLE IF NOT EXISTS "TrnWadWorkOrder" (
    "Id"               BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    "Title"            VARCHAR(200) NOT NULL,
    "Description"      TEXT,
    "WorkType"         VARCHAR(30)  NOT NULL,
    "Priority"         VARCHAR(10)  NOT NULL DEFAULT 'NORMAL',
    "Status"           VARCHAR(30)  NOT NULL DEFAULT 'DRAFT',
    "Wilayah"          VARCHAR(100),
    "LocationText"     VARCHAR(200),
    "Latitude"         NUMERIC(10,6),
    "Longitude"        NUMERIC(10,6),
    "ObjectId"         INTEGER,
    "AssigneeUserId"   INTEGER,
    "AssigneeName"     VARCHAR(150),
    "CreatedByUserId"  INTEGER NOT NULL,
    "CreatedByName"    VARCHAR(150) NOT NULL,
    "DueDate"          DATE,
    "StartedAt"        TIMESTAMPTZ,
    "SubmittedAt"      TIMESTAMPTZ,
    "VerifiedAt"       TIMESTAMPTZ,
    "VerifiedByUserId" INTEGER,
    "VerifiedByName"   VARCHAR(150),
    "ReturnReason"     VARCHAR(500),
    "ResultType"       VARCHAR(30),
    "ResultId"         BIGINT,
    "SubmitRequestId"  UUID,
    "RowVersion"       BIGINT NOT NULL DEFAULT 0,
    "CreatedAt"        TIMESTAMPTZ NOT NULL DEFAULT now(),
    "UpdatedAt"        TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT "FK_TrnWadWorkOrder_MstWadObject"
        FOREIGN KEY ("ObjectId") REFERENCES "MstWadObject"("Id") ON DELETE RESTRICT
);

COMMENT ON TABLE "TrnWadWorkOrder" IS
    'Pekerjaan lapangan WAD: penugasan, tenggat, status, dan tautan hasil pencatatan.';

/* =========================================================
   2. TrnWadWorkOrderHistory (append-only)
========================================================= */
CREATE TABLE IF NOT EXISTS "TrnWadWorkOrderHistory" (
    "Id"          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    "WorkOrderId" BIGINT NOT NULL,
    "FromStatus"  VARCHAR(30),
    "ToStatus"    VARCHAR(30) NOT NULL,
    "ActorUserId" INTEGER,
    "ActorName"   VARCHAR(150) NOT NULL,
    "Note"        VARCHAR(500),
    "CreatedAt"   TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT "FK_TrnWadWorkOrderHistory_TrnWadWorkOrder"
        FOREIGN KEY ("WorkOrderId") REFERENCES "TrnWadWorkOrder"("Id") ON DELETE RESTRICT
);

COMMENT ON TABLE "TrnWadWorkOrderHistory" IS
    'Jejak audit perpindahan status work order. Tidak diubah atau dihapus lewat API.';

/* =========================================================
   3. Check constraint (nilai katalog harus sama dengan
      WadWorkOrderStatus / Priority / Type / ResultType di C#)
========================================================= */
DO $$
DECLARE
    c RECORD;
BEGIN
    FOR c IN
        SELECT * FROM (VALUES
            ('CK_TrnWadWorkOrder_Status',
             '"Status" IN (''DRAFT'',''DITUGASKAN'',''DIKERJAKAN'',''MENUNGGU_VERIFIKASI'',''PERLU_REVISI'',''SELESAI'',''DIBATALKAN'')'),
            ('CK_TrnWadWorkOrder_Priority',
             '"Priority" IN (''RENDAH'',''NORMAL'',''TINGGI'',''KRITIS'')'),
            ('CK_TrnWadWorkOrder_WorkType',
             '"WorkType" IN (''TMAT_TMAK'',''CURAH_HUJAN'',''BANGUNAN_AIR'',''SUBSIDEN'',''SIPON'',''LAHAN_TERGENANG'',''LAINNYA'')'),
            ('CK_TrnWadWorkOrder_ResultType',
             '"ResultType" IS NULL OR "ResultType" IN (''REPORT'',''BANGUNAN'',''SUBSIDEN'',''SIPON'',''GENANGAN'',''OVERFLOW'')'),
            -- PERLU_REVISI tanpa alasan membuat petugas tidak tahu apa yang harus
            -- diperbaiki, jadi alasan wajib di level database, bukan hanya API.
            ('CK_TrnWadWorkOrder_ReturnReason',
             '"Status" <> ''PERLU_REVISI'' OR length(btrim(coalesce("ReturnReason", ''''))) > 0'),
            ('CK_TrnWadWorkOrder_ResultPair',
             '("ResultType" IS NULL AND "ResultId" IS NULL)
              OR ("ResultType" IS NOT NULL AND "ResultId" IS NOT NULL)')
        ) AS t(conname, predicate)
    LOOP
        -- Drop lalu tambah ulang: kalau daftar katalog di C# bertambah (mis.
        -- ResultType OVERFLOW), skrip yang dijalankan ulang benar-benar
        -- menyamakan constraint, bukan diam-diam mempertahankan daftar lama.
        EXECUTE format('ALTER TABLE public.%I DROP CONSTRAINT IF EXISTS %I',
                       'TrnWadWorkOrder', c.conname);
        EXECUTE format('ALTER TABLE public.%I ADD CONSTRAINT %I CHECK (%s)',
                       'TrnWadWorkOrder', c.conname, c.predicate);
    END LOOP;
END $$;

/* =========================================================
   4. Index
========================================================= */
-- Antrean dashboard: "Tugas Saya" dan daftar prioritas.
CREATE INDEX IF NOT EXISTS "IX_TrnWadWorkOrder_AssigneeUserId_Status"
    ON "TrnWadWorkOrder" ("AssigneeUserId", "Status");

CREATE INDEX IF NOT EXISTS "IX_TrnWadWorkOrder_Status_DueDate"
    ON "TrnWadWorkOrder" ("Status", "DueDate");

CREATE INDEX IF NOT EXISTS "IX_TrnWadWorkOrder_ObjectId"
    ON "TrnWadWorkOrder" ("ObjectId");

CREATE UNIQUE INDEX IF NOT EXISTS "UX_TrnWadWorkOrder_SubmitRequestId"
    ON "TrnWadWorkOrder" ("SubmitRequestId")
    WHERE "SubmitRequestId" IS NOT NULL;

-- Urutan prioritas dashboard (KRITIS dulu, tenggat paling dekat dulu).
CREATE INDEX IF NOT EXISTS "IX_TrnWadWorkOrder_Dashboard"
    ON "TrnWadWorkOrder" ("Priority" DESC, "DueDate" NULLS LAST)
    WHERE "Status" NOT IN ('SELESAI','DIBATALKAN');

CREATE INDEX IF NOT EXISTS "IX_TrnWadWorkOrderHistory_WorkOrderId_CreatedAt"
    ON "TrnWadWorkOrderHistory" ("WorkOrderId", "CreatedAt" DESC);

/* =========================================================
   5. Verifikasi
========================================================= */
SELECT 'TrnWadWorkOrder' AS tabel, count(*) AS kolom
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'TrnWadWorkOrder'
UNION ALL
SELECT 'TrnWadWorkOrderHistory', count(*)
FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'TrnWadWorkOrderHistory'
UNION ALL
SELECT 'check_constraint', count(*)
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace
  AND conname LIKE 'CK_TrnWadWorkOrder_%';

COMMIT;

-- ============================================================================
-- ROLLBACK
-- Data pekerjaan adalah catatan operasional; jangan dijatuhkan tanpa alasan.
-- Kalau perlu membuang tabelnya (mis. lingkungan uji lokal), jalankan:
-- BEGIN;
-- DROP TABLE IF EXISTS "TrnWadWorkOrderHistory";
-- DROP TABLE IF EXISTS "TrnWadWorkOrder";
-- COMMIT;
-- ============================================================================
