import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show Bidi, DateFormat;

import '../../../core/accounting/accounting_controller.dart';
import '../../../core/api/api_error.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/theme/chawli_theme.dart';
import '../../../core/voice/app_voice_commands.dart';
import '../../../core/voice/voice_input_button.dart';
import '../../../core/whatsapp/whatsapp.dart';
import '../../../core/widgets/chawli_3d.dart';
import '../../../core/widgets/error_retry_view.dart';

/// WhatsApp hub (Home → WhatsApp): the connection check, and a panel that
/// runs the same commands a linked phone can send on WhatsApp — typed or
/// spoken into the phone's microphone.
class WhatsappScreen extends StatelessWidget {
  const WhatsappScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ChawliBackground(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          Row(
            children: [
              const Chawli3DIcon(Icons.chat_rounded, size: 28),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.chwTabWhatsapp,
                  style: const TextStyle(
                    color: ChawliColors.gold,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    shadows: [Shadow(color: Color(0xCC000000), offset: Offset(0, 2), blurRadius: 2)],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const WhatsAppConnectionCard(),
          const SizedBox(height: 16),
          const WhatsAppCommandPanel(),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.icon, required this.child});
  final String title;
  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Chawli3D(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Chawli3DIcon(icon, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(title, style: const TextStyle(color: ChawliColors.goldHi, fontSize: 17, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

// --- Connection check ----------------------------------------------------------

const _okColor = Color(0xFF7FD18B);
const _warnColor = Color(0xFFF2B84B);
const _failColor = Color(0xFFFF8A80);

/// Colour, icon and words for each overall status. Status colours are the
/// only non-gold accents on this screen (semantic, as the design system allows).
({Color color, IconData icon, String label}) whatsAppStatusLook(String status, AppLocalizations l10n) {
  switch (status) {
    case 'CONNECTED':
      return (color: _okColor, icon: Icons.check_circle_rounded, label: l10n.waStatusConnected);
    case 'DEGRADED':
      return (color: _warnColor, icon: Icons.warning_amber_rounded, label: l10n.waStatusDegraded);
    default:
      return (color: _failColor, icon: Icons.cancel_rounded, label: l10n.waStatusDisconnected);
  }
}

String whatsAppCheckLabel(String key, AppLocalizations l10n) => switch (key) {
  'CONFIG' => l10n.waCheckConfig,
  'ENABLED' => l10n.waCheckEnabled,
  'GRAPH' => l10n.waCheckGraph,
  'WEBHOOK' => l10n.waCheckWebhook,
  'REPLIES' => l10n.waCheckReplies,
  'AI' => l10n.waCheckAi,
  'MY_LINK' => l10n.waCheckMyLink,
  'VOICE' => l10n.waCheckVoice,
  _ => key,
};

class WhatsAppConnectionCard extends ConsumerWidget {
  const WhatsAppConnectionCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final health = ref.watch(whatsAppHealthProvider);
    return _Panel(
      title: l10n.waConnection,
      icon: Icons.wifi_tethering_rounded,
      child: health.when(
        skipLoadingOnRefresh: false,
        loading: () => Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5)),
              const SizedBox(width: 12),
              Flexible(child: Text(l10n.waChecking, style: const TextStyle(color: ChawliColors.cream))),
            ],
          ),
        ),
        error: (error, _) {
          final forbidden = error is DioException && error.response?.statusCode == 403;
          if (forbidden) return Text(l10n.waOwnerOnly, style: const TextStyle(color: ChawliColors.muted));
          return ErrorRetryView(
            message: apiErrorMessage(error, l10n.waStatusDisconnected),
            onRetry: () => ref.invalidate(whatsAppHealthProvider),
            busy: health.isLoading,
          );
        },
        data: (data) => WhatsAppHealthBody(health: data),
      ),
    );
  }
}

class WhatsAppHealthBody extends ConsumerWidget {
  const WhatsAppHealthBody({super.key, required this.health});
  final WhatsAppHealth health;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final look = whatsAppStatusLook(health.status, l10n);
    final notConfigured = health.checks.any((c) => c.key == 'CONFIG' && c.level == 'FAIL');
    final time = DateFormat('HH:mm').format(health.checkedAt.toLocal());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: look.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: look.color.withValues(alpha: 0.7)),
            ),
            child: Row(
              children: [
                Icon(look.icon, color: look.color, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(look.label, style: TextStyle(color: look.color, fontSize: 17, fontWeight: FontWeight.w800)),
                      Text(l10n.waCheckedAt(time), style: const TextStyle(color: ChawliColors.muted, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final check in health.checks) _CheckRow(check: check),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: () => ref.invalidate(whatsAppHealthProvider),
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n.waTestConnection),
            ),
            if (notConfigured)
              OutlinedButton.icon(onPressed: () => context.go('/settings'), icon: const Icon(Icons.settings_rounded), label: Text(l10n.waOpenSettings)),
          ],
        ),
      ],
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({required this.check});
  final WhatsAppHealthCheck check;

  @override
  Widget build(BuildContext context) {
    final (icon, color) = switch (check.level) {
      'OK' => (Icons.check_circle_outline_rounded, _okColor),
      'INFO' => (Icons.info_outline_rounded, ChawliColors.muted),
      'WARN' => (Icons.warning_amber_rounded, _warnColor),
      _ => (Icons.error_outline_rounded, _failColor),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(whatsAppCheckLabel(check.key, context.l10n), style: const TextStyle(color: ChawliColors.text, fontWeight: FontWeight.w600)),
                if (check.detail != null && check.detail!.isNotEmpty)
                  // Server detail is technical English (token errors, timestamps): always left-to-right.
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        check.detail!,
                        textAlign: Directionality.of(context) == TextDirection.rtl ? TextAlign.right : TextAlign.left,
                        style: const TextStyle(color: ChawliColors.muted, fontSize: 12.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Voice / text command panel ------------------------------------------------

/// What the panel shows after a command ran.
class CommandOutcome {
  const CommandOutcome({required this.said, required this.intent, required this.status, required this.reply, this.draftId});
  final String said;

  /// query, record, blocked, help, link, or open (an app-side navigation).
  final String intent;

  /// ANSWERED, DRAFT_CREATED, BLOCKED, FAILED, HELP, or OPENED.
  final String status;
  final String reply;
  final String? draftId;
}

class WhatsAppCommandPanel extends ConsumerStatefulWidget {
  const WhatsAppCommandPanel({super.key});

  @override
  ConsumerState<WhatsAppCommandPanel> createState() => _WhatsAppCommandPanelState();
}

class _WhatsAppCommandPanelState extends ConsumerState<WhatsAppCommandPanel> {
  final _controller = TextEditingController();
  bool _busy = false;
  bool _listening = false;
  CommandOutcome? _outcome;
  String? _error;

  static const _examples = ['aaj kitna chara laga?', 'aaj bank se kitni transactions hui?', 'kitni bakriyan hain?', 'is hafte kitna doodh?', 'scan karo'];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _run([String? preset]) async {
    final text = (preset ?? _controller.text).trim();
    if (text.isEmpty || _busy) return;
    if (preset != null) _controller.text = preset;
    FocusScope.of(context).unfocus();

    final command = parseAppVoiceCommand(text);
    if (command is OpenRouteCommand) {
      setState(() {
        _error = null;
        _outcome = CommandOutcome(said: text, intent: 'open', status: 'OPENED', reply: command.route);
      });
      context.go(command.route);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(whatsAppRepositoryProvider).runCommand(requireWorkspaceIdFromWidget(ref), text);
      if (!mounted) return;
      setState(() => _outcome = CommandOutcome(said: text, intent: result.intent, status: result.status, reply: result.reply, draftId: result.draftId));
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(error, context.l10n.waResultFailed));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Panel(
      title: l10n.waControlTitle,
      icon: Icons.record_voice_over_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.waControlHint, style: const TextStyle(color: ChawliColors.muted, height: 1.45)),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            minLines: 1,
            maxLines: 3,
            maxLength: 1000,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _run(),
            decoration: InputDecoration(
              labelText: l10n.waCommandField,
              counterText: '',
              suffixIcon: VoiceInputButton(
                onResult: (words) => setState(() => _controller.text = words),
                onListeningChanged: (listening) {
                  final finished = _listening && !listening;
                  setState(() => _listening = listening);
                  // Run as soon as the person stops talking — speaking is the whole point.
                  if (finished && _controller.text.trim().isNotEmpty) _run();
                },
                onUnavailable: (reason) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(reason))),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: FilledButton.icon(
              onPressed: _busy ? null : () => _run(),
              icon: _busy
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: ChawliColors.onGold))
                  : const Icon(Icons.send_rounded),
              label: Text(l10n.waSend),
            ),
          ),
          const SizedBox(height: 12),
          Text(l10n.waTry, style: const TextStyle(color: ChawliColors.cream, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final example in _examples)
                ActionChip(
                  // Roman Urdu examples read left-to-right in both languages.
                  label: Text(example, textDirection: TextDirection.ltr),
                  onPressed: _busy ? null : () => _run(example),
                ),
            ],
          ),
          if (_error != null) ...[const SizedBox(height: 12), ErrorRetryView(message: _error!, onRetry: () => _run(), busy: _busy)],
          if (_outcome != null && _error == null) ...[const SizedBox(height: 14), CommandOutcomeView(outcome: _outcome!)],
        ],
      ),
    );
  }
}

class CommandOutcomeView extends StatelessWidget {
  const CommandOutcomeView({super.key, required this.outcome});
  final CommandOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final intentLabel = switch (outcome.intent) {
      'query' => l10n.waIntentQuery,
      'record' => l10n.waIntentRecord,
      'blocked' => l10n.waIntentBlocked,
      'help' => l10n.waIntentHelp,
      'link' => l10n.waIntentLink,
      _ => l10n.waIntentOpen,
    };
    final (statusLabel, statusColor) = switch (outcome.status) {
      'ANSWERED' || 'HELP' => (l10n.waResultAnswered, _okColor),
      'DRAFT_CREATED' => (l10n.waResultDraft, ChawliColors.goldHi),
      'BLOCKED' => (l10n.waResultBlocked, _warnColor),
      'OPENED' => (l10n.waResultOpened, _okColor),
      _ => (l10n.waResultFailed, _failColor),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFF09120D),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ChawliColors.gold.withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.waYouSaid, style: const TextStyle(color: ChawliColors.muted, fontSize: 12)),
            Text('“${outcome.said}”', textDirection: _directionOf(outcome.said), style: const TextStyle(color: ChawliColors.text, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.waUnderstoodAs, style: const TextStyle(color: ChawliColors.muted, fontSize: 12)),
                Chip(label: Text(intentLabel), visualDensity: VisualDensity.compact),
                Text(statusLabel, style: TextStyle(color: statusColor, fontWeight: FontWeight.w700)),
              ],
            ),
            if (outcome.status != 'OPENED') ...[
              const SizedBox(height: 10),
              SelectableText(outcome.reply, textDirection: _directionOf(outcome.reply), style: const TextStyle(color: ChawliColors.cream, height: 1.5)),
            ],
            if (outcome.draftId != null) ...[
              const SizedBox(height: 10),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/ai-assistant'),
                  icon: const Icon(Icons.fact_check_rounded),
                  label: Text(l10n.waReviewDrafts),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Replies follow the language they were written in (Roman Urdu reads left-to-right even on the Urdu screen).
TextDirection _directionOf(String text) => Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr;
