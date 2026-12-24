import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/finance_entry.dart';
import '../state/farm_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/add_expense_dialog.dart';
import '../widgets/empty_state.dart';
import '../widgets/finance_summary_card.dart';
import '../widgets/section_title.dart';

enum _FinanceFilter { all, income, expense }

/// Farm finance overview with totals, ratio bar, search, filters and undo delete.
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.controller});

  final FarmController controller;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  final TextEditingController _searchController = TextEditingController();
  _FinanceFilter _filter = _FinanceFilter.all;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddTransactionDialog(BuildContext context) async {
    final cropOptions = <String>{
      'General',
      ...widget.controller.crops.map((crop) => crop.name),
    }.toList(growable: false);
    await showDialog<void>(
      context: context,
      builder: (_) => AddExpenseDialog(
        cropOptions: cropOptions,
        onSave: (title, amount, kind, category, cropName) {
          widget.controller.addFinanceEntry(
            title: title,
            amount: amount,
            kind: kind,
            category: category,
            cropName: cropName,
          );
        },
      ),
    );
  }

  Future<void> _copyCsv(BuildContext context) async {
    final csv = widget.controller.exportFinancesCsv();
    await Clipboard.setData(ClipboardData(text: csv));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Transactions CSV copied to clipboard')),
      );
  }

  Future<void> _deleteEntry(BuildContext context, FinanceEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);
    final removed = await widget.controller.deleteFinanceEntry(entry.id);
    if (removed == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${entry.title}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              widget.controller.restoreFinanceEntry(removed.$1, removed.$2);
            },
          ),
        ),
      );
  }

  List<FinanceEntry> _filterEntries(List<FinanceEntry> entries) {
    final needle = _query.trim().toLowerCase();
    return entries.where((entry) {
      final matchesKind = switch (_filter) {
        _FinanceFilter.all => true,
        _FinanceFilter.income => entry.isIncome,
        _FinanceFilter.expense => !entry.isIncome,
      };
      final matchesQuery = needle.isEmpty ||
          entry.title.toLowerCase().contains(needle) ||
          entry.category.toLowerCase().contains(needle);
      return matchesKind && matchesQuery;
    }).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = context.palette;
    final entries = widget.controller.finances;
    final visible = _filterEntries(entries);
    final income = widget.controller.totalIncome;
    final expenses = widget.controller.totalExpenses;
    final net = widget.controller.netBalance;
    final totalFlow = income + expenses;
    final incomeShare = totalFlow == 0 ? 0.5 : income / totalFlow;
    final breakdown = widget.controller.expenseBreakdownByCategory;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(child: SectionTitle('Farm finances')),
            FilledButton.icon(
              key: const Key('add-transaction-button'),
              onPressed: () => _openAddTransactionDialog(context),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                minimumSize: const Size(0, 42),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Track income and spending for your farm.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: <Widget>[
            Expanded(
              child: FinanceSummaryCard(
                title: 'Income',
                amount: formatRupees(income),
                amountColor: palette.income,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FinanceSummaryCard(
                title: 'Expenses',
                amount: formatRupees(expenses),
                amountColor: palette.expense,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.account_balance_outlined,
                      color: colors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Net balance',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      formatRupees(net),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: net >= 0 ? colors.primary : palette.expense,
                      ),
                    ),
                  ],
                ),
                if (totalFlow > 0) ...<Widget>[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      height: 7,
                      child: Row(
                        children: <Widget>[
                          if (incomeShare > 0)
                            Expanded(
                              flex: (incomeShare * 1000).round().clamp(1, 1000),
                              child: ColoredBox(color: palette.income),
                            ),
                          if (incomeShare < 1)
                            Expanded(
                              flex: ((1 - incomeShare) * 1000)
                                  .round()
                                  .clamp(1, 1000),
                              child: ColoredBox(color: palette.expense),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (breakdown.isNotEmpty && expenses > 0) ...<Widget>[
          const SizedBox(height: 14),
          Card(
            key: const Key('category-breakdown-card'),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Spending by category',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final (category, amount) in breakdown.take(4))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  category,
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              Text(
                                '${formatRupees(amount)} (${((amount / expenses) * 100).round()}%)',
                                style: TextStyle(
                                  color: colors.onSurface,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(999),
                            child: LinearProgressIndicator(
                              value: amount / expenses,
                              minHeight: 6,
                              backgroundColor: colors.primaryContainer,
                              color: palette.expense,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            const Expanded(child: SectionTitle('Transactions')),
            if (entries.isNotEmpty)
              TextButton.icon(
                key: const Key('export-csv-button'),
                onPressed: () => _copyCsv(context),
                icon: const Icon(Icons.download_outlined, size: 16),
                label: const Text('CSV'),
              ),
            const SizedBox(width: 4),
            Text(
              '${entries.length} total',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
        if (entries.isNotEmpty) ...<Widget>[
          const SizedBox(height: 10),
          TextField(
            key: const Key('expense-search-field'),
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search transactions or categories...',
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
          Row(
            children: <Widget>[
              for (final (value, label) in const <(_FinanceFilter, String)>[
                (_FinanceFilter.all, 'All'),
                (_FinanceFilter.income, 'Income'),
                (_FinanceFilter.expense, 'Expense'),
              ])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(label, style: const TextStyle(fontSize: 11.5)),
                    selected: _filter == value,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => setState(() => _filter = value),
                  ),
                ),
            ],
          ),
        ],
        const SizedBox(height: 10),
        if (entries.isEmpty)
          const EmptyState(
            icon: Icons.receipt_long_outlined,
            title: 'No transactions yet',
            description: 'Add income or an expense to see it listed here.',
          )
        else if (visible.isEmpty)
          const EmptyState(
            icon: Icons.search_off_outlined,
            title: 'No matching transactions',
            description: 'Try a different search term or filter.',
          )
        else
          for (final entry in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: _TransactionCard(
                key: ValueKey<String>('entry-${entry.id}'),
                entry: entry,
                onDelete: () => _deleteEntry(context, entry),
              ),
            ),
      ],
    );
  }
}

class _TransactionCard extends StatelessWidget {
  const _TransactionCard({
    super.key,
    required this.entry,
    required this.onDelete,
  });

  final FinanceEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = context.palette;
    final accent = entry.isIncome ? palette.income : palette.expense;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(
                entry.isIncome
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color: accent,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.cropName == 'General'
                        ? '${entry.kind.label} · ${entry.category}'
                        : '${entry.kind.label} · ${entry.category} · ${entry.cropName}',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              formatSignedRupees(entry.amount, positive: entry.isIncome),
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
                fontSize: 14.5,
              ),
            ),
            IconButton(
              key: ValueKey<String>('delete-entry-${entry.id}'),
              tooltip: 'Delete transaction',
              visualDensity: VisualDensity.compact,
              onPressed: onDelete,
              icon: Icon(
                Icons.delete_outline,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
