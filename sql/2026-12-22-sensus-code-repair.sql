BEGIN;

DO $check$
BEGIN
    IF current_database() <> 'helpdeskasd' THEN
        RAISE EXCEPTION 'Perbaikan kolom Code Sensus hanya untuk helpdeskasd.';
    END IF;
END $check$;

ALTER TABLE "MstHpt" ADD COLUMN IF NOT EXISTS "Code" varchar(30);
ALTER TABLE "MstHptParameter" ADD COLUMN IF NOT EXISTS "Code" varchar(30);

UPDATE "MstHpt" AS t
SET "Code" = v.code
FROM (VALUES
    (1, 'PLASISPA'),
    (2, 'ULAT_API'),
    (3, 'KUMBANG'),
    (4, 'GANODERMA'),
    (5, 'HPT_LAIN'),
    (6, 'KELAPA'),
    (13, 'RAYAP'),
    (14, 'TEST'),
    (15, 'TEST2'),
    (16, 'ULAT_KANTONG'),
    (17, 'TIRATHABA'),
    (18, 'HELMINTHOSPORIUM'),
    (19, 'FUSARIUM'),
    (20, 'BUSUK_PUCUK'),
    (21, 'CURVULARIA'),
    (22, 'PESTALOTIA')
) AS v(id, code)
WHERE t."Id" = v.id
  AND (t."Code" IS NULL OR btrim(t."Code") = '');

UPDATE "MstHptParameter" AS t
SET "Code" = v.code
FROM (VALUES
    (1, 'DAUN_RUSAK'),
    (2, 'JML_HAMA'),
    (3, 'STADIA'),
    (4, 'JML_ULAT'),
    (5, 'TEMPAT_BIAK'),
    (6, 'PUCUK_SERANG'),
    (7, 'BADAN_BUAH'),
    (8, 'STADIUM'),
    (9, 'INTENSITAS'),
    (10, 'NAMA_HPT'),
    (11, 'JML_BUAH'),
    (12, 'POKOK_SISIP'),
    (13, 'POKOK_MATI'),
    (14, 'POKOK_HIDUP'),
    (19, 'FASE'),
    (20, 'KERUSAKAN'),
    (21, 'KET'),
    (22, 'NO_JALUR'),
    (23, 'NO_POHON'),
    (24, 'CATATAN_POKOK'),
    (25, 'NO_JALUR'),
    (26, 'NO_POHON'),
    (27, 'CATATAN_POKOK'),
    (28, 'JENIS_ULAT'),
    (29, 'TELUR'),
    (30, 'ULAT_KECIL'),
    (31, 'ULAT_BESAR'),
    (32, 'ULAT_MATI'),
    (33, 'PUPA_HIDUP'),
    (34, 'PUPA_KOSONG_MATI'),
    (35, 'NO_PELEPAH'),
    (38, 'JML_ULAT')
) AS v(id, code)
WHERE t."Id" = v.id
  AND (t."Code" IS NULL OR btrim(t."Code") = '');

DO $verify$
BEGIN
    IF EXISTS (SELECT 1 FROM "MstHpt" WHERE "Code" IS NULL OR btrim("Code") = '') THEN
        RAISE EXCEPTION 'Masih ada MstHpt tanpa Code.';
    END IF;
    IF EXISTS (SELECT 1 FROM "MstHptParameter" WHERE "Code" IS NULL OR btrim("Code") = '') THEN
        RAISE EXCEPTION 'Masih ada MstHptParameter tanpa Code.';
    END IF;
END $verify$;

ALTER TABLE "MstHpt" ALTER COLUMN "Code" SET NOT NULL;
ALTER TABLE "MstHptParameter" ALTER COLUMN "Code" SET NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS "SnsJenis_Code_key" ON "MstHpt" ("Code");
CREATE UNIQUE INDEX IF NOT EXISTS "UQ_MstHptParameter_Jenis_Code" ON "MstHptParameter" ("JenisId", "Code");

COMMIT;
