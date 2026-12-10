-- Cloud & universal backup destinations (Feature 2, D084). Additive only: two new tables, no existing table changes.
CREATE TABLE "backup_destinations" (
    "id" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "providerId" TEXT NOT NULL,
    "label" TEXT,
    "configEncrypted" TEXT NOT NULL,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "status" TEXT NOT NULL DEFAULT 'PENDING_AUTH',
    "accountLabel" TEXT,
    "lastTestedAt" TIMESTAMP(3),
    "lastTestOk" BOOLEAN,
    "lastError" TEXT,
    "createdByUserId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "backup_destinations_pkey" PRIMARY KEY ("id")
);

CREATE TABLE "backup_remote_copies" (
    "id" TEXT NOT NULL,
    "backupId" TEXT NOT NULL,
    "destinationId" TEXT NOT NULL,
    "remoteRef" TEXT,
    "status" TEXT NOT NULL,
    "error" TEXT,
    "sizeBytes" INTEGER,
    "sha256" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "backup_remote_copies_pkey" PRIMARY KEY ("id")
);

CREATE UNIQUE INDEX "backup_destinations_workspaceId_providerId_key" ON "backup_destinations"("workspaceId", "providerId");
CREATE INDEX "backup_destinations_workspaceId_idx" ON "backup_destinations"("workspaceId");
CREATE INDEX "backup_remote_copies_backupId_idx" ON "backup_remote_copies"("backupId");
CREATE INDEX "backup_remote_copies_destinationId_idx" ON "backup_remote_copies"("destinationId");

ALTER TABLE "backup_destinations" ADD CONSTRAINT "backup_destinations_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "backup_remote_copies" ADD CONSTRAINT "backup_remote_copies_backupId_fkey" FOREIGN KEY ("backupId") REFERENCES "backups"("id") ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE "backup_remote_copies" ADD CONSTRAINT "backup_remote_copies_destinationId_fkey" FOREIGN KEY ("destinationId") REFERENCES "backup_destinations"("id") ON DELETE CASCADE ON UPDATE CASCADE;
