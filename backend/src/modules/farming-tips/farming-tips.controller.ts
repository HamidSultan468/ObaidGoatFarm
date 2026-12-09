import { Body, Controller, Delete, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { CreateTipDto } from './dto/create-tip.dto.js';
import { UpdateTipDto } from './dto/update-tip.dto.js';
import { FarmingTipsService } from './farming-tips.service.js';

/** "Top 3 Businesses — Latest International Updates" (2026-11-06): admin-curated content, never fetched live. */
@Controller('workspaces/:workspaceId/farming-tips')
@UseGuards(WorkspaceGuard)
export class FarmingTipsController {
  constructor(private readonly tips: FarmingTipsService) {}

  /** The dashboard's 3 cards — any active member. */
  @Get('top-three')
  topThree(@Param('workspaceId') workspaceId: string) {
    return this.tips.topThree(workspaceId);
  }

  /** The admin management list — every tip, active or not. */
  @Get()
  @UseGuards(RolesGuard)
  @Roles('OWNER', 'ADMIN')
  list(@Param('workspaceId') workspaceId: string) {
    return this.tips.list(workspaceId);
  }

  @Post()
  @UseGuards(RolesGuard)
  @Roles('OWNER', 'ADMIN')
  @AuditAction('farmingTip.create')
  create(@Param('workspaceId') workspaceId: string, @Body() dto: CreateTipDto) {
    return this.tips.create(workspaceId, dto);
  }

  @Patch(':tipId')
  @UseGuards(RolesGuard)
  @Roles('OWNER', 'ADMIN')
  @AuditAction('farmingTip.update')
  update(@Param('workspaceId') workspaceId: string, @Param('tipId') tipId: string, @Body() dto: UpdateTipDto) {
    return this.tips.update(workspaceId, tipId, dto);
  }

  @Delete(':tipId')
  @UseGuards(RolesGuard)
  @Roles('OWNER', 'ADMIN')
  @AuditAction('farmingTip.delete')
  async remove(@Param('workspaceId') workspaceId: string, @Param('tipId') tipId: string) {
    await this.tips.remove(workspaceId, tipId);
  }
}
