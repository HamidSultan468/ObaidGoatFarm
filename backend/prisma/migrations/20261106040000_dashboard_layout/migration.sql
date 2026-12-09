-- CreateEnum
CREATE TYPE "DashboardWidgetSize" AS ENUM ('SMALL', 'MEDIUM', 'LARGE', 'FULL_WIDTH');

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

-- CreateIndex
CREATE UNIQUE INDEX "user_dashboard_layouts_userId_workspaceId_widgetId_key" ON "user_dashboard_layouts"("userId", "workspaceId", "widgetId");

-- CreateIndex
CREATE UNIQUE INDEX "workspace_default_dashboard_layouts_workspaceId_widgetId_key" ON "workspace_default_dashboard_layouts"("workspaceId", "widgetId");

-- AddForeignKey
ALTER TABLE "user_dashboard_layouts" ADD CONSTRAINT "user_dashboard_layouts_userId_fkey" FOREIGN KEY ("userId") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "user_dashboard_layouts" ADD CONSTRAINT "user_dashboard_layouts_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "workspace_default_dashboard_layouts" ADD CONSTRAINT "workspace_default_dashboard_layouts_workspaceId_fkey" FOREIGN KEY ("workspaceId") REFERENCES "workspaces"("id") ON DELETE CASCADE ON UPDATE CASCADE;

