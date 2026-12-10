import { describe, expect, it } from 'vitest';
import { NetworkPolicy } from './network-policy.js';
import { ProviderConfigError } from './provider-errors.js';

const resolving = (...addresses: string[]) => async () => addresses;

describe('NetworkPolicy', () => {
  it('always refuses loopback, link-local (cloud metadata) and unspecified addresses', async () => {
    const policy = new NetworkPolicy({ allowPrivate: true });
    for (const host of ['127.0.0.1', '::1', '169.254.169.254', '0.0.0.0', '224.0.0.1', 'fe80::1']) {
      await expect(policy.assertAllowed(host), host).rejects.toBeInstanceOf(ProviderConfigError);
    }
  });

  it('refuses a name that resolves to a forbidden address (DNS pointing inside)', async () => {
    const policy = new NetworkPolicy({ allowPrivate: true, resolve: resolving('10.0.0.5', '169.254.169.254') });
    await expect(policy.assertAllowed('innocent.example.com')).rejects.toThrow(/cannot be used/);
  });

  it('allows LAN ranges only when the administrator opted in', async () => {
    for (const host of ['10.1.2.3', '172.16.0.9', '172.31.255.1', '192.168.1.20', 'fd12:3456::1']) {
      await expect(new NetworkPolicy({ allowPrivate: true }).assertAllowed(host), host).resolves.toBeUndefined();
      await expect(new NetworkPolicy({ allowPrivate: false }).assertAllowed(host), host).rejects.toThrow(/Private network/);
    }
  });

  it('allows ordinary public addresses and lets 172.32.x through (outside 172.16/12)', async () => {
    const policy = new NetworkPolicy({ allowPrivate: false, resolve: resolving('93.184.216.34') });
    await expect(policy.assertAllowed('example.com')).resolves.toBeUndefined();
    await expect(policy.assertAllowed('172.32.0.1')).resolves.toBeUndefined();
  });

  it('treats an IPv4-mapped loopback as loopback, and an unresolvable name as a clear error', async () => {
    await expect(new NetworkPolicy({ allowPrivate: true }).assertAllowed('::ffff:127.0.0.1')).rejects.toThrow(/itself/);
    const failing = new NetworkPolicy({ allowPrivate: true, resolve: async () => { throw new Error('ENOTFOUND'); } });
    await expect(failing.assertAllowed('nope.invalid')).rejects.toThrow(/could not be found/);
    await expect(failing.assertAllowed('  ')).rejects.toThrow(/Enter the server address/);
  });
});
