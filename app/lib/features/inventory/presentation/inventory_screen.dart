import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/accounting/accounting_controller.dart';
import '../../../core/api/api_error.dart';
import '../../../core/inventory/inventory.dart';
import '../../../core/l10n/active_locale.dart';
import '../../../core/widgets/form_dialog.dart';
import '../../../core/l10n/l10n_context.dart';
import '../../../core/widgets/error_retry_view.dart';
import '../../../core/widgets/chawli_page.dart';

class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  String? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(inventoryListProvider);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChawliPageHeader(
            title: context.l10n.ivTitle,
            subtitle: context.l10n.ivSubtitle,
            actions: [
              FilledButton.icon(
                  onPressed: () => showDialog<bool>(context: context, builder: (_) => const _AddItemDialog()),
                  icon: const Icon(Icons.add_rounded),
                  label: Text(context.l10n.ivAddItem),
              ),
              OutlinedButton.icon(
                onPressed: () => context.go('/goat-farm/feed-log'),
                icon: const Icon(Icons.grass_rounded),
                label: Text(context.l10n.flTitle),
              ),
            ],
          ),
          const SizedBox(height: 16),
          itemsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (items) {
              final categories = items.map((i) => i.category).toSet().toList()..sort();
              if (categories.isEmpty) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(label: Text(context.l10n.ivAllCategories), selected: _categoryFilter == null, onSelected: (_) => setState(() => _categoryFilter = null)),
                    for (final category in categories)
                      ChoiceChip(label: Text(category), selected: _categoryFilter == category, onSelected: (_) => setState(() => _categoryFilter = category)),
                  ],
                ),
              );
            },
          ),
          Expanded(
            child: itemsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => ErrorRetryView(message: apiErrorMessage(error, context.l10n.ivLoadFailed), onRetry: () => ref.invalidate(inventoryListProvider), busy: itemsAsync.isLoading),
              data: (allItems) {
                final items = _categoryFilter == null ? allItems : allItems.where((i) => i.category == _categoryFilter).toList();
                if (items.isEmpty) return ChawliEmptyState(icon: Icons.inventory_2_rounded, message: context.l10n.ivEmpty);
                return ChawliListPanel(child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) => _ItemRow(item: items[index]),
                ));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({required this.item});
  final InventoryItem item;

  bool get _isLow => (double.tryParse(item.quantity) ?? 0) <= (double.tryParse(item.lowStockThreshold) ?? 0);

  Future<void> _restock(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final controller = TextEditingController(text: item.quantity);
    final newQuantity = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.ivUpdateTitle(item.name)),
        content: TextField(controller: controller, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l10n.ivQuantityUnit(item.unit))),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()), child: Text(l10n.commonSave)),
        ],
      ),
    );
    if (newQuantity == null || newQuantity.isEmpty || !context.mounted) return;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(inventoryRepositoryProvider).update(workspaceId, item.id, quantity: newQuantity);
      ref.invalidate(inventoryListProvider);
      ref.invalidate(lowStockProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.ivUpdateFailed))));
    }
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(inventoryRepositoryProvider).delete(workspaceId, item.id);
      ref.invalidate(inventoryListProvider);
      ref.invalidate(lowStockProvider);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(apiErrorMessage(error, l10n.ivDeleteFailed))));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListTile(
      leading: Icon(_isLow ? Icons.warning_amber_rounded : Icons.inventory_2_outlined, color: _isLow ? Theme.of(context).colorScheme.error : null),
      title: Text(item.name),
      subtitle: Text(context.l10n.ivRowSubtitle(item.category, item.quantity, item.unit, item.lowStockThreshold)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextButton(onPressed: () => _restock(context, ref), child: Text(context.l10n.commonUpdate)),
          IconButton(tooltip: context.l10n.commonDelete, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(context, ref)),
        ],
      ),
    );
  }
}

class _AddItemDialog extends ConsumerStatefulWidget {
  const _AddItemDialog();

  @override
  ConsumerState<_AddItemDialog> createState() => _AddItemDialogState();
}

class _AddItemDialogState extends ConsumerState<_AddItemDialog> {
  final _name = TextEditingController();
  final _category = TextEditingController();
  final _quantity = TextEditingController();
  final _unit = TextEditingController(text: currentL10n().adKg);
  final _threshold = TextEditingController(text: '0');

  @override
  void dispose() {
    _name.dispose();
    _category.dispose();
    _quantity.dispose();
    _unit.dispose();
    _threshold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workspaceId = requireWorkspaceIdFromWidget(ref);
    return FormDialog(
      title: context.l10n.ivAddTitle,
      submitLabel: context.l10n.commonAdd,
      validate: () {
        if (_name.text.trim().isEmpty) return context.l10n.ivNeedName;
        if (_category.text.trim().isEmpty) return context.l10n.ivNeedCategory;
        if (_quantity.text.trim().isEmpty) return context.l10n.ivNeedQuantity;
        if (_unit.text.trim().isEmpty) return context.l10n.ivNeedUnit;
        return null;
      },
      onSubmit: () async {
        await ref.read(inventoryRepositoryProvider).create(
          workspaceId,
          name: _name.text.trim(),
          category: _category.text.trim(),
          quantity: _quantity.text.trim(),
          unit: _unit.text.trim(),
          lowStockThreshold: _threshold.text.trim().isEmpty ? null : _threshold.text.trim(),
        );
        ref.invalidate(inventoryListProvider);
        ref.invalidate(lowStockProvider);
      },
      children: [
        TextField(controller: _name, decoration: InputDecoration(labelText: context.l10n.commonName)),
        TextField(controller: _category, decoration: InputDecoration(labelText: context.l10n.ivCategoryField)),
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 6,
            children: [
              for (final preset in [context.l10n.ivPresetFeed, context.l10n.ivPresetMedicine, context.l10n.ivPresetSupplies, context.l10n.ivPresetEquipment])
                ActionChip(label: Text(preset), onPressed: () => setState(() => _category.text = preset)),
            ],
          ),
        ),
        TextField(controller: _quantity, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: context.l10n.ivQuantityField)),
        TextField(controller: _unit, decoration: InputDecoration(labelText: context.l10n.ivUnitField, hintText: context.l10n.ivUnitHint)),
        TextField(controller: _threshold, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: context.l10n.ivThresholdField)),
      ],
    );
  }
}
