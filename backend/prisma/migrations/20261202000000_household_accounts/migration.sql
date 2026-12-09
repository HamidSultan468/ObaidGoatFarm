-- AlterTable
ALTER TABLE "accounts" ADD COLUMN     "isHousehold" BOOLEAN NOT NULL DEFAULT false;

-- AlterTable
ALTER TABLE "journal_entries" ADD COLUMN     "isHousehold" BOOLEAN NOT NULL DEFAULT false;

-- CreateIndex
CREATE INDEX "journal_entries_workspaceId_isHousehold_idx" ON "journal_entries"("workspaceId", "isHousehold");
