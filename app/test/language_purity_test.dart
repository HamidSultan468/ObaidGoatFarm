import 'dart:convert';
import 'dart:io';

import 'package:app/core/l10n/domain_labels.dart';
import 'package:app/core/l10n/generated/app_localizations_en.dart';
import 'package:app/core/l10n/generated/app_localizations_ur.dart';
import 'package:app/core/l10n/role_label.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _arb(String name) => jsonDecode(File('lib/core/l10n/arb/$name').readAsStringSync()) as Map<String, dynamic>;

Set<String> _messageKeys(Map<String, dynamic> arb) => arb.keys.where((k) => !k.startsWith('@')).toSet();

/// `{name}` / `{count, plural, ...}` placeholders are code, not words.
String _withoutPlaceholders(String message) => message.replaceAll(RegExp(r'\{[^{}]*(\{[^{}]*\}[^{}]*)*\}'), '');

void main() {
  final en = _arb('app_en.arb');
  final ur = _arb('app_ur.arb');

  group('ARB files', () {
    test('English and Urdu define exactly the same messages', () {
      final onlyEn = _messageKeys(en).difference(_messageKeys(ur));
      final onlyUr = _messageKeys(ur).difference(_messageKeys(en));
      expect(onlyEn, isEmpty, reason: 'in English but not Urdu: $onlyEn');
      expect(onlyUr, isEmpty, reason: 'in Urdu but not English: $onlyUr');
    });

    test('Urdu messages contain no English words (only the brand name)', () {
      final latin = RegExp(r'[A-Za-z]');
      // Proper names that are written the same in every language: the app name and the AI model names.
      const brandOnly = {'appTitle', 'aiModelOpus', 'aiModelSonnet', 'aiModelHaiku'};
      final offenders = [
        for (final k in _messageKeys(ur))
          if (k != '@@locale' && !brandOnly.contains(k) && ur[k] is String && latin.hasMatch(_withoutPlaceholders(ur[k] as String))) '$k = ${ur[k]}',
      ];
      expect(offenders, isEmpty, reason: 'English letters in Urdu mode:\n${offenders.join('\n')}');
    });

    test('English messages contain no Urdu script', () {
      final arabic = RegExp(r'[؀-ۿ]');
      final offenders = [
        for (final k in _messageKeys(en))
          if (en[k] is String && arabic.hasMatch(en[k] as String)) '$k = ${en[k]}',
      ];
      expect(offenders, isEmpty, reason: 'Urdu letters in English mode:\n${offenders.join('\n')}');
    });
  });

  group('server values shown in the picked language', () {
    final l10nEn = AppLocalizationsEn();
    final l10nUr = AppLocalizationsUr();

    test('role labels', () {
      expect(roleLabel(l10nEn, 'OWNER'), 'Owner');
      expect(roleLabel(l10nUr, 'OWNER'), 'مالک');
      expect(roleLabel(l10nUr, 'SOMETHING_NEW'), 'SOMETHING_NEW');
    });

    test('due labels count calendar days both ways', () {
      final now = DateTime(2026, 12, 2);
      expect(dueLabelL10n(l10nEn, DateTime(2026, 12, 7), now), 'in 5 days');
      expect(dueLabelL10n(l10nUr, DateTime(2026, 12, 7), now), '5 دن میں');
      expect(dueLabelL10n(l10nEn, now, now), 'today');
      expect(dueLabelL10n(l10nEn, DateTime(2026, 11, 29), now), '3 days overdue');
      expect(dueLabelL10n(l10nUr, DateTime(2026, 11, 29), now), '3 دن کی تاخیر');
    });

    test('age labels', () {
      final now = DateTime(2026, 11, 4);
      expect(ageLabelL10n(l10nEn, DateTime(2026, 6, 4), now), '5m');
      expect(ageLabelL10n(l10nUr, DateTime(2026, 6, 4), now), '5 ماہ');
      expect(ageLabelL10n(l10nEn, DateTime(2024, 8, 4), now), '2y 3m');
      expect(ageLabelL10n(l10nEn, null, now), isNull);
    });

    test('default account names are translated, user-made ones are left alone', () {
      expect(accountNameLabel(l10nUr, 'General Expense'), 'عمومی خرچ');
      expect(accountNameLabel(l10nEn, 'General Expense'), 'General Expense');
      expect(accountNameLabel(l10nUr, 'My Special Fund'), 'My Special Fund');
    });

    test('weather and health labels fall back to the raw value when unknown', () {
      expect(weatherConditionLabel(l10nUr, 'Light rain'), 'ہلکی بارش');
      expect(weatherConditionLabel(l10nUr, 'Volcanic ash'), 'Volcanic ash');
      expect(healthTypeLabel(l10nUr, 'VACCINATION'), 'ٹیکہ کاری');
      expect(healthStatusLabel(l10nEn, 'UNDER_TREATMENT'), 'Under treatment');
    });
  });
}
