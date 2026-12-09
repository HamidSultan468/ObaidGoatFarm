import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/accounting/accounting_controller.dart';
import '../../../../core/crops/crops.dart';
import '../../../../core/farm/farm_controller.dart';
import '../../../../core/l10n/domain_labels.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/workspace/workspace_controller.dart';
import '../../../../core/workspace/workspace_models.dart';
import '../sidebar_nav.dart';

/// One row in the search drop-down. [route] is where tapping it goes.
class _SearchResult {
  const _SearchResult({required this.label, required this.group, required this.icon, this.route, this.workspace, this.noMatchQuery});
  final String label;
  final String group;
  final IconData icon;
  final String? route;
  final Workspace? workspace;

  /// Set only on the single "no matches" row; holds the typed text so
  /// selecting the row (Enter) keeps the query instead of replacing it.
  final String? noMatchQuery;
}

const _maxPerGroup = 5;

enum _Kind { goat, crop, contact, transaction }

class _Record {
  const _Record({required this.kind, required this.label, required this.haystack, required this.route, this.entryType, this.memo});
  final _Kind kind;
  final String label;
  final String haystack;
  final String route;
  final String? entryType;
  final String? memo;
}

/// Searches real data: sidebar destinations, the caller's workspaces, and —
/// from two letters on — goats (tag, name, breed), crops, customers/suppliers
/// and transactions (memo, document number) of the current workspace.
/// Nothing is fabricated; a source that fails to load is simply skipped.
class GlobalSearchField extends ConsumerStatefulWidget {
  const GlobalSearchField({super.key, required this.showAdminConsole, this.autofocus = false});

  final bool showAdminConsole;
  final bool autofocus;

  @override
  ConsumerState<GlobalSearchField> createState() => _GlobalSearchFieldState();
}

class _GlobalSearchFieldState extends ConsumerState<GlobalSearchField> {
  /// Data records, loaded once when the field appears so typing filters them
  /// synchronously (an async options builder made the field drop keystrokes).
  List<_Record> _records = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadWithRetry());
  }

  /// The shell can appear a moment before the workspace is selected or the
  /// network answers; try again a few times rather than staying empty.
  Future<void> _loadWithRetry() async {
    for (final delay in const [0, 2, 5, 10]) {
      await Future<void>.delayed(Duration(seconds: delay));
      if (!mounted) return;
      await _load();
      if (_records.isNotEmpty) return;
    }
  }

  Future<void> _load() async {
    final found = <_Record>[];
    Future<void> guarded(Future<void> Function() load) async {
      try {
        await load();
      } catch (_) {
        // One source failing (offline, no permission) must not blank the others.
      }
    }

    await Future.wait([
      guarded(() async {
        for (final a in await ref.read(allAnimalsProvider.future)) {
          found.add(_Record(kind: _Kind.goat, label: a.ref.label, haystack: '${a.tagNumber} ${a.name ?? ''} ${a.breed ?? ''}', route: '/goat-farm/animals/${a.id}'));
        }
      }),
      guarded(() async {
        for (final c in await ref.read(cropsProvider(null).future)) {
          found.add(_Record(kind: _Kind.crop, label: c.name, haystack: c.name, route: '/crops'));
        }
      }),
      guarded(() async {
        for (final c in await ref.read(contactsControllerProvider.future)) {
          found.add(_Record(kind: _Kind.contact, label: c.name, haystack: '${c.name} ${c.email ?? ''} ${c.phone ?? ''}', route: '/contacts/${c.id}'));
        }
      }),
      guarded(() async {
        for (final e in await ref.read(transactionsControllerProvider.future)) {
          found.add(_Record(kind: _Kind.transaction, label: e.memo ?? e.entryType, haystack: '${e.memo ?? ''} ${e.documentNumber ?? ''}', route: '/accounts', entryType: e.entryType, memo: e.memo));
        }
      }),
    ]);
    if (mounted) setState(() => _records = found);
  }

  @override
  Widget build(BuildContext context) {
    final showAdminConsole = widget.showAdminConsole;
    final autofocus = widget.autofocus;
    final l10n = AppLocalizations.of(context)!;
    final workspaceState = ref.watch(workspaceControllerProvider);
    final workspaces = workspaceState is WorkspaceSelected ? workspaceState.all : const <Workspace>[];
    final navItems = [...sidebarNavItems, ...hiddenFromMainMenu, if (showAdminConsole) adminConsoleNavItem];
    // Autocomplete's callbacks have no BuildContext, so labels are resolved here.
    final navResults = [for (final item in navItems) _SearchResult(label: item.label(context), group: l10n.searchGroupMenu, icon: item.icon, route: item.route)];

    List<_SearchResult> dataResults(String query) {
      final out = <_SearchResult>[];
      final perKind = <_Kind, int>{};
      for (final r in _records) {
        final label = r.kind == _Kind.transaction ? (r.memo == null ? entryTypeLabel(l10n, r.entryType!) : memoLabel(l10n, r.memo!)) : r.label;
        if (!r.haystack.toLowerCase().contains(query) && !label.toLowerCase().contains(query)) continue;
        if ((perKind[r.kind] = (perKind[r.kind] ?? 0) + 1) > _maxPerGroup) continue;
        out.add(_SearchResult(
          label: label,
          group: switch (r.kind) {
            _Kind.goat => l10n.navGoatFarm,
            _Kind.crop => l10n.navCrops,
            _Kind.contact => l10n.navContacts,
            _Kind.transaction => l10n.navAccounts,
          },
          icon: switch (r.kind) {
            _Kind.goat => Icons.pets_rounded,
            _Kind.crop => Icons.grass_rounded,
            _Kind.contact => Icons.people_alt_rounded,
            _Kind.transaction => Icons.receipt_long_rounded,
          },
          route: r.route,
        ));
      }
      return out;
    }

    return Autocomplete<_SearchResult>(
      displayStringForOption: (result) => result.noMatchQuery ?? result.label,
      optionsBuilder: (textEditingValue) {
        final query = textEditingValue.text.trim().toLowerCase();
        if (query.isEmpty) return const Iterable<_SearchResult>.empty();

        final results = <_SearchResult>[
          ...navResults.where((r) => r.label.toLowerCase().contains(query)),
          for (final ws in workspaces.where((ws) => ws.name.toLowerCase().contains(query)))
            _SearchResult(label: ws.name, group: l10n.searchWorkspaceSuffix, icon: Icons.business_rounded, workspace: ws),
        ];
        if (query.length >= 2) results.addAll(dataResults(query));
        if (results.isEmpty) {
          // Tell the user nothing matched instead of showing nothing at all.
          return [_SearchResult(label: l10n.searchNoResults(textEditingValue.text.trim()), group: l10n.searchNoResultsHint, icon: Icons.search_off_rounded, noMatchQuery: textEditingValue.text)];
        }
        return results;
      },
      onSelected: (result) {
        if (result.noMatchQuery != null) return;
        if (result.workspace != null) {
          ref.read(workspaceControllerProvider.notifier).select(result.workspace!);
        } else if (result.route != null) {
          context.go(result.route!);
          // When shown in the phone search dialog, close it after jumping.
          if (autofocus && Navigator.of(context).canPop()) Navigator.of(context).pop();
        }
      },
      fieldViewBuilder: (context, controller, focusNode, onSubmitted) {
        return TextField(
          controller: controller,
          focusNode: focusNode,
          autofocus: autofocus,
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            prefixIcon: const Icon(Icons.search_rounded),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide(color: Theme.of(context).dividerColor)),
            filled: true,
            fillColor: Theme.of(context).cardColor,
          ),
        );
      },
      optionsViewBuilder: (context, onSelected, options) {
        return Align(
          alignment: AlignmentDirectional.topStart,
          child: Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 360, minWidth: 300, maxWidth: 440),
              child: ListView(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                children: [
                  for (final result in options)
                    ListTile(
                      dense: true,
                      leading: Icon(result.icon),
                      title: Text(result.label, maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(result.group, style: Theme.of(context).textTheme.bodySmall),
                      enabled: result.noMatchQuery == null,
                      onTap: result.noMatchQuery == null ? () => onSelected(result) : null,
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
