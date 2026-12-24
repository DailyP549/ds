import 'package:agrismart/app.dart';
import 'package:agrismart/data/farm_store.dart';
import 'package:agrismart/models/crop.dart';
import 'package:agrismart/models/farm_data.dart';
import 'package:agrismart/models/farm_task.dart';
import 'package:agrismart/models/finance_entry.dart';
import 'package:agrismart/screens/settings_screen.dart';
import 'package:agrismart/widgets/add_expense_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<MemoryFarmStore> pumpAgriSmart(
  WidgetTester tester, {
  MemoryFarmStore? store,
}) async {
  tester.view.physicalSize = const Size(430, 932);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final memoryStore = store ?? MemoryFarmStore();
  await tester.pumpWidget(AgriSmartApp(store: memoryStore));
  await tester.pumpAndSettle();
  return memoryStore;
}

Future<void> tapNav(WidgetTester tester, String label) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text(label),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('dashboard shows seed data and bottom tabs switch screens',
      (tester) async {
    await pumpAgriSmart(tester);

    expect(find.text('AgriSmart'), findsOneWidget);
    expect(find.text('Your farm companion'), findsOneWidget);
    expect(find.text('Good day, Farmer! 🌱'), findsOneWidget);
    expect(find.text('Active crops'), findsOneWidget);
    expect(find.text('Pending tasks'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text('29°C'), findsOneWidget);
    expect(find.text('Farm snapshot'), findsOneWidget);
    expect(find.text('Quick actions'), findsOneWidget);
    expect(find.text("Today's farming tip"), findsOneWidget);

    await tapNav(tester, 'Crops');
    expect(find.text('My crops'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    expect(find.text('Tomato'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey<String>('crop-crop-rice')),
        matching: find.text('Vegetative'),
      ),
      findsOneWidget,
    );

    await tapNav(tester, 'Tasks');
    expect(find.text('Farm tasks'), findsOneWidget);
    expect(find.text('Tap a task when it is completed. 0 of 3 done.'),
        findsOneWidget);
    expect(find.text('Irrigate rice field'), findsOneWidget);

    await tapNav(tester, 'Market');
    expect(find.text('Market prices'), findsOneWidget);
    expect(find.text('Paddy'), findsOneWidget);
    expect(find.text('₹2,300 / quintal'), findsOneWidget);
    expect(find.text('Groundnut'), findsOneWidget);

    await tapNav(tester, 'More');
    expect(find.text('More tools'), findsOneWidget);
    expect(find.text('Weather information'), findsOneWidget);
    expect(find.text('Crop health guidance'), findsOneWidget);
    expect(find.text('Income and spending'), findsOneWidget);
    expect(find.text('Profile and preferences'), findsOneWidget);
  });

  testWidgets('adds a crop with validation and persists it', (tester) async {
    final store = await pumpAgriSmart(tester);

    await tapNav(tester, 'Crops');
    await tester.tap(find.byKey(const Key('add-crop-button')));
    await tester.pumpAndSettle();

    expect(find.text('Add crop'), findsOneWidget);

    await tester.tap(find.byKey(const Key('crop-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a crop name'), findsOneWidget);
    expect(find.text('Enter the planted area'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('crop-name-field')), 'Maize');
    await tester.enterText(
      find.byKey(const Key('crop-area-field')),
      '1.2 acres',
    );
    await tester.enterText(
      find.byKey(const Key('crop-date-field')),
      '20 Dec 2026',
    );
    await tester.tap(find.byKey(const Key('crop-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Add crop'), findsNothing);
    expect(find.text('Maize'), findsOneWidget);
    expect(find.text('Area: 1.2 acres'), findsOneWidget);
    expect(find.textContaining('Planted: 20 Dec 2026'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(Card),
        matching: find.text('Newly planted'),
      ),
      findsOneWidget,
    );
    expect(find.text('3 crops in your field'), findsOneWidget);

    final persisted = await store.load();
    expect(persisted!.crops, hasLength(3));
    expect(persisted.crops.last.name, 'Maize');
    expect(persisted.crops.last.stage, 'Newly planted');

    await tapNav(tester, 'Home');
    expect(find.text('Active crops'), findsOneWidget);
    expect(find.text('3'), findsNWidgets(2));
  });

  testWidgets('cancel on add crop dialog leaves crops unchanged',
      (tester) async {
    await pumpAgriSmart(tester);

    await tapNav(tester, 'Crops');
    await tester.tap(find.byKey(const Key('add-crop-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('crop-name-field')), 'Maize');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(find.text('Add crop'), findsNothing);
    expect(find.text('Maize'), findsNothing);
    expect(find.text('2 crops in your field'), findsOneWidget);
  });

  testWidgets('toggles tasks by checkbox and card, updating dashboard counts',
      (tester) async {
    final store = await pumpAgriSmart(tester);

    await tapNav(tester, 'Tasks');
    expect(find.text('Tap a task when it is completed. 0 of 3 done.'),
        findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey<String>('task-checkbox-task-irrigate')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Tap a task when it is completed. 1 of 3 done.'),
        findsOneWidget);
    final checkbox = tester.widget<Checkbox>(
      find.byKey(const ValueKey<String>('task-checkbox-task-irrigate')),
    );
    expect(checkbox.value, isTrue);
    expect((await store.load())!.tasks.first.done, isTrue);

    await tester.tap(find.byKey(const ValueKey<String>('task-task-fertilizer')));
    await tester.pumpAndSettle();
    expect(find.text('Tap a task when it is completed. 2 of 3 done.'),
        findsOneWidget);

    await tapNav(tester, 'Home');
    expect(find.text('Active crops'), findsOneWidget);
    expect(find.text('Pending tasks'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tapNav(tester, 'Tasks');
    await tester.tap(
      find.byKey(const ValueKey<String>('task-checkbox-task-irrigate')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Tap a task when it is completed. 1 of 3 done.'),
        findsOneWidget);
  });

  testWidgets('weather and crop health screens work from the More hub',
      (tester) async {
    await pumpAgriSmart(tester);

    await tapNav(tester, 'More');
    await tester.tap(find.text('Weather'));
    await tester.pumpAndSettle();

    expect(find.text('29°C'), findsOneWidget);
    expect(find.text('Partly cloudy · Sample conditions'), findsOneWidget);
    expect(find.text('Chennai region'), findsOneWidget);
    expect(find.text('Humidity'), findsOneWidget);
    expect(find.text('68%'), findsOneWidget);
    expect(find.text('Wind'), findsOneWidget);
    expect(find.text('12 km/h'), findsOneWidget);
    expect(find.text('Rain probability'), findsOneWidget);
    expect(find.text('20% today'), findsOneWidget);
    expect(find.textContaining('demonstration values, not a live forecast'),
        findsOneWidget);

    await tester.tap(find.byKey(const Key('back-button')));
    await tester.pumpAndSettle();
    expect(find.text('More tools'), findsOneWidget);

    await tester.tap(find.text('Disease'));
    await tester.pumpAndSettle();

    expect(find.text('Crop health assistant'), findsOneWidget);
    expect(find.text('Rice'), findsOneWidget);
    final disabledButton = tester.widget<FilledButton>(
      find.byKey(const Key('guidance-button')),
    );
    expect(disabledButton.onPressed, isNull);

    await tester.enterText(
      find.byKey(const Key('symptoms-field')),
      'Yellow spots on older leaves',
    );
    await tester.pump();
    final enabledButton = tester.widget<FilledButton>(
      find.byKey(const Key('guidance-button')),
    );
    expect(enabledButton.onPressed, isNotNull);

    await tester.tap(find.byKey(const Key('guidance-button')));
    await tester.pumpAndSettle();

    expect(find.text('Suggested next steps'), findsOneWidget);
    expect(find.text('Rice · General guidance'), findsOneWidget);
    expect(
      find.textContaining('Check affected and healthy plants for comparison.'),
      findsOneWidget,
    );
    expect(
      find.textContaining('Ask a local agricultural extension officer'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('disease-crop-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tomato').last);
    await tester.pumpAndSettle();
    expect(find.text('Tomato · General guidance'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('symptoms-field')),
      'White powder on leaves',
    );
    await tester.pump();
    expect(find.text('Suggested next steps'), findsNothing);
  });

  testWidgets('adds income and expense transactions and updates totals',
      (tester) async {
    final store = await pumpAgriSmart(tester);

    await tapNav(tester, 'More');
    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();

    expect(find.text('Farm finances'), findsOneWidget);
    expect(find.text('₹5,200'), findsOneWidget);
    expect(find.text('₹4,200'), findsOneWidget);
    expect(find.text('₹1,000'), findsOneWidget);
    expect(find.text('Seeds'), findsOneWidget);
    expect(find.text('−₹1,800'), findsOneWidget);
    expect(find.text('−₹2,400'), findsOneWidget);
    expect(find.text('+₹5,200'), findsOneWidget);

    await tester.tap(find.byKey(const Key('add-transaction-button')));
    await tester.pumpAndSettle();
    expect(find.text('Add transaction'), findsOneWidget);

    await tester.tap(find.byKey(const Key('expense-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a description'), findsOneWidget);
    expect(find.text('Enter an amount above 0'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('expense-title-field')),
      'Paddy sale',
    );
    await tester.enterText(
      find.byKey(const Key('expense-amount-field')),
      '1500',
    );
    await tester.tap(
      find.descendant(
        of: find.byType(AddExpenseDialog),
        matching: find.text('Income'),
      ),
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('expense-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Add transaction'), findsNothing);
    expect(find.text('Paddy sale'), findsOneWidget);
    expect(find.text('+₹1,500'), findsOneWidget);
    expect(find.text('₹6,700'), findsOneWidget);
    expect(find.text('₹2,500'), findsOneWidget);
    expect(find.text('4 total'), findsOneWidget);

    var persisted = await store.load();
    expect(persisted!.finances.first.title, 'Paddy sale');
    expect(persisted.finances.first.kind, EntryKind.income);
    expect(persisted.finances.first.amount, 1500);

    await tester.tap(find.byKey(const Key('add-transaction-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('expense-title-field')),
      'Labour',
    );
    await tester.enterText(
      find.byKey(const Key('expense-amount-field')),
      '700',
    );
    await tester.tap(find.byKey(const Key('expense-save-button')));
    await tester.pumpAndSettle();

    expect(find.text('Labour'), findsOneWidget);
    expect(find.text('−₹700'), findsOneWidget);
    expect(find.text('₹4,900'), findsOneWidget);
    expect(find.text('₹1,800'), findsOneWidget);
    expect(find.text('5 total'), findsOneWidget);

    persisted = await store.load();
    expect(persisted!.finances.first.title, 'Labour');
    expect(persisted.finances.first.kind, EntryKind.expense);
  });

  testWidgets('settings switches theme and persists the choice',
      (tester) async {
    final store = await pumpAgriSmart(tester);

    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(find.text('Farmer profile'), findsOneWidget);
    expect(find.text('Farm Owner'), findsOneWidget);
    expect(find.text('Chennai region'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('AgriSmart version 1.0'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    final darkContext = tester.element(find.byType(SettingsScreen));
    expect(Theme.of(darkContext).brightness, Brightness.dark);
    expect((await store.load())!.themeMode, ThemeMode.dark);
    expect(find.byType(SettingsScreen), findsOneWidget);

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();
    final lightContext = tester.element(find.byType(SettingsScreen));
    expect(Theme.of(lightContext).brightness, Brightness.light);
    expect((await store.load())!.themeMode, ThemeMode.light);

    await tester.tap(find.byKey(const Key('back-button')));
    await tester.pumpAndSettle();
    expect(find.text('Good day, Farmer! 🌱'), findsOneWidget);
  });

  testWidgets('restores saved crops, tasks, finances and dark theme on launch',
      (tester) async {
    final store = MemoryFarmStore(
      const FarmData(
        crops: <Crop>[
          Crop(
            id: 'crop-maize',
            name: 'Maize',
            area: '1 acre',
            planted: '20 Dec 2026',
            stage: 'Newly planted',
          ),
        ],
        tasks: <FarmTask>[
          FarmTask(
            id: 'task-1',
            title: 'Irrigate field',
            detail: 'Today · 6:00 AM',
            done: true,
          ),
        ],
        finances: <FinanceEntry>[
          FinanceEntry(
            id: 'entry-1',
            title: 'Paddy sale',
            amount: 3000,
            kind: EntryKind.income,
          ),
        ],
        themeMode: ThemeMode.dark,
      ),
    );

    await pumpAgriSmart(tester, store: store);

    final context = tester.element(find.byType(Scaffold).first);
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(find.text('Active crops'), findsOneWidget);
    expect(find.text('Pending tasks'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);

    await tapNav(tester, 'Crops');
    expect(find.text('Maize'), findsOneWidget);
    expect(find.text('1 crop in your field'), findsOneWidget);

    await tapNav(tester, 'Tasks');
    expect(find.text('Tap a task when it is completed. 1 of 1 done.'),
        findsOneWidget);

    await tapNav(tester, 'More');
    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    expect(find.text('Paddy sale'), findsOneWidget);
    expect(find.text('+₹3,000'), findsOneWidget);
    expect(find.text('₹3,000'), findsNWidgets(2));
    expect(find.text('₹0'), findsOneWidget);
  });

  testWidgets('supports search, filters, task creation, undo delete and profile edit',
      (tester) async {
    final store = await pumpAgriSmart(tester);

    // Home tip rotation
    await tester.tap(find.byKey(const Key('next-tip-button')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Irrigate early in the morning'), findsOneWidget);

    // Crop search & delete with Undo
    await tapNav(tester, 'Crops');
    await tester.enterText(find.byKey(const Key('crop-search-field')), 'Tom');
    await tester.pumpAndSettle();
    expect(find.text('Tomato'), findsOneWidget);
    expect(find.text('Rice'), findsNothing);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('delete-crop-crop-tomato')));
    await tester.pumpAndSettle();
    expect(find.text('1 crop in your field'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('2 crops in your field'), findsOneWidget);

    // Add task and filter pending/done
    await tapNav(tester, 'Tasks');
    await tester.tap(find.byKey(const Key('add-task-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('task-title-field')),
      'Check drip lines',
    );
    await tester.tap(find.byKey(const Key('task-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Check drip lines'), findsOneWidget);
    expect(find.text('Tap a task when it is completed. 0 of 4 done.'),
        findsOneWidget);

    // Market search
    await tapNav(tester, 'Market');
    await tester.enterText(find.byKey(const Key('market-search-field')), 'Turm');
    await tester.pumpAndSettle();
    expect(find.text('Turmeric'), findsOneWidget);
    expect(find.text('Paddy'), findsNothing);

    // Settings edit profile & persist
    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-profile-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('profile-name-field')), 'Ravi');
    await tester.enterText(
      find.byKey(const Key('profile-location-field')),
      'Coimbatore',
    );
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Ravi'), findsOneWidget);
    expect(find.text('Coimbatore'), findsOneWidget);
    final saved = await store.load();
    expect(saved!.farmerName, 'Ravi');
    expect(saved.location, 'Coimbatore');
  });

  testWidgets('calculators, market estimator, weather outlook and next task work',
      (tester) async {
    await pumpAgriSmart(tester);

    // Complete next pending task right from Home dashboard
    expect(find.text('Irrigate rice field'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-complete-next-task')));
    await tester.pumpAndSettle();
    expect(find.text('Apply organic fertilizer'), findsOneWidget);

    // Market price estimator
    await tapNav(tester, 'Market');
    await tester.tap(find.text('Paddy'));
    await tester.pumpAndSettle();
    expect(find.text('Paddy estimate'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('market-qty-field')), '4');
    await tester.pump();
    expect(find.text('₹9,200'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Calculators from More hub
    await tapNav(tester, 'More');
    await tester.tap(find.text('Calculators'));
    await tester.pumpAndSettle();
    expect(find.text('Land area converter'), findsOneWidget);
    expect(find.text('100.0'), findsOneWidget); // 1 acre = 100 cents
    expect(find.text('Harvest profit estimator'), findsOneWidget);
    expect(find.text('₹18,800'), findsOneWidget); // 10*2300 - 4200
  });

  testWidgets('field journal and crop calendar work from the More hub',
      (tester) async {
    await pumpAgriSmart(tester);

    await tapNav(tester, 'More');
    await tester.tap(find.text('Field journal'));
    await tester.pumpAndSettle();
    expect(find.text('Field journal'), findsOneWidget);
    await tester.tap(find.byKey(const Key('add-journal-button')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('journal-note-field')),
      'Mulched tomato beds',
    );
    await tester.tap(find.byKey(const Key('journal-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('Mulched tomato beds'), findsOneWidget);

    await tester.tap(find.byKey(const Key('back-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Crop calendar'));
    await tester.pumpAndSettle();
    expect(find.text('Crop calendar'), findsOneWidget);
    await tester.tap(find.text('Rabi'));
    await tester.pumpAndSettle();
    expect(find.text('Wheat'), findsOneWidget);
    expect(find.text('Watermelon'), findsNothing);
  });

  testWidgets('inventory adjusts stock and schemes screen filters cleanly',
      (tester) async {
    await pumpAgriSmart(tester);

    await tapNav(tester, 'More');
    await tester.tap(find.text('Inventory'));
    await tester.pumpAndSettle();
    expect(find.text('Farm inventory'), findsOneWidget);
    expect(find.text('Low stock'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey<String>('inc-inv-inv-urea')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey<String>('inc-inv-inv-urea')));
    await tester.pumpAndSettle();
    expect(find.text('Low stock'), findsNothing);

    await tester.tap(find.byKey(const Key('back-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Schemes & helplines'));
    await tester.pumpAndSettle();
    expect(find.text('Kisan Call Centre'), findsOneWidget);
    expect(find.text('1800-180-1551'), findsOneWidget);
  });

  testWidgets('home low-stock alert, category breakdown and language switch work',
      (tester) async {
    await pumpAgriSmart(tester);

    expect(find.byKey(const Key('home-low-stock-banner')), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-low-stock-banner')));
    await tester.pumpAndSettle();
    expect(find.text('Farm inventory'), findsOneWidget);

    await tapNav(tester, 'More');
    await tester.tap(find.text('Expenses'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('category-breakdown-card')), findsOneWidget);
    expect(find.text('Spending by category'), findsOneWidget);

    await tester.tap(find.byKey(const Key('profile-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('edit-profile-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-language-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tamil').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile-save-button')));
    await tester.pumpAndSettle();
    expect(find.text('உங்கள் பண்ணை தோழன்'), findsOneWidget);
  });
}
