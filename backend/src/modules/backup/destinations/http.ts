import { ProviderAuthError, ProviderConfigError, ProviderError, ProviderNotFoundError, ProviderUnavailableError } from './provider-errors.js';

export interface RequestOptions extends Omit<RequestInit, 'signal' | 'body'> {
  /** A Buffer is sent as raw bytes. */
  body?: BodyInit | Buffer | null;
  /** Milliseconds; uploads and downloads of big files need more than the default. */
  timeoutMs?: number;
  /** Statuses that are an expected answer, not an error (e.g. 404 while probing, 405 on "folder exists"). */
  okStatuses?: number[];
}

/** Short, secret-free excerpt of an error body for the owner's message. */
function excerpt(text: string): string {
  return text.replace(/\s+/g, ' ').replace(/<[^>]+>/g, ' ').trim().slice(0, 200);
}

/**
 * One place that turns "fetch" outcomes into provider errors: network trouble
 * and 5xx become "unavailable", 401/403 become "auth", 404 "not found", other
 * 4xx a message with the service's own explanation.
 */
export async function request(fetchFn: typeof fetch, what: string, url: string, options: RequestOptions = {}): Promise<Response> {
  const { timeoutMs = 30_000, okStatuses = [], body: payload, ...init } = options;
  let response: Response;
  try {
    response = await fetchFn(url, { ...init, body: payload as BodyInit | null | undefined, signal: AbortSignal.timeout(timeoutMs) });
  } catch (error) {
    const timedOut = (error as Error).name === 'TimeoutError' || (error as Error).name === 'AbortError';
    throw new ProviderUnavailableError(timedOut ? `${what}: the server did not answer in time` : `${what}: could not connect (${(error as Error).message})`);
  }
  if (response.ok || okStatuses.includes(response.status)) return response;

  const body = excerpt(await response.text().catch(() => ''));
  const detail = body ? ` — ${body}` : '';
  if (response.status === 401) throw new ProviderAuthError(`${what}: the login was refused or has expired${detail}`);
  if (response.status === 403) throw new ProviderAuthError(`${what}: access was denied${detail}`);
  if (response.status === 404) throw new ProviderNotFoundError(`${what}: not found${detail}`);
  if (response.status === 429 || response.status >= 500) throw new ProviderUnavailableError(`${what}: the service is busy or failing (${response.status})${detail}`);
  if (response.status === 507 || response.status === 413) throw new ProviderError(`${what}: no space left or the file is too large${detail}`);
  throw new ProviderError(`${what}: rejected (${response.status})${detail}`);
}

export async function requestJson<T>(fetchFn: typeof fetch, what: string, url: string, options: RequestOptions = {}): Promise<T> {
  const response = await request(fetchFn, what, url, options);
  try {
    return (await response.json()) as T;
  } catch {
    throw new ProviderUnavailableError(`${what}: the answer was not understood`);
  }
}

/** Parses a user typed http(s) URL; refuses anything else (file:, ftp:, javascript:). */
export function parseHttpUrl(value: string, label: string): URL {
  let url: URL;
  try {
    url = new URL(value.trim());
  } catch {
    throw new ProviderConfigError(`${label} is not a valid address`);
  }
  if (url.protocol !== 'https:' && url.protocol !== 'http:') throw new ProviderConfigError(`${label} must start with https:// or http://`);
  if (url.username || url.password) throw new ProviderConfigError(`${label} must not contain a username or password — enter them in their own fields`);
  return url;
}
