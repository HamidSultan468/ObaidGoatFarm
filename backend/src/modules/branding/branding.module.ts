import { Module } from '@nestjs/common';
import { BrandingController } from './branding.controller.js';
import { BrandingService } from './branding.service.js';

/** Settings -> Branding: the logo / monogram and card pictures a workspace owner can change without any code. */
@Module({ controllers: [BrandingController], providers: [BrandingService] })
export class BrandingModule {}
