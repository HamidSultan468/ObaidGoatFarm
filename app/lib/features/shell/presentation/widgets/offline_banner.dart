import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/auth/auth_controller.dart' show apiClientProvider;
import '../../../../core/farm/farm_controller.dart';
import '../../../../core/inventory/inventory.dart';
import '../../../../core/l10n/l10n_context.dart';
import '../../../../core/land/land.dart';
import '../../../../core/offline/connectivity_controller.dart';
import '../../../../core/theme/chawli_theme.dart';

/// Reads the main lists again (D080). Used when the connection returns and
/// while the app is showing saved copies, so the live data replaces them by itself.
void refreshCachedLists(WidgetRef ref) {
  ref.invalidate(herdProvider);
  ref.invalidate(allAnimalsProvider);
  ref.invalidate(farmOverviewProvider);
  ref.invalidate(inventoryListProvider);
  ref.invalidate(lowStockProvider);
  ref.invalidate(landParcelsProvider);
  ref.invalidate(allLandParcelsProvider);
  ref.invalidate(accountsControllerProvider);
  ref.invalidate(transactionsControllerProvider);
  ref.invalidate(contactsControllerProvider);
}

/// A slim strip, "Offline - showing last saved data", shown while there is no
/// connection or while the lists on screen are saved copies. It also brings the
/// live data back by itself: when the connection returns, and every 15 seconds
/// while saved copies are shown (a server that was down comes back too).
class OfflineBanner extends ConsumerStatefulWidget {
  const OfflineBanner({super.key, this.coverStatusBar = false});

  /// On a page that draws under the status bar (Home): the strip takes the status bar's place.
  final bool coverStatusBar;

  @override
  ConsumerState<OfflineBanner> createState() => _OfflineBannerState();
}

class _OfflineBannerState extends ConsumerState<OfflineBanner> {
  Timer? _retry;

  @override
  void initState() {
    super.initState();
    _retry = Timer.periodic(const Duration(seconds: 15), (_) {
      if (mounted && ref.read(apiClientProvider).offlineCache.servingCached.value) refreshCachedLists(ref);
    });
  }

  @override
  void dispose() {
    _retry?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cache = ref.watch(apiClientProvider).offlineCache;
    // The connection came back: read everything again right away.
    ref.listen(connectivityProvider, (previous, next) {
      if (previous?.value == false && next.value == true) refreshCachedLists(ref);
    });
    final offline = ref.watch(connectivityProvider).value == false;
    return ValueListenableBuilder<bool>(
      valueListenable: cache.servingCached,
      builder: (context, saved, _) {
        if (!offline && !saved) return const SizedBox(width: double.infinity);
        return Semantics(
          liveRegion: true,
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(12, 6 + (widget.coverStatusBar ? MediaQuery.paddingOf(context).top : 0), 12, 6),
            color: ChawliColors.warn.withValues(alpha: 0.22),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.cloud_off_rounded, size: 16, color: ChawliColors.warn),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    context.l10n.orBanner,
                    maxLines: 2,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: ChawliColors.cream, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Home draws under the status bar itself. While the strip is shown it takes
/// the status bar's place and the page below skips that space, so nothing is
/// pushed down twice; while it is hidden the page is exactly as before. The
/// tree has the same shape either way, so the page keeps its state.
class OfflineBannerFrame extends ConsumerWidget {
  const OfflineBannerFrame({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cache = ref.watch(apiClientProvider).offlineCache;
    final offline = ref.watch(connectivityProvider).value == false;
    return ValueListenableBuilder<bool>(
      valueListenable: cache.servingCached,
      builder: (context, saved, _) => Column(
        children: [
          const OfflineBanner(coverStatusBar: true),
          Expanded(child: MediaQuery.removePadding(context: context, removeTop: offline || saved, child: child)),
        ],
      ),
    );
  }
}
