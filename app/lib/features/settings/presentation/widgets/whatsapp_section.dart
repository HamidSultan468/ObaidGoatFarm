import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/auth/auth_controller.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/active_locale.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/notifications/notifications.dart';
import '../../../../core/whatsapp/whatsapp.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/theme/chawli_theme.dart';
import '../../../../core/widgets/chawli_page.dart';

/// WhatsApp: owners/admins connect the business number; members link their
/// own phone with a one-time code. Messages only ever create drafts.
class WhatsAppSection extends ConsumerStatefulWidget {
  const WhatsAppSection({super.key, required this.canManage});
  final bool canManage;

  @override
  ConsumerState<WhatsAppSection> createState() => _WhatsAppSectionState();
}

class _WhatsAppSectionState extends ConsumerState<WhatsAppSection> {
  final _phone = TextEditingController();
  LinkStart? _pending;
  bool _busy = false;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.seSomethingWrong))));
    } finally {
      ref.invalidate(whatsAppConfigProvider);
      ref.invalidate(myWhatsAppLinkProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showMessages() async {
    final messages = await ref.read(whatsAppRepositoryProvider).messages(requireWorkspaceIdFromWidget(ref));
    if (!mounted) return;
    final now = DateTime.now();
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.l10n.seWaLogTitle),
        content: SizedBox(
          width: 520,
          height: 420,
          child: messages.isEmpty
              ? ChawliEmptyState(icon: Icons.chat_rounded, message: context.l10n.seWaNoMessages)
              : ListView(
                  children: [
                    for (final m in messages)
                      ListTile(
                        dense: true,
                        leading: Icon(m.direction == 'INBOUND' ? Icons.call_received_rounded : Icons.call_made_rounded),
                        title: Text('${m.phoneE164} · ${enumLabel(context.l10n, m.status)} · ${timeAgoL10n(context.l10n, m.createdAt, now)}'),
                        subtitle: Text([?m.body, if (m.error != null) context.l10n.seWaError(activeLanguageCode == 'en' ? m.error! : context.l10n.errServer)].join('\n'), maxLines: 3, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                ),
        ),
        actions: [FilledButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(context.l10n.commonClose))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final config = ref.watch(whatsAppConfigProvider);
    final myLink = ref.watch(myWhatsAppLinkProvider).value;
    final apiBase = ref.watch(apiClientProvider).raw.options.baseUrl;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: config.when(
          loading: () => const LinearProgressIndicator(),
          error: (error, _) => Text(apiErrorMessage(error, context.l10n.seWaLoadFailed)),
          data: (c) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.l10n.drSourceWhatsappPlain, style: chawliSectionTitleStyle(Theme.of(context))),
              const SizedBox(height: 4),
              Text(
                context.l10n.seWaHelp,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              if (widget.canManage) ...[
                if (!c.configured)
                  Text(context.l10n.seWaNotConnected)
                else ...[
                  Text(context.l10n.seWaBusinessNumber(c.displayPhone ?? c.phoneNumberId ?? '', c.isEnabled ? context.l10n.seWaOn : context.l10n.seWaOff)),
                  const SizedBox(height: 4),
                  _CopyRow(label: context.l10n.seWaWebhook, value: '$apiBase${c.webhookPath}'),
                  _CopyRow(label: context.l10n.seWaVerifyToken, value: c.verifyToken ?? ''),
                ],
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => showDialog<bool>(context: context, builder: (_) => _ConnectDialog(existing: c)).then((_) => ref.invalidate(whatsAppConfigProvider)),
                      icon: const Icon(Icons.link_rounded),
                      label: Text(c.configured ? context.l10n.seWaUpdateConn : context.l10n.seWaConnect),
                    ),
                    if (c.configured) TextButton(onPressed: _busy ? null : _showMessages, child: Text(context.l10n.seWaMessageLog)),
                  ],
                ),
                const Divider(height: 24),
              ],
              Text(context.l10n.seWaMyPhone, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              if (!c.configured)
                Text(context.l10n.seWaNeedAdmin)
              else if (myLink != null && myLink.verified)
                Row(
                  children: [
                    Icon(Icons.verified_rounded, color: ChawliColors.ok, size: 18),
                    const SizedBox(width: 6),
                    Expanded(child: Text(context.l10n.seWaLinked(myLink.phoneE164))),
                    TextButton(onPressed: _busy ? null : () => _run(() => ref.read(whatsAppRepositoryProvider).unlink(requireWorkspaceIdFromWidget(ref))), child: Text(context.l10n.seWaUnlink)),
                  ],
                )
              else ...[
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SizedBox(width: 220, child: TextField(controller: _phone, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: context.l10n.seWaMyNumber, hintText: '0300 1234567', isDense: true))),
                    FilledButton(
                      onPressed: _busy
                          ? null
                          : () => _run(() async {
                              final start = await ref.read(whatsAppRepositoryProvider).startLink(requireWorkspaceIdFromWidget(ref), _phone.text.trim());
                              setState(() => _pending = start);
                            }),
                      child: Text(context.l10n.seWaGetCode),
                    ),
                  ],
                ),
                if (_pending != null) ...[
                  const SizedBox(height: 8),
                  SelectableText(context.l10n.seWaCode(_pending!.code), style: Theme.of(context).textTheme.titleLarge),
                  Text(activeLanguageCode == 'en' ? _pending!.instructions : context.l10n.seWaInstructions),
                  TextButton(onPressed: () => ref.invalidate(myWhatsAppLinkProvider), child: Text(context.l10n.seWaSentIt)),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CopyRow extends StatelessWidget {
  const _CopyRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(label, style: Theme.of(context).textTheme.bodySmall), SelectableText(value)],
          ),
        ),
        IconButton(
          tooltip: context.l10n.seCopy,
          icon: const Icon(Icons.copy_rounded, size: 18),
          onPressed: () => Clipboard.setData(ClipboardData(text: value)),
        ),
      ],
    );
  }
}

class _ConnectDialog extends ConsumerStatefulWidget {
  const _ConnectDialog({required this.existing});
  final WhatsAppConfigInfo existing;

  @override
  ConsumerState<_ConnectDialog> createState() => _ConnectDialogState();
}

class _ConnectDialogState extends ConsumerState<_ConnectDialog> {
  late final _phoneNumberId = TextEditingController(text: widget.existing.phoneNumberId ?? '');
  late final _display = TextEditingController(text: widget.existing.displayPhone ?? '');
  final _token = TextEditingController();
  final _secret = TextEditingController();
  late bool _enabled = widget.existing.configured ? widget.existing.isEnabled : true;

  @override
  void dispose() {
    for (final c in [_phoneNumberId, _display, _token, _secret]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormDialog(
      title: context.l10n.seWaConnTitle,
      fallbackError: context.l10n.seWaConnFallback,
      validate: () {
        if (!RegExp(r'^\d{5,30}$').hasMatch(_phoneNumberId.text.trim())) return context.l10n.seWaNeedPhoneId;
        if (_token.text.trim().length < 20) return context.l10n.seWaNeedToken;
        if (_secret.text.trim().length < 16) return context.l10n.seWaNeedSecret;
        return null;
      },
      onSubmit: () => ref.read(whatsAppRepositoryProvider).saveConfig(requireWorkspaceIdFromWidget(ref), {
        'phoneNumberId': _phoneNumberId.text.trim(),
        if (_display.text.trim().isNotEmpty) 'displayPhone': _display.text.trim(),
        'accessToken': _token.text.trim(),
        'appSecret': _secret.text.trim(),
        'isEnabled': _enabled,
      }),
      children: [
        Text(context.l10n.seWaConnHelp),
        TextField(controller: _phoneNumberId, decoration: InputDecoration(labelText: context.l10n.seWaPhoneId)),
        TextField(controller: _display, decoration: InputDecoration(labelText: context.l10n.seWaBusinessPhone)),
        TextField(controller: _token, obscureText: true, decoration: InputDecoration(labelText: context.l10n.seWaToken)),
        TextField(controller: _secret, obscureText: true, decoration: InputDecoration(labelText: context.l10n.seWaSecret)),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(context.l10n.seWaEnabled), value: _enabled, onChanged: (v) => setState(() => _enabled = v)),
      ],
    );
  }
}
