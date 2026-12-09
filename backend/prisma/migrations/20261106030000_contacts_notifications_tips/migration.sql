-- CreateEnum
CREATE TYPE "ContactDeliveryStatus" AS ENUM ('PENDING', 'DELIVERED');

-- CreateEnum
CREATE TYPE "TipCategory" AS ENUM ('GOAT_FARM', 'DAIRY_FARM', 'AGRICULTURE');

-- AlterEnum
ALTER TYPE "NotificationCategory" ADD VALUE 'CONTACT_ACTIVITY';

-- CreateTable
CREATE TABLE "contact_deliveries" (
    "id" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "contactId" TEXT NOT NULL,
    "orderDate" TIMESTAMP(3) NOT NULL,
    "expectedDeliveryDate" TIMESTAMP(3) NOT NULL,
    "status" "ContactDeliveryStatus" NOT NULL DEFAULT 'PENDING',
    "deliveredAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "contact_deliveries_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "farming_tips" (
    "id" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "category" "TipCategory" NOT NULL,
    "title" TEXT NOT NULL,
    "body" TEXT NOT NULL,
    "imageUrl" TEXT,
    "readMoreUrl" TEXT,
    "isActive" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "farming_tips_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE INDEX "contact_deliveries_workspaceId_contactId_status_idx" ON "contact_deliveries"("workspaceId", "contactId", "status");

-- CreateIndex
CREATE INDEX "farming_tips_workspaceId_category_isActive_idx" ON "farming_tips"("workspaceId", "category", "isActive");

-- AddForeignKey
ALTER TABLE "contact_deliveries" ADD CONSTRAINT "contact_deliveries_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "contact_deliveries" ADD CONSTRAINT "contact_deliveries_contactId_fkey" FOREIGN KEY ("contactId") REFERENCES "contacts"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "farming_tips" ADD CONSTRAINT "farming_tips_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

