import { Controller, Get, Param, UseGuards } from '@nestjs/common';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { FeatureFlagsService } from './feature-flags.service.js';

/** Read-only for any workspace member — drives which optional modules the sidebar shows. Toggling a flag is a Super Admin action (AdminController). */
@Controller('workspaces/:workspaceId/feature-flags')
@UseGuards(WorkspaceGuard)
export class FeatureFlagsController {
  constructor(private readonly featureFlags: FeatureFlagsService) {}

  @Get()
  list(@Param('workspaceId') workspaceId: string) {
    return this.featureFlags.listForWorkspace(workspaceId);
  }
}
