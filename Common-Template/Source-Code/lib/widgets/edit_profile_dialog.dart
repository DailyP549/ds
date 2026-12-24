import 'package:material_ui/material_ui.dart';

/// Modal dialog for editing the local farmer profile.
class EditProfileDialog extends StatefulWidget {
  const EditProfileDialog({
    super.key,
    required this.initialName,
    required this.initialLocation,
    required this.initialLanguage,
    required this.onSave,
  });

  final String initialName;
  final String initialLocation;
  final String initialLanguage;
  final void Function(String name, String location, String language) onSave;

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  static const List<String> _languages = <String>[
    'English',
    'Tamil',
    'Hindi',
    'Telugu',
    'Kannada',
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late String _language;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _locationController = TextEditingController(text: widget.initialLocation);
    _language = _languages.contains(widget.initialLanguage)
        ? widget.initialLanguage
        : _languages.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _submit() {
    widget.onSave(
      _nameController.text.trim(),
      _locationController.text.trim(),
      _language,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Edit profile'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          TextField(
            key: const Key('profile-name-field'),
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('profile-location-field'),
            controller: _locationController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(labelText: 'Location'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            key: const Key('profile-language-field'),
            initialValue: _language,
            decoration: const InputDecoration(labelText: 'Language'),
            items: <DropdownMenuItem<String>>[
              for (final language in _languages)
                DropdownMenuItem<String>(
                  value: language,
                  child: Text(language),
                ),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _language = value);
              }
            },
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: const Key('profile-save-button'),
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
