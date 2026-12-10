import { connect as netConnect, type Socket } from 'node:net';
import { connect as tlsConnect, type TLSSocket } from 'node:tls';
import { ProviderAuthError, ProviderConfigError, ProviderError, ProviderNotFoundError, ProviderUnavailableError } from './provider-errors.js';

export interface FtpOptions {
  host: string;
  port: number;
  username: string;
  password: string;
  /** Explicit FTPS (AUTH TLS) for the control AND data connections. */
  secure: boolean;
  /** Accept a self-signed certificate (common on a NAS). Off by default. */
  allowSelfSigned?: boolean;
  timeoutMs?: number;
}

export interface FtpEntry {
  name: string;
  size: number;
  modifiedAt: Date | null;
}

interface Reply {
  code: number;
  text: string;
}

/** Control-channel values must never carry a line break: it would let a typed path inject a second FTP command. */
function safe(value: string): string {
  if (/[\r\n\u0000]/.test(value)) throw new ProviderConfigError('The path contains characters that are not allowed');
  return value;
}

/**
 * A small FTP / explicit-FTPS client on node:net / node:tls (no dependency):
 * passive mode only, binary transfers, one connection per operation.
 * The data connection always goes to the host the owner typed — never to the
 * address the server announces — which closes the FTP "bounce" hole.
 */
export class FtpClient {
  private socket: Socket | TLSSocket;
  private buffer = '';
  private replies: Reply[] = [];
  private waiting: Array<{ resolve: (r: Reply) => void; reject: (e: Error) => void }> = [];
  private partial: { code: string; lines: string[] } | null = null;
  private failure: Error | null = null;
  private closed = false;

  private constructor(
    socket: Socket,
    private readonly options: FtpOptions,
  ) {
    this.socket = socket;
    this.attach(socket);
  }

  static async open(options: FtpOptions): Promise<FtpClient> {
    const timeout = options.timeoutMs ?? 30_000;
    const socket = await new Promise<Socket>((resolve, reject) => {
      const s = netConnect({ host: options.host, port: options.port });
      s.setTimeout(timeout);
      s.once('connect', () => resolve(s));
      s.once('timeout', () => {
        s.destroy();
        reject(new ProviderUnavailableError('FTP server: the connection timed out'));
      });
      s.once('error', (e) => reject(new ProviderUnavailableError(`FTP server: could not connect (${e.message})`)));
    });
    socket.setTimeout(timeout);
    const client = new FtpClient(socket, options);
    try {
      await client.expect(await client.read(), [220], 'FTP server greeting');
      if (options.secure) await client.startTls();
      await client.login();
      await client.send('TYPE I', [200]);
      return client;
    } catch (error) {
      client.close();
      throw error;
    }
  }

  close(): void {
    this.closed = true;
    this.socket.destroy();
  }

  async ensureDirectory(path: string): Promise<void> {
    let current = '';
    for (const part of safe(path).split('/').filter(Boolean)) {
      current += `/${part}`;
      const reply = await this.raw(`MKD ${current}`);
      // 550 = exists (or no permission; the CWD below tells which).
      if (reply.code !== 257 && reply.code !== 550) throw this.error('FTP create folder', reply);
    }
    await this.send(`CWD ${path.startsWith('/') ? path : `/${path}`}`, [250], 'FTP folder');
  }

  async upload(name: string, data: Buffer): Promise<void> {
    const data$ = await this.openData();
    try {
      const start = await this.raw(`STOR ${safe(name)}`);
      if (start.code !== 150 && start.code !== 125) throw this.error('FTP upload', start);
      await new Promise<void>((resolve, reject) => {
        data$.once('error', reject);
        data$.end(data, () => resolve());
      });
    } finally {
      data$.destroy();
    }
    await this.expect(await this.read(), [226, 250], 'FTP upload');
  }

  async download(name: string): Promise<Buffer> {
    const data$ = await this.openData();
    const chunks: Buffer[] = [];
    const finished = new Promise<void>((resolve, reject) => {
      data$.on('data', (c: Buffer) => chunks.push(c));
      data$.once('end', resolve);
      data$.once('close', resolve);
      data$.once('error', reject);
    });
    const start = await this.raw(`RETR ${safe(name)}`);
    if (start.code !== 150 && start.code !== 125) {
      data$.destroy();
      throw this.error('FTP download', start);
    }
    await finished;
    await this.expect(await this.read(), [226, 250], 'FTP download');
    return Buffer.concat(chunks);
  }

  async remove(name: string): Promise<void> {
    const reply = await this.raw(`DELE ${safe(name)}`);
    if (reply.code !== 250 && reply.code !== 550) throw this.error('FTP delete', reply);
  }

  async list(): Promise<FtpEntry[]> {
    const mlsd = await this.listing('MLSD');
    if (mlsd !== null) return mlsd.split(/\r?\n/).filter(Boolean).flatMap((line) => parseMlsd(line));
    const names = (await this.listing('NLST')) ?? '';
    const entries: FtpEntry[] = [];
    for (const name of names.split(/\r?\n/).map((n) => n.trim()).filter(Boolean).slice(0, 500)) {
      const size = await this.raw(`SIZE ${safe(name)}`);
      const modified = await this.raw(`MDTM ${safe(name)}`);
      entries.push({ name, size: size.code === 213 ? Number(size.text.trim()) : 0, modifiedAt: modified.code === 213 ? parseFtpTime(modified.text.trim()) : null });
    }
    return entries;
  }

  // --- protocol ------------------------------------------------------------------

  private async login(): Promise<void> {
    const user = await this.raw(`USER ${safe(this.options.username)}`);
    if (user.code === 230) return;
    if (user.code !== 331 && user.code !== 332) throw new ProviderAuthError('FTP server: the username was not accepted');
    const pass = await this.raw(`PASS ${safe(this.options.password)}`);
    if (pass.code === 530 || pass.code === 430) throw new ProviderAuthError('FTP server: the username or password is wrong');
    if (pass.code !== 230 && pass.code !== 202) throw this.error('FTP login', pass);
  }

  private async startTls(): Promise<void> {
    const auth = await this.raw('AUTH TLS');
    if (auth.code !== 234) throw new ProviderConfigError('This FTP server does not support secure (TLS) connections. Turn "Secure connection" off only if the network is trusted.');
    this.socket.removeAllListeners('data');
    const secured = await new Promise<TLSSocket>((resolve, reject) => {
      const t = tlsConnect({ socket: this.socket, servername: this.options.host, rejectUnauthorized: !this.options.allowSelfSigned });
      t.once('secureConnect', () => resolve(t));
      t.once('error', (e) => reject(new ProviderUnavailableError(`FTP server: the secure connection failed (${e.message})`)));
    });
    this.socket = secured;
    secured.setTimeout(this.options.timeoutMs ?? 30_000);
    this.attach(secured);
    await this.send('PBSZ 0', [200]);
    await this.send('PROT P', [200]);
  }

  private async listing(command: 'MLSD' | 'NLST'): Promise<string | null> {
    const data$ = await this.openData();
    const chunks: Buffer[] = [];
    const finished = new Promise<void>((resolve, reject) => {
      data$.on('data', (c: Buffer) => chunks.push(c));
      data$.once('end', resolve);
      data$.once('close', resolve);
      data$.once('error', reject);
    });
    const start = await this.raw(command);
    if (start.code !== 150 && start.code !== 125) {
      data$.destroy();
      // 550 on an empty folder is normal for NLST; 500/501/502 mean MLSD is unsupported.
      if (command === 'MLSD' && [500, 501, 502, 504].includes(start.code)) return null;
      if (start.code === 550 || start.code === 450) return '';
      throw this.error('FTP list', start);
    }
    await finished;
    await this.expect(await this.read(), [226, 250], 'FTP list');
    return Buffer.concat(chunks).toString('utf8');
  }

  private async openData(): Promise<Socket | TLSSocket> {
    let port: number;
    const epsv = await this.raw('EPSV');
    if (epsv.code === 229) {
      const m = /\(\|\|\|(\d+)\|\)/.exec(epsv.text);
      if (!m) throw new ProviderUnavailableError('FTP server: unexpected passive-mode answer');
      port = Number(m[1]);
    } else {
      const pasv = await this.raw('PASV');
      const m = /(\d+),(\d+),(\d+),(\d+),(\d+),(\d+)/.exec(pasv.text);
      if (pasv.code !== 227 || !m) throw this.error('FTP passive mode', pasv);
      port = Number(m[5]) * 256 + Number(m[6]);
    }
    const timeout = this.options.timeoutMs ?? 30_000;
    return new Promise((resolve, reject) => {
      const onError = (e: Error) => reject(new ProviderUnavailableError(`FTP server: the data connection failed (${e.message})`));
      if (this.options.secure) {
        const t = tlsConnect({
          host: this.options.host,
          port,
          servername: this.options.host,
          rejectUnauthorized: !this.options.allowSelfSigned,
          session: (this.socket as TLSSocket).getSession?.(),
        });
        t.setTimeout(timeout);
        t.once('secureConnect', () => resolve(t));
        t.once('error', onError);
      } else {
        const s = netConnect({ host: this.options.host, port });
        s.setTimeout(timeout);
        s.once('connect', () => resolve(s));
        s.once('error', onError);
      }
    });
  }

  private async send(command: string, ok: number[], what = 'FTP server'): Promise<Reply> {
    return this.expect(await this.raw(command), ok, what);
  }

  private async raw(command: string): Promise<Reply> {
    if (this.closed) throw new ProviderUnavailableError('FTP server: the connection was closed');
    this.socket.write(`${command}\r\n`);
    return this.read();
  }

  private expect(reply: Reply, ok: number[], what: string): Reply {
    if (!ok.includes(reply.code)) throw this.error(what, reply);
    return reply;
  }

  private error(what: string, reply: Reply): ProviderError {
    const detail = reply.text.replace(/\s+/g, ' ').slice(0, 160);
    if (reply.code === 530 || reply.code === 532) return new ProviderAuthError(`${what}: not logged in`);
    if (reply.code === 550) return new ProviderNotFoundError(`${what}: file or folder not found, or no permission (${detail})`);
    if (reply.code >= 400 && reply.code < 500) return new ProviderUnavailableError(`${what}: the server is busy or refused (${reply.code} ${detail})`);
    return new ProviderError(`${what}: rejected (${reply.code} ${detail})`);
  }

  // --- reply parsing ---------------------------------------------------------------

  private attach(socket: Socket): void {
    socket.on('data', (chunk: Buffer) => {
      this.buffer += chunk.toString('utf8');
      let index: number;
      while ((index = this.buffer.indexOf('\n')) >= 0) {
        const line = this.buffer.slice(0, index).replace(/\r$/, '');
        this.buffer = this.buffer.slice(index + 1);
        this.onLine(line);
      }
    });
    const fail = (message: string) => {
      this.failure ??= new ProviderUnavailableError(message);
      for (const w of this.waiting.splice(0)) w.reject(this.failure);
    };
    socket.on('error', (e) => fail(`FTP server: connection error (${e.message})`));
    socket.on('timeout', () => {
      socket.destroy();
      fail('FTP server: the connection timed out');
    });
    socket.on('close', () => {
      if (!this.closed) fail('FTP server: the connection was closed');
    });
  }

  private onLine(line: string): void {
    if (this.partial) {
      this.partial.lines.push(line);
      if (line.startsWith(`${this.partial.code} `)) {
        const done = this.partial;
        this.partial = null;
        this.push({ code: Number(done.code), text: done.lines.join('\n') });
      }
      return;
    }
    const m = /^(\d{3})([ -])(.*)$/.exec(line);
    if (!m) return;
    if (m[2] === '-') this.partial = { code: m[1]!, lines: [m[3]!] };
    else this.push({ code: Number(m[1]), text: m[3]! });
  }

  private push(reply: Reply): void {
    const waiter = this.waiting.shift();
    if (waiter) waiter.resolve(reply);
    else this.replies.push(reply);
  }

  private read(): Promise<Reply> {
    const ready = this.replies.shift();
    if (ready) return Promise.resolve(ready);
    if (this.failure) return Promise.reject(this.failure);
    return new Promise((resolve, reject) => this.waiting.push({ resolve, reject }));
  }
}

/** `type=file;size=1234;modify=20260101120000; name` */
function parseMlsd(line: string): FtpEntry[] {
  const space = line.indexOf(' ');
  if (space < 0) return [];
  const facts = Object.fromEntries(
    line
      .slice(0, space)
      .split(';')
      .filter(Boolean)
      .map((f) => {
        const [k, ...v] = f.split('=');
        return [k!.toLowerCase(), v.join('=')];
      }),
  ) as Record<string, string>;
  if (facts.type !== 'file') return [];
  return [{ name: line.slice(space + 1), size: Number(facts.size ?? 0), modifiedAt: facts.modify ? parseFtpTime(facts.modify) : null }];
}

function parseFtpTime(value: string): Date | null {
  const m = /^(\d{4})(\d{2})(\d{2})(\d{2})(\d{2})(\d{2})/.exec(value);
  return m ? new Date(Date.UTC(Number(m[1]), Number(m[2]) - 1, Number(m[3]), Number(m[4]), Number(m[5]), Number(m[6]))) : null;
}
