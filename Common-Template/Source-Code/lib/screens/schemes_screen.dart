import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/section_title.dart';

class _SchemeInfo {
  const _SchemeInfo({
    required this.name,
    required this.category,
    required this.summary,
    required this.contact,
    this.isPhone = false,
  });

  final String name;
  final String category;
  final String summary;
  final String contact;
  final bool isPhone;
}

/// Offline quick-reference directory of farmer support schemes and helplines.
class SchemesScreen extends StatefulWidget {
  const SchemesScreen({super.key});

  @override
  State<SchemesScreen> createState() => _SchemesScreenState();
}

class _SchemesScreenState extends State<SchemesScreen> {
  static const List<String> _categories = <String>[
    'All',
    'Helpline',
    'Income',
    'Insurance',
    'Soil & Credit',
    'Market',
  ];

  static const List<_SchemeInfo> _items = <_SchemeInfo>[
    _SchemeInfo(
      name: 'Kisan Call Centre',
      category: 'Helpline',
      summary: 'Toll-free agricultural advisory helpline in regional languages.',
      contact: '1800-180-1551',
      isPhone: true,
    ),
    _SchemeInfo(
      name: 'PM-KISAN',
      category: 'Income',
      summary:
          'Direct income support scheme for eligible landholding farmer families.',
      contact: 'pmkisan.gov.in',
    ),
    _SchemeInfo(
      name: 'PMFBY Crop Insurance',
      category: 'Insurance',
      summary:
          'Insurance protection against non-preventable natural crop losses.',
      contact: 'pmfby.gov.in',
    ),
    _SchemeInfo(
      name: 'Soil Health Card',
      category: 'Soil & Credit',
      summary:
          'Provides soil nutrient reports and crop-wise fertilizer guidance.',
      contact: 'soilhealth.dac.gov.in',
    ),
    _SchemeInfo(
      name: 'Kisan Credit Card (KCC)',
      category: 'Soil & Credit',
      summary:
          'Short-term credit support for seeds, fertilizers and farm operations.',
      contact: 'Check your local bank branch',
    ),
    _SchemeInfo(
      name: 'e-NAM',
      category: 'Market',
      summary:
          'Electronic trading portal linking participating APMC mandis.',
      contact: 'enam.gov.in',
    ),
  ];

  String _category = 'All';

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('Copied "$text"')));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final visible = _items
        .where((item) => _category == 'All' || item.category == _category)
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        const SectionTitle('Schemes & helplines'),
        const SizedBox(height: 4),
        Text(
          'Offline quick reference for farmer support programs.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12.5),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              for (final category in _categories)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label:
                        Text(category, style: const TextStyle(fontSize: 11.5)),
                    selected: _category == category,
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => setState(() => _category = category),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        for (final item in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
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
                            item.category,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: colors.onPrimaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.summary,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Icon(
                          item.isPhone
                              ? Icons.call_outlined
                              : Icons.public_outlined,
                          size: 16,
                          color: colors.primary,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.contact,
                            style: TextStyle(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          key: ValueKey<String>('copy-scheme-${item.name}'),
                          onPressed: () => _copy(item.contact),
                          icon: const Icon(Icons.copy_outlined, size: 15),
                          label: const Text('Copy'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        Text(
          'General reference only — verify current eligibility, benefits and '
          'helpline details on official government portals or with your local '
          'agriculture officer.',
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
