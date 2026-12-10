import 'dart:io';

import 'package:app/core/l10n/generated/app_localizations_en.dart';
import 'package:app/core/l10n/generated/app_localizations_ur.dart';
import 'package:app/core/notifications/notification_texts.dart';
import 'package:app/core/notifications/notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

AppNotification _n({String? key, Map<String, dynamic>? params, String title = 'Stored title', String body = 'Stored body'}) => AppNotification(
  id: 'n1',
  category: 'FARM_HEALTH',
  severity: 'WARNING',
  title: title,
  body: body,
  createdAt: DateTime(2026, 12, 3),
  templateKey: key,
  templateParams: params,
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ur');
  });

  final en = AppLocalizationsEn();
  final ur = AppLocalizationsUr();
  final latin = RegExp(r'[A-Za-z]');

  test('every template key the backend defines has a frontend translation (contract)', () {
    final source = File('../backend/src/modules/notifications/notification-templates.ts').readAsStringSync();
    final backendKeys = RegExp(r":\s*'([a-z_]+)',").allMatches(source).map((m) => m.group(1)!).toSet();
    expect(backendKeys, isNotEmpty);
    expect(handledNotificationTemplates.difference(backendKeys), isEmpty, reason: 'handled by the app but not defined by the backend');
    expect(backendKeys.difference(handledNotificationTemplates), isEmpty, reason: 'defined by the backend but not translated in the app');
  });

  test('a structured notification is written in each language from key + params', () {
    final n = _n(key: 'task_overdue', params: {'task': 'Clean the pen', 'assignee': 'Ali', 'date': '2026-12-01'});
    final english = notificationText(en, n);
    final urdu = notificationText(ur, n);
    expect(english.title, contains('Clean the pen'));
    expect(english.title, isNot(equals(urdu.title)));
    // Only the user's own data (task, assignee) and digits may be Latin in Urdu mode.
    final urduScaffolding = '${urdu.title} ${urdu.body}'.replaceAll('Clean the pen', '').replaceAll('Ali', '');
    expect(latin.hasMatch(urduScaffolding), isFalse, reason: urduScaffolding);
  });

  test('every known template renders in Urdu without English words around user data', () {
    final samples = <String, Map<String, dynamic>>{
      'health_due': {'type': 'VACCINATION', 'animal': 'G-048', 'description': 'PPR', 'date': '2026-12-05'},
      'health_overdue': {'type': 'DEWORMING', 'animal': 'G-048', 'description': 'PPR', 'date': '2026-12-01'},
      'kidding_soon': {'dam': 'G-048', 'date': '2026-12-10'},
      'kidding_overdue': {'dam': 'G-048', 'date': '2026-12-01'},
      'lease_soon': {'parcel': 'North', 'date': '2026-12-20'},
      'lease_ended': {'parcel': 'North', 'date': '2026-11-20'},
      'task_overdue': {'task': 'T', 'assignee': 'A', 'date': '2026-12-01'},
      'delivery_late': {'contact': 'C', 'date': '2026-12-01'},
      'approval_pending': {'entryType': 'EXPENSE', 'memo': ''},
      'task_assigned': {'task': 'T', 'date': '2026-12-05', 'priority': 'HIGH'},
      'task_done': {'assignee': 'A', 'task': 'T'},
      'contact_added': {'kind': 'supplier', 'name': 'N'},
      'payment_received': {'name': 'N', 'amount': '125750.0000'},
      'backup_restored': {'workspace': 'W', 'date': '2026-12-01'},
      'backup_copy_failed': {'failed': 1, 'total': 2},
    };
    expect(samples.keys.toSet(), handledNotificationTemplates);
    const userData = ['G-048', 'PPR', 'North', 'Rs.', 'N', 'W', 'C', 'A', 'T'];
    for (final entry in samples.entries) {
      final text = notificationText(ur, _n(key: entry.key, params: entry.value));
      var scaffolding = '${text.title} ${text.body}';
      for (final u in userData) {
        scaffolding = scaffolding.replaceAll(u, '');
      }
      expect(latin.hasMatch(scaffolding), isFalse, reason: '${entry.key}: ${text.title} / ${text.body}');
      expect(text.title, isNotEmpty);
      expect(notificationText(en, _n(key: entry.key, params: entry.value)).title, isNotEmpty);
    }
  });

  test('payment amounts always show "Rs." with English digits in both languages', () {
    final n = _n(key: 'payment_received', params: {'name': 'N', 'amount': '125750.0000'});
    expect(notificationText(en, n).body, contains('Rs. 125,750.00'));
    expect(notificationText(ur, n).body, contains('Rs. 125,750.00'));
  });

  group('older rows (English sentence only) are recognised and translated', () {
    test('task overdue', () {
      final parsed = legacyTemplate('Task overdue: Clean the pen', 'Assigned to Ali, was due 2026-12-01.');
      expect(parsed?.$1, 'task_overdue');
      expect(parsed?.$2['assignee'], 'Ali');
    });

    test('a health reminder is not mistaken for a task', () {
      final parsed = legacyTemplate('Vaccination due: G-048', 'PPR — due 2026-12-05.');
      expect(parsed?.$1, 'health_due');
      expect(parsed?.$2['type'], 'VACCINATION');
    });

    test('kidding, lease, delivery, payment, backup', () {
      expect(legacyTemplate('Kidding expected soon: G-1', 'Expected kidding date 2026-12-10.')?.$1, 'kidding_soon');
      expect(legacyTemplate('Lease ended: North', 'Lease end date 2026-11-20.')?.$1, 'lease_ended');
      expect(legacyTemplate('Delivery late: Acme', 'Expected 2026-12-01.')?.$1, 'delivery_late');
      expect(legacyTemplate('Payment received from Acme', r'$500.00 received.')?.$2['amount'], '500.00');
      expect(legacyTemplate('Backup restored', '"Farm" was created from the backup of 2026-12-01.')?.$1, 'backup_restored');
    });

    test('an announcement typed by an admin is shown exactly as written', () {
      final n = _n(title: 'Meeting tomorrow', body: 'Everyone at 9am');
      expect(notificationText(ur, n).title, 'Meeting tomorrow');
      expect(notificationText(ur, n).body, 'Everyone at 9am');
    });
  });
}
