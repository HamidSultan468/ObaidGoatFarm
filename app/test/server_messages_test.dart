import 'dart:io';

import 'package:app/core/api/api_error.dart';
import 'package:app/core/l10n/active_locale.dart';
import 'package:app/core/l10n/generated/app_localizations_en.dart';
import 'package:app/core/l10n/generated/app_localizations_ur.dart';
import 'package:app/core/l10n/server_messages.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

final _latin = RegExp(r'[A-Za-z]');

DioException _error(int status, Map<String, dynamic> body) => DioException(
  requestOptions: RequestOptions(path: '/x'),
  response: Response(requestOptions: RequestOptions(path: '/x'), statusCode: status, data: body),
);

/// What the server would send for [english] in Urdu, or null when the catalog does not know it.
String? _urdu(String english) {
  final l = AppLocalizationsUr();
  final exact = serverMessages[english];
  if (exact != null) return exact(l);
  for (final (pattern, text) in serverMessagePatterns) {
    final match = pattern.firstMatch(english);
    if (match != null) return text(l, match);
  }
  return null;
}

void main() {
  tearDown(() => activeLanguageCode = 'en');

  test('every fixed server message has an Urdu text with no English words', () {
    final english = AppLocalizationsEn();
    final urdu = AppLocalizationsUr();
    expect(serverMessages.length, greaterThan(150));
    serverMessages.forEach((message, text) {
      expect(text(english), message, reason: 'English mode shows the server text as it is');
      final ur = text(urdu);
      expect(ur.trim(), isNotEmpty, reason: message);
      // Digits, punctuation and the "+92" of a phone example are fine; Latin letters are not.
      expect(_latin.hasMatch(ur), isFalse, reason: '$message -> $ur');
    });
  });

  test('messages with a changing part keep that part and translate the rest', () {
    expect(_urdu('Tag number G-12 is already in use'), 'ٹیگ نمبر G-12 پہلے سے استعمال میں ہے');
    expect(_urdu('Unknown report "land"'), 'رپورٹ «land» معلوم نہیں');
    expect(_urdu('The dam must be female'), 'dam مادہ ہونا چاہیے');
    expect(_urdu('Cannot change status from SOLD to ACTIVE'), 'حالت SOLD سے ACTIVE نہیں بدلی جا سکتی');
    expect(_urdu('No Accounts Payable account'), 'ادائیگیوں کا اکاؤنٹ نہیں ملا');
    expect(_urdu('Invalid land parcel'), 'زمین کا ٹکڑا درست نہیں', reason: 'a fixed message wins over the general "Invalid x" pattern');
    expect(_urdu('Invalid sire'), 'sire درست نہیں');
    expect(_urdu('Something the app has never heard of'), isNull);
  });

  test('in Urdu mode a server error is shown in Urdu, in English mode as the server wrote it', () {
    final error = _error(403, {'statusCode': 403, 'message': 'No permission: this feature is turned off for you'});
    activeLanguageCode = 'ur';
    expect(apiErrorMessage(_error(404, {'message': 'Animal not found'}), 'x'), 'جانور نہیں ملا');
    expect(apiErrorMessage(_error(409, {'message': 'An animal with this tag number already exists'}), 'x'), 'اس ٹیگ نمبر کا جانور پہلے سے موجود ہے');
    activeLanguageCode = 'en';
    expect(apiErrorMessage(error, 'x'), 'No permission: this feature is turned off for you');
  });

  test('validation reasons are translated one by one; unknown ones are left out, never shown in English', () {
    activeLanguageCode = 'ur';
    final text = apiErrorMessage(
      _error(400, {
        'message': 'Bad Request Exception',
        'details': ['amount must be a positive decimal string', 'some brand new rule', 'price must be greater than zero'],
      }),
      'x',
    );
    expect(text, 'رقم مثبت اعشاریہ والا عدد ہو\nقیمت صفر سے زیادہ ہو');
    expect(_latin.hasMatch(text), isFalse);
  });

  test('a message the app does not know falls back to the plain reason of the HTTP status (Urdu, no English)', () {
    activeLanguageCode = 'ur';
    final text = apiErrorMessage(_error(403, {'message': 'Some new English sentence'}), 'x');
    expect(text, isNot('Some new English sentence'));
    expect(_latin.hasMatch(text), isFalse);
  });

  test('every error message in the backend source is in the catalog (add a message there, add its Urdu here)', () {
    final source = Directory('../backend/src');
    if (!source.existsSync()) return; // the app is built without the backend next to it
    final exception = RegExp(r"new (?:BadRequest|NotFound|Forbidden|Conflict|Unauthorized|PreconditionFailed|PayloadTooLarge|UnprocessableEntity|ServiceUnavailable|TooManyRequests|Gone)Exception\(\s*(['\x22`])((?:\\.|(?!\1).)*)\1", dotAll: true);
    final missing = <String>{};
    for (final file in source.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.ts') && !f.path.endsWith('.spec.ts'))) {
      for (final match in exception.allMatches(file.readAsStringSync())) {
        var message = match.group(2)!.replaceAll(r"\'", "'");
        if (message.contains(r'${')) {
          // A message with a changing part: it must match a pattern (the part is filled with a sample).
          final filled = [for (final sample in ['SAMPLE', 'male', 'Accounts Payable']) message.replaceAll(RegExp(r'\$\{[^}]*\}'), sample)];
          if (filled.every((m) => _urdu(m) == null)) missing.add(message);
        } else if (_urdu(message) == null) {
          missing.add(message);
        }
      }
    }
    expect(missing, isEmpty, reason: 'These server messages have no Urdu text yet');
  });
}
