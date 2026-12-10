import { Injectable } from '@nestjs/common';
import type { DestinationsConfig } from './destinations.config.js';
import { ProviderConfigError } from './provider-errors.js';
import type { BackupStorageProvider } from './provider.types.js';
import { DropboxProvider } from './providers/dropbox.provider.js';
import { FolderProvider, SmbShareProvider } from './providers/folder.provider.js';
import { FtpProvider } from './providers/ftp.provider.js';
import { GoogleDriveProvider } from './providers/google-drive.provider.js';
import { OneDriveProvider } from './providers/onedrive.provider.js';
import { S3Provider } from './providers/s3.provider.js';
import { SftpProvider } from './providers/sftp.provider.js';
import { WebDavProvider } from './providers/webdav.provider.js';

/**
 * Every backup target the server knows about, by id. Adding a target means
 * writing one class that implements BackupStorageProvider and registering it
 * here — the API, the stored settings and the app's forms need no changes.
 */
@Injectable()
export class BackupProviderRegistry {
  private readonly providers = new Map<string, BackupStorageProvider>();

  register(provider: BackupStorageProvider): this {
    if (this.providers.has(provider.id)) throw new Error(`Backup provider ${provider.id} is already registered`);
    this.providers.set(provider.id, provider);
    return this;
  }

  has(id: string): boolean {
    return this.providers.has(id);
  }

  get(id: string): BackupStorageProvider {
    const provider = this.providers.get(id);
    if (!provider) throw new ProviderConfigError('This kind of backup destination is not supported');
    return provider;
  }

  all(): BackupStorageProvider[] {
    return [...this.providers.values()];
  }
}

/** The built-in set: 3 cloud drives, S3/R2, WebDAV, FTP/FTPS, SFTP, a server folder and a Windows SMB share. */
export function createDefaultRegistry(config: DestinationsConfig): BackupProviderRegistry {
  return new BackupProviderRegistry()
    .register(new GoogleDriveProvider())
    .register(new DropboxProvider())
    .register(new OneDriveProvider())
    .register(new S3Provider())
    .register(new WebDavProvider())
    .register(new FtpProvider())
    .register(new SftpProvider())
    .register(new SmbShareProvider(config.smbHosts))
    .register(new FolderProvider(config.localRoots));
}
