import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_error.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/widgets/chawli_page.dart';

/// Two steps: request a code (always succeeds the same way — never reveals
/// whether the email exists), then enter that code + a new password. Since
/// this deployment may have no email service configured, step 1 also tells
/// the user to ask a Super Admin for the code if none arrives.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _newPassword = TextEditingController();
  bool _requested = false;
  bool _busy = false;
  String? _error;
  String? _success;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _newPassword.dispose();
    super.dispose();
  }

  Future<void> _requestCode() async {
    if (_email.text.trim().isEmpty) {
      setState(() => _error = context.l10n.fpEnterEmail);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).requestPasswordReset(_email.text.trim());
      setState(() {
        _requested = true;
        _busy = false;
      });
    } catch (error) {
      setState(() {
        _busy = false;
        _error = apiErrorMessage(error, context.l10n.fpFailed);
      });
    }
  }

  Future<void> _resetPassword() async {
    if (_code.text.trim().length != 6) {
      setState(() => _error = context.l10n.fpEnterCode);
      return;
    }
    if (_newPassword.text.length < 12) {
      setState(() => _error = context.l10n.fpPwShort);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(authRepositoryProvider).resetPassword(email: _email.text.trim(), code: _code.text.trim(), newPassword: _newPassword.text);
      if (!mounted) return;
      setState(() => _success = context.l10n.fpDone);
    } catch (error) {
      setState(() => _error = apiErrorMessage(error, context.l10n.fpInvalid));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Same leather texture as the rest of the app.
      body: ChawliBackground(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Icon(Icons.lock_reset_rounded, size: 48, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(height: 16),
                  GoldText(context.l10n.fpTitle, textAlign: TextAlign.center, style: chawliPageTitleStyle(Theme.of(context))),
                  const SizedBox(height: 24),
                  if (_success != null) ...[
                    Text(_success!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => context.go('/login'), child: Text(context.l10n.fpBack)),
                  ] else if (!_requested) ...[
                    Text(context.l10n.fpIntro, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 16),
                    if (_error != null) ...[_ErrorBanner(message: _error!), const SizedBox(height: 16)],
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(labelText: context.l10n.commonEmail, prefixIcon: const Icon(Icons.email_outlined)),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : _requestCode,
                      style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: _busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(context.l10n.fpRequest),
                    ),
                    TextButton(onPressed: () => context.go('/login'), child: Text(context.l10n.fpBack)),
                  ] else ...[
                    Text(context.l10n.fpRequested(_email.text), textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                    const SizedBox(height: 16),
                    if (_error != null) ...[_ErrorBanner(message: _error!), const SizedBox(height: 16)],
                    TextField(
                      controller: _code,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 22, letterSpacing: 6),
                      decoration: InputDecoration(labelText: context.l10n.fpCodeField, counterText: ''),
                    ),
                    TextField(
                      controller: _newPassword,
                      obscureText: true,
                      decoration: InputDecoration(labelText: context.l10n.seNewPw, prefixIcon: const Icon(Icons.lock_outline)),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : _resetPassword,
                      style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                      child: _busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)) : Text(context.l10n.fpReset),
                    ),
                    TextButton(onPressed: () => setState(() => _requested = false), child: Text(context.l10n.fpDifferentEmail)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Theme.of(context).colorScheme.errorContainer, borderRadius: BorderRadius.circular(8)),
      child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.onErrorContainer)),
    );
  }
}
