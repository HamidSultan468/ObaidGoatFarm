import '../l10n/date_l10n.dart';
import '../l10n/domain_labels.dart';
import '../l10n/generated/app_localizations.dart';
import '../accounting/money_format.dart';
import 'notifications.dart';

/// A notification's title and body, written in the language the user picked.
class NotificationText {
  const NotificationText(this.title, this.body);
  final String title;
  final String body;
}

/// The template keys the backend sends (`notification-templates.ts`). A test
/// keeps this list and that file in step, so a new backend template cannot
/// ship without a translation here.
const handledNotificationTemplates = {
  'health_due',
  'health_overdue',
  'kidding_soon',
  'kidding_overdue',
  'lease_soon',
  'lease_ended',
  'task_overdue',
  'delivery_late',
  'approval_pending',
  'task_assigned',
  'task_done',
  'contact_added',
  'payment_received',
  'backup_restored',
  'backup_copy_failed',
};

/// Title + body for [n] in the user's language.
///
/// Rows carrying a template key (everything created since templates were
/// introduced) are rendered from key + parameters. Older rows only have the
/// English sentence, which [legacyTemplate] recognises and re-reads into the
/// same key + parameters. Free text typed by an admin (announcements) has no
/// template and is shown exactly as written.
NotificationText notificationText(AppLocalizations l, AppNotification n) {
  final template = n.templateKey != null ? (n.templateKey!, n.templateParams ?? const <String, dynamic>{}) : legacyTemplate(n.title, n.body);
  if (template != null) {
    final built = _fromTemplate(l, template.$1, template.$2);
    if (built != null) return built;
  }
  return NotificationText(n.title, n.body);
}

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

String _date(AppLocalizations l, Object? iso) {
  final text = '$iso';
  final parsed = DateTime.tryParse(text);
  return parsed == null ? text : formatDateL10n(l.localeName, parsed);
}

NotificationText? _fromTemplate(AppLocalizations l, String key, Map<String, dynamic> p) {
  String s(String name) => '${p[name] ?? ''}';
  switch (key) {
    case 'health_due':
      return NotificationText(l.ntHealthDueTitle(healthTypeLabel(l, s('type')), s('animal')), l.ntHealthDueBody(s('description'), _date(l, p['date'])));
    case 'health_overdue':
      return NotificationText(l.ntHealthOverdueTitle(healthTypeLabel(l, s('type')), s('animal')), l.ntHealthDueBody(s('description'), _date(l, p['date'])));
    case 'kidding_soon':
      return NotificationText(l.ntKiddingSoonTitle(s('dam')), l.ntKiddingBody(_date(l, p['date'])));
    case 'kidding_overdue':
      return NotificationText(l.ntKiddingOverdueTitle(s('dam')), l.ntKiddingBody(_date(l, p['date'])));
    case 'lease_soon':
      return NotificationText(l.ntLeaseSoonTitle(s('parcel')), l.ntLeaseBody(_date(l, p['date'])));
    case 'lease_ended':
      return NotificationText(l.ntLeaseEndedTitle(s('parcel')), l.ntLeaseBody(_date(l, p['date'])));
    case 'task_overdue':
      return NotificationText(l.ntTaskOverdueTitle(s('task')), l.ntTaskOverdueBody(s('assignee'), _date(l, p['date'])));
    case 'delivery_late':
      return NotificationText(l.ntDeliveryLateTitle(s('contact')), l.ntDeliveryLateBody(_date(l, p['date'])));
    case 'approval_pending':
      final memo = s('memo');
      final what = '${entryTypeLabel(l, s('entryType'))}${memo.isEmpty ? '' : ': $memo'}';
      return NotificationText(l.ntApprovalTitle, l.ntApprovalBody(what));
    case 'task_assigned':
      return NotificationText(l.ntTaskAssignedTitle(s('task')), l.ntTaskAssignedBody(_date(l, p['date']), taskPriorityLabel(l, s('priority'))));
    case 'task_done':
      return NotificationText(l.ntTaskDoneTitle(s('assignee')), s('task'));
    case 'contact_added':
      return s('kind') == 'supplier'
          ? NotificationText(l.ntContactAddedSupplierTitle(s('name')), l.ntContactAddedSupplierBody(s('name')))
          : NotificationText(l.ntContactAddedCustomerTitle(s('name')), l.ntContactAddedCustomerBody(s('name')));
    case 'payment_received':
      return NotificationText(l.ntPaymentReceivedTitle(s('name')), l.ntPaymentReceivedBody(formatCurrency(s('amount'))));
    case 'backup_restored':
      return NotificationText(l.ntBackupRestoredTitle, l.ntBackupRestoredBody(s('workspace'), _date(l, p['date'])));
    case 'backup_copy_failed':
      return NotificationText(l.ntBackupCopyFailedTitle, l.ntBackupCopyFailedBody(_int(p['failed']), _int(p['total'])));
  }
  return null;
}

/// Reads an older notification's English sentence back into template key +
/// parameters (null when it is none of the known system messages). Mirrors the
/// exact wording the backend used before templates existed.
(String, Map<String, dynamic>)? legacyTemplate(String title, String body) {
  RegExpMatch? t(String pattern) => RegExp(pattern).firstMatch(title);
  RegExpMatch? b(String pattern) => RegExp(pattern, dotAll: true).firstMatch(body);
  const day = r'(\d{4}-\d{2}-\d{2})';

  var m = t(r'^Kidding (overdue|expected soon): (.+)$');
  if (m != null) {
    final bm = b('^Expected kidding date $day\\.\$');
    if (bm == null) return null;
    return (m.group(1) == 'overdue' ? 'kidding_overdue' : 'kidding_soon', {'dam': m.group(2)!, 'date': bm.group(1)!});
  }
  m = t(r'^Lease (ended|ending soon): (.+)$');
  if (m != null) {
    final bm = b('^Lease end date $day\\.');
    if (bm == null) return null;
    return (m.group(1) == 'ended' ? 'lease_ended' : 'lease_soon', {'parcel': m.group(2)!, 'date': bm.group(1)!});
  }
  m = t(r'^Task overdue: (.+)$');
  if (m != null) {
    final bm = b('^Assigned to (.+), was due $day\\.\$');
    if (bm == null) return null;
    return ('task_overdue', {'task': m.group(1)!, 'assignee': bm.group(1)!, 'date': bm.group(2)!});
  }
  m = t(r'^Delivery late: (.+)$');
  if (m != null) {
    final bm = b('^Expected $day\\.\$');
    if (bm == null) return null;
    return ('delivery_late', {'contact': m.group(1)!, 'date': bm.group(1)!});
  }
  if (title == 'Transaction awaiting approval') {
    final bm = b(r'^(.+?)(?:: (.*))? needs an owner or admin to approve or reject it\.$');
    if (bm == null) return null;
    return ('approval_pending', {'entryType': bm.group(1)!.toUpperCase().replaceAll(' ', '_'), 'memo': bm.group(2) ?? ''});
  }
  m = t(r'^New task assigned: (.+)$');
  if (m != null) {
    final bm = b('^Due $day — (low|medium|high) priority\\.\$');
    if (bm == null) return null;
    return ('task_assigned', {'task': m.group(1)!, 'date': bm.group(1)!, 'priority': bm.group(2)!.toUpperCase()});
  }
  m = t(r'^Task done by (.+)$');
  if (m != null) return ('task_done', {'assignee': m.group(1)!, 'task': body});
  m = t(r'^New (customer|supplier) added: (.+)$');
  if (m != null) return ('contact_added', {'kind': m.group(1)!, 'name': m.group(2)!});
  m = t(r'^Payment received from (.+)$');
  if (m != null) {
    final bm = b(r'^(?:\$|Rs\. ?)([\d.]+) received\.$');
    if (bm == null) return null;
    return ('payment_received', {'name': m.group(1)!, 'amount': bm.group(1)!});
  }
  if (title == 'Backup restored') {
    final bm = b('^"(.+)" was created from the backup of $day\\.');
    if (bm == null) return null;
    return ('backup_restored', {'workspace': bm.group(1)!, 'date': bm.group(2)!});
  }
  // Health reminders last: "Task overdue: …" would otherwise also match.
  m = t(r'^(.+?) (due|overdue): (.+)$');
  if (m != null) {
    final bm = b('^(.*) — due $day\\.\$');
    if (bm == null) return null;
    return (
      m.group(2) == 'overdue' ? 'health_overdue' : 'health_due',
      {'type': m.group(1)!.toUpperCase().replaceAll(' ', '_'), 'animal': m.group(3)!, 'description': bm.group(1)!, 'date': bm.group(2)!},
    );
  }
  return null;
}
