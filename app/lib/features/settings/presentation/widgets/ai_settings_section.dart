import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/ai/ai.dart';
import '../../../../core/api/api_error.dart';
import '../../../../core/l10n/active_locale.dart';
import '../../../../core/widgets/form_dialog.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/chawli_page.dart';

/// AI provider keys (write-only), failover order, monthly limits, usage.
class AiSettingsSection extends ConsumerStatefulWidget {
  const AiSettingsSection({super.key});

  @override
  ConsumerState<AiSettingsSection> createState() => _AiSettingsSectionState();
}

class _AiSettingsSectionState extends ConsumerState<AiSettingsSection> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, {String? success}) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
      if (success != null) messenger.showSnackBar(SnackBar(content: Text(success)));
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.seSomethingWrong))));
    } finally {
      ref.invalidate(aiProvidersProvider);
      ref.invalidate(aiUsageProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final providers = ref.watch(aiProvidersProvider);
    final usage = ref.watch(aiUsageProvider).value ?? const [];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(context.l10n.seAiTitle, style: chawliSectionTitleStyle(Theme.of(context)))),
                TextButton.icon(
                  onPressed: _busy ? null : () => showDialog<bool>(context: context, builder: (_) => const _AddProviderDialog()).then((_) => ref.invalidate(aiProvidersProvider)),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.l10n.seAiAddKey),
                ),
              ],
            ),
            Text(
              context.l10n.seAiHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            providers.when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(apiErrorMessage(error, context.l10n.seAiLoadFailed)),
              data: (list) => list.isEmpty
                  ? Text(context.l10n.seAiNotSet)
                  : Column(
                      children: [
                        for (final p in list)
                          Builder(
                            builder: (context) {
                              final u = usage.where((x) => x.configId == p.id).firstOrNull;
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                leading: CircleAvatar(child: Text('${p.priority}')),
                                title: Text(context.l10n.seAiKeyHint(aiModelLabel(context.l10n, p.model), p.keyHint)),
                                subtitle: Text([
                                  if (u != null) context.l10n.seAiUsage(u.requests, u.failures, u.inputTokens + u.outputTokens),
                                  if (p.monthlyRequestLimit != null) context.l10n.seAiLimit(p.monthlyRequestLimit!),
                                ].join(' · ')),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Switch(
                                      value: p.isEnabled,
                                      onChanged: _busy ? null : (v) => _run(() => ref.read(aiRepositoryProvider).updateProvider(requireWorkspaceIdFromWidget(ref), p.id, {'isEnabled': v})),
                                    ),
                                    PopupMenuButton<String>(
                                      enabled: !_busy,
                                      onSelected: (action) async {
                                        final repo = ref.read(aiRepositoryProvider);
                                        final ws = requireWorkspaceIdFromWidget(ref);
                                        if (action == 'test') {
                                          await _run(() async {
                                            final (ok, message) = await repo.testProvider(ws, p.id);
                                            if (mounted) {
                                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? (activeLanguageCode == 'en' ? '✓ $message' : context.l10n.seAiTestOk) : (activeLanguageCode == 'en' ? context.l10n.seAiTestFailDetail(message) : context.l10n.seAiTestFail))));
                                            }
                                          });
                                        } else if (action == 'delete') {
                                          await _run(() => repo.removeProvider(ws, p.id), success: context.l10n.seAiRemoved);
                                        }
                                      },
                                      itemBuilder: (_) => [
                                        PopupMenuItem(value: 'test', child: Text(context.l10n.seAiTest)),
                                        PopupMenuItem(value: 'delete', child: Text(context.l10n.commonRemove)),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddProviderDialog extends ConsumerStatefulWidget {
  const _AddProviderDialog();

  @override
  ConsumerState<_AddProviderDialog> createState() => _AddProviderDialogState();
}

class _AddProviderDialogState extends ConsumerState<_AddProviderDialog> {
  final _key = TextEditingController();
  final _limit = TextEditingController();
  String _model = aiModelChoices.keys.first;
  int _priority = 1;

  @override
  void dispose() {
    _key.dispose();
    _limit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FormDialog(
      title: context.l10n.seAiAddTitle,
      fallbackError: context.l10n.seAiSaveFallback,
      validate: () {
        if (_key.text.trim().length < 20) return context.l10n.seAiPasteKey;
        if (_limit.text.trim().isNotEmpty && (int.tryParse(_limit.text.trim()) ?? 0) < 1) return context.l10n.seAiLimitInvalid;
        return null;
      },
      onSubmit: () => ref.read(aiRepositoryProvider).addProvider(
        requireWorkspaceIdFromWidget(ref),
        apiKey: _key.text.trim(),
        model: _model,
        priority: _priority,
        monthlyRequestLimit: _limit.text.trim().isEmpty ? null : int.parse(_limit.text.trim()),
      ),
      children: [
        TextField(controller: _key, obscureText: true, decoration: InputDecoration(labelText: context.l10n.seAiKeyField)),
        DropdownButtonFormField<String>(
          initialValue: _model,
          isExpanded: true,
          decoration: InputDecoration(labelText: context.l10n.seAiModel),
          items: [for (final e in aiModelChoices.entries) DropdownMenuItem(value: e.key, child: Text(aiModelLabel(context.l10n, e.key)))],
          onChanged: (v) => setState(() => _model = v ?? _model),
        ),
        DropdownButtonFormField<int>(
          initialValue: _priority,
          decoration: InputDecoration(labelText: context.l10n.seAiOrder),
          items: [for (var i = 1; i <= 5; i++) DropdownMenuItem(value: i, child: Text('$i'))],
          onChanged: (v) => setState(() => _priority = v ?? _priority),
        ),
        TextField(controller: _limit, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: context.l10n.seAiMonthlyLimit)),
      ],
    );
  }
}
