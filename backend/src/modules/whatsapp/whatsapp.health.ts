/**
 * WhatsApp connection health. Each check reports a level; the overall status
 * is derived from the worst one, so the app can show one clear badge plus the
 * reason behind it.
 *
 * - FAIL  → nothing can work (not configured, disabled, token rejected, Meta unreachable)
 * - WARN  → it works partly (no webhook traffic seen yet, last reply failed, AI not set up)
 * - INFO  → optional extras that are off (voice notes, your own phone not linked)
 */

export type HealthLevel = 'OK' | 'INFO' | 'WARN' | 'FAIL';

export type HealthCheckKey = 'CONFIG' | 'ENABLED' | 'GRAPH' | 'WEBHOOK' | 'REPLIES' | 'AI' | 'MY_LINK' | 'VOICE';

export interface HealthCheck {
  key: HealthCheckKey;
  level: HealthLevel;
  /** Technical detail for the owner (English), e.g. "Graph API 401: Invalid OAuth access token". */
  detail?: string;
}

export type HealthStatus = 'CONNECTED' | 'DEGRADED' | 'DISCONNECTED';

export function overallStatus(checks: HealthCheck[]): HealthStatus {
  if (checks.some((c) => c.level === 'FAIL')) return 'DISCONNECTED';
  if (checks.some((c) => c.level === 'WARN')) return 'DEGRADED';
  return 'CONNECTED';
}

/** Webhook traffic older than this (or none at all) means Meta may not be delivering messages. */
export const WEBHOOK_STALE_MS = 7 * 24 * 60 * 60_000;

export function webhookCheck(lastInboundAt: Date | null, now = new Date()): HealthCheck {
  if (!lastInboundAt) return { key: 'WEBHOOK', level: 'WARN', detail: 'No message has reached the webhook yet' };
  if (now.getTime() - lastInboundAt.getTime() > WEBHOOK_STALE_MS) {
    return { key: 'WEBHOOK', level: 'WARN', detail: `Last message received ${lastInboundAt.toISOString()}` };
  }
  return { key: 'WEBHOOK', level: 'OK', detail: `Last message received ${lastInboundAt.toISOString()}` };
}

export function repliesCheck(lastOutbound: { status: string; error: string | null } | null): HealthCheck {
  if (!lastOutbound) return { key: 'REPLIES', level: 'OK', detail: 'No replies sent yet' };
  if (lastOutbound.status === 'FAILED') return { key: 'REPLIES', level: 'WARN', detail: lastOutbound.error ?? 'Last reply failed' };
  return { key: 'REPLIES', level: 'OK' };
}

/** Maps the Graph API probe result (phone-number lookup with the stored token) to a check. */
export function graphCheck(result: { ok: true; verifiedName?: string } | { ok: false; httpStatus?: number; message: string }): HealthCheck {
  if (result.ok) return { key: 'GRAPH', level: 'OK', detail: result.verifiedName };
  if (result.httpStatus === 401 || result.httpStatus === 403) return { key: 'GRAPH', level: 'FAIL', detail: `Access token rejected: ${result.message}` };
  if (result.httpStatus) return { key: 'GRAPH', level: 'FAIL', detail: `Graph API ${result.httpStatus}: ${result.message}` };
  return { key: 'GRAPH', level: 'FAIL', detail: `WhatsApp could not be reached: ${result.message}` };
}
