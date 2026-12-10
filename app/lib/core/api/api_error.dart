import 'package:dio/dio.dart';
import '../l10n/active_locale.dart';
import '../l10n/server_messages.dart';

/// A message already resolved to plain text by the caller (e.g. the offline
/// outbox reporting that the server rejected a queued write) — distinct
/// from a raw [DioException] so [apiErrorMessage] can show it verbatim
/// instead of falling back to a generic message.
class AppMessageException implements Exception {
  const AppMessageException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Turns a backend error into text for the user. The API's error body is
/// `{ message, details? }` (see HttpExceptionFilter): `details` lists
/// field-level problems (validation errors, an incomplete draft). For plain
/// validation failures the top-level `message` is only "Bad Request
/// Exception", so `details` is preferred whenever it is present.
String apiErrorMessage(Object error, String fallback) {
  if (error is AppMessageException) return error.message;
  if (error is DioException) {
    // The server writes its messages in English only, so in any other
    // language the reason is described from the HTTP status instead — a
    // language is never shown mixed with the other.
    if (activeLanguageCode != 'en') return localizedServerMessage(error) ?? localizedStatusMessage(error) ?? fallback;
    final data = error.response?.data;
    if (data is Map) {
      final message = data['message'];
      final details = data['details'];
      final detailText = details is List ? details.whereType<String>().join('\n') : '';
      final genericMessage = message is String && RegExp(r'^[A-Za-z ]*Exception$').hasMatch(message);
      if (message is String && message.isNotEmpty && !genericMessage) {
        return detailText.isEmpty ? message : '$message\n$detailText';
      }
      if (detailText.isNotEmpty) return detailText;
      if (message is List && message.isNotEmpty) return message.join('\n');
    }
  }
  return fallback;
}

/// A plain-language reason for a failed request, in the active language, based
/// on what kind of failure it was (null when the status gives no useful hint).
String? localizedStatusMessage(DioException error) {
  final l = currentL10n();
  final status = error.response?.statusCode;
  if (status == null) return l.errNoConnection;
  if (status == 401) return l.errUnauthorized;
  if (status == 403) return l.errForbidden;
  if (status == 404) return l.errNotFound;
  if (status == 409) return l.errConflict;
  if (status == 412) return l.errPrecondition;
  if (status == 429) return l.errTooMany;
  if (status >= 500) return l.errServer;
  if (status >= 400) return l.errBadRequest;
  return null;
}

/// The server's own message in the active language, when the app knows it (D081):
/// the fixed messages and the ones with a changing part are looked up in the
/// catalog built from the backend's messages. Validation errors list their
/// reasons in `details`; each known reason is translated and an unknown one is
/// left out, so a language is never shown mixed with the other. Null when
/// nothing is known, and the plain reason from the HTTP status is shown instead.
String? localizedServerMessage(DioException error) {
  final data = error.response?.data;
  if (data is! Map) return null;
  final l = currentL10n();
  String? translate(String english) {
    final exact = serverMessages[english];
    if (exact != null) return exact(l);
    for (final (pattern, text) in serverMessagePatterns) {
      final match = pattern.firstMatch(english);
      if (match != null) return text(l, match);
    }
    return null;
  }

  final message = data['message'];
  final details = data['details'];
  final reasons = [
    if (message is String) message,
    if (message is List) ...message.whereType<String>(),
    if (details is List) ...details.whereType<String>(),
  ];
  final known = [for (final reason in reasons) ?translate(reason)];
  return known.isEmpty ? null : known.join('\n');
}
