-- CreateTable
CREATE TABLE "feed_logs" (
    "id" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "logDate" TIMESTAMP(3) NOT NULL,
    "animalId" TEXT,
    "groupName" TEXT,
    "feedType" TEXT NOT NULL,
    "quantityKg" DECIMAL(10,2) NOT NULL,
    "givenBy" TEXT NOT NULL,
    "notes" TEXT,
    "createdById" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "feed_logs_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "feed_logs_workspaceId_logDate_idx" ON "feed_logs"("workspaceId", "logDate");

-- CreateIndex
CREATE INDEX "feed_logs_workspaceId_animalId_idx" ON "feed_logs"("workspaceId", "animalId");

-- AddForeignKey
ALTER TABLE "feed_logs" ADD CONSTRAINT "feed_logs_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "feed_logs" ADD CONSTRAINT "feed_logs_animalId_fkey" FOREIGN KEY ("animalId") REFERENCES "animals"("id") ON DELETE CASCADE ON UPDATE CASCADE;
