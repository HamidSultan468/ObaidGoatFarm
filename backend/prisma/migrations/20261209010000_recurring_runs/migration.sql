-- CreateEnum
CREATE TYPE "RecurringRunMode" AS ENUM ('AUTO', 'MANUAL');

-- AlterTable
ALTER TABLE "recurring_templates" ADD COLUMN     "createdByUserId" TEXT;

-- CreateTable
CREATE TABLE "recurring_runs" (
    "id" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "templateId" TEXT NOT NULL,
    "dueDate" TIMESTAMP(3) NOT NULL,
    "mode" "RecurringRunMode" NOT NULL,
    "journalEntryId" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "recurring_runs_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "recurring_runs_workspaceId_createdAt_idx" ON "recurring_runs"("workspaceId", "createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "recurring_runs_templateId_dueDate_key" ON "recurring_runs"("templateId", "dueDate");

-- AddForeignKey
ALTER TABLE "recurring_runs" ADD CONSTRAINT "recurring_runs_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "recurring_runs" ADD CONSTRAINT "recurring_runs_templateId_fkey" FOREIGN KEY ("templateId") REFERENCES "recurring_templates"("id") ON DELETE CASCADE ON UPDATE CASCADE;
