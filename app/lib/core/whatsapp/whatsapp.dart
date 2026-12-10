import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../accounting/accounting_controller.dart';
import '../api/api_client.dart';
import '../auth/auth_controller.dart';

class WhatsAppConfigInfo {
  const WhatsAppConfigInfo({required this.configured, this.businessNumber, this.phoneNumberId, this.displayPhone, this.verifyToken, this.isEnabled = false, this.webhookPath});
  final bool configured;

  /// The WhatsApp Business number the owner entered (kept even before the Meta details are added).
  final String? businessNumber;
  final String? phoneNumberId;
  final String? displayPhone;
  final String? verifyToken;
  final bool isEnabled;
  final String? webhookPath;

  factory WhatsAppConfigInfo.fromJson(Map<String, dynamic> json) => WhatsAppConfigInfo(
    configured: json['configured'] as bool,
    businessNumber: json['businessNumber'] as String?,
    phoneNumberId: json['phoneNumberId'] as String?,
    displayPhone: json['displayPhone'] as String?,
    verifyToken: json['verifyToken'] as String?,
    isEnabled: json['isEnabled'] as bool? ?? false,
    webhookPath: json['webhookPath'] as String?,
  );
}

class MyWhatsAppLink {
  const MyWhatsAppLink({required this.phoneE164, required this.verified});
  final String phoneE164;
  final bool verified;
}

class LinkStart {
  const LinkStart({required this.code, required this.instructions});
  final String code;
  final String instructions;
}

class WhatsAppMessage {
  const WhatsAppMessage({required this.direction, required this.phoneE164, required this.status, required this.createdAt, this.body, this.error});
  final String direction;
  final String phoneE164;
  final String status;
  final String? body;
  final String? error;
  final DateTime createdAt;

  factory WhatsAppMessage.fromJson(Map<String, dynamic> json) => WhatsAppMessage(
    direction: json['direction'] as String,
    phoneE164: json['phoneE164'] as String,
    status: json['status'] as String,
    body: json['body'] as String?,
    error: json['error'] as String?,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

/// One line of the connection diagnostics. [level] is OK, INFO, WARN or FAIL.
class WhatsAppHealthCheck {
  const WhatsAppHealthCheck({required this.key, required this.level, this.detail});
  final String key;
  final String level;
  final String? detail;

  factory WhatsAppHealthCheck.fromJson(Map<String, dynamic> json) =>
      WhatsAppHealthCheck(key: json['key'] as String, level: json['level'] as String, detail: json['detail'] as String?);
}

/// Overall connection state as computed by the server: CONNECTED, DEGRADED or DISCONNECTED.
class WhatsAppHealth {
  const WhatsAppHealth({required this.status, required this.checkedAt, required this.checks});
  final String status;
  final DateTime checkedAt;
  final List<WhatsAppHealthCheck> checks;

  factory WhatsAppHealth.fromJson(Map<String, dynamic> json) => WhatsAppHealth(
    status: json['status'] as String,
    checkedAt: DateTime.parse(json['checkedAt'] as String),
    checks: (json['checks'] as List).map((c) => WhatsAppHealthCheck.fromJson(c as Map<String, dynamic>)).toList(),
  );
}

/// What the server did with one command: [intent] is query, record, blocked, help or link;
/// [status] is ANSWERED, DRAFT_CREATED, BLOCKED, FAILED or HELP.
class WhatsAppCommandResult {
  const WhatsAppCommandResult({required this.intent, required this.status, required this.reply, this.topic, this.draftId});
  final String intent;
  final String status;
  final String reply;
  final String? topic;
  final String? draftId;

  factory WhatsAppCommandResult.fromJson(Map<String, dynamic> json) => WhatsAppCommandResult(
    intent: json['intent'] as String,
    status: json['status'] as String,
    reply: json['reply'] as String,
    topic: json['topic'] as String?,
    draftId: json['draftId'] as String?,
  );
}

class WhatsAppRepository {
  WhatsAppRepository(this._apiClient);
  final ApiClient _apiClient;
  String _ws(String ws) => '/workspaces/$ws/whatsapp';

  Future<WhatsAppConfigInfo> config(String ws) async =>
      WhatsAppConfigInfo.fromJson((await _apiClient.raw.get('${_ws(ws)}/config')).data as Map<String, dynamic>);

  Future<void> saveConfig(String ws, Map<String, dynamic> body) => _apiClient.raw.put('${_ws(ws)}/config', data: body);

  Future<void> removeConfig(String ws) => _apiClient.raw.delete('${_ws(ws)}/config');

  /// Saves the WhatsApp Business number (the server stores it in international form).
  Future<WhatsAppConfigInfo> saveNumber(String ws, String number) async =>
      WhatsAppConfigInfo.fromJson((await _apiClient.raw.put('${_ws(ws)}/number', data: {'number': number})).data as Map<String, dynamic>);

  Future<WhatsAppConfigInfo> removeNumber(String ws) async =>
      WhatsAppConfigInfo.fromJson((await _apiClient.raw.delete('${_ws(ws)}/number')).data as Map<String, dynamic>);

  Future<MyWhatsAppLink?> myLink(String ws) async {
    final data = (await _apiClient.raw.get('${_ws(ws)}/my-link')).data;
    if (data is! Map<String, dynamic>) return null;
    return MyWhatsAppLink(phoneE164: data['phoneE164'] as String, verified: data['verified'] as bool);
  }

  Future<LinkStart> startLink(String ws, String phone) async {
    final data = (await _apiClient.raw.post('${_ws(ws)}/my-link', data: {'phone': phone})).data as Map<String, dynamic>;
    return LinkStart(code: data['code'] as String, instructions: data['instructions'] as String);
  }

  Future<void> unlink(String ws) => _apiClient.raw.delete('${_ws(ws)}/my-link');

  Future<WhatsAppHealth> health(String ws) async =>
      WhatsAppHealth.fromJson((await _apiClient.raw.get('${_ws(ws)}/health')).data as Map<String, dynamic>);

  /// Runs a command exactly as a WhatsApp message would (read-only answers, drafts, safety blocks).
  Future<WhatsAppCommandResult> runCommand(String ws, String text) async =>
      WhatsAppCommandResult.fromJson((await _apiClient.raw.post('${_ws(ws)}/command', data: {'text': text})).data as Map<String, dynamic>);

  Future<List<WhatsAppMessage>> messages(String ws) async =>
      ((await _apiClient.raw.get('${_ws(ws)}/messages')).data as List).map((j) => WhatsAppMessage.fromJson(j as Map<String, dynamic>)).toList();
}

final whatsAppRepositoryProvider = Provider<WhatsAppRepository>((ref) => WhatsAppRepository(ref.watch(apiClientProvider)));

final whatsAppConfigProvider = FutureProvider<WhatsAppConfigInfo>((ref) {
  return ref.read(whatsAppRepositoryProvider).config(requireWorkspaceId(ref));
});

final myWhatsAppLinkProvider = FutureProvider<MyWhatsAppLink?>((ref) {
  return ref.read(whatsAppRepositoryProvider).myLink(requireWorkspaceId(ref));
});

final whatsAppHealthProvider = FutureProvider<WhatsAppHealth>((ref) {
  return ref.read(whatsAppRepositoryProvider).health(requireWorkspaceId(ref));
});
