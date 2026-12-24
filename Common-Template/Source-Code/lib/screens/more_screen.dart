import 'package:material_ui/material_ui.dart';

import '../navigation/app_destination.dart';
import '../theme/app_theme.dart';
import '../widgets/feature_card.dart';
import '../widgets/section_title.dart';

/// Hub for the secondary tools that do not have their own bottom-nav tab.
class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key, required this.onNavigate});

  final ValueChanged<AppDestination> onNavigate;

  static const List<(AppDestination, String, IconData, String)> _tools =
      <(AppDestination, String, IconData, String)>[
    (
      AppDestination.weather,
      'Weather',
      Icons.wb_sunny_outlined,
      'Weather information',
    ),
    (
      AppDestination.disease,
      'Disease',
      Icons.biotech_outlined,
      'Crop health guidance',
    ),
    (
      AppDestination.expenses,
      'Expenses',
      Icons.account_balance_wallet_outlined,
      'Income and spending',
    ),
    (
      AppDestination.calculators,
      'Calculators',
      Icons.calculate_outlined,
      'Area converter and profit estimator',
    ),
    (
      AppDestination.journal,
      'Field journal',
      Icons.menu_book_outlined,
      'Daily crop observations and notes',
    ),
    (
      AppDestination.calendar,
      'Crop calendar',
      Icons.calendar_month_outlined,
      'Seasonal sowing and harvest guide',
    ),
    (
      AppDestination.inventory,
      'Inventory',
      Icons.inventory_2_outlined,
      'Seeds, fertilizer and low-stock alerts',
    ),
    (
      AppDestination.schemes,
      'Schemes & helplines',
      Icons.support_agent_outlined,
      'Farmer programs and toll-free numbers',
    ),
    (
      AppDestination.farmMap,
      'Farm map',
      Icons.map_outlined,
      'Live OpenStreetMap, plot pins and area tool',
    ),
    (
      AppDestination.settings,
      'Settings',
      Icons.settings_outlined,
      'Profile and preferences',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        const SectionTitle('More tools'),
        const SizedBox(height: 4),
        Text(
          'Weather, crop health, finances and preferences.',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12.5,
          ),
        ),
        const SizedBox(height: 14),
        for (final (destination, name, icon, description) in _tools)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FeatureCard(
              title: name,
              description: description,
              icon: icon,
              onTap: () => onNavigate(destination),
            ),
          ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            'AgriSmart · Works offline',
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 11.5,
            ),
          ),
        ),
      ],
    );
  }
}
