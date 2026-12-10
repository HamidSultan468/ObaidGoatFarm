import { Body, Controller, Delete, Get, Param, Post, Put, Res, UploadedFile, UseGuards, UseInterceptors } from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import type { Response } from 'express';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { Roles } from '../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../common/guards/workspace.guard.js';
import { BrandingService, type BrandingFile } from './branding.service.js';
import { MAX_BRANDING_BYTES, SetMonogramDto } from './dto/branding.dto.js';
import { Feature } from '../../common/decorators/feature.decorator.js';

/** Only the owner and admins may change how the workspace looks; every member sees it. */
const BRANDING_EDITORS = ['OWNER', 'ADMIN'] as const;

@Controller('workspaces/:workspaceId/branding')
@UseGuards(WorkspaceGuard)
export class BrandingController {
  constructor(private readonly branding: BrandingService) {}

  @Get()
  overview(@Param('workspaceId') workspaceId: string) {
    return this.branding.overview(workspaceId);
  }

  @Feature('SETTINGS')

  @Put('monogram')
  @UseGuards(RolesGuard)
  @Roles(...BRANDING_EDITORS)
  @AuditAction('branding.monogram.set')
  setMonogram(@Param('workspaceId') workspaceId: string, @Body() dto: SetMonogramDto) {
    return this.branding.setMonogram(workspaceId, dto.monogram);
  }

  @Get(':slot')
  async picture(@Param('workspaceId') workspaceId: string, @Param('slot') slot: string, @Res() res: Response) {
    const file = await this.branding.read(workspaceId, slot);
    res.set({
      'Content-Type': file.mimeType,
      'Content-Length': String(file.content.length),
      'Cache-Control': 'private, no-cache',
      'X-Content-Type-Options': 'nosniff',
    });
    res.end(file.content);
  }

  /** multipart/form-data with a `file` field. */
  @Feature('SETTINGS')
  @Post(':slot')
  @UseGuards(RolesGuard)
  @Roles(...BRANDING_EDITORS)
  @AuditAction('branding.picture.upload')
  @UseInterceptors(FileInterceptor('file', { limits: { fileSize: MAX_BRANDING_BYTES + 1, files: 1 } }))
  upload(@Param('workspaceId') workspaceId: string, @Param('slot') slot: string, @UploadedFile() file?: BrandingFile) {
    return this.branding.upload(workspaceId, slot, file);
  }

  @Feature('SETTINGS')

  @Delete(':slot')
  @UseGuards(RolesGuard)
  @Roles(...BRANDING_EDITORS)
  @AuditAction('branding.picture.remove')
  remove(@Param('workspaceId') workspaceId: string, @Param('slot') slot: string) {
    return this.branding.remove(workspaceId, slot);
  }
}
