import 'package:material_ui/material_ui.dart';

import '../models/inventory_item.dart';
import '../state/farm_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_title.dart';

/// Offline farm supplies tracker with low-stock alerts, quick adjust and undo delete.
class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key, required this.controller});

  final FarmController controller;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _categoryFilter = 'All';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddDialog() async {
    await showDialog<void>(
      context: context,
      builder: (_) => _AddInventoryDialog(
        onSave: (name, category, quantity, unit, minStock) {
          widget.controller.addInventoryItem(
            name: name,
            category: category,
            quantity: quantity,
            unit: unit,
            minStock: minStock,
          );
        },
      ),
    );
  }

  Future<void> _deleteItem(InventoryItem item) async {
    final messenger = ScaffoldMessenger.of(context);
    final removed = await widget.controller.deleteInventoryItem(item.id);
    if (removed == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed ${item.name}'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              widget.controller.restoreInventoryItem(removed.$1, removed.$2);
            },
          ),
        ),
      );
  }

  String _formatQty(double qty) {
    return qty == qty.roundToDouble()
        ? qty.toInt().toString()
        : qty.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = context.palette;
    final items = widget.controller.inventory;
    final lowStock = widget.controller.lowStockCount;
    final needle = _query.trim().toLowerCase();
    final visible = items.where((item) {
      final matchesCategory =
          _categoryFilter == 'All' || item.category == _categoryFilter;
      final matchesQuery = needle.isEmpty ||
          item.name.toLowerCase().contains(needle) ||
          item.category.toLowerCase().contains(needle);
      return matchesCategory && matchesQuery;
    }).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(child: SectionTitle('Farm inventory')),
            FilledButton.icon(
              key: const Key('add-inventory-button'),
              onPressed: _openAddDialog,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                minimumSize: const Size(0, 42),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add item'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          lowStock > 0
              ? '${items.length} items · $lowStock running low'
              : '${items.length} items in stock',
          style: TextStyle(
            color: lowStock > 0 ? palette.expense : colors.onSurfaceVariant,
            fontSize: 12.5,
            fontWeight: lowStock > 0 ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
        if (items.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          TextField(
            key: const Key('inventory-search-field'),
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search seeds, fertilizer, tools...',
              prefixIcon: const Icon(Icons.search, size: 20),
              isDense: true,
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (final category in <String>[
                  'All',
                  ...InventoryItem.categories,
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label:
                          Text(category, style: const TextStyle(fontSize: 11.5)),
                      selected: _categoryFilter == category,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) =>
                          setState(() => _categoryFilter = category),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        if (items.isEmpty)
          const EmptyState(
            icon: Icons.inventory_2_outlined,
            title: 'No supplies tracked yet',
            description: 'Add seeds, fertilizer or fuel to monitor stock.',
          )
        else if (visible.isEmpty)
          const EmptyState(
            icon: Icons.search_off_outlined,
            title: 'No matching items',
            description: 'Try another search term or category filter.',
          )
        else
          for (final item in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                key: ValueKey<String>('inventory-${item.id}'),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              item.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 15,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          if (item.isLowStock)
                            Container(
                              margin: const EdgeInsets.only(right: 4),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: palette.expense.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'Low stock',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: palette.expense,
                                ),
                              ),
                            ),
                          IconButton(
                            key: ValueKey<String>('delete-inv-${item.id}'),
                            tooltip: 'Delete item',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _deleteItem(item),
                            icon: Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        '${item.category} · Alert at ≤ ${_formatQty(item.minStock)} ${item.unit}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: <Widget>[
                          Text(
                            '${_formatQty(item.quantity)} ${item.unit}',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: item.isLowStock
                                  ? palette.expense
                                  : colors.primary,
                            ),
                          ),
                          const Spacer(),
                          IconButton.outlined(
                            key: ValueKey<String>('dec-inv-${item.id}'),
                            tooltip: 'Decrease quantity',
                            visualDensity: VisualDensity.compact,
                            onPressed: item.quantity <= 0
                                ? null
                                : () => widget.controller
                                    .adjustInventoryQty(item.id, -1),
                            icon: const Icon(Icons.remove, size: 17),
                          ),
                          const SizedBox(width: 6),
                          IconButton.outlined(
                            key: ValueKey<String>('inc-inv-${item.id}'),
                            tooltip: 'Increase quantity',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => widget.controller
                                .adjustInventoryQty(item.id, 1),
                            icon: const Icon(Icons.add, size: 17),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
      ],
    );
  }
}

class _AddInventoryDialog extends StatefulWidget {
  const _AddInventoryDialog({required this.onSave});

  final void Function(
    String name,
    String category,
    double quantity,
    String unit,
    double minStock,
  ) onSave;

  @override
  State<_AddInventoryDialog> createState() => _AddInventoryDialogState();
}

class _AddInventoryDialogState extends State<_AddInventoryDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController();
  final TextEditingController _minController = TextEditingController(text: '2');
  String _category = InventoryItem.categories.first;
  String _unit = InventoryItem.units.first;

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _minController.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final qty = double.tryParse(_qtyController.text.trim()) ?? 0;
    final minStock = double.tryParse(_minController.text.trim()) ?? 2;
    widget.onSave(
      _nameController.text.trim(),
      _category,
      qty,
      _unit,
      minStock,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Add supply item'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              key: const Key('inv-name-field'),
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Item name',
                hintText: 'e.g. DAP fertilizer',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an item name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('inv-category-field'),
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: <DropdownMenuItem<String>>[
                for (final category in InventoryItem.categories)
                  DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    key: const Key('inv-qty-field'),
                    controller: _qtyController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    validator: (value) {
                      final parsed = double.tryParse(value?.trim() ?? '');
                      if (parsed == null || parsed < 0) {
                        return 'Enter ≥ 0';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    key: const Key('inv-unit-field'),
                    initialValue: _unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: <DropdownMenuItem<String>>[
                      for (final unit in InventoryItem.units)
                        DropdownMenuItem<String>(
                          value: unit,
                          child: Text(unit),
                        ),
                    ],
                    onChanged: (value) {
                      if (value != null) setState(() => _unit = value);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('inv-min-field'),
              controller: _minController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Low-stock alert at',
                helperText: 'Shows a badge when quantity is at or below this',
              ),
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('inv-save-button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
