import { describe, expect, it } from 'vitest';
import type { DestinationsConfig } from './destinations.config.js';
import { ProviderConfigError } from './provider-errors.js';
import { BackupProviderRegistry, createDefaultRegistry } from './provider-registry.js';
import type { BackupStorageProvider } from './provider.types.js';

const config: DestinationsConfig = {
  oauthRedirectBase: 'https://api.example.com',
  allowPrivateHosts: true,
  localRoots: [process.platform === 'win32' ? 'C:\\backups-root' : '/srv/backups-root'],
  smbHosts: ['nas'],
  oauthClients: {},
};

describe('BackupProviderRegistry', () => {
  it('registers every built-in destination type once', () => {
    const ids = createDefaultRegistry(config).all().map((p) => p.id);
    expect(ids.sort()).toEqual(['DROPBOX', 'FTP', 'GOOGLE_DRIVE', 'LOCAL_FOLDER', 'ONEDRIVE', 'S3', 'SFTP', 'SMB', 'WEBDAV']);
  });

  it('rejects a duplicate id and an unknown id', () => {
    const registry = createDefaultRegistry(config);
    expect(() => registry.register(registry.get('S3'))).toThrow(/already registered/);
    expect(() => registry.get('DOES_NOT_EXIST')).toThrow(ProviderConfigError);
    expect(registry.has('S3')).toBe(true);
    expect(registry.has('NOPE')).toBe(false);
  });

  it('accepts a custom provider that implements the interface (pluggable)', async () => {
    const custom: BackupStorageProvider = {
      id: 'CUSTOM',
      describe: () => ({ id: 'CUSTOM', label: 'Custom', kind: 'LOCAL', description: '', oauth: false, fields: [], available: true }),
      validateConfig: () => ({ valid: true, errors: {}, normalized: {} }),
      testConnection: async () => ({ ok: true, message: 'ok' }),
      uploadBackup: async (_c, name, data) => ({ ref: name, name, sizeBytes: data.length, modifiedAt: null }),
      listBackups: async () => [],
      downloadBackup: async () => Buffer.alloc(0),
      restoreBackup: async () => Buffer.alloc(0),
      deleteBackup: async () => undefined,
    };
    const registry = new BackupProviderRegistry().register(custom);
    expect(registry.get('CUSTOM')).toBe(custom);
  });

  it('every descriptor is well formed: secrets are password fields, no secret has a default, keys are unique', () => {
    for (const provider of createDefaultRegistry(config).all()) {
      const d = provider.describe();
      expect(d.id).toBe(provider.id);
      expect(d.label.length).toBeGreaterThan(2);
      expect(new Set(d.fields.map((f) => f.key)).size).toBe(d.fields.length);
      for (const field of d.fields) {
        if (field.secret) {
          expect(field.type, `${d.id}.${field.key}`).toBe('password');
          expect(field.defaultValue, `${d.id}.${field.key}`).toBeUndefined();
        }
      }
      if (d.oauth) expect(provider.oauth).toBeDefined();
    }
  });

  it('validateConfig reports every missing required field and drops unknown keys', () => {
    const s3 = createDefaultRegistry(config).get('S3');
    const empty = s3.validateConfig({});
    expect(empty.valid).toBe(false);
    expect(Object.keys(empty.errors).sort()).toEqual(['accessKeyId', 'bucket', 'secretAccessKey']);
    const ok = s3.validateConfig({ bucket: 'my-bucket', accessKeyId: 'AKIAEXAMPLE1234', secretAccessKey: 'x'.repeat(20), evil: 'ignored' });
    expect(ok.valid).toBe(true);
    expect(ok.normalized.evil).toBeUndefined();
    expect(ok.normalized.region).toBe('us-east-1');
  });
});
