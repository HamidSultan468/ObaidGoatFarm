import { constants } from 'node:fs';
import { access, mkdir, readdir, readFile, rename, rm, stat, writeFile } from 'node:fs/promises';
import { basename, join, resolve, sep } from 'node:path';
import { BaseBackupProvider } from '../base-provider.js';
import { ProviderConfigError, ProviderError, ProviderNotFoundError } from '../provider-errors.js';
import { BACKUP_FILE_EXTENSION, type ProviderContext, type ProviderDescriptor, type StoredBackup } from '../provider.types.js';

const insideRoot = (path: string, root: string): boolean => {
  const a = process.platform === 'win32' ? resolve(path).toLowerCase() : resolve(path);
  const b = process.platform === 'win32' ? resolve(root).toLowerCase() : resolve(root);
  return a === b || a.startsWith(b.endsWith(sep) ? b : b + sep);
};

/** Read/write a folder the SERVER can reach: a disk, a USB drive or a mounted network share on the machine running the backend. */
export class FolderProvider extends BaseBackupProvider {
  readonly id: string = 'LOCAL_FOLDER';

  constructor(protected readonly roots: string[]) {
    super();
  }

  describe(): ProviderDescriptor {
    return {
      id: this.id,
      label: 'Server folder / external drive',
      kind: 'LOCAL',
      oauth: false,
      available: true,
      description: `A folder on the computer that runs the server — an extra disk, a USB drive or a mounted network share. Allowed locations: ${this.roots.join(', ')}.`,
      fields: [{ key: 'path', label: 'Folder path', type: 'text', required: true, secret: false, placeholder: this.roots[0] }],
    };
  }

  protected override validateExtra(n: Record<string, string>, errors: Record<string, string>): void {
    if (!n.path) return;
    if (/[\u0000-\u001f]/.test(n.path) || n.path.split(/[\\/]/).includes('..')) errors.path = 'Folder path must not contain .. or special characters';
    else if (!this.roots.some((root) => insideRoot(n.path!, root))) errors.path = `Folder must be inside one of: ${this.roots.join(', ')} (the server administrator can add more)`;
  }

  /** The folder to use, re-checked against the allowed roots on every call. */
  protected directory(ctx: ProviderContext): string {
    const path = ctx.config.path;
    if (!path) throw new ProviderConfigError('The folder path is missing');
    const full = resolve(path);
    if (!this.roots.some((root) => insideRoot(full, root))) throw new ProviderConfigError('That folder is not an allowed backup location');
    return full;
  }

  protected async connect(ctx: ProviderContext): Promise<string | undefined> {
    const dir = this.directory(ctx);
    try {
      await mkdir(dir, { recursive: true });
      await access(dir, constants.R_OK | constants.W_OK);
    } catch (error) {
      throw new ProviderError(`The folder cannot be read or written (${(error as NodeJS.ErrnoException).code ?? 'error'}). Check it exists and the server has permission.`);
    }
    return dir;
  }

  async uploadBackup(ctx: ProviderContext, fileName: string, data: Buffer): Promise<StoredBackup> {
    const dir = await this.ready(ctx);
    const path = this.file(dir, fileName);
    const partial = `${path}.partial`;
    try {
      // Write then rename: a power cut never leaves a half-written file that looks like a backup.
      await writeFile(partial, data, { flag: 'w' });
      await rename(partial, path);
    } catch (error) {
      await rm(partial, { force: true }).catch(() => undefined);
      throw new ProviderError(`Could not write the file (${(error as NodeJS.ErrnoException).code ?? 'error'})`);
    }
    return { ref: fileName, name: fileName, sizeBytes: data.length, modifiedAt: ctx.now() };
  }

  async listBackups(ctx: ProviderContext): Promise<StoredBackup[]> {
    const dir = this.directory(ctx);
    let names: string[];
    try {
      names = await readdir(dir);
    } catch (error) {
      if ((error as NodeJS.ErrnoException).code === 'ENOENT') return [];
      throw new ProviderError(`The folder cannot be read (${(error as NodeJS.ErrnoException).code ?? 'error'})`);
    }
    const found: StoredBackup[] = [];
    for (const name of names.filter((n) => n.endsWith(BACKUP_FILE_EXTENSION))) {
      const info = await stat(join(dir, name)).catch(() => null);
      if (info?.isFile()) found.push({ ref: name, name, sizeBytes: info.size, modifiedAt: info.mtime });
    }
    return found.sort((a, b) => (b.modifiedAt?.getTime() ?? 0) - (a.modifiedAt?.getTime() ?? 0));
  }

  async downloadBackup(ctx: ProviderContext, ref: string): Promise<Buffer> {
    try {
      return await readFile(this.file(this.directory(ctx), ref));
    } catch (error) {
      if (error instanceof ProviderError) throw error;
      if ((error as NodeJS.ErrnoException).code === 'ENOENT') throw new ProviderNotFoundError('That backup file was not found in the folder');
      throw new ProviderError(`Could not read the file (${(error as NodeJS.ErrnoException).code ?? 'error'})`);
    }
  }

  async deleteBackup(ctx: ProviderContext, ref: string): Promise<void> {
    await rm(this.file(this.directory(ctx), ref), { force: true });
  }

  protected async ready(ctx: ProviderContext): Promise<string> {
    const dir = this.directory(ctx);
    await mkdir(dir, { recursive: true }).catch((error: NodeJS.ErrnoException) => {
      throw new ProviderError(`The folder cannot be created (${error.code ?? 'error'})`);
    });
    return dir;
  }

  /** A file inside [dir]: only a bare file name, never a path. */
  protected file(dir: string, name: string): string {
    if (basename(name) !== name || name.includes('/') || name.includes('\\') || name === '..' || name === '.' || /[\u0000-\u001f]/.test(name)) {
      throw new ProviderConfigError('That file name is not valid');
    }
    return join(dir, name);
  }
}

/**
 * A Windows network share (\\host\share\folder) reached through the server's
 * own Windows login — the server PC must already be allowed to open the share.
 * Because Windows sends the server's credentials to whatever host is named,
 * only hosts the administrator lists in BACKUP_SMB_HOSTS can be used.
 */
export class SmbShareProvider extends FolderProvider {
  override readonly id = 'SMB';

  constructor(private readonly allowedHosts: string[]) {
    super([]);
  }

  override describe(): ProviderDescriptor {
    const supported = process.platform === 'win32';
    const enabled = supported && this.allowedHosts.length > 0;
    return {
      id: this.id,
      label: 'LAN / NAS (SMB share)',
      kind: 'NETWORK',
      oauth: false,
      available: enabled,
      unavailableReason: !supported
        ? 'SMB shares work directly only on a Windows server. On Linux, mount the share and use "Server folder".'
        : this.allowedHosts.length === 0
          ? 'The server administrator must list allowed hosts in BACKUP_SMB_HOSTS first.'
          : undefined,
      description: 'A Windows / Samba share such as \\\\nas\\backups. The server PC must already be able to open the share with its own Windows login.',
      fields: [
        { key: 'host', label: 'Server name or IP', type: 'text', required: true, secret: false, placeholder: 'nas or 192.168.1.20' },
        { key: 'share', label: 'Share name', type: 'text', required: true, secret: false, placeholder: 'backups' },
        { key: 'folder', label: 'Folder inside the share', type: 'text', required: false, secret: false, defaultValue: 'CHAWLI SMART FARMS Backups' },
      ],
    };
  }

  protected override validateExtra(n: Record<string, string>, errors: Record<string, string>): void {
    if (n.host && !/^[A-Za-z0-9._-]{1,253}$/.test(n.host)) errors.host = 'Server name looks wrong (use a name or IP address only)';
    else if (n.host && this.allowedHosts.length > 0 && !this.allowedHosts.includes(n.host.toLowerCase())) {
      errors.host = 'This server is not allowed by the server administrator';
    }
    if (n.share && !/^[A-Za-z0-9 ._$-]{1,80}$/.test(n.share)) errors.share = 'Share name looks wrong';
    if (n.folder && (n.folder.split(/[\\/]/).includes('..') || /[\u0000-\u001f:*?"<>|]/.test(n.folder))) errors.folder = 'Folder must not contain .. or special characters';
  }

  protected override directory(ctx: ProviderContext): string {
    if (process.platform !== 'win32') throw new ProviderConfigError('SMB shares are supported directly only on a Windows server. Mount the share and use "Server folder" instead.');
    const { host, share } = ctx.config;
    if (!host || !share) throw new ProviderConfigError('The server name or share name is missing');
    if (!this.allowedHosts.includes(host.toLowerCase())) throw new ProviderConfigError('This server is not allowed by the server administrator');
    const folder = (ctx.config.folder || 'CHAWLI SMART FARMS Backups').split(/[\\/]/).filter(Boolean);
    if (folder.includes('..')) throw new ProviderConfigError('Folder must not contain ..');
    return `\\\\${host}\\${share}${folder.length ? `\\${folder.join('\\')}` : ''}`;
  }
}
