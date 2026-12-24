import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/empty_state.dart';
import '../widgets/section_title.dart';

/// Illustrative market prices with search, trends and revenue estimator.
class MarketScreen extends StatefulWidget {
  const MarketScreen({super.key});

  @override
  State<MarketScreen> createState() => _MarketScreenState();
}

class _MarketScreenState extends State<MarketScreen> {
  static const List<(String, int, int)> _prices = <(String, int, int)>[
    ('Paddy', 2300, 1),
    ('Tomato', 1800, -1),
    ('Groundnut', 6200, 1),
    ('Onion', 2100, 0),
    ('Turmeric', 13500, 1),
    ('Sugarcane', 340, 0),
    ('Banana', 2600, 1),
    ('Cotton', 7100, -1),
  ];

  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openEstimator(String crop, int ratePerQuintal) async {
    await showDialog<void>(
      context: context,
      builder: (_) => _MarketEstimateDialog(
        crop: crop,
        ratePerQuintal: ratePerQuintal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = context.palette;
    final needle = _query.trim().toLowerCase();
    final visible = _prices
        .where((item) => needle.isEmpty || item.$1.toLowerCase().contains(needle))
        .toList(growable: false);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        const SectionTitle('Market prices'),
        const SizedBox(height: 4),
        Text(
          'Illustrative prices · verify with your local mandi',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          key: const Key('market-search-field'),
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: 'Search crops...',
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
        const SizedBox(height: 14),
        if (visible.isEmpty)
          const EmptyState(
            icon: Icons.search_off_outlined,
            title: 'No matching crops',
            description: 'Try another crop name.',
          )
        else
          for (final (crop, rate, trend) in visible)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openEstimator(crop, rate),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            trend > 0
                                ? Icons.trending_up
                                : trend < 0
                                    ? Icons.trending_down
                                    : Icons.trending_flat,
                            size: 19,
                            color: trend > 0
                                ? palette.income
                                : trend < 0
                                    ? palette.expense
                                    : colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            crop,
                            style: TextStyle(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w600,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${formatRupees(rate)} / quintal',
                          style: TextStyle(
                            color: colors.primary,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        const SizedBox(height: 4),
        Text(
          'Demo rates only — not live mandi prices. Tap a crop to estimate harvest value.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

class _MarketEstimateDialog extends StatefulWidget {
  const _MarketEstimateDialog({
    required this.crop,
    required this.ratePerQuintal,
  });

  final String crop;
  final int ratePerQuintal;

  @override
  State<_MarketEstimateDialog> createState() => _MarketEstimateDialogState();
}

class _MarketEstimateDialogState extends State<_MarketEstimateDialog> {
  final TextEditingController _qtyController = TextEditingController(text: '5');

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final qty = double.tryParse(_qtyController.text.trim()) ?? 0;
    final safeQty = qty < 0 ? 0.0 : qty;
    final estimate = (safeQty * widget.ratePerQuintal).round();
    return AlertDialog(
      title: Text('${widget.crop} estimate'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Sample rate: ${formatRupees(widget.ratePerQuintal)} / quintal',
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12.5),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('market-qty-field'),
            controller: _qtyController,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Quantity (quintals)',
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Estimated payout',
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  formatRupees(estimate),
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}
