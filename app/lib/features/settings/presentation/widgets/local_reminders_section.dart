import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/date_l10n.dart';
import '../../../../core/reminders/local_reminders_service.dart';
import '../../../../core/reminders/reminders_controller.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/widgets/chawli_page.dart';

/// Free, on-device reminders for vaccine/breeding due dates, low stock and a
/// daily feeding time — no Firebase/APNs account needed, since these use the
/// phone or browser's own notification system directly.
class LocalRemindersSection extends ConsumerWidget {
  const LocalRemindersSection({super.key});

  Future<void> _pickFeedingTime(BuildContext context, WidgetRef ref, int currentMinutes) async {
    final picked = await showTimePicker(context: context, initialTime: TimeOfDay(hour: currentMinutes ~/ 60, minute: currentMinutes % 60));
    if (picked == null) return;
    ref.read(feedingReminderTimeProvider.notifier).setTime(picked.hour, picked.minute);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final enabled = ref.watch(remindersEnabledProvider);
    final feedingMinutes = ref.watch(feedingReminderTimeProvider);
    final syncState = ref.watch(remindersSyncProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.seReminders, style: chawliSectionTitleStyle(Theme.of(context))),
            const SizedBox(height: 4),
            Text(
              l10n.seRemindersHelp,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.seRemindersOn),
              value: enabled,
              onChanged: (v) => ref.read(remindersEnabledProvider.notifier).setEnabled(v),
            ),
            if (enabled) ...[
              Row(
                children: [
                  Expanded(child: Text(l10n.seFeedingReminder)),
                  TextButton(
                    onPressed: () => _pickFeedingTime(context, ref, feedingMinutes),
                    child: Text(timeLabelL10n(context.l10n, feedingMinutes ~/ 60, feedingMinutes % 60)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      syncState.isLoading ? l10n.seScheduling : syncState.hasError ? l10n.seScheduleFailed : l10n.seScheduled,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      final messenger = ScaffoldMessenger.of(context);
                      final sent = await LocalRemindersService.instance.showTestNotification();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            sent
                                ? l10n.seTestSent
                                : l10n.seTestFailed,
                          ),
                        ),
                      );
                    },
                    child: Text(l10n.seSendTest),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
