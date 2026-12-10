import { Injectable, Logger, Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { Cron } from '@nestjs/schedule';
import { DocumentsModule } from '../documents/documents.module.js';
import { NotificationsModule } from '../notifications/notifications.module.js';
import { AdminBackupController, BackupController, BackupRestoreController } from './backup.controller.js';
import { BackupService } from './backup.service.js';
import { BackupDestinationController, BackupOAuthController } from './destinations/backup-destination.controller.js';
import {
  BACKUP_DESTINATIONS_CONFIG,
  BACKUP_HTTP_FETCH,
  BACKUP_NETWORK_POLICY,
  BackupDestinationService,
} from './destinations/backup-destination.service.js';
import { destinationsConfigFromEnv, type DestinationsConfig } from './destinations/destinations.config.js';
import { NetworkPolicy } from './destinations/network-policy.js';
import { BackupProviderRegistry, createDefaultRegistry } from './destinations/provider-registry.js';
import { BACKUP_STORAGE_PROVIDER, LocalDiskBackupProvider } from './storage/backup-storage.provider.js';

/** Daily automatic backups at 02:00 server time. */
@Injectable()
export class BackupScheduler {
  private readonly logger = new Logger(BackupScheduler.name);
  private running = false;

  constructor(private readonly backups: BackupService) {}

  @Cron('0 2 * * *')
  async runDaily() {
    if (this.running) return;
    this.running = true;
    try {
      const result = await this.backups.runScheduledBackups();
      this.logger.log(`Daily backups: ${result.completed} completed, ${result.failed} failed`);
    } finally {
      this.running = false;
    }
  }
}

/**
 * Backup & Restore (Phase 10) + cloud / universal destinations (Feature 2).
 * The server always keeps its own encrypted copy (LocalDiskBackupProvider);
 * destinations are extra copies registered in BackupProviderRegistry.
 */
@Module({
  imports: [DocumentsModule, NotificationsModule],
  controllers: [BackupController, BackupRestoreController, AdminBackupController, BackupDestinationController, BackupOAuthController],
  providers: [
    BackupService,
    BackupScheduler,
    BackupDestinationService,
    { provide: BACKUP_STORAGE_PROVIDER, useClass: LocalDiskBackupProvider },
    {
      provide: BACKUP_DESTINATIONS_CONFIG,
      inject: [ConfigService],
      useFactory: (config: ConfigService): DestinationsConfig => config.getOrThrow<DestinationsConfig>('backupDestinations'),
    },
    { provide: BackupProviderRegistry, inject: [BACKUP_DESTINATIONS_CONFIG], useFactory: (config: DestinationsConfig) => createDefaultRegistry(config) },
    { provide: BACKUP_HTTP_FETCH, useValue: ((input, init) => fetch(input, init)) as typeof fetch },
    {
      provide: BACKUP_NETWORK_POLICY,
      inject: [BACKUP_DESTINATIONS_CONFIG],
      useFactory: (config: DestinationsConfig) => new NetworkPolicy({ allowPrivate: config.allowPrivateHosts }),
    },
  ],
})
export class BackupModule {}
