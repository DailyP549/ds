import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/journal_entry.dart';
import '../state/farm_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_title.dart';

/// Offline field journal for recording dated farm observations and actions.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, required this.controller});

  final FarmController controller;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _tagFilter = 'All';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddDialog() async {
    final cropNames = <String>{
      'General',
      ...widget.controller.crops.map((crop) => crop.name),
    }.toList(growable: false);

    await showDialog<void>(
      context: context,
      builder: (_) => _AddJournalDialog(
        cropOptions: cropNames,
        onSave: (date, crop, tag, note) {
          widget.controller.addJournalEntry(
            date: date,
            crop: crop,
            tag: tag,
            note: note,
          );
        },
      ),
    );
  }

  Future<void> _deleteEntry(JournalEntry entry) async {
    final messenger = ScaffoldMessenger.of(context);
    final removed = await widget.controller.deleteJournalEntry(entry.id);
    if (removed == null) return;
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: const Text('Removed journal note'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              widget.controller.restoreJournalEntry(removed.$1, removed.$2);
            },
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final entries = widget.controller.journal;
    final needle = _query.trim().toLowerCase();
    final visible = entries.where((entry) {
      final matchesTag = _tagFilter == 'All' || entry.tag == _tagFilter;
      final matchesQuery = needle.isEmpty ||
          entry.note.toLowerCase().contains(needle) ||
          entry.crop.toLowerCase().contains(needle) ||
          entry.tag.toLowerCase().contains(needle);
      return matchesTag && matchesQuery;
    }).toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        Row(
          children: <Widget>[
            const Expanded(child: SectionTitle('Field journal')),
            FilledButton.icon(
              key: const Key('add-journal-button'),
              onPressed: _openAddDialog,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                minimumSize: const Size(0, 42),
              ),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add note'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Log daily observations, irrigation, fertilizer and pest checks.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12.5),
        ),
        if (entries.isNotEmpty) ...<Widget>[
          const SizedBox(height: 12),
          TextField(
            key: const Key('journal-search-field'),
            controller: _searchController,
            onChanged: (value) => setState(() => _query = value),
            decoration: InputDecoration(
              hintText: 'Search notes or crops...',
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
                for (final tag in <String>['All', ...JournalEntry.tags])
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(tag, style: const TextStyle(fontSize: 11.5)),
                      selected: _tagFilter == tag,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() => _tagFilter = tag),
                    ),
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 14),
        if (entries.isEmpty)
          const EmptyState(
            icon: Icons.menu_book_outlined,
            title: 'No journal notes yet',
            description: 'Add your first observation to build a season log.',
          )
        else if (visible.isEmpty)
          const EmptyState(
            icon: Icons.search_off_outlined,
            title: 'No matching notes',
            description: 'Try a different keyword or tag filter.',
          )
        else
          for (final entry in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                key: ValueKey<String>('journal-${entry.id}'),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              entry.tag,
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: colors.onPrimaryContainer,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${entry.crop} · ${entry.date}',
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                          IconButton(
                            key: ValueKey<String>('delete-journal-${entry.id}'),
                            tooltip: 'Delete note',
                            visualDensity: VisualDensity.compact,
                            onPressed: () => _deleteEntry(entry),
                            icon: Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: Text(
                          entry.note,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 13.5,
                            height: 1.45,
                          ),
                        ),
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

class _AddJournalDialog extends StatefulWidget {
  const _AddJournalDialog({
    required this.cropOptions,
    required this.onSave,
  });

  final List<String> cropOptions;
  final void Function(String date, String crop, String tag, String note) onSave;

  @override
  State<_AddJournalDialog> createState() => _AddJournalDialogState();
}

class _AddJournalDialogState extends State<_AddJournalDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _noteController = TextEditingController();
  late final TextEditingController _dateController;
  late String _crop;
  String _tag = JournalEntry.tags.first;

  @override
  void initState() {
    super.initState();
    _crop = widget.cropOptions.first;
    _dateController = TextEditingController(
      text: DateFormat('dd MMM yyyy').format(DateTime.now()),
    );
  }

  @override
  void dispose() {
    _noteController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    widget.onSave(
      _dateController.text.trim(),
      _crop,
      _tag,
      _noteController.text.trim(),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Add journal note'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(
              key: const Key('journal-date-field'),
              controller: _dateController,
              decoration: const InputDecoration(labelText: 'Date'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('journal-crop-field'),
              initialValue: _crop,
              decoration: const InputDecoration(labelText: 'Crop'),
              items: <DropdownMenuItem<String>>[
                for (final crop in widget.cropOptions)
                  DropdownMenuItem<String>(value: crop, child: Text(crop)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _crop = value);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('journal-tag-field'),
              initialValue: _tag,
              decoration: const InputDecoration(labelText: 'Category'),
              items: <DropdownMenuItem<String>>[
                for (final tag in JournalEntry.tags)
                  DropdownMenuItem<String>(value: tag, child: Text(tag)),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _tag = value);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('journal-note-field'),
              controller: _noteController,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Observation / action',
                hintText: 'e.g. Applied neem spray on lower leaves',
                alignLabelWithHint: true,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a short note';
                }
                return null;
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
          key: const Key('journal-save-button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
