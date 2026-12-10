import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/menu/menu_prefs.dart';
import '../../../shell/presentation/sidebar_nav.dart';
import '../../../../core/widgets/chawli_page.dart';

/// Settings -> Menu: drag to reorder the side menu, switch pages off and on.
class MenuSection extends ConsumerWidget {
  const MenuSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final prefs = ref.watch(menuPrefsProvider);
    final controller = ref.read(menuPrefsProvider.notifier);
    final items = prefs.arrange(sidebarNavItems, (item) => item.route);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.menu_open_rounded, size: 20, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Expanded(child: Text(l10n.seMenu, style: chawliSectionTitleStyle(theme))),
              ],
            ),
            const SizedBox(height: 4),
            Text(l10n.seMenuHelp, style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            ReorderableListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              buildDefaultDragHandles: false,
              onReorderItem: (oldIndex, newIndex) {
                final routes = [for (final item in items) item.route];
                routes.insert(newIndex, routes.removeAt(oldIndex));
                controller.setOrder(routes);
              },
              children: [
                for (var i = 0; i < items.length; i++)
                  ListTile(
                    key: ValueKey(items[i].route),
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(items[i].icon, color: prefs.isHidden(items[i].route) ? theme.disabledColor : theme.colorScheme.primary),
                    title: Text(items[i].label(context), style: prefs.isHidden(items[i].route) ? TextStyle(color: theme.disabledColor) : null),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Switch(
                          value: !prefs.isHidden(items[i].route),
                          onChanged: alwaysVisibleRoutes.contains(items[i].route) ? null : (visible) => controller.setHidden(items[i].route, !visible),
                        ),
                        ReorderableDragStartListener(index: i, child: const Padding(padding: EdgeInsets.all(8), child: Icon(Icons.drag_indicator_rounded))),
                      ],
                    ),
                  ),
              ],
            ),
            TextButton.icon(onPressed: controller.reset, icon: const Icon(Icons.restart_alt_rounded), label: Text(l10n.seMenuReset)),
          ],
        ),
      ),
    );
  }
}
