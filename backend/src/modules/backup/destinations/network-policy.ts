import { lookup } from 'node:dns/promises';
import { isIP } from 'node:net';
import { ProviderConfigError } from './provider-errors.js';

export interface NetworkPolicyOptions {
  /** LAN / NAS hosts (10.x, 172.16-31.x, 192.168.x, fc00::/7). Needed for a NAS on the same network as the server. */
  allowPrivate: boolean;
  /** Only for tests: 127.x / ::1. Never enabled in production code paths. */
  allowLoopback?: boolean;
  resolve?: (host: string) => Promise<string[]>;
}

/**
 * Where a user-typed host may point. A workspace owner types an S3 endpoint,
 * a WebDAV URL or an FTP host, so the server would otherwise be a proxy into
 * its own network (SSRF). Loopback, link-local (cloud metadata 169.254.x),
 * "any" and multicast addresses are ALWAYS refused; private LAN ranges are
 * allowed only when the administrator opts in (BACKUP_ALLOW_PRIVATE_HOSTS).
 */
export class NetworkPolicy {
  constructor(private readonly options: NetworkPolicyOptions) {}

  async assertAllowed(host: string): Promise<void> {
    const clean = host.trim().replace(/^\[|\]$/g, '');
    if (!clean) throw new ProviderConfigError('Enter the server address');
    const addresses = isIP(clean) ? [clean] : await this.resolve(clean);
    if (addresses.length === 0) throw new ProviderConfigError(`The address "${clean}" could not be found`);
    for (const address of addresses) {
      const reason = this.refusal(address);
      if (reason) throw new ProviderConfigError(reason);
    }
  }

  private async resolve(host: string): Promise<string[]> {
    try {
      if (this.options.resolve) return await this.options.resolve(host);
      return (await lookup(host, { all: true })).map((entry) => entry.address);
    } catch {
      throw new ProviderConfigError(`The address "${host}" could not be found`);
    }
  }

  private refusal(address: string): string | null {
    const ip = address.toLowerCase().replace(/^::ffff:/, '');
    if (isIP(ip) === 4) {
      const [a, b] = ip.split('.').map(Number) as [number, number];
      if (a === 127) return this.options.allowLoopback ? null : 'This server itself cannot be used as a backup destination';
      if (a === 0 || a >= 224) return 'This address cannot be used as a backup destination';
      if (a === 169 && b === 254) return 'This address cannot be used as a backup destination';
      if (a === 10 || (a === 172 && b >= 16 && b <= 31) || (a === 192 && b === 168)) {
        return this.options.allowPrivate ? null : 'Private network addresses are not allowed by the server administrator';
      }
      return null;
    }
    if (ip === '::1') return this.options.allowLoopback ? null : 'This server itself cannot be used as a backup destination';
    if (ip === '::' || ip.startsWith('ff') || ip.startsWith('fe80')) return 'This address cannot be used as a backup destination';
    if (ip.startsWith('fc') || ip.startsWith('fd')) {
      return this.options.allowPrivate ? null : 'Private network addresses are not allowed by the server administrator';
    }
    return null;
  }
}
