/// Spoken or typed commands that the app handles by itself: opening a
/// module ("goat farm kholo", "open settings", "سکینر کھولو") or starting a
/// scan. Anything else — questions like "aaj kitna chara laga?" or records
/// like "2 bakriyan bechi" — goes to the server's command endpoint, which
/// answers read-only, makes approval-only drafts, and refuses destructive
/// actions.
library;

sealed class AppVoiceCommand {
  const AppVoiceCommand();
}

/// Open a screen. [route] is a go_router path from app_router.dart.
class OpenRouteCommand extends AppVoiceCommand {
  const OpenRouteCommand(this.route);
  final String route;

  @override
  bool operator ==(Object other) => other is OpenRouteCommand && other.route == route;
  @override
  int get hashCode => route.hashCode;
}

/// Not an app-side command: send the text to the server.
class ServerCommand extends AppVoiceCommand {
  const ServerCommand(this.text);
  final String text;
}

const _openVerbs =
    r'(open|show|go to|goto|take me to|start|kholo|khol do|kholen|kholain|khol|dikhao|dikhaen|chalo|le chalo|jao|کھولو|کھولیں|دکھاؤ|دکھائیں|چلو|جاؤ)';

/// A question is never a navigation command ("bank me kitne paise?" must be answered, not opened).
final _question = RegExp(r'(\?|\b(how|what|kitna|kitni|kitne|kya|kia|batao|bataen)\b|کتنا|کتنی|کتنے|کیا|بتاؤ|؟)', caseSensitive: false);

/// Deleting, reversing or sending money is never turned into navigation: the server refuses it with a clear reason.
final _unsafe = RegExp(
  r'(delete|remove|erase|wipe|reverse|undo|cancel|hatao|mitao|mita do|transfer|bhejo|bhej do)|ڈیلیٹ|مٹا|ہٹا|بھیج|ٹرانسفر',
  caseSensitive: false,
);

final _scan = RegExp(r'\b(scan|scanner|skan|scaner)\b|سکین|اسکین|سکینر|اسکینر', caseSensitive: false);

/// Module words → route. Order matters: more specific entries first.
final _modules = <(RegExp, String)>[
  (RegExp(r'\b(milk|doodh|dudh)\b|دودھ', caseSensitive: false), '/milk-records'),
  (RegExp(r'\b(goat|goats|bakri|bakriyan|bakriyon|herd|farm)\b|بکری|بکریوں|فارم', caseSensitive: false), '/goat-farm'),
  (RegExp(r'\b(agriculture|crops?|fasal|fasl|zaraat|zirat)\b|زراعت|فصل', caseSensitive: false), '/crops'),
  (RegExp(r'\b(notifications?|alerts?|ittila|ittilaat)\b|اطلاعات|اطلاع', caseSensitive: false), '/notifications'),
  (RegExp(r'\b(settings?|tarteebat)\b|ترتیبات|سیٹنگ', caseSensitive: false), '/settings'),
  (RegExp(r'\b(bank|accounts?|hisab|hisaab)\b|بینک|اکاؤنٹ|حساب', caseSensitive: false), '/accounts'),
  (RegExp(r'\b(reports?)\b|رپورٹ', caseSensitive: false), '/reports'),
  (RegExp(r'\b(inventory|stock|godam)\b|اسٹاک|سٹاک|گودام', caseSensitive: false), '/inventory'),
  (RegExp(r'\b(land|zameen|zamin)\b|زمین', caseSensitive: false), '/land'),
  (RegExp(r'\b(staff|amla|mulazim|workers?)\b|عملہ|ملازم', caseSensitive: false), '/staff'),
  (RegExp(r'\b(records?|documents?|kaghzat|folders?|files?)\b|ریکارڈ|کاغذات|فولڈر', caseSensitive: false), '/records'),
  (RegExp(r'\b(calculator)\b|کیلکولیٹر', caseSensitive: false), '/calculator'),
  (RegExp(r'\b(invoices?)\b|انوائس', caseSensitive: false), '/invoices'),
  (RegExp(r'\b(household|ghar|gharelu)\b|گھریلو|گھر', caseSensitive: false), '/household'),
  (RegExp(r'\b(whatsapp)\b|واٹس ایپ', caseSensitive: false), '/whatsapp'),
  (RegExp(r'\b(assistant|ai)\b|معاون', caseSensitive: false), '/ai-assistant'),
  (RegExp(r'\b(home|dashboard)\b|ہوم', caseSensitive: false), '/dashboard'),
];

final _verb = RegExp('(^|\\s)$_openVerbs(\\s|\$)', caseSensitive: false);

AppVoiceCommand parseAppVoiceCommand(String input) {
  final text = input.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  if (text.isEmpty || _question.hasMatch(text) || _unsafe.hasMatch(text)) return ServerCommand(input.trim());

  final hasVerb = _verb.hasMatch(text);
  final words = text.split(' ').length;
  // "scan", "scan karo", "scanner kholo", "سکین کریں"
  final doIt = text.endsWith(' karo') || text.endsWith(' kar do') || text.endsWith(' کریں') || text.endsWith(' کرو');
  if (_scan.hasMatch(text) && (hasVerb || doIt || words <= 3)) return const OpenRouteCommand('/scanner');

  if (hasVerb || words <= 2) {
    for (final (pattern, route) in _modules) {
      if (pattern.hasMatch(text)) return OpenRouteCommand(route);
    }
  }
  return ServerCommand(input.trim());
}
