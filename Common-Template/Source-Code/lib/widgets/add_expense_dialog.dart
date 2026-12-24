import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/finance_entry.dart';

/// Modal dialog for adding a farm income or expense record.
class AddExpenseDialog extends StatefulWidget {
  const AddExpenseDialog({
    super.key,
    required this.onSave,
    this.cropOptions = const <String>['General'],
  });

  final void Function(
    String title,
    int amount,
    EntryKind kind,
    String category,
    String cropName,
  ) onSave;
  final List<String> cropOptions;

  @override
  State<AddExpenseDialog> createState() => _AddExpenseDialogState();
}

class _AddExpenseDialogState extends State<AddExpenseDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  EntryKind _kind = EntryKind.expense;
  String _category = FinanceEntry.categories.first;
  late String _cropName;

  @override
  void initState() {
    super.initState();
    _cropName = widget.cropOptions.first;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;
    widget.onSave(
      _titleController.text.trim(),
      amount,
      _kind,
      _category,
      _cropName,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Add transaction'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextFormField(
              key: const Key('expense-title-field'),
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'e.g. Seeds',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a description';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('expense-amount-field'),
              controller: _amountController,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Amount (₹)',
                hintText: '0',
              ),
              validator: (value) {
                final amount = int.tryParse(value?.trim() ?? '');
                if (amount == null || amount <= 0) {
                  return 'Enter an amount above 0';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('expense-category-field'),
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: <DropdownMenuItem<String>>[
                for (final category in FinanceEntry.categories)
                  DropdownMenuItem<String>(
                    value: category,
                    child: Text(category),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _category = value);
                }
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('expense-crop-field'),
              initialValue: _cropName,
              decoration: const InputDecoration(labelText: 'Linked crop'),
              items: <DropdownMenuItem<String>>[
                for (final crop in widget.cropOptions)
                  DropdownMenuItem<String>(value: crop, child: Text(crop)),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _cropName = value);
                }
              },
            ),
            const SizedBox(height: 14),
            SegmentedButton<EntryKind>(
              key: const Key('expense-kind-selector'),
              showSelectedIcon: false,
              expandedInsets: EdgeInsets.zero,
              segments: const <ButtonSegment<EntryKind>>[
                ButtonSegment<EntryKind>(
                  value: EntryKind.expense,
                  label: Text('Expense'),
                ),
                ButtonSegment<EntryKind>(
                  value: EntryKind.income,
                  label: Text('Income'),
                ),
              ],
              selected: <EntryKind>{_kind},
              onSelectionChanged: (selection) {
                setState(() => _kind = selection.first);
              },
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
          key: const Key('expense-save-button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
