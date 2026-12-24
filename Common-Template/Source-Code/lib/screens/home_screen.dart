import 'package:material_ui/material_ui.dart';

import '../models/farm_data.dart';
import '../navigation/app_destination.dart';
import '../state/farm_controller.dart';
import '../theme/app_theme.dart';
import '../utils/app_strings.dart';
import '../utils/formatters.dart';
import '../widgets/action_tile.dart';
import '../widgets/info_card.dart';
import '../widgets/mini_stat.dart';
import '../widgets/section_title.dart';

/// Dashboard with a greeting, live counts, balance snapshot, quick actions and tips.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    required this.onNavigate,
  });

  final FarmController controller;
  final ValueChanged<AppDestination> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _tips = <String>[
    'Check the underside of leaves regularly. Early detection can help prevent pests and diseases from spreading.',
    'Irrigate early in the morning to reduce evaporation and lower the risk of fungal leaf infections.',
    'Add organic mulch around tomato and vegetable beds to retain soil moisture and suppress weeds.',
    'Rotate legumes like groundnut with cereals to naturally replenish nitrogen in your soil.',
    'Test soil moisture a few inches deep before watering to avoid over-irrigation and root stress.',
    'Keep a quick log of seed and fertilizer costs after each purchase to know your real harvest profit.',
  ];

  int _tipIndex = 0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final palette = context.palette;
    final controller = widget.controller;
    final strings = AppStrings.of(controller.language);
    final net = controller.netBalance;
    final lowStock = controller.lowStockCount;
    final nextTask = controller.nextPendingTask;
    final greetingName = controller.farmerName == FarmData.defaultFarmerName
        ? strings.greetingDefault
        : controller.farmerName;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: <Widget>[
        _HeroCard(
          greetingName: greetingName,
          subtitle: strings.heroSubtitle,
          activeCropsLabel: strings.activeCrops,
          pendingTasksLabel: strings.pendingTasks,
          cropCount: controller.crops.length,
          pendingTasks: controller.pendingTaskCount,
        ),
        if (lowStock > 0) ...<Widget>[
          const SizedBox(height: 12),
          Card(
            key: const Key('home-low-stock-banner'),
            color: palette.expense.withValues(alpha: 0.12),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => widget.onNavigate(AppDestination.inventory),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      Icons.warning_amber_rounded,
                      color: palette.expense,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${strings.lowStockTitle}: $lowStock ${lowStock == 1 ? 'item' : 'items'}',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Text(
                      strings.viewInventory,
                      style: TextStyle(
                        color: palette.expense,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        if (nextTask != null) ...<Widget>[
          const SizedBox(height: 12),
          Card(
            color: colors.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
              child: Row(
                children: <Widget>[
                  Icon(Icons.schedule, color: colors.primary, size: 20),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Next up · ${nextTask.detail}',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 11,
                          ),
                        ),
                        Text(
                          nextTask.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    key: const Key('home-complete-next-task'),
                    onPressed: () => controller.toggleTask(nextTask.id),
                    child: const Text('Done'),
                  ),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => widget.onNavigate(AppDestination.expenses),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                      Icons.account_balance_outlined,
                      size: 19,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          strings.farmBalance,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 11.5,
                          ),
                        ),
                        Text(
                          formatRupees(net),
                          style: TextStyle(
                            color: net >= 0 ? palette.income : palette.expense,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    strings.viewFinances,
                    style: TextStyle(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Icon(Icons.chevron_right, size: 18, color: colors.primary),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        SectionTitle(strings.farmSnapshot),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: InfoCard(
                title: 'Weather',
                value: '29°C',
                sub: 'Partly cloudy',
                icon: Icons.wb_cloudy_outlined,
                onTap: () => widget.onNavigate(AppDestination.weather),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: InfoCard(
                title: 'Rain chance',
                value: '20%',
                sub: 'Today',
                icon: Icons.water_drop_outlined,
                onTap: () => widget.onNavigate(AppDestination.weather),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SectionTitle(strings.quickActions),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: ActionTile(
                title: strings.myCrops,
                icon: Icons.spa_outlined,
                onTap: () => widget.onNavigate(AppDestination.crops),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ActionTile(
                title: strings.tasks,
                icon: Icons.task_alt,
                onTap: () => widget.onNavigate(AppDestination.tasks),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: ActionTile(
                title: strings.diseaseHelp,
                icon: Icons.biotech_outlined,
                onTap: () => widget.onNavigate(AppDestination.disease),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ActionTile(
                title: strings.expenses,
                icon: Icons.account_balance_wallet_outlined,
                onTap: () => widget.onNavigate(AppDestination.expenses),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            Expanded(child: SectionTitle(strings.todaysTip)),
            TextButton.icon(
              key: const Key('next-tip-button'),
              onPressed: () {
                setState(() => _tipIndex = (_tipIndex + 1) % _tips.length);
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Next tip'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Card(
          color: colors.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.lightbulb_outline,
                  color: colors.primary,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _tips[_tipIndex],
                    style: TextStyle(
                      color: colors.onPrimaryContainer,
                      fontSize: 13,
                      height: 1.45,
                    ),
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

class _HeroCard extends StatelessWidget {
  const _HeroCard({
    required this.greetingName,
    required this.subtitle,
    required this.activeCropsLabel,
    required this.pendingTasksLabel,
    required this.cropCount,
    required this.pendingTasks,
  });

  final String greetingName;
  final String subtitle;
  final String activeCropsLabel;
  final String pendingTasksLabel;
  final int cropCount;
  final int pendingTasks;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final gradientEnd = Color.lerp(colors.primary, colors.secondary, 0.55)!;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[colors.primary, gradientEnd],
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.primary.withValues(alpha: 0.22),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -18,
            bottom: -26,
            child: Icon(
              Icons.eco,
              size: 140,
              color: colors.onPrimary.withValues(alpha: 0.10),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Good day, $greetingName! 🌱',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: colors.onPrimary.withValues(alpha: 0.84),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    MiniStat(value: '$cropCount', label: activeCropsLabel),
                    const SizedBox(width: 28),
                    MiniStat(value: '$pendingTasks', label: pendingTasksLabel),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
