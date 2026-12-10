import { Body, Controller, Delete, Get, Param, Patch, Post, Put, UseGuards } from '@nestjs/common';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { CurrentUser, type AuthenticatedUser } from '../../common/decorators/current-user.decorator.js';
import { GlobalRoles } from '../../common/decorators/global-roles.decorator.js';
import { GlobalRolesGuard } from '../../common/guards/global-roles.guard.js';
import { MfaRequiredGuard } from '../../common/guards/mfa-required.guard.js';
import { CreateLicenseDto, SetPlatformSettingDto, UpdateLicenseDto } from './dto/platform.dto.js';
import { LicensesService } from './licenses.service.js';
import { PlatformSettingsService } from './platform-settings.service.js';

/**
 * Super Admin only (D082): client licences and the platform-wide settings.
 * Reading needs the Super Admin Owner role; every change also needs MFA, like
 * the rest of the owner operations under /admin.
 */
@Controller('admin')
@UseGuards(GlobalRolesGuard)
@GlobalRoles('SUPER_ADMIN_OWNER')
export class PlatformAdminController {
  constructor(
    private readonly licenses: LicensesService,
    private readonly settings: PlatformSettingsService,
  ) {}

  @Get('licenses')
  listLicenses() {
    return this.licenses.list();
  }

  @Post('licenses')
  @UseGuards(MfaRequiredGuard)
  @AuditAction('admin.license.create')
  createLicense(@Body() dto: CreateLicenseDto) {
    return this.licenses.create(dto);
  }

  @Patch('licenses/:id')
  @UseGuards(MfaRequiredGuard)
  @AuditAction('admin.license.update')
  updateLicense(@Param('id') id: string, @Body() dto: UpdateLicenseDto) {
    return this.licenses.update(id, dto);
  }

  @Get('platform-settings')
  listSettings() {
    return this.settings.describe();
  }

  @Put('platform-settings/:key')
  @UseGuards(MfaRequiredGuard)
  @AuditAction('admin.platformSetting.set')
  setSetting(@Param('key') key: string, @Body() dto: SetPlatformSettingDto, @CurrentUser() user: AuthenticatedUser) {
    return this.settings.set(key, dto.value, user.userId);
  }

  @Delete('platform-settings/:key')
  @UseGuards(MfaRequiredGuard)
  @AuditAction('admin.platformSetting.clear')
  clearSetting(@Param('key') key: string) {
    return this.settings.clear(key);
  }
}

/** What every signed-in client app reads at start-up: the platform theme (D082). */
@Controller('app-config')
export class AppConfigController {
  constructor(private readonly settings: PlatformSettingsService) {}

  @Get()
  config() {
    return this.settings.appConfig();
  }
}
