import { BadRequestException } from '@nestjs/common';
import { describe, expect, it, vi } from 'vitest';
import { WhatsAppService } from './whatsapp.service.js';

const build = (config: object | null = null, workspaceNumber: string | null = null) => {
  const prisma = {
    whatsAppConfig: { findUnique: vi.fn().mockResolvedValue(config), updateMany: vi.fn().mockResolvedValue({ count: 1 }) },
    workspace: {
      findUnique: vi.fn().mockImplementation(() => Promise.resolve({ whatsappBusinessNumber: workspaceNumber })),
      update: vi.fn().mockImplementation(({ data }) => {
        workspaceNumber = data.whatsappBusinessNumber;
        return Promise.resolve({});
      }),
    },
  };
  const service = new WhatsAppService(prisma as never, null as never, null as never, null as never, null as never, null as never, null as never);
  return { service, prisma };
};

describe('WhatsApp Business number', () => {
  it('with nothing entered the config says so', async () => {
    const { service } = build();
    expect(await service.getConfig('w1')).toEqual({ configured: false, businessNumber: null });
  });

  it('saves the number as E.164 before any Meta credentials exist, and clears it', async () => {
    const { service, prisma } = build();
    const saved = await service.saveBusinessNumber('w1', '0300 1234567');
    expect(prisma.workspace.update.mock.calls[0][0].data).toEqual({ whatsappBusinessNumber: '+923001234567' });
    expect(saved).toMatchObject({ configured: false, businessNumber: '+923001234567' });
    expect(await service.clearBusinessNumber('w1')).toEqual({ configured: false, businessNumber: null });
  });

  it('keeps the connected config in step with the number', async () => {
    const config = { phoneNumberId: '123456', displayPhone: null, verifyToken: 'v', isEnabled: true };
    const { service, prisma } = build(config);
    await service.saveBusinessNumber('w1', '+923001234567');
    expect(prisma.whatsAppConfig.updateMany.mock.calls[0][0].data).toEqual({ displayPhone: '+923001234567' });
  });

  it('refuses a number that is not a phone number', async () => {
    const { service } = build();
    await expect(service.saveBusinessNumber('w1', 'abc')).rejects.toBeInstanceOf(BadRequestException);
  });
});
