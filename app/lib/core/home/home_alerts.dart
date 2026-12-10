import '../farm/farm_format.dart';
import '../inventory/inventory.dart';
import '../l10n/generated/app_localizations.dart';
import '../notifications/notification_texts.dart';
import '../notifications/notifications.dart';

/// One tile of Home's Notifications card. Either a real unread notification
/// ([notification]) or a real low-stock inventory item ([lowStock]).
class HomeAlert {
  const HomeAlert({required this.title, required this.body, this.notification, this.lowStock});

  final String title;
  final String body;
  final AppNotification? notification;
  final InventoryItem? lowStock;

  /// The screen a tap opens when the alert has no link of its own.
  String get fallbackRoute => lowStock != null ? '/inventory' : '/notifications';
}

/// The tiles for Home's Notifications card, newest unread notifications
/// first, then inventory items at or below their low-stock level; at most
/// [max]. Both inputs are real server data: nothing is invented, so with
/// nothing unread and nothing low the list is empty (Home then says
/// "No new notifications").
List<HomeAlert> buildHomeAlerts(AppLocalizations l10n, List<AppNotification> unread, List<InventoryItem> lowStock, {int max = 4}) {
  final alerts = <HomeAlert>[];
  final sorted = [...unread]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  for (final notification in sorted) {
    if (alerts.length >= max) break;
    final text = notificationText(l10n, notification);
    alerts.add(HomeAlert(title: text.title, body: text.body, notification: notification));
  }
  for (final item in lowStock) {
    if (alerts.length >= max) break;
    alerts.add(
      HomeAlert(
        title: l10n.lowStockItemLow(item.name),
        body: l10n.lowStockSubtitle(trimDecimal(item.quantity), item.unit, trimDecimal(item.lowStockThreshold)),
        lowStock: item,
      ),
    );
  }
  return alerts;
}
