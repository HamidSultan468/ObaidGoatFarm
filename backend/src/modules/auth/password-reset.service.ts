import { BadRequestException, Injectable, Logger, UnauthorizedException } from '@nestjs/common';
import * as bcrypt from 'bcrypt';
import { randomInt } from 'node:crypto';
import { PrismaService } from '../../prisma/prisma.service.js';
import { MailerService } from '../notifications/mailer.service.js';

const BCRYPT_ROUNDS = 12;
const CODE_TTL_MS = 60 * 60 * 1000;

/**
 * Forgot/reset password. Since this deployment may not have SMTP configured
 * (DECISIONS.md — notifications fall back to in-app only when unset), the
 * code is always generated the same way whether a user requests it
 * themselves or a Super Admin generates one on their behalf to read out to
 * them — the only difference is who sees the plaintext code and how.
 */
@Injectable()
export class PasswordResetService {
  private readonly logger = new Logger(PasswordResetService.name);

  constructor(
    private readonly prisma: PrismaService,
    private readonly mailer: MailerService,
  ) {}

  private generateCode(): string {
    return randomInt(0, 1_000_000).toString().padStart(6, '0');
  }

  /** Always resolves the same way regardless of whether the email exists — never reveals account existence. */
  async requestReset(email: string): Promise<void> {
    const user = await this.prisma.user.findUnique({ where: { email } });
    if (!user || !user.isActive) return;

    const code = this.generateCode();
    const codeHash = await bcrypt.hash(code, BCRYPT_ROUNDS);
    await this.prisma.passwordResetCode.create({
      data: { userId: user.id, codeHash, expiresAt: new Date(Date.now() + CODE_TTL_MS), createdByAdmin: false },
    });

    if (this.mailer.isConfigured) {
      try {
        await this.mailer.send(user.email, 'Your password reset code', `Your password reset code is ${code}. It expires in 1 hour. If you did not request this, ignore this email.`);
      } catch (error) {
        this.logger.warn(`Could not email reset code to ${user.email}: ${(error as Error).message}`);
      }
    } else {
      this.logger.log(`SMTP not configured — ask a Super Admin to generate a reset code for ${user.email} from the Admin Console.`);
    }
  }

  /** Super Admin action: returns the plaintext code once, to read out to the user (phone/WhatsApp) when there's no email service. */
  async adminGenerateCode(userId: string): Promise<{ code: string; expiresAt: Date }> {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    const code = this.generateCode();
    const codeHash = await bcrypt.hash(code, BCRYPT_ROUNDS);
    const expiresAt = new Date(Date.now() + CODE_TTL_MS);
    await this.prisma.passwordResetCode.create({ data: { userId: user.id, codeHash, expiresAt, createdByAdmin: true } });
    return { code, expiresAt };
  }

  async resetPassword(email: string, code: string, newPassword: string): Promise<void> {
    const user = await this.prisma.user.findUnique({ where: { email } });
    if (!user) throw new UnauthorizedException('Invalid or expired code');

    const candidates = await this.prisma.passwordResetCode.findMany({
      where: { userId: user.id, usedAt: null, expiresAt: { gt: new Date() } },
      orderBy: { createdAt: 'desc' },
    });

    let matched: (typeof candidates)[number] | undefined;
    for (const candidate of candidates) {
      if (await bcrypt.compare(code, candidate.codeHash)) {
        matched = candidate;
        break;
      }
    }
    if (!matched) throw new UnauthorizedException('Invalid or expired code');

    const passwordHash = await bcrypt.hash(newPassword, BCRYPT_ROUNDS);
    await this.prisma.$transaction([
      this.prisma.user.update({ where: { id: user.id }, data: { passwordHash } }),
      this.prisma.passwordResetCode.update({ where: { id: matched.id }, data: { usedAt: new Date() } }),
      // A reset via a one-time code (not the full current password) is the
      // higher-risk path — every other session is logged out as a precaution.
      this.prisma.refreshToken.updateMany({ where: { userId: user.id, revokedAt: null }, data: { revokedAt: new Date() } }),
    ]);
  }

  async changePassword(userId: string, currentPassword: string, newPassword: string): Promise<void> {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    const valid = await bcrypt.compare(currentPassword, user.passwordHash);
    if (!valid) throw new UnauthorizedException('Current password is incorrect');

    const passwordHash = await bcrypt.hash(newPassword, BCRYPT_ROUNDS);
    await this.prisma.user.update({ where: { id: userId }, data: { passwordHash } });
  }

  async changeEmail(userId: string, newEmail: string, currentPassword: string): Promise<{ email: string }> {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    const valid = await bcrypt.compare(currentPassword, user.passwordHash);
    if (!valid) throw new UnauthorizedException('Current password is incorrect');

    const existing = await this.prisma.user.findUnique({ where: { email: newEmail } });
    if (existing && existing.id !== userId) throw new BadRequestException('That email is already in use');

    const updated = await this.prisma.user.update({ where: { id: userId }, data: { email: newEmail } });
    return { email: updated.email };
  }
}
