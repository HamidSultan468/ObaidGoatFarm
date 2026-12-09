-- AlterTable
ALTER TABLE "workspaces" ADD COLUMN     "monogram" TEXT;

-- CreateTable
CREATE TABLE "branding_assets" (
    "id" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "slot" TEXT NOT NULL,
    "mimeType" TEXT NOT NULL,
    "sizeBytes" INTEGER NOT NULL,
    "data" BYTEA NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "branding_assets_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "branding_assets_workspaceId_slot_key" ON "branding_assets"("workspaceId", "slot");

-- AddForeignKey
ALTER TABLE "branding_assets" ADD CONSTRAINT "branding_assets_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;
