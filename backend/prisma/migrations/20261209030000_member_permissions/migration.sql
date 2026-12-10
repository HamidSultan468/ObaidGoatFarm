-- AlterTable
ALTER TABLE "workspace_memberships" ADD COLUMN     "deniedFeatures" TEXT[] DEFAULT ARRAY[]::TEXT[];
