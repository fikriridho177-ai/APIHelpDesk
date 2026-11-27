BEGIN;
DO $$
DECLARE
    form_id int;
    approved bigint;
    pending bigint;
    today date := (CURRENT_TIMESTAMP AT TIME ZONE 'Asia/Jakarta')::date;
BEGIN
    SELECT "Id" INTO form_id FROM "MstQcForm" WHERE "Code" = 'QC-HORMON-NNS' ORDER BY "Id" DESC LIMIT 1;
    IF form_id IS NULL THEN
        INSERT INTO "MstQcForm" ("Code", "Name", "Commodity", "Version", "Active", "CreatedAt")
        VALUES ('QC-HORMON-NNS', 'Hormon Nenas Uji', 'NANAS', 1, false, now()) RETURNING "Id" INTO form_id;
    END IF;
    INSERT INTO "MstQcPersil" ("Sumber","PersilId","PersilKode","Komoditas","WilayahKode","Active","SyncedAt","CreatedAt")
    VALUES ('RSUP_NANAS','QC7-UJI-A','QC7-UJI-A','NANAS','QC7-UJI',true,now(),now()),
           ('RSUP_NANAS','QC7-UJI-B','QC7-UJI-B','NANAS','QC7-UJI',true,now(),now());
    INSERT INTO "TrnQcInspection" ("FormId","InspectionDate","Status","Commodity","WilayahKode","PersilSumber","PersilId","PersilKode","CurrentApprovalLevel","Revision","CreatedAt")
    VALUES (form_id,DATE '2026-10-16','APPROVED','NANAS','QC7-UJI','RSUP_NANAS','QC7-UJI-A','QC7-UJI-A',4,0,now())
    RETURNING "Id" INTO approved;
    INSERT INTO "TrnQcInspection" ("FormId","InspectionDate","Status","Commodity","WilayahKode","PersilSumber","PersilId","PersilKode","CurrentApprovalLevel","Revision","CreatedAt")
    VALUES (form_id,DATE '2026-10-17','SUBMITTED','NANAS','QC7-UJI','RSUP_NANAS','QC7-UJI-B','QC7-UJI-B',2,0,now())
    RETURNING "Id" INTO pending;
    INSERT INTO "TrnQcInspSampelHormonNenas"
        ("InspectionId","RowNo","NomorJalur","JumlahPohon","TidakBerbunga","Umur60to79","Umur80to99","Umur100to119","UmurOver120")
    VALUES (approved,1,'UJI-1',40,2,1,2,3,4), (approved,2,'UJI-2',50,1,0,2,0,0);
    INSERT INTO "TrnQcApproval" ("InspectionId","Level","Revision","Action","Status","CreatedAt")
    VALUES (pending,2,0,'','PENDING', CURRENT_TIMESTAMP - interval '4 days');
    INSERT INTO "TrnQcFinding" ("InspectionId","Description","Severity","Status","TargetDate","CreatedAt")
    VALUES (approved,'Temuan uji','MINOR','OPEN',today - 2,CURRENT_TIMESTAMP - interval '5 days');

    IF (SELECT "PersenNonSpec" FROM "vwQcRekapWilayahBulanan"
        WHERE "PeriodYear" = 2026 AND "PeriodMonth" = 10 AND "PersilKode" = 'QC7-UJI-A') IS DISTINCT FROM 16.67::numeric
       OR EXISTS (SELECT 1 FROM "vwQcRekapWilayahBulanan" WHERE "PersilKode" = 'QC7-UJI-B') THEN
        RAISE EXCEPTION 'Rekap non-spec atau status final tidak sesuai.';
    END IF;
    IF (SELECT COUNT(*) FROM "vwQcCoverage" WHERE "PeriodYear" = 2026 AND "PeriodMonth" = 10
        AND "WilayahKode" = 'QC7-UJI' AND "SudahDiinspeksi") <> 1
       OR (SELECT COUNT(*) FROM "vwQcCoverage" WHERE "PeriodYear" = 2026 AND "PeriodMonth" = 11
        AND "WilayahKode" = 'QC7-UJI' AND NOT "SudahDiinspeksi") <> 2 THEN
        RAISE EXCEPTION 'Cakupan persil tidak sesuai.';
    END IF;
    IF (SELECT "UmurHari" FROM "vwQcApprovalPending" WHERE "InspectionId" = pending) IS DISTINCT FROM 4
       OR (SELECT "TerlambatHari" FROM "vwQcFindingAging" WHERE "InspectionId" = approved) IS DISTINCT FROM 2 THEN
        RAISE EXCEPTION 'Aging persetujuan atau temuan tidak sesuai.';
    END IF;
END $$;
ROLLBACK;
