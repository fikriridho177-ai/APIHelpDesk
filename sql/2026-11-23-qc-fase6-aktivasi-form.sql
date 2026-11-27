-- Setelah tabel, API, dan frontend Fase 6 terpasang serta uji rilis lulus.
-- Jalankan dalam satu transaksi. Isi CompanyId PKBPayroll RSTM lewat Master QC.
BEGIN;
DO $$
BEGIN
    IF to_regclass('"vwQcPlNenasRekap"') IS NULL OR to_regclass('"vwQcHormonNenasRekap"') IS NULL
       OR to_regclass('"vwQcPemupukanKelapaRekap"') IS NULL OR to_regclass('"vwQcPanenKelapaRekap"') IS NULL
       OR to_regclass('"vwQcTebasSanitasiRekap"') IS NULL OR to_regclass('"vwQcPupukTaburRekap"') IS NULL
       OR to_regclass('"vwQcPupukDasarRekap"') IS NULL OR to_regclass('"vwQcPupukPowerRekap"') IS NULL
       OR to_regclass('"vwQcInventarisKelapaRekap"') IS NULL OR to_regclass('"vwQcPengirimanNenasRekap"') IS NULL THEN
        RAISE EXCEPTION 'Aktivasi ditolak karena view Fase 6 belum lengkap.';
    END IF;
END $$;

WITH latest AS (
    SELECT DISTINCT ON ("Code") "Id", "Code", "CompanyId"
    FROM "MstQcForm"
    WHERE "Code" IN ('QC-PL-NNS','QC-HORMON-NNS','QC-PEMUPUKAN-KLP','QC-PANEN-KLP-RSTM',
                     'QC-PUPUK-DASAR-NNS','QC-PUPUK-POWER-NNS','QC-PENGIRIMAN-NNS')
    ORDER BY "Code", "Version" DESC, "Id" DESC
)
UPDATE "MstQcForm" f
SET "Active" = true
FROM latest
WHERE f."Id" = latest."Id" AND NOT f."Active"
  AND (latest."Code" <> 'QC-PANEN-KLP-RSTM' OR latest."CompanyId" IS NOT NULL);

COMMIT;
