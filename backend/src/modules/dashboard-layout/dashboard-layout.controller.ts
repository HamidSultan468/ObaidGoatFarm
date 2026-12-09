import { Body, Controller, Get, Param, Post, Put, Req, UseGuards } from '@nestjs/common';
import type { Request } from 'express';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { CurrentUser, type AuthenticatedUser } from '../../common/decorators/current-user.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import type { WorkspaceMembershipContext } from '../../common/guards/workspace.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { DashboardLayoutService } from './dashboard-layout.service.js';
import { SaveLayoutDto } from './dto/save-layout.dto.js';

type LayoutRequest = Request & { membership?: WorkspaceMembershipContext };

/** Dashboard customization — every member's own layout, resolved against their role. */
@Controller('workspaces/:workspaceId/dashboard-layout')
@UseGuards(WorkspaceGuard)
export class DashboardLayoutController {
  constructor(private readonly layout: DashboardLayoutService) {}

  @Get()
  getLayout(@Param('workspaceId') workspaceId: string, @CurrentUser() user: AuthenticatedUser, @Req() req: LayoutRequest) {
    return this.layout.getLayout(workspaceId, user.userId, req.membership!.role);
  }

  @Post()
  @AuditAction('dashboardLayout.save')
  saveLayout(
    @Param('workspaceId') workspaceId: string,
    @CurrentUser() user: AuthenticatedUser,
    @Req() req: LayoutRequest,
    @Body() dto: SaveLayoutDto,
  ) {
    return this.layout.saveLayout(workspaceId, user.userId, req.membership!.role, dto.items);
  }

  @Post('reset')
  @AuditAction('dashboardLayout.reset')
  resetLayout(@Param('workspaceId') workspaceId: string, @CurrentUser() user: AuthenticatedUser, @Req() req: LayoutRequest) {
    return this.layout.resetLayout(workspaceId, user.userId, req.membership!.role);
  }

  /** OWNER only — sets the fallback layout for every member who hasn't customized their own. */
  @Put('default')
  @UseGuards(RolesGuard)
  @Roles('OWNER')
  @AuditAction('dashboardLayout.setDefault')
  setDefault(@Param('workspaceId') workspaceId: string, @Body() dto: SaveLayoutDto) {
    return this.layout.setWorkspaceDefault(workspaceId, dto.items);
  }
}
