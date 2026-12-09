import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/notifications/notifications.dart';
import '../../../../core/widgets/chawli_3d.dart';
import '../../../../core/widgets/chawli_icons.dart';
import '../../../../core/theme/chawli_theme.dart';

/// How often the unread badge refreshes while the app is open.
const _pollInterval = Duration(seconds: 60);

Icon severityIcon(String severity, ColorScheme scheme) => switch (severity) {
  'CRITICAL' => Icon(Icons.error_rounded, color: scheme.error),
  'WARNING' => const Icon(Icons.warning_amber_rounded, color: ChawliColors.warn),
  _ => Icon(Icons.notifications_rounded, color: scheme.primary),
};

/// Opens a notification: marks it read and follows its in-app link.
Future<void> openNotification(BuildContext context, WidgetRef ref, AppNotification n) async {
  if (!n.isRead) {
    try {
      await ref.read(notificationsRepositoryProvider).markRead(n.id);
    } catch (_) {
      // Opening still works if marking read fails; the badge refreshes later.
    }
    refreshNotifications(ref);
  }
  if (n.link != null && context.mounted) context.go(n.link!);
}

/// Top-bar bell: the real unread count as a badge (refreshed every minute);
/// tapping it opens the Notifications screen.
class NotificationBell extends ConsumerStatefulWidget {
  const NotificationBell({super.key});

  @override
  ConsumerState<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends ConsumerState<NotificationBell> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_pollInterval, (_) => ref.invalidate(unreadCountProvider));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final count = ref.watch(unreadCountProvider).value ?? 0;
    return IconButton(
      tooltip: count == 0 ? context.l10n.navNotifications : context.l10n.bellUnread(count),
      onPressed: () => context.go('/notifications'),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        child: const Chawli3DIcon.custom(ChawliGlyphs.bell, size: 25),
      ),
    );
  }
}
