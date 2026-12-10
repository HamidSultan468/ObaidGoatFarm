import { Logger } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { BackupService } from './backup.service.js';
import type { UploadOutcome } from './destinations/backup-destination.service.js';

/** Builds a BackupService with only what copyToDestinations touches (the real constructor needs the whole app). */
function serviceWith(outcomes: UploadOutcome[] | Error) {
  const notifyByRule = vi.fn().mockResolvedValue(undefined);
  const service = Object.create(BackupService.prototype) as Record<string, unknown>;
  service.logger = new Logger('test');
  service.notifications = { notifyByRule };
  service.destinations = { uploadToAll: vi.fn().mockImplementation(async () => { if (outcomes instanceof Error) throw outcomes; return outcomes; }) };
  const copy = (trigger: 'MANUAL' | 'SCHEDULED') =>
    (service as unknown as { copyToDestinations: (w: string, b: object, f: Buffer, t: string) => Promise<UploadOutcome[]> }).copyToDestinations('w1', { id: 'b1', startedAt: new Date() }, Buffer.from('x'), trigger);
  return { copy, notifyByRule };
}

describe('copying a finished backup to destinations', () => {
  it('stays silent when every destination got the copy', async () => {
    const { copy, notifyByRule } = serviceWith([{ destinationId: 'd1', label: 'Google Drive', ok: true }]);
    expect(await copy('MANUAL')).toHaveLength(1);
    expect(notifyByRule).not.toHaveBeenCalled();
  });

  it('warns once with a short translatable template and no provider error text when one destination fails', async () => {
    const { copy, notifyByRule } = serviceWith([
      { destinationId: 'd1', label: 'Google Drive', ok: true },
      { destinationId: 'd2', label: 'Amazon S3', ok: false, error: 'S3 storage: access was denied — the signature does not match' },
    ]);
    await copy('SCHEDULED');
    expect(notifyByRule).toHaveBeenCalledTimes(1);
    const note = notifyByRule.mock.calls[0]![1] as { severity: string; template: { key: string; params: Record<string, number> }; body: string };
    expect(note.severity).toBe('WARNING');
    expect(note.template).toEqual({ key: 'backup_copy_failed', params: { failed: 1, total: 2 } });
    expect(note.body).toContain('daily backup is safe on the server');
    expect(note.body).toContain('1 of 2 places');
    expect(note.body).not.toContain('signature');
  });

  it('never fails the backup when the destinations layer itself breaks', async () => {
    const { copy, notifyByRule } = serviceWith(new Error('database down'));
    expect(await copy('MANUAL')).toEqual([]);
    expect(notifyByRule).not.toHaveBeenCalled();
  });
});
