import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'data/farm_store.dart';
import 'navigation/app_destination.dart';
import 'screens/calculators_screen.dart';
import 'screens/calendar_screen.dart';
import 'screens/crops_screen.dart';
import 'screens/disease_screen.dart';
import 'screens/expenses_screen.dart';
import 'screens/farm_map_screen.dart';
import 'screens/home_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/market_screen.dart';
import 'screens/more_screen.dart';
import 'screens/schemes_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/tasks_screen.dart';
import 'screens/weather_screen.dart';
import 'state/farm_controller.dart';
import 'theme/app_theme.dart';
import 'utils/app_strings.dart';

/// Root widget: wires the controller, Material 3 themes and app shell together.
class AgriSmartApp extends StatefulWidget {
  const AgriSmartApp({super.key, this.store});

  /// Optional store override used by tests and previews.
  final FarmStore? store;

  @override
  State<AgriSmartApp> createState() => _AgriSmartAppState();
}

class _AgriSmartAppState extends State<AgriSmartApp> {
  late final FarmController _controller;

  @override
  void initState() {
    super.initState();
    _controller = FarmController(store: widget.store);
    unawaited(_controller.load());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'AgriSmart',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: _controller.themeMode,
          home: AppShell(controller: _controller),
        );
      },
    );
  }
}

/// App bar + bottom navigation shell that switches between screens.
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.controller});

  final FarmController controller;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const List<AppDestination> _tabs = <AppDestination>[
    AppDestination.home,
    AppDestination.crops,
    AppDestination.tasks,
    AppDestination.market,
    AppDestination.more,
  ];

  AppDestination _destination = AppDestination.home;
  final List<AppDestination> _history = <AppDestination>[];

  int get _selectedTab {
    switch (_destination) {
      case AppDestination.home:
        return 0;
      case AppDestination.crops:
        return 1;
      case AppDestination.tasks:
        return 2;
      case AppDestination.market:
        return 3;
      case AppDestination.more:
      case AppDestination.weather:
      case AppDestination.disease:
      case AppDestination.expenses:
      case AppDestination.calculators:
      case AppDestination.journal:
      case AppDestination.calendar:
      case AppDestination.inventory:
      case AppDestination.schemes:
      case AppDestination.farmMap:
      case AppDestination.settings:
        return 4;
    }
  }

  bool get _showBackButton {
    return _destination == AppDestination.weather ||
        _destination == AppDestination.disease ||
        _destination == AppDestination.expenses ||
        _destination == AppDestination.calculators ||
        _destination == AppDestination.journal ||
        _destination == AppDestination.calendar ||
        _destination == AppDestination.inventory ||
        _destination == AppDestination.schemes ||
        _destination == AppDestination.farmMap ||
        _destination == AppDestination.settings;
  }

  void _go(AppDestination next) {
    if (_destination == next) return;
    setState(() {
      _history.add(_destination);
      _destination = next;
    });
  }

  void _selectTab(int index) {
    setState(() {
      _history.clear();
      _destination = _tabs[index];
    });
  }

  void _goBack() {
    setState(() {
      _destination =
          _history.isNotEmpty ? _history.removeLast() : AppDestination.more;
    });
  }

  Widget _buildBody() {
    final controller = widget.controller;
    switch (_destination) {
      case AppDestination.home:
        return HomeScreen(controller: controller, onNavigate: _go);
      case AppDestination.crops:
        return CropsScreen(controller: controller);
      case AppDestination.tasks:
        return TasksScreen(controller: controller);
      case AppDestination.market:
        return const MarketScreen();
      case AppDestination.more:
        return MoreScreen(onNavigate: _go);
      case AppDestination.weather:
        return const WeatherScreen();
      case AppDestination.disease:
        return const DiseaseScreen();
      case AppDestination.expenses:
        return ExpensesScreen(controller: controller);
      case AppDestination.calculators:
        return CalculatorsScreen(controller: controller);
      case AppDestination.journal:
        return JournalScreen(controller: controller);
      case AppDestination.calendar:
        return const CalendarScreen();
      case AppDestination.inventory:
        return InventoryScreen(controller: controller);
      case AppDestination.schemes:
        return const SchemesScreen();
      case AppDestination.farmMap:
        return FarmMapScreen(controller: controller);
      case AppDestination.settings:
        return SettingsScreen(controller: controller);
    }
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, AppStrings strings) {
    final colors = context.colors;
    return AppBar(
      automaticallyImplyLeading: false,
      leading: _showBackButton
          ? IconButton(
              key: const Key('back-button'),
              tooltip: MaterialLocalizations.of(context).backButtonTooltip,
              onPressed: _goBack,
              icon: const Icon(Icons.arrow_back),
            )
          : null,
      titleSpacing: _showBackButton ? 0 : 16,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'AgriSmart',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              color: colors.primary,
              letterSpacing: -0.2,
              height: 1.15,
            ),
          ),
          Text(
            strings.appTagline,
            style: TextStyle(
              fontSize: 11,
              color: colors.onSurfaceVariant,
              height: 1.3,
            ),
          ),
        ],
      ),
      actions: <Widget>[
        IconButton(
          key: const Key('profile-button'),
          tooltip: 'Profile and settings',
          onPressed: () => _go(AppDestination.settings),
          icon: Icon(
            Icons.account_circle_outlined,
            color: colors.primary,
            size: 26,
          ),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final strings = AppStrings.of(widget.controller.language);
    return Scaffold(
      appBar: _buildAppBar(context, strings),
      body: SafeArea(top: false, child: _buildBody()),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.outlineVariant)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedTab,
          onDestinationSelected: _selectTab,
          destinations: <NavigationDestination>[
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: strings.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.spa_outlined),
              selectedIcon: const Icon(Icons.spa),
              label: strings.navCrops,
            ),
            NavigationDestination(
              icon: const Icon(Icons.check_circle_outline),
              selectedIcon: const Icon(Icons.check_circle),
              label: strings.navTasks,
            ),
            NavigationDestination(
              icon: const Icon(Icons.storefront_outlined),
              selectedIcon: const Icon(Icons.storefront),
              label: strings.navMarket,
            ),
            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view),
              label: strings.navMore,
            ),
          ],
        ),
      ),
    );
  }
}
