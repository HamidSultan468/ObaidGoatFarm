import { Module } from '@nestjs/common';
import { AiModule } from '../ai/ai.module.js';
import { DocumentsModule } from '../documents/documents.module.js';
import { WhatsAppCommandController, WhatsAppLinkController, WhatsAppSettingsController, WhatsAppWebhookController } from './whatsapp.controller.js';
import { WhatsAppMediaService } from './whatsapp.media.js';
import { WhatsAppQueryService } from './whatsapp.queries.js';
import { WhatsAppService } from './whatsapp.service.js';

/** WhatsApp Business (Phase 11): signed webhook in, Graph API replies out, drafts only. */
@Module({
  imports: [AiModule, DocumentsModule],
  controllers: [WhatsAppSettingsController, WhatsAppLinkController, WhatsAppCommandController, WhatsAppWebhookController],
  providers: [WhatsAppService, WhatsAppMediaService, WhatsAppQueryService],
})
export class WhatsAppModule {}
