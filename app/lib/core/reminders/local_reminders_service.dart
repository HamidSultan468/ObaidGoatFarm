import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../l10n/active_locale.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Free, on-device reminders (vaccine/breeding due dates, low stock) — the
/// phone/browser's own notification system, no Firebase/APNs account and no
/// server push needed. Covers every platform this app ships for (Android,
/// iOS, Windows, macOS, Linux, Web), each through its own free OS/browser
/// notification API.
///
/// Honest limitation: a notification is only as fresh as the last time the
/// app scheduled it (see `remindersSyncProvider`, which does this once per
/// app session). On the Web specifically, a scheduled reminder can only ever
/// fire while that browser tab stays open — browsers don't let a page wake
/// itself up once closed without a push subscription, which needs a server
/// (out of scope here, see DECISIONS.md).
class LocalRemindersService {
  LocalRemindersService._();
  static final instance = LocalRemindersService._();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  /// A fixed per-app id Windows uses to route a toast's activation callback
  /// back to this app; it never needs to match anything else.
  static const _windowsGuid = '5e3f9d1a-6b2c-4e8a-9f0d-1c7a2b4e6d3f';

  /// Every call below is best-effort: the device may have no notification
  /// permission, the browser may block them outright, or (web) the page may
  /// not be a secure context — none of that should ever surface as a crash,
  /// since reminders are a convenience on top of data the app already shows.
  Future<bool> _ensureInitialized() async {
    if (_initialized) return true;
    try {
      tz_data.initializeTimeZones();
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
        macOS: DarwinInitializationSettings(),
        linux: LinuxInitializationSettings(defaultActionName: 'Open'),
        windows: WindowsInitializationSettings(appName: 'Chawli Smart Farms', appUserModelId: 'ChawliSmartFarms.App', guid: _windowsGuid),
      );
      final ok = await _plugin.initialize(settings: settings);
      if (!kIsWeb) {
        await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();
        await _plugin
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }
      _initialized = (ok ?? true);
    } catch (_) {
      _initialized = false;
    }
    return _initialized;
  }

  /// Converts a device-local wall-clock time into the absolute instant the
  /// plugin needs, without requiring the device's IANA timezone name (not
  /// reliably available without another plugin): `DateTime.toUtc()` already
  /// applies the OS's real offset/DST, so re-expressing that instant under
  /// the UTC location is correct everywhere, cheaply.
  tz.TZDateTime _asTz(DateTime localTime) => tz.TZDateTime.from(localTime.toUtc(), tz.UTC);

  Future<void> cancelAll() async {
    if (!await _ensureInitialized()) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  /// Schedules one notification at 9am on [dueDate] (or ~1 minute from now
  /// if that's already passed, so an overdue item still surfaces promptly).
  Future<void> scheduleOneShot({required int id, required String title, required String body, required DateTime dueDate}) async {
    if (!await _ensureInitialized()) return;
    var target = DateTime(dueDate.year, dueDate.month, dueDate.day, 9);
    if (!target.isAfter(DateTime.now())) target = DateTime.now().add(const Duration(minutes: 1));
    final details = NotificationDetails(
      android: AndroidNotificationDetails('reminders', currentL10n().rmChannel, channelDescription: currentL10n().rmChannelDesc),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
      linux: LinuxNotificationDetails(),
      windows: WindowsNotificationDetails(),
    );
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: _asTz(target),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
    } catch (_) {
      // Best-effort — one reminder failing to schedule shouldn't block the rest.
    }
  }

  /// Schedules a notification that repeats every day at [hour]:[minute].
  Future<void> scheduleDaily({required int id, required String title, required String body, required int hour, required int minute}) async {
    if (!await _ensureInitialized()) return;
    var target = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, hour, minute);
    if (!target.isAfter(DateTime.now())) target = target.add(const Duration(days: 1));
    final details = NotificationDetails(
      android: AndroidNotificationDetails('reminders', currentL10n().rmChannel, channelDescription: currentL10n().rmChannelDesc),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
      linux: LinuxNotificationDetails(),
      windows: WindowsNotificationDetails(),
    );
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: _asTz(target),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (_) {}
  }

  /// A quick one-off notification, fired right away — used for the test
  /// button in Settings so the user can confirm reminders actually work on
  /// their device before relying on a scheduled one days away. Returns
  /// whether it actually went out, so the button can report back honestly.
  Future<bool> showTestNotification() async {
    if (!await _ensureInitialized()) return false;
    final details = NotificationDetails(
      android: AndroidNotificationDetails('reminders', currentL10n().rmChannel, channelDescription: currentL10n().rmChannelDesc),
      iOS: DarwinNotificationDetails(),
      macOS: DarwinNotificationDetails(),
      linux: LinuxNotificationDetails(),
      windows: WindowsNotificationDetails(),
    );
    try {
      await _plugin.show(id: 999999, title: currentL10n().rmTestTitle, body: currentL10n().rmTestBody, notificationDetails: details);
      return true;
    } catch (_) {
      return false;
    }
  }
}

/// Stable per-category id ranges so repeated scheduling runs replace the
/// same notification instead of piling up duplicates (cancelAll() between
/// runs makes this mostly moot, but keeps ids collision-free either way).
int healthReminderId(String healthRecordId) => 1000000 + healthRecordId.hashCode.remainder(800000).abs();
int breedingReminderId(String breedingRecordId) => 2000000 + breedingRecordId.hashCode.remainder(800000).abs();
int lowStockReminderId(String itemId) => 3000000 + itemId.hashCode.remainder(800000).abs();
const feedingReminderId = 4000001;
