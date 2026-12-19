BEGIN;

DO $check$
BEGIN
    IF current_database() <> 'helpdeskasd' THEN
        RAISE EXCEPTION 'Skrip workflow GIS hanya boleh dijalankan pada helpdeskasd.';
    END IF;
END $check$;

ALTER TABLE "TrnGisLayerEdit" ADD COLUMN IF NOT EXISTS "BatchId" uuid;
CREATE INDEX IF NOT EXISTS "IX_TrnGisLayerEdit_BatchId"
    ON "TrnGisLayerEdit" ("BatchId") WHERE "BatchId" IS NOT NULL;

ALTER TABLE "TrnLynRequestLog"
    ADD COLUMN IF NOT EXISTS "GisEditId" bigint,
    ADD COLUMN IF NOT EXISTS "GisCompany" text;
ALTER TABLE "TrnLynRequestLog"
    ALTER COLUMN "Action" TYPE varchar(50);
CREATE INDEX IF NOT EXISTS "IX_TrnLynRequestLog_GisEditId"
    ON "TrnLynRequestLog" ("GisEditId") WHERE "GisEditId" IS NOT NULL;

-- Shared read receipts for GIS and RNA. Their source logs remain separate.
CREATE TABLE IF NOT EXISTS "TrnWorkflowNoticeRead" (
    "UserId" integer NOT NULL,
    "Stream" text NOT NULL,
    "EventId" bigint NOT NULL,
    PRIMARY KEY ("UserId", "Stream", "EventId")
);

-- Preserve events and read receipts from installations of the previous script.
-- Imported IDs are negative so they do not consume the service log sequence.
DO $migration$
BEGIN
    IF to_regclass('"TrnGisWorkflowEvent"') IS NOT NULL THEN
        WITH copied AS (
            INSERT INTO "TrnLynRequestLog"
                ("Id", "RequestId", "UserId", "GisEditId", "GisCompany", "Action", "Note", "CreatedAt")
                OVERRIDING SYSTEM VALUE
            SELECT -event."Id", ticket."Id", actor."Id", edit."Id", event."Company",
                'GIS_' || event."Kind", event."Title", event."OccurredAt"
            FROM "TrnGisWorkflowEvent" event
            JOIN "TrnGisLayerEdit" edit ON edit."Id" = event."EditId"
            JOIN "TrnLynRequest" ticket ON ticket."Id" = edit."TicketId"
            JOIN "UtlUser" actor ON actor."Id" = event."OwnerId"
            ON CONFLICT ("Id") DO NOTHING
            RETURNING "Id"
        )
        INSERT INTO "TrnWorkflowNoticeRead" ("UserId", "Stream", "EventId")
        SELECT receipt."UserId", 'GIS_TICKET', copied."Id"
        FROM "TrnWorkflowNoticeRead" receipt
        JOIN copied ON receipt."EventId" = -copied."Id"
        WHERE receipt."Stream" = 'GIS'
        ON CONFLICT DO NOTHING;
    END IF;
END $migration$;

-- Recover the latest known state for requests created before notices existed.
-- Prior transitions cannot be inferred from the current row.
INSERT INTO "TrnLynRequestLog"
    ("RequestId", "UserId", "GisEditId", "GisCompany", "Action", "ToStatus", "Note", "CreatedAt")
SELECT ticket."Id", actor."Id", edit."Id",
    CASE edit."LayerId"
        WHEN '00000000-0000-4000-8000-0000000000c1' THEN 'RSUPPKB'
        WHEN '00000000-0000-4000-8000-0000000000c2' THEN 'GHS'
        WHEN '00000000-0000-4000-8000-0000000000c3' THEN 'RSTM'
        ELSE CASE company.code WHEN 'RSUP' THEN 'RSUPPKB' ELSE company.code END
    END,
    CASE edit."Status"
        WHEN 'MENUNGGU_PERIKSA' THEN 'GIS_SUBMITTED'
        WHEN 'PERLU_PERBAIKAN' THEN 'GIS_REVISION_REQUIRED'
        WHEN 'DIPUBLIKASIKAN' THEN
            CASE edit."PublishState"
                WHEN 'PUBLISHED' THEN 'GIS_PUBLISHED'
                WHEN 'FAILED' THEN 'GIS_PUBLISH_FAILED'
                ELSE 'GIS_APPROVED'
            END
    END,
    edit."Status", edit."LayerName",
    CASE edit."Status"
        WHEN 'MENUNGGU_PERIKSA' THEN COALESCE(edit."SubmittedAt", edit."UpdatedAt", edit."CreatedAt")
        WHEN 'PERLU_PERBAIKAN' THEN COALESCE(edit."ReviewedAt", edit."UpdatedAt", edit."CreatedAt")
        ELSE COALESCE(edit."UpdatedAt", edit."ReviewedAt", edit."CreatedAt")
    END
FROM "TrnGisLayerEdit" edit
JOIN "TrnLynRequest" ticket ON ticket."Id" = edit."TicketId"
JOIN "UtlUser" actor ON actor."Id" = edit."CreatedByUserId"
CROSS JOIN LATERAL (
    SELECT upper(nullif(btrim(coalesce(edit."Properties"->>'Company', edit."Properties"->>'company')), '')) AS code
) company
WHERE edit."Status" IN ('MENUNGGU_PERIKSA', 'PERLU_PERBAIKAN', 'DIPUBLIKASIKAN')
    AND NOT EXISTS (
        SELECT 1 FROM "TrnLynRequestLog" log WHERE log."GisEditId" = edit."Id"
    );

COMMIT;
