import 'package:material_ui/material_ui.dart';

import '../state/farm_controller.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/section_title.dart';

/// Offline farm utilities: Indian land area converter and harvest profit estimator.
class CalculatorsScreen extends StatefulWidget {
  const CalculatorsScreen({super.key, required this.controller});

  final FarmController controller;

  @override
  State<CalculatorsScreen> createState() => _CalculatorsScreenState();
}

class _CalculatorsScreenState extends State<CalculatorsScreen> {
  // Exact conversion factors to square metres.
  static const Map<String, double> _sqMetersPerUnit = <String, double>{
    'Acres': 4046.8564224,
    'Hectares': 10000.0,
    'Cents': 40.468564224,
    'Guntha': 101.17141056,
    'Sq ft': 0.09290304,
    'Sq m': 1.0,
  };

  static const Map<String, double> _seedKgPerAcre = <String, double>{
    'Paddy': 25.0,
    'Wheat': 40.0,
    'Groundnut': 45.0,
    'Maize': 8.0,
    'Cotton': 1.5,
    'Tomato': 0.15,
  };

  final TextEditingController _areaController = TextEditingController(text: '1');
  final TextEditingController _quantityController =
      TextEditingController(text: '10');
  final TextEditingController _priceController =
      TextEditingController(text: '2300');
  final TextEditingController _seedAcresController =
      TextEditingController(text: '1');
  late final TextEditingController _costController;

  String _fromUnit = 'Acres';
  String _seedCrop = 'Paddy';

  @override
  void initState() {
    super.initState();
    _costController = TextEditingController(
      text: widget.controller.totalExpenses.toString(),
    );
  }

  @override
  void dispose() {
    _areaController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _costController.dispose();
    _seedAcresController.dispose();
    super.dispose();
  }

  String _formatArea(double value) {
    if (value == 0) return '0';
    if (value >= 100) return value.toStringAsFixed(1);
    if (value >= 1) return value.toStringAsFixed(2);
    return value.toStringAsFixed(4);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = context.palette;

    final rawArea = double.tryParse(_areaController.text.trim()) ?? 0;
    final sqMeters = (rawArea < 0 ? 0 : rawArea) * _sqMetersPerUnit[_fromUnit]!;

    final quantity = double.tryParse(_quantityController.text.trim()) ?? 0;
    final price = double.tryParse(_priceController.text.trim()) ?? 0;
    final cost = double.tryParse(_costController.text.trim()) ?? 0;
    final revenue = ((quantity < 0 ? 0 : quantity) * (price < 0 ? 0 : price))
        .round();
    final netProfit = revenue - (cost < 0 ? 0 : cost).round();

    final seedAcres = double.tryParse(_seedAcresController.text.trim()) ?? 0;
    final seedKg = (seedAcres < 0 ? 0 : seedAcres) * _seedKgPerAcre[_seedCrop]!;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        const SectionTitle('Farm calculators'),
        const SizedBox(height: 4),
        Text(
          'Offline land unit converter and harvest profit estimator.',
          style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12.5),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.square_foot, color: colors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Land area converter',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 2,
                      child: TextField(
                        key: const Key('area-value-field'),
                        controller: _areaController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Area',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        key: const Key('area-unit-field'),
                        initialValue: _fromUnit,
                        decoration: const InputDecoration(
                          labelText: 'Unit',
                          isDense: true,
                        ),
                        items: <DropdownMenuItem<String>>[
                          for (final unit in _sqMetersPerUnit.keys)
                            DropdownMenuItem<String>(
                              value: unit,
                              child: Text(unit),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _fromUnit = value);
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 8),
                for (final entry in _sqMetersPerUnit.entries)
                  if (entry.key != _fromUnit)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              entry.key,
                              style: TextStyle(
                                color: colors.onSurfaceVariant,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          Text(
                            _formatArea(sqMeters / entry.value),
                            style: TextStyle(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      Icons.calculate_outlined,
                      color: colors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Harvest profit estimator',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        key: const Key('calc-quantity-field'),
                        controller: _quantityController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Yield (quintals)',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        key: const Key('calc-price-field'),
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Rate (₹ / q)',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key('calc-cost-field'),
                  controller: _costController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    labelText: 'Total cost (₹)',
                    helperText: 'Pre-filled with your logged farm expenses',
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: <Widget>[
                      _ResultRow(
                        label: 'Estimated revenue',
                        value: formatRupees(revenue),
                        valueColor: colors.onPrimaryContainer,
                      ),
                      const SizedBox(height: 6),
                      _ResultRow(
                        label: 'Estimated net profit',
                        value: formatRupees(netProfit),
                        valueColor:
                            netProfit >= 0 ? palette.income : palette.expense,
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.grass_outlined, color: colors.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Seed rate estimator',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15.5,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        key: const Key('seed-crop-field'),
                        initialValue: _seedCrop,
                        decoration: const InputDecoration(
                          labelText: 'Crop',
                          isDense: true,
                        ),
                        items: <DropdownMenuItem<String>>[
                          for (final crop in _seedKgPerAcre.keys)
                            DropdownMenuItem<String>(
                              value: crop,
                              child: Text(crop),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _seedCrop = value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        key: const Key('seed-acres-field'),
                        controller: _seedAcresController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Acres',
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _ResultRow(
                    label: 'Estimated seed needed',
                    value: '${_formatArea(seedKg)} kg',
                    valueColor: colors.primary,
                    bold: true,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Approximate guideline — confirm exact rate with your seed supplier or agriculture officer.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ResultRow extends StatelessWidget {
  const _ResultRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.bold = false,
  });

  final String label;
  final String value;
  final Color valueColor;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: context.colors.onPrimaryContainer,
              fontSize: bold ? 13.5 : 12.5,
              fontWeight: bold ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: bold ? 17 : 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
