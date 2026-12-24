import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../models/crop.dart';

/// Modal dialog for creating or editing a crop.
class AddCropDialog extends StatefulWidget {
  const AddCropDialog({
    super.key,
    required this.onSave,
    this.initialCrop,
  });

  final void Function(String name, String area, String planted, String stage)
      onSave;
  final Crop? initialCrop;

  @override
  State<AddCropDialog> createState() => _AddCropDialogState();
}

class _AddCropDialogState extends State<AddCropDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _areaController;
  late final TextEditingController _dateController;
  late String _stage;

  bool get _isEditing => widget.initialCrop != null;

  @override
  void initState() {
    super.initState();
    final crop = widget.initialCrop;
    _nameController = TextEditingController(text: crop?.name ?? '');
    _areaController = TextEditingController(text: crop?.area ?? '');
    _dateController = TextEditingController(
      text: (crop == null || crop.planted == 'Not specified')
          ? ''
          : crop.planted,
    );
    _stage = (crop != null && Crop.stages.contains(crop.stage))
        ? crop.stage
        : Crop.stages.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _areaController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 2),
    );
    if (picked != null && mounted) {
      _dateController.text = DateFormat('dd MMM yyyy').format(picked);
    }
  }

  void _submit() {
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    widget.onSave(
      _nameController.text.trim(),
      _areaController.text.trim(),
      _dateController.text.trim(),
      _stage,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: Text(_isEditing ? 'Edit crop' : 'Add crop'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextFormField(
              key: const Key('crop-name-field'),
              controller: _nameController,
              autofocus: !_isEditing,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Crop name',
                hintText: 'e.g. Rice',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter a crop name';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('crop-area-field'),
              controller: _areaController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Area (e.g. 1 acre)',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter the planted area';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              key: const Key('crop-date-field'),
              controller: _dateController,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Planting date',
                hintText: 'DD MMM YYYY',
                helperText: 'Optional — defaults to Not specified',
                suffixIcon: IconButton(
                  tooltip: 'Pick planting date',
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                ),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('crop-stage-field'),
              initialValue: _stage,
              decoration: const InputDecoration(labelText: 'Growth stage'),
              items: <DropdownMenuItem<String>>[
                for (final stage in Crop.stages)
                  DropdownMenuItem<String>(value: stage, child: Text(stage)),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _stage = value);
                }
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
          key: const Key('crop-save-button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
