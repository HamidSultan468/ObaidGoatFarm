import { Global, Module } from '@nestjs/common';
import { LicensesService } from './licenses.service.js';
import { AppConfigController, PlatformAdminController } from './platform.controller.js';
import { PlatformSettingsService } from './platform-settings.service.js';

/** Super Admin platform features (D082): licences and platform-wide settings. Global so the AI and WhatsApp modules read the settings. */
@Global()
@Module({
  controllers: [PlatformAdminController, AppConfigController],
  providers: [LicensesService, PlatformSettingsService],
  exports: [PlatformSettingsService],
})
export class PlatformModule {}
