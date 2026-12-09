import { Body, Controller, Delete, Get, HttpCode, HttpStatus, Param, Post, Req } from '@nestjs/common';
import type { Request } from 'express';
import { AuditAction } from '../../common/decorators/audit-action.decorator.js';
import { CurrentUser, type AuthenticatedUser } from '../../common/decorators/current-user.decorator.js';
import { Public } from '../../common/decorators/public.decorator.js';
import { AuthService } from './auth.service.js';
import { ChangeEmailDto } from './dto/change-email.dto.js';
import { ChangePasswordDto } from './dto/change-password.dto.js';
import { LoginDto } from './dto/login.dto.js';
import { MfaLoginDto } from './dto/mfa-login.dto.js';
import { MfaVerifyDto } from './dto/mfa-verify.dto.js';
import { RefreshTokenDto } from './dto/refresh-token.dto.js';
import { RegisterDto } from './dto/register.dto.js';
import { RequestPasswordResetDto } from './dto/request-password-reset.dto.js';
import { ResetPasswordDto } from './dto/reset-password.dto.js';
import { MfaService } from './mfa.service.js';
import { PasswordResetService } from './password-reset.service.js';

function header(request: Request, name: string): string | undefined {
  const value = request.headers[name];
  return typeof value === 'string' && value.trim() ? value.trim().slice(0, 120) : undefined;
}

function extractDeviceId(request: Request): string | undefined {
  return header(request, 'x-device-id');
}

/** Client-reported device metadata (device/session management — Phase 03). Optional: an older or minimal client simply won't enrich its sessions. */
function extractDeviceInfo(request: Request): { deviceName?: string; platform?: string } {
  return { deviceName: header(request, 'x-device-name'), platform: header(request, 'x-device-platform') };
}

@Controller('auth')
export class AuthController {
  constructor(
    private readonly authService: AuthService,
    private readonly mfaService: MfaService,
    private readonly passwordResetService: PasswordResetService,
  ) {}

  /** Lets a client holding a still-valid access token restore its session
   * with fresh profile data, without re-prompting for credentials. */
  @Get('me')
  async me(@CurrentUser() user: AuthenticatedUser) {
    return this.authService.getProfile(user.userId);
  }

  @Public()
  @Post('register')
  async register(@Body() dto: RegisterDto) {
    return this.authService.register(dto);
  }

  /** Returns either real session tokens, or `{ mfaRequired: true, mfaToken }` if the account has MFA enabled — see POST /auth/mfa/login. */
  @Public()
  @Post('login')
  @HttpCode(HttpStatus.OK)
  async login(@Body() dto: LoginDto, @Req() request: Request) {
    return this.authService.login(dto, extractDeviceId(request), extractDeviceInfo(request));
  }

  @Public()
  @Post('refresh')
  @HttpCode(HttpStatus.OK)
  async refresh(@Body() dto: RefreshTokenDto) {
    return this.authService.refresh(dto.refreshToken);
  }

  @Public()
  @Post('logout')
  @HttpCode(HttpStatus.NO_CONTENT)
  async logout(@Body() dto: RefreshTokenDto): Promise<void> {
    await this.authService.logout(dto.refreshToken);
  }

  /** Step two of login for an MFA-enabled account: exchanges the challenge token + a TOTP code for real session tokens. */
  @Public()
  @Post('mfa/login')
  @HttpCode(HttpStatus.OK)
  async mfaLogin(@Body() dto: MfaLoginDto, @Req() request: Request) {
    return this.authService.loginWithMfa(dto.mfaToken, dto.code, extractDeviceId(request), extractDeviceInfo(request));
  }

  /** Starts MFA enrollment: generates and stores (encrypted) a new TOTP secret, not yet enforced until verify-setup succeeds. */
  @Post('mfa/setup')
  @AuditAction('auth.mfa.setup')
  async mfaSetup(@CurrentUser() user: AuthenticatedUser) {
    return this.mfaService.beginSetup(user.userId, user.email);
  }

  @Post('mfa/verify-setup')
  @HttpCode(HttpStatus.NO_CONTENT)
  @AuditAction('auth.mfa.enable')
  async mfaVerifySetup(@CurrentUser() user: AuthenticatedUser, @Body() dto: MfaVerifyDto): Promise<void> {
    await this.mfaService.verifySetup(user.userId, dto.code);
  }

  @Post('mfa/disable')
  @HttpCode(HttpStatus.NO_CONTENT)
  @AuditAction('auth.mfa.disable')
  async mfaDisable(@CurrentUser() user: AuthenticatedUser, @Body() dto: MfaVerifyDto): Promise<void> {
    await this.mfaService.disable(user.userId, dto.code);
  }

  /** Always responds the same way (204) whether or not the email exists — never reveals account existence. If SMTP isn't configured on this deployment, a Super Admin generates the code instead (Admin Console). */
  @Public()
  @Post('forgot-password')
  @HttpCode(HttpStatus.NO_CONTENT)
  @AuditAction('auth.password.requestReset')
  async forgotPassword(@Body() dto: RequestPasswordResetDto): Promise<void> {
    await this.passwordResetService.requestReset(dto.email);
  }

  @Public()
  @Post('reset-password')
  @HttpCode(HttpStatus.NO_CONTENT)
  @AuditAction('auth.password.reset')
  async resetPassword(@Body() dto: ResetPasswordDto): Promise<void> {
    await this.passwordResetService.resetPassword(dto.email, dto.code, dto.newPassword);
  }

  @Post('change-password')
  @HttpCode(HttpStatus.NO_CONTENT)
  @AuditAction('auth.password.change')
  async changePassword(@CurrentUser() user: AuthenticatedUser, @Body() dto: ChangePasswordDto): Promise<void> {
    await this.passwordResetService.changePassword(user.userId, dto.currentPassword, dto.newPassword);
  }

  @Post('change-email')
  @AuditAction('auth.email.change')
  async changeEmail(@CurrentUser() user: AuthenticatedUser, @Body() dto: ChangeEmailDto) {
    return this.passwordResetService.changeEmail(user.userId, dto.newEmail, dto.currentPassword);
  }

  /** Lists the caller's active sessions (one per non-revoked refresh token) — the basis for "log out this device" / device management. */
  @Get('sessions')
  async listSessions(@CurrentUser() user: AuthenticatedUser) {
    return this.authService.listSessions(user.userId);
  }

  @Delete('sessions/:sessionId')
  @HttpCode(HttpStatus.NO_CONTENT)
  @AuditAction('auth.session.revoke')
  async revokeSession(@CurrentUser() user: AuthenticatedUser, @Param('sessionId') sessionId: string): Promise<void> {
    await this.authService.revokeSession(user.userId, sessionId);
  }
}
