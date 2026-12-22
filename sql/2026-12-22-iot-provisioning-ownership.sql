-- 2026-12-22 — provisioning klaim, rotasi kunci, kepemilikan perangkat,
-- dan status paket firmware. Idempoten; aman dijalankan berulang.

ALTER TABLE "MstIotDeviceAgent"
    ADD COLUMN IF NOT EXISTS "ChipId" varchar(64) NULL,
    ADD COLUMN IF NOT EXISTS "MacAddress" varchar(64) NULL,
    ADD COLUMN IF NOT EXISTS "OwnerType" varchar(64) NULL,
    ADD COLUMN IF NOT EXISTS "OwnerId" varchar(128) NULL,
    ADD COLUMN IF NOT EXISTS "OwnerLabel" varchar(200) NULL;

ALTER TABLE "MstIotFirmwarePackage"
    ADD COLUMN IF NOT EXISTS "Status" varchar(32) NOT NULL DEFAULT 'Active';

UPDATE "MstIotFirmwarePackage"
SET "Status" = 'Active'
WHERE "Status" IS NULL OR btrim("Status") = '';

CREATE TABLE IF NOT EXISTS "TrnIotDeviceAssignment" (
    "Id" uuid PRIMARY KEY,
    "DeviceAgentId" uuid NOT NULL,
    "OwnerType" varchar(64) NOT NULL,
    "OwnerId" varchar(128) NULL,
    "OwnerLabel" varchar(200) NOT NULL,
    "Notes" varchar(500) NULL,
    "CreatedBy" varchar(128) NULL,
    "StartedAt" timestamptz NOT NULL,
    "EndedAt" timestamptz NULL,
    CONSTRAINT "FK_TrnIotDeviceAssignment_MstIotDeviceAgent"
        FOREIGN KEY ("DeviceAgentId") REFERENCES "MstIotDeviceAgent" ("Id") ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS "IX_TrnIotDeviceAssignment_DeviceAgentId_StartedAt"
    ON "TrnIotDeviceAssignment" ("DeviceAgentId", "StartedAt");

CREATE TABLE IF NOT EXISTS "TrnIotProvisioningClaim" (
    "Id" uuid PRIMARY KEY,
    "DeviceAgentId" uuid NOT NULL,
    "CodePrefix" varchar(32) NOT NULL,
    "Salt" bytea NOT NULL,
    "CodeHash" bytea NOT NULL,
    "CreatedBy" varchar(128) NULL,
    "CreatedAt" timestamptz NOT NULL,
    "ExpiresAt" timestamptz NOT NULL,
    "UsedAt" timestamptz NULL,
    "RevokedAt" timestamptz NULL,
    CONSTRAINT "FK_TrnIotProvisioningClaim_MstIotDeviceAgent"
        FOREIGN KEY ("DeviceAgentId") REFERENCES "MstIotDeviceAgent" ("Id") ON DELETE CASCADE
);

CREATE UNIQUE INDEX IF NOT EXISTS "IX_TrnIotProvisioningClaim_CodePrefix"
    ON "TrnIotProvisioningClaim" ("CodePrefix");

CREATE INDEX IF NOT EXISTS "IX_TrnIotProvisioningClaim_DeviceAgentId_ExpiresAt"
    ON "TrnIotProvisioningClaim" ("DeviceAgentId", "ExpiresAt");
