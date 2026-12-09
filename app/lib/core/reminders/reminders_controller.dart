import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../api/secure_storage_provider.dart';
import '../farm/farm_controller.dart';
import '../inventory/inventory.dart';
import 'local_reminders_service.dart';
import '../l10n/active_locale.dart';
import '../l10n/domain_labels.dart';
import '../l10n/locale_controller.dart';

const _enabledKey = 'reminders_enabled';
const _feedingHourKey = 'reminders_feeding_hour';
const _feedingMinuteKey = 'reminders_feeding_minute';

/// Whether local (free, on-device) reminders are turned on. Defaults to on —
/// the OS/browser's own permission prompt is the real gate, this is just
/// whether the app tries to schedule them at all.
final remindersEnabledProvider = NotifierProvider<RemindersEnabledController, bool>(RemindersEnabledController.new);

class RemindersEnabledController extends Notifier<bool> {
  @override
  bool build() {
    _loadSaved();
    return true;
  }

  Future<void> _loadSaved() async {
    final saved = await ref.read(secureStorageProvider).read(_enabledKey);
    if (saved != null) state = saved == 'true';
  }

  void setEnabled(bool enabled) {
    state = enabled;
    ref.read(secureStorageProvider).write(_enabledKey, enabled.toString());
    ref.invalidate(remindersSyncProvider);
  }
}

/// The daily time ("feeding reminder") as minutes after midnight; default 7am.
final feedingReminderTimeProvider = NotifierProvider<FeedingReminderTimeController, int>(FeedingReminderTimeController.new);

class FeedingReminderTimeController extends Notifier<int> {
  static const _defaultMinutes = 7 * 60;

  @override
  int build() {
    _loadSaved();
    return _defaultMinutes;
  }

  Future<void> _loadSaved() async {
    final hour = await ref.read(secureStorageProvider).read(_feedingHourKey);
    final minute = await ref.read(secureStorageProvider).read(_feedingMinuteKey);
    if (hour != null && minute != null) state = int.parse(hour) * 60 + int.parse(minute);
  }

  void setTime(int hour, int minute) {
    state = hour * 60 + minute;
    ref.read(secureStorageProvider).write(_feedingHourKey, hour.toString());
    ref.read(secureStorageProvider).write(_feedingMinuteKey, minute.toString());
    ref.invalidate(remindersSyncProvider);
  }
}

/// Schedules every local reminder from the workspace's current data. Runs
/// once per app session the first time anything watches it (see AppShell);
/// invalidated whenever a reminders setting changes. Reminders are only ever
/// as fresh as the last time this ran — see LocalRemindersService's doc.
final remindersSyncProvider = FutureProvider<void>((ref) async {
  final enabled = ref.watch(remindersEnabledProvider);
  final service = LocalRemindersService.instance;
  if (!enabled) {
    await service.cancelAll();
    return;
  }

  final workspaceId = requireWorkspaceId(ref);
  final overview = await ref.read(farmRepositoryProvider).getOverview(workspaceId);
  final lowStock = await ref.read(inventoryRepositoryProvider).lowStock(workspaceId);
  final feedingMinutes = ref.watch(feedingReminderTimeProvider);
  // Reminder text is written when it is scheduled, so a language change schedules it again.
  ref.watch(localeProvider);
  final l = currentL10n();

  await service.cancelAll();

  for (final item in overview.dueHealth) {
    await service.scheduleOneShot(
      id: healthReminderId(item.id),
      title: item.overdue ? l.rmHealthOverdue(healthTypeLabel(l, item.type)) : l.rmHealthDue(healthTypeLabel(l, item.type)),
      body: '${item.animal.label} — ${item.description}',
      dueDate: item.nextDueDate,
    );
  }
  for (final kidding in overview.upcomingKiddings) {
    await service.scheduleOneShot(
      id: breedingReminderId(kidding.id),
      title: l.rmKiddingTitle,
      body: l.rmKiddingBody(kidding.dam.label),
      dueDate: kidding.expectedKiddingDate,
    );
  }
  for (final item in lowStock) {
    await service.scheduleOneShot(
      id: lowStockReminderId(item.id),
      title: l.rmLowTitle(item.name),
      body: l.rmLowBody(item.quantity, item.unit, item.lowStockThreshold),
      dueDate: DateTime.now(),
    );
  }
  await service.scheduleDaily(
    id: feedingReminderId,
    title: l.rmFeedTitle,
    body: l.rmFeedBody,
    hour: feedingMinutes ~/ 60,
    minute: feedingMinutes % 60,
  );
});
