import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/section_title.dart';

/// Collects a crop and symptom description and shows general next-step advice.
/// This is rule-free guidance, not an image-based AI diagnosis.
class DiseaseScreen extends StatefulWidget {
  const DiseaseScreen({super.key});

  @override
  State<DiseaseScreen> createState() => _DiseaseScreenState();
}

class _DiseaseScreenState extends State<DiseaseScreen> {
  static const List<String> _crops = <String>[
    'Rice',
    'Tomato',
    'Groundnut',
    'Cotton',
    'Other',
  ];

  static const List<String> _quickSymptoms = <String>[
    'Yellow leaves',
    'Brown spots',
    'Wilting',
    'White powder',
    'Leaf holes',
  ];

  final TextEditingController _symptomsController = TextEditingController();
  String _crop = 'Rice';
  bool _showGuidance = false;

  bool get _hasSymptoms => _symptomsController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _symptomsController.dispose();
    super.dispose();
  }

  void _onSymptomsChanged(String value) {
    setState(() {
      _showGuidance = false;
    });
  }

  void _appendSymptom(String symptom) {
    final current = _symptomsController.text.trim();
    if (current.toLowerCase().contains(symptom.toLowerCase())) return;
    _symptomsController.text =
        current.isEmpty ? symptom : '$current, ${symptom.toLowerCase()}';
    _symptomsController.selection = TextSelection.fromPosition(
      TextPosition(offset: _symptomsController.text.length),
    );
    setState(() => _showGuidance = false);
  }

  void _showGuidanceForSymptoms() {
    if (!_hasSymptoms) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _showGuidance = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        const SectionTitle('Crop health assistant'),
        const SizedBox(height: 4),
        Text(
          'Describe what you see on the plant. This starter version gives '
          'general guidance, not an AI diagnosis.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12.5,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Crop',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13.5,
            color: colors.onSurface,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: const Key('disease-crop-field'),
          initialValue: _crop,
          decoration: const InputDecoration(labelText: 'Select crop'),
          items: <DropdownMenuItem<String>>[
            for (final crop in _crops)
              DropdownMenuItem<String>(value: crop, child: Text(crop)),
          ],
          onChanged: (value) {
            if (value != null) {
              setState(() => _crop = value);
            }
          },
        ),
        const SizedBox(height: 14),
        Text(
          'Common symptoms',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12.5,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: <Widget>[
            for (final symptom in _quickSymptoms)
              ActionChip(
                label: Text(symptom, style: const TextStyle(fontSize: 11.5)),
                visualDensity: VisualDensity.compact,
                onPressed: () => _appendSymptom(symptom),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('symptoms-field'),
          controller: _symptomsController,
          minLines: 4,
          maxLines: 6,
          keyboardType: TextInputType.multiline,
          textCapitalization: TextCapitalization.sentences,
          onChanged: _onSymptomsChanged,
          decoration: InputDecoration(
            labelText: 'Describe symptoms',
            hintText: 'Example: yellow spots on older leaves...',
            alignLabelWithHint: true,
            suffixIcon: _hasSymptoms
                ? IconButton(
                    tooltip: 'Clear symptoms',
                    icon: const Icon(Icons.close, size: 18),
                    onPressed: () {
                      _symptomsController.clear();
                      setState(() => _showGuidance = false);
                    },
                  )
                : null,
          ),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          key: const Key('guidance-button'),
          onPressed: _hasSymptoms ? _showGuidanceForSymptoms : null,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
          ),
          icon: const Icon(Icons.search, size: 20),
          label: const Text('Get basic guidance'),
        ),
        if (_showGuidance) ...<Widget>[
          const SizedBox(height: 16),
          Card(
            key: const Key('guidance-card'),
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Icon(
                        Icons.fact_check_outlined,
                        color: colors.primary,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Suggested next steps',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_crop · General guidance',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 11.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '• Check affected and healthy plants for comparison.\n'
                    '• Look for pests on both sides of leaves.\n'
                    '• Avoid applying chemicals until the cause is confirmed.\n'
                    '• Ask a local agricultural extension officer for a diagnosis.',
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 13,
                      height: 1.55,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          'For serious or spreading symptoms, consult a qualified agronomist. '
          'Do not rely on this screen for pesticide decisions.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 11.5,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
