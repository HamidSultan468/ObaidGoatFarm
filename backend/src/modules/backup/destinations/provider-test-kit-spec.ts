import { NetworkPolicy } from './network-policy.js';
import type { ProviderContext } from './provider.types.js';

export interface RecordedCall {
  method: string;
  url: string;
  headers: Record<string, string>;
  body: Buffer | string | null;
}

export type Responder = (call: RecordedCall) => Response | Promise<Response> | undefined;

/** A fetch that records every request and answers from [responders] (first one that returns a Response wins). */
export function fakeFetch(...responders: Responder[]) {
  const calls: RecordedCall[] = [];
  const fn = (async (input: string | URL | Request, init?: RequestInit) => {
    const headers: Record<string, string> = {};
    new Headers(init?.headers).forEach((value, key) => (headers[key.toLowerCase()] = value));
    const raw = init?.body as unknown;
    const body = raw == null ? null : Buffer.isBuffer(raw) || raw instanceof Uint8Array ? Buffer.from(raw as Uint8Array) : String(raw);
    const call: RecordedCall = { method: (init?.method ?? 'GET').toUpperCase(), url: String(input), headers, body };
    calls.push(call);
    for (const responder of responders) {
      const response = await responder(call);
      if (response) return response;
    }
    return new Response('unexpected request', { status: 599 });
  }) as typeof fetch;
  return { fn, calls };
}

export const json = (value: unknown, status = 200, headers: Record<string, string> = {}) =>
  new Response(JSON.stringify(value), { status, headers: { 'Content-Type': 'application/json', ...headers } });

export const bytes = (value: Buffer | string, status = 200, headers: Record<string, string> = {}) => new Response(Buffer.from(value), { status, headers });

/** A provider context with an in-memory settings object and a network policy that accepts any public/loopback address. */
export function makeContext(
  config: Record<string, string>,
  fetchFn: typeof fetch,
  extras: Partial<ProviderContext> = {},
): ProviderContext & { saved: Array<Record<string, string>> } {
  const saved: Array<Record<string, string>> = [];
  return {
    config,
    fetch: fetchFn,
    network: new NetworkPolicy({ allowPrivate: true, allowLoopback: true, resolve: async () => ['93.184.216.34'] }),
    oauthClient: { clientId: 'client-id', clientSecret: 'client-secret' },
    now: () => new Date('2026-12-10T10:00:00.000Z'),
    persist: async (patch) => {
      saved.push(patch);
      Object.assign(config, patch);
    },
    ...extras,
    saved,
  };
}

/** A well-formed encrypted-backup-looking file (header TSMB), for restore checks. */
export function fakeBackupFile(size = 200): Buffer {
  return Buffer.concat([Buffer.from('TSMB'), Buffer.alloc(size, 7)]);
}
