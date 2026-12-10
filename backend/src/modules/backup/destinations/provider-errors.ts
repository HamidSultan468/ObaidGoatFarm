/**
 * Errors a storage provider can raise. The destination service maps each kind
 * to a clean 4xx/5xx response — a provider failure must never surface as a
 * raw 500 stack trace. Messages are written for the farm owner, contain no
 * secrets, and are safe to show.
 */
export class ProviderError extends Error {
  constructor(
    message: string,
    readonly kind: 'config' | 'auth' | 'unavailable' | 'not_found' | 'rejected' = 'rejected',
  ) {
    super(message);
    this.name = new.target.name;
  }
}

/** The settings are wrong or incomplete (HTTP 400). */
export class ProviderConfigError extends ProviderError {
  constructor(message: string) {
    super(message, 'config');
  }
}

/** The login expired, was revoked, or the credentials are wrong: the owner must sign in / re-enter them (HTTP 409). */
export class ProviderAuthError extends ProviderError {
  constructor(message: string) {
    super(message, 'auth');
  }
}

/** The service could not be reached or failed on its side (HTTP 502). */
export class ProviderUnavailableError extends ProviderError {
  constructor(message: string) {
    super(message, 'unavailable');
  }
}

/** The file or folder does not exist (HTTP 404). */
export class ProviderNotFoundError extends ProviderError {
  constructor(message: string) {
    super(message, 'not_found');
  }
}
