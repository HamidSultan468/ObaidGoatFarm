import 'package:dio/dio.dart';
import '../l10n/active_locale.dart';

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
    if (activeLanguageCode != 'en') return localizedStatusMessage(error) ?? fallback;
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
