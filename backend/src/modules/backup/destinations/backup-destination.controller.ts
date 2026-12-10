import { Body, Controller, Delete, Get, Header, Param, Post, Put, Query, Res, UseGuards } from '@nestjs/common';
import type { Response } from 'express';
import { IsBoolean, IsObject, IsOptional, IsString, MaxLength } from 'class-validator';
import { AuditAction } from '../../../common/decorators/audit-action.decorator.js';
import { CurrentUser, type AuthenticatedUser } from '../../../common/decorators/current-user.decorator.js';
import { Feature } from '../../../common/decorators/feature.decorator.js';
import { Public } from '../../../common/decorators/public.decorator.js';
import { Roles } from '../../../common/decorators/roles.decorator.js';
import { RolesGuard } from '../../../common/guards/roles.guard.js';
import { WorkspaceGuard } from '../../../common/guards/workspace.guard.js';
import { BackupService } from '../backup.service.js';
import { BackupDestinationService } from './backup-destination.service.js';

export class SaveDestinationDto {
  @IsOptional()
  @IsString()
  @MaxLength(80)
  label?: string;

  /** Field values from the provider's descriptor; secrets left blank keep their saved value. */
  @IsOptional()
  @IsObject()
  config?: Record<string, unknown>;

  @IsOptional()
  @IsBoolean()
  isActive?: boolean;
}

export class SetActiveDto {
  @IsBoolean()
  isActive!: boolean;
}

export class RestoreRemoteDto {
  @IsString()
  @MaxLength(1000)
  ref!: string;
}

/** Where a workspace sends extra copies of its backups. OWNER/ADMIN look and test; only the OWNER changes credentials or disconnects. */
@Feature('BACKUP')
@Controller('workspaces/:workspaceId/backup-destinations')
@UseGuards(WorkspaceGuard, RolesGuard)
@Roles('OWNER', 'ADMIN')
export class BackupDestinationController {
  constructor(
    private readonly destinations: BackupDestinationService,
    private readonly backups: BackupService,
  ) {}

  /** Supported destination types and the form fields each needs. */
  @Get('providers')
  providers() {
    return this.destinations.providers();
  }

  @Get()
  list(@Param('workspaceId') workspaceId: string) {
    return this.destinations.list(workspaceId);
  }

  @Put(':providerId')
  @Roles('OWNER')
  @AuditAction('backup.destination.save')
  save(
    @Param('workspaceId') workspaceId: string,
    @Param('providerId') providerId: string,
    @Body() dto: SaveDestinationDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.destinations.save(workspaceId, user.userId, providerId, dto);
  }

  /** Starts the browser sign-in for Google Drive / Dropbox / OneDrive. The app opens `authUrl`. */
  @Post(':providerId/oauth/start')
  @Roles('OWNER')
  @AuditAction('backup.destination.oauthStart')
  startOAuth(@Param('workspaceId') workspaceId: string, @Param('providerId') providerId: string, @CurrentUser() user: AuthenticatedUser) {
    return this.destinations.startOAuth(workspaceId, user.userId, providerId);
  }

  @Post(':destinationId/test')
  @AuditAction('backup.destination.test')
  test(@Param('workspaceId') workspaceId: string, @Param('destinationId') destinationId: string) {
    return this.destinations.test(workspaceId, destinationId);
  }

  @Post(':destinationId/active')
  @Roles('OWNER')
  @AuditAction('backup.destination.setActive')
  setActive(@Param('workspaceId') workspaceId: string, @Param('destinationId') destinationId: string, @Body() dto: SetActiveDto) {
    return this.destinations.setActive(workspaceId, destinationId, dto.isActive);
  }

  /** Backups found at the destination itself (also those made before this server's data was lost). */
  @Get(':destinationId/backups')
  listRemote(@Param('workspaceId') workspaceId: string, @Param('destinationId') destinationId: string) {
    return this.destinations.listRemote(workspaceId, destinationId);
  }

  /** The verified encrypted file of a backup stored at the destination (to keep a copy elsewhere or restore from a file). */
  @Get(':destinationId/download')
  @AuditAction('backup.destination.download')
  async download(
    @Param('workspaceId') workspaceId: string,
    @Param('destinationId') destinationId: string,
    @Query('ref') ref: string | undefined,
    @Res() res: Response,
  ) {
    const file = await this.destinations.fetchFile(workspaceId, destinationId, ref ?? '');
    res.set({
      'Content-Type': 'application/octet-stream',
      'Content-Length': String(file.length),
      'Content-Disposition': 'attachment; filename="chawli-backup.tsmbak"',
      'Cache-Control': 'private, no-store',
      'X-Content-Type-Options': 'nosniff',
    });
    res.end(file);
  }

  /** Sends an existing backup to a destination (e.g. to retry a failed upload). */
  @Post(':destinationId/upload/:backupId')
  @AuditAction('backup.destination.upload')
  upload(@Param('workspaceId') workspaceId: string, @Param('destinationId') destinationId: string, @Param('backupId') backupId: string) {
    return this.backups.uploadExisting(workspaceId, backupId, destinationId);
  }

  /** Verifies the remote file, then restores it into a NEW workspace. Only the owner of the source workspace may do this. */
  @Post(':destinationId/restore')
  @Roles('OWNER')
  @AuditAction('backup.destination.restore')
  restore(
    @Param('workspaceId') workspaceId: string,
    @Param('destinationId') destinationId: string,
    @Body() dto: RestoreRemoteDto,
    @CurrentUser() user: AuthenticatedUser,
  ) {
    return this.backups.restoreFromDestination(workspaceId, destinationId, dto.ref, user.userId, user.globalRole);
  }

  @Delete(':destinationId')
  @Roles('OWNER')
  @AuditAction('backup.destination.disconnect')
  disconnect(@Param('workspaceId') workspaceId: string, @Param('destinationId') destinationId: string) {
    return this.destinations.disconnect(workspaceId, destinationId);
  }
}

const escapeHtml = (value: string) => value.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);

/**
 * The page the browser lands on after signing in with Google / Dropbox /
 * Microsoft. It carries no app login, so everything is verified through the
 * encrypted, expiring `state` made when the owner pressed Connect.
 */
@Controller('backup-oauth')
export class BackupOAuthController {
  constructor(private readonly destinations: BackupDestinationService) {}

  @Public()
  @Get('callback')
  @Header('Content-Type', 'text/html; charset=utf-8')
  @Header('Cache-Control', 'no-store')
  @Header('Content-Security-Policy', "default-src 'none'; style-src 'unsafe-inline'")
  @Header('X-Content-Type-Options', 'nosniff')
  async callback(@Query('code') code: string | undefined, @Query('state') state: string | undefined, @Query('error') error: string | undefined, @Res() res: Response) {
    const result = await this.destinations.completeOAuth(code, state, error);
    const title = result.ok ? 'Connected' : 'Not connected';
    res.send(
      `<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${title}</title>` +
        '<style>body{font-family:system-ui,sans-serif;background:#10100e;color:#f3e9d2;display:flex;min-height:100vh;align-items:center;justify-content:center;margin:0}' +
        'main{max-width:28rem;padding:2rem;text-align:center}h1{color:#d4a73a;font-size:1.4rem}</style></head><body><main>' +
        `<h1>${title}${result.provider ? ` — ${escapeHtml(result.provider)}` : ''}</h1><p>${escapeHtml(result.message)}</p></main></body></html>`,
    );
  }
}
