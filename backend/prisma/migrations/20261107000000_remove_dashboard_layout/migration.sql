-- DropForeignKey
ALTER TABLE "user_dashboard_layouts" DROP CONSTRAINT "user_dashboard_layouts_userId_fkey";

-- DropForeignKey
ALTER TABLE "user_dashboard_layouts" DROP CONSTRAINT "user_dashboard_layouts_workspaceId_fkey";

-- DropForeignKey
ALTER TABLE "workspace_default_dashboard_layouts" DROP CONSTRAINT "workspace_default_dashboard_layouts_workspaceId_fkey";

-- DropTable
DROP TABLE "user_dashboard_layouts";

-- DropTable
DROP TABLE "workspace_default_dashboard_layouts";

-- DropEnum
DROP TYPE "DashboardWidgetSize";

