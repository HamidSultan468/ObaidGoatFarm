import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/auth/sessions_controller.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/notifications/notifications.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/chawli_page.dart';

class SessionsSection extends ConsumerWidget {
  const SessionsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sessionsAsync = ref.watch(sessionsControllerProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.devices_rounded, size: 20, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(AppLocalizations.of(context)!.settingsSessionsSection, style: chawliSectionTitleStyle(Theme.of(context)))),
                IconButton(
                  tooltip: AppLocalizations.of(context)!.refresh,
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () => ref.read(sessionsControllerProvider.notifier).refresh(),
                ),
              ],
            ),
            const SizedBox(height: 8),
            sessionsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => Text(
                context.l10n.seSessionsFailed,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
              data: (sessions) {
                if (sessions.isEmpty) {
                  return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(context.l10n.seNoSessions));
                }
                return Column(
                  children: sessions
                      .map(
                        (session) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(_platformIcon(session.platform)),
                          title: Text(session.deviceName != null ? deviceNameLabel(context.l10n, session.deviceName!) : (session.deviceId ?? context.l10n.seUnknownDevice)),
                          subtitle: Text(context.l10n.seSignedIn(timeAgoL10n(context.l10n, session.createdAt, DateTime.now()))),
                          trailing: TextButton(
                            onPressed: () => ref.read(sessionsControllerProvider.notifier).revoke(session.id),
                            child: Text(AppLocalizations.of(context)!.revoke),
                          ),
                        ),
                      )
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  IconData _platformIcon(String? platform) => switch (platform) {
    'android' || 'ios' => Icons.smartphone_rounded,
    'windows' || 'macos' || 'linux' => Icons.computer_rounded,
    'web' => Icons.public_rounded,
    _ => Icons.devices_other_rounded,
  };

}
