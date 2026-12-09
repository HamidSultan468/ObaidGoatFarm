-- CreateEnum
CREATE TYPE "DashboardWidgetSize" AS ENUM ('SMALL', 'MEDIUM', 'LARGE', 'FULL_WIDTH');

-- CreateEnum
CREATE TYPE "CropStatus" AS ENUM ('PLANTED', 'GROWING', 'HARVESTED', 'FAILED');

-- AlterTable
ALTER TABLE "workspaces" ADD COLUMN     "weatherLatitude" DECIMAL(9,6),
ADD COLUMN     "weatherLocation" TEXT,
ADD COLUMN     "weatherLongitude" DECIMAL(9,6);

-- CreateTable
CREATE TABLE "user_dashboard_layouts" (
    "id" TEXT NOT NULL,
    "userId" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "widgetId" TEXT NOT NULL,
    "positionOrder" INTEGER NOT NULL,
    "column" INTEGER NOT NULL,
    "size" "DashboardWidgetSize" NOT NULL DEFAULT 'MEDIUM',
    "isVisible" BOOLEAN NOT NULL DEFAULT true,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "user_dashboard_layouts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "workspace_default_dashboard_layouts" (
    "id" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "widgetId" TEXT NOT NULL,
    "positionOrder" INTEGER NOT NULL,
    "column" INTEGER NOT NULL,
    "size" "DashboardWidgetSize" NOT NULL DEFAULT 'MEDIUM',
    "isVisible" BOOLEAN NOT NULL DEFAULT true,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "workspace_default_dashboard_layouts_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "milk_records" (
    "id" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "animalId" TEXT NOT NULL,
    "recordDate" TIMESTAMP(3) NOT NULL,
    "quantityL" DECIMAL(10,2) NOT NULL,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "milk_records_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "crops" (
    "id" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "landParcelId" TEXT,
    "name" TEXT NOT NULL,
    "areaValue" DECIMAL(14,4) NOT NULL,
    "areaUnit" TEXT NOT NULL,
    "status" "CropStatus" NOT NULL DEFAULT 'PLANTED',
    "plantedDate" TIMESTAMP(3),
    "expectedHarvestDate" TIMESTAMP(3),
    "harvestedDate" TIMESTAMP(3),
    "yieldQuantity" DECIMAL(14,4),
    "yieldUnit" TEXT,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "crops_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "inventory_items" (
    "id" TEXT NOT NULL,
    "workspaceId" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "category" TEXT NOT NULL,
    "quantity" DECIMAL(14,3) NOT NULL,
    "unit" TEXT NOT NULL,
    "lowStockThreshold" DECIMAL(14,3) NOT NULL DEFAULT 0,
    "notes" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "inventory_items_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "user_dashboard_layouts_userId_workspaceId_widgetId_key" ON "user_dashboard_layouts"("userId", "workspaceId", "widgetId");

-- CreateIndex
CREATE UNIQUE INDEX "workspace_default_dashboard_layouts_workspaceId_widgetId_key" ON "workspace_default_dashboard_layouts"("workspaceId", "widgetId");

-- CreateIndex
CREATE INDEX "milk_records_workspaceId_animalId_recordDate_idx" ON "milk_records"("workspaceId", "animalId", "recordDate");

-- CreateIndex
CREATE INDEX "crops_workspaceId_status_idx" ON "crops"("workspaceId", "status");

-- CreateIndex
CREATE INDEX "inventory_items_workspaceId_category_idx" ON "inventory_items"("workspaceId", "category");

-- AddForeignKey
ALTER TABLE "user_dashboard_layouts" ADD CONSTRAINT "user_dashboard_layouts_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_dashboard_layouts" ADD CONSTRAINT "user_dashboard_layouts_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workspace_default_dashboard_layouts" ADD CONSTRAINT "workspace_default_dashboard_layouts_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "milk_records" ADD CONSTRAINT "milk_records_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "milk_records" ADD CONSTRAINT "milk_records_animalId_fkey" FOREIGN KEY ("animalId") REFERENCES "animals"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "crops" ADD CONSTRAINT "crops_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "crops" ADD CONSTRAINT "crops_landParcelId_fkey" FOREIGN KEY ("landParcelId") REFERENCES "land_parcels"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "inventory_items" ADD CONSTRAINT "inventory_items_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

