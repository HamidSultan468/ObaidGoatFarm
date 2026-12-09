import { describe, expect, it } from 'vitest';
import { contentDisposition, sanitizeFileName, sniffMimeType } from './file-type.util.js';

const bytes = (...values: number[]) => Buffer.from(values);

describe('sniffMimeType', () => {
  it('recognizes the allowed types by their magic bytes', () => {
    expect(sniffMimeType(bytes(0xff, 0xd8, 0xff, 0xe0, 0x00))).toBe('image/jpeg');
    expect(sniffMimeType(bytes(0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0x00))).toBe('image/png');
    expect(sniffMimeType(Buffer.concat([Buffer.from('RIFF'), bytes(0, 0, 0, 0), Buffer.from('WEBPVP8 ')]))).toBe('image/webp');
    expect(sniffMimeType(Buffer.from('%PDF-1.7\n'))).toBe('application/pdf');
  });

  it('rejects binary garbage and empty files', () => {
    expect(sniffMimeType(bytes(0x4d, 0x5a, 0x90, 0x00, 0xff, 0xfe, 0x01, 0x02))).toBeNull();
    expect(sniffMimeType(Buffer.alloc(0))).toBeNull();
  });

  it('rejects a RIFF file that is not WEBP (e.g. WAV)', () => {
    expect(sniffMimeType(Buffer.concat([Buffer.from('RIFF'), bytes(0, 0, 0, 0), Buffer.from('WAVE')]))).toBeNull();
  });

  it('accepts genuine plain text, including a voice-note transcript (never executed — always served as text/plain + nosniff)', () => {
    expect(sniffMimeType(Buffer.from('Vaccinated 3 goats today, cost 1500 rupees.'))).toBe('text/plain');
    // Looks like HTML/SVG, but it's still just text: safe as text/plain since the browser never
    // sniffs the Content-Type away from it (DocumentsController.download sets nosniff).
    expect(sniffMimeType(Buffer.from('<html><script>alert(1)</script>'))).toBe('text/plain');
    expect(sniffMimeType(Buffer.from('<svg xmlns='))).toBe('text/plain');
  });

  it('rejects text with embedded control/null bytes (not genuinely plain text)', () => {
    expect(sniffMimeType(Buffer.from('safe text\u0000hidden binary'))).toBeNull();
  });
});

describe('sanitizeFileName', () => {
  it('strips directories (path traversal) from the name', () => {
    expect(sanitizeFileName('../../etc/passwd')).toBe('passwd');
    expect(sanitizeFileName('C:\\Users\\me\\receipt.pdf')).toBe('receipt.pdf');
  });

  it('removes quotes and control characters that could break headers', () => {
    expect(sanitizeFileName('bad"\r\nname.pdf')).toBe('badname.pdf');
  });

  it('keeps Urdu names and falls back when nothing is left', () => {
    expect(sanitizeFileName('رسید.pdf')).toBe('رسید.pdf');
    expect(sanitizeFileName('..')).toBe('document');
    expect(sanitizeFileName('')).toBe('document');
  });
});

describe('contentDisposition', () => {
  it('gives an ASCII fallback plus the exact UTF-8 name', () => {
    expect(contentDisposition('رسید.pdf', false)).toBe(
      `attachment; filename="____.pdf"; filename*=UTF-8''${encodeURIComponent('رسید.pdf')}`,
    );
    expect(contentDisposition('photo.jpg', true)).toBe(`inline; filename="photo.jpg"; filename*=UTF-8''photo.jpg`);
  });
});
