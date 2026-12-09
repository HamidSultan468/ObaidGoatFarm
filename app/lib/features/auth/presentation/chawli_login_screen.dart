import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_models.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/widgets/coin_logo.dart';

/// Login screen of the Chawli design: dark green-black textured background,
/// 3D coin logo turning once every 6 s, bold gold title, gold pill button.
class ChawliLoginScreen extends ConsumerWidget {
  const ChawliLoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);
    return Scaffold(
      backgroundColor: ChawliColors.bg,
      body: ChawliBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Coin face 133 dp tall as in the reference (height = size * 392/432).
                    const Center(child: CoinLogo(size: 146)),
                    const SizedBox(height: 20),
                    // Brand name as in reference/chawli-login.png: Poppins ExtraBold
                    // (bundled font), measured cap height 17 dp, width ~298 dp.
                    const Directionality(
                      textDirection: TextDirection.ltr,
                      child: GoldText(
                        'CHAWLI SMART FARMS',
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: TextStyle(fontFamily: ChawliTheme.fontFamily, fontSize: 24.5, fontWeight: FontWeight.w800, letterSpacing: 0.3),
                      ),
                    ),
                    const SizedBox(height: 28),
                    if (authState is AuthMfaRequired) const _MfaForm() else const _CredentialsForm(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _fieldDecoration(String label, IconData icon, {Widget? suffix}) {
  OutlineInputBorder border(Color color, double width) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide(color: color, width: width));
  return InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: ChawliColors.muted),
    floatingLabelStyle: const TextStyle(color: ChawliColors.gold),
    prefixIcon: Icon(icon, color: ChawliColors.goldHi),
    suffixIcon: suffix,
    filled: true,
    // Measured from reference/chawli-login.png: fields are darker than the background.
    fillColor: const Color(0xFF09120D),
    enabledBorder: border(ChawliColors.gold.withValues(alpha: 0.6), 1.5),
    focusedBorder: border(ChawliColors.goldHi, 2),
    errorBorder: border(const Color(0xFFFF8A80), 1.5),
    focusedErrorBorder: border(const Color(0xFFFF8A80), 2),
  );
}

class _GoldButton extends StatelessWidget {
  const _GoldButton({required this.label, required this.loading, required this.onPressed});
  final String label;
  final bool loading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Chawli3D(
      gold: true,
      pill: true,
      height: 52,
      onTap: loading ? null : onPressed,
      semanticLabel: label,
      child: Center(
        child: loading
            ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: ChawliColors.onGold))
            : Text(label, style: const TextStyle(color: ChawliColors.onGold, fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 0.4)),
      ),
    );
  }
}

class _CredentialsForm extends ConsumerStatefulWidget {
  const _CredentialsForm();

  @override
  ConsumerState<_CredentialsForm> createState() => _CredentialsFormState();
}

class _CredentialsFormState extends ConsumerState<_CredentialsForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authControllerProvider.notifier).login(email: _emailController.text.trim(), password: _passwordController.text);
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthLoading;
    final errorMessage = authState is AuthUnauthenticated ? authState.errorMessage : null;
    final l10n = AppLocalizations.of(context)!;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (errorMessage != null) ...[_ErrorBanner(message: errorMessage), const SizedBox(height: 16)],
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: ChawliColors.text),
            decoration: _fieldDecoration(l10n.loginEmailLabel, Icons.email_outlined),
            validator: (value) {
              if (value == null || value.isEmpty) return l10n.loginEmailRequired;
              if (!value.contains('@')) return l10n.loginEmailInvalid;
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: const TextStyle(color: ChawliColors.text),
            decoration: _fieldDecoration(
              l10n.loginPasswordLabel,
              Icons.lock_outline,
              suffix: IconButton(
                tooltip: _obscurePassword ? l10n.loginShowPassword : l10n.loginHidePassword,
                icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: ChawliColors.muted),
                onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
              ),
            ),
            validator: (value) => (value == null || value.isEmpty) ? l10n.loginPasswordRequired : null,
            onFieldSubmitted: (_) => _submit(),
          ),
          const SizedBox(height: 24),
          _GoldButton(label: l10n.loginButton, loading: isLoading, onPressed: _submit),
          Align(
            alignment: Alignment.center,
            child: TextButton(
              onPressed: () => context.go('/forgot-password'),
              child: Text(context.l10n.loginForgot, style: const TextStyle(color: ChawliColors.muted)),
            ),
          ),
          if (kDebugMode)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.chwTestMode,
                textAlign: TextAlign.center,
                style: const TextStyle(color: ChawliColors.muted, fontSize: 11, fontWeight: FontWeight.w500),
              ),
            ),
        ],
      ),
    );
  }
}

class _MfaForm extends ConsumerStatefulWidget {
  const _MfaForm();

  @override
  ConsumerState<_MfaForm> createState() => _MfaFormState();
}

class _MfaFormState extends ConsumerState<_MfaForm> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_codeController.text.trim().length != 6) return;
    await ref.read(authControllerProvider.notifier).completeMfaLogin(_codeController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final isLoading = authState is AuthLoading;
    final errorMessage = authState is AuthMfaRequired ? authState.errorMessage : null;
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: Chawli3DIcon(Icons.shield_outlined, size: 32)),
        const SizedBox(height: 12),
        Text(l10n.mfaPrompt, textAlign: TextAlign.center, style: const TextStyle(color: ChawliColors.text)),
        const SizedBox(height: 20),
        if (errorMessage != null) ...[_ErrorBanner(message: errorMessage), const SizedBox(height: 16)],
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 24, letterSpacing: 8, color: ChawliColors.text),
          decoration: _fieldDecoration('', Icons.pin_outlined).copyWith(counterText: '', labelText: null),
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: 16),
        _GoldButton(label: l10n.mfaVerifyButton, loading: isLoading, onPressed: _submit),
        TextButton(
          onPressed: () => ref.read(authControllerProvider.notifier).cancelMfaChallenge(),
          child: Text(l10n.mfaBackToLogin, style: const TextStyle(color: ChawliColors.muted)),
        ),
      ],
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
      decoration: BoxDecoration(color: const Color(0xFF4A1C1A), borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFFF8A80))),
      child: Text(message, style: const TextStyle(color: Color(0xFFFFDAD6))),
    );
  }
}
