import { Body, Controller, Delete, Get, Param, Patch, Post, UseGuards } from '@nestjs/common';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { RECORD_MANAGERS, RECORD_WRITERS } from '../../common/roles/record-roles.js';
import { CreateInventoryItemDto } from './dto/create-inventory-item.dto.js';
import { UpdateInventoryItemDto } from './dto/update-inventory-item.dto.js';
import { InventoryService } from './inventory.service.js';
import { Feature } from '../../common/decorators/feature.decorator.js';

/** Feed/medicine/supply stock with a low-stock threshold (2026-11-07). */
@Feature('INVENTORY')
@Controller('workspaces/:workspaceId/inventory')
@UseGuards(WorkspaceGuard)
export class InventoryController {
  constructor(private readonly inventory: InventoryService) {}

  @Post()
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('inventory.item.create')
  create(@Param('workspaceId') workspaceId: string, @Body() dto: CreateInventoryItemDto) {
    return this.inventory.create(workspaceId, dto);
  }

  @Get()
  findAll(@Param('workspaceId') workspaceId: string) {
    return this.inventory.findAll(workspaceId);
  }

  @Get('low-stock')
  lowStock(@Param('workspaceId') workspaceId: string) {
    return this.inventory.lowStock(workspaceId);
  }

  @Patch(':itemId')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_WRITERS)
  @AuditAction('inventory.item.update')
  update(@Param('workspaceId') workspaceId: string, @Param('itemId') itemId: string, @Body() dto: UpdateInventoryItemDto) {
    return this.inventory.update(workspaceId, itemId, dto);
  }

  @Delete(':itemId')
  @UseGuards(RolesGuard)
  @Roles(...RECORD_MANAGERS)
  @AuditAction('inventory.item.delete')
  async remove(@Param('workspaceId') workspaceId: string, @Param('itemId') itemId: string) {
    await this.inventory.remove(workspaceId, itemId);
  }
}
