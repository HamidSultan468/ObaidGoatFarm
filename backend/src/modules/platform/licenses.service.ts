import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { PrismaService } from '../../prisma/prisma.service.js';

export interface LicenseInput {
  clientName?: string;
  contactEmail?: string | null;
  workspaceId?: string | null;
  status?: 'ACTIVE' | 'BLOCKED';
  expiresAt?: string;
  notes?: string | null;
}

/** Whether a licence closes its workspace now: blocked, or past its expiry. */
export function licenseProblem(license: { status: string; expiresAt: Date } | null | undefined, now = new Date()): 'BLOCKED' | 'EXPIRED' | null {
  if (!license) return null;
  if (license.status === 'BLOCKED') return 'BLOCKED';
  return license.expiresAt.getTime() < now.getTime() ? 'EXPIRED' : null;
}

const blank = (value: string | null | undefined) => {
  const trimmed = value?.trim();
  return trimmed ? trimmed : null;
};

/**
 * Client licences (D082): the Super Admin creates one per client workspace
 * with an expiry date, and can block or reopen it. The enforcement itself is
 * in WorkspaceGuard, on every request.
 */
@Injectable()
export class LicensesService {
  constructor(private readonly prisma: PrismaService) {}

  async list(now = new Date()) {
    const licenses = await this.prisma.clientLicense.findMany({
      orderBy: { expiresAt: 'asc' },
      include: { workspace: { select: { id: true, name: true } } },
    });
    return licenses.map((l) => ({ ...l, problem: licenseProblem(l, now) }));
  }

  private async assertWorkspaceFree(workspaceId: string, exceptLicenseId?: string) {
    const workspace = await this.prisma.workspace.findUnique({ where: { id: workspaceId }, include: { license: { select: { id: true } } } });
    if (!workspace) throw new NotFoundException('Workspace not found');
    if (workspace.license && workspace.license.id !== exceptLicenseId) throw new ConflictException('A licence for this workspace already exists');
  }

  async create(input: LicenseInput) {
    const clientName = blank(input.clientName);
    if (!clientName) throw new BadRequestException('Write the client name');
    if (!input.expiresAt) throw new BadRequestException('Choose the expiry date');
    if (input.workspaceId) await this.assertWorkspaceFree(input.workspaceId);
    const license = await this.prisma.clientLicense.create({
      data: {
        clientName,
        contactEmail: blank(input.contactEmail),
        workspaceId: input.workspaceId || null,
        status: input.status ?? 'ACTIVE',
        expiresAt: new Date(input.expiresAt),
        notes: blank(input.notes),
      },
      include: { workspace: { select: { id: true, name: true } } },
    });
    return { ...license, problem: licenseProblem(license) };
  }

  async update(id: string, input: LicenseInput) {
    const existing = await this.prisma.clientLicense.findUnique({ where: { id } });
    if (!existing) throw new NotFoundException('Licence not found');
    if (input.workspaceId) await this.assertWorkspaceFree(input.workspaceId, id);
    const license = await this.prisma.clientLicense.update({
      where: { id },
      data: {
        clientName: input.clientName !== undefined ? (blank(input.clientName) ?? existing.clientName) : undefined,
        contactEmail: input.contactEmail !== undefined ? blank(input.contactEmail) : undefined,
        workspaceId: input.workspaceId !== undefined ? input.workspaceId || null : undefined,
        status: input.status,
        expiresAt: input.expiresAt ? new Date(input.expiresAt) : undefined,
        notes: input.notes !== undefined ? blank(input.notes) : undefined,
      },
      include: { workspace: { select: { id: true, name: true } } },
    });
    return { ...license, problem: licenseProblem(license) };
  }
}
