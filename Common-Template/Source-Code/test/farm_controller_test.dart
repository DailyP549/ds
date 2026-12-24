import 'package:agrismart/data/farm_store.dart';
import 'package:agrismart/models/crop.dart';
import 'package:agrismart/models/farm_data.dart';
import 'package:agrismart/models/farm_task.dart';
import 'package:agrismart/models/finance_entry.dart';
import 'package:agrismart/state/farm_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FarmController', () {
    test('starts with the seed data and expected totals', () {
      final controller = FarmController(store: MemoryFarmStore());
      addTearDown(controller.dispose);

      expect(controller.crops, Crop.seed);
      expect(controller.tasks, FarmTask.seed);
      expect(controller.finances, FinanceEntry.seed);
      expect(controller.themeMode, ThemeMode.system);
      expect(controller.pendingTaskCount, 3);
      expect(controller.completedTaskCount, 0);
      expect(controller.totalIncome, 5200);
      expect(controller.totalExpenses, 4200);
      expect(controller.netBalance, 1000);
    });

    test('load keeps seed data when the store is empty', () async {
      final controller = FarmController(store: MemoryFarmStore());
      addTearDown(controller.dispose);
      await controller.load();
      expect(controller.isLoaded, isTrue);
      expect(controller.crops, Crop.seed);
    });

    test('load restores a saved snapshot', () async {
      const saved = FarmData(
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
      );
      final controller = FarmController(store: MemoryFarmStore(saved));
      addTearDown(controller.dispose);

      await controller.load();

      expect(controller.crops.single.name, 'Maize');
      expect(controller.tasks.single.done, isTrue);
      expect(controller.pendingTaskCount, 0);
      expect(controller.totalIncome, 3000);
      expect(controller.totalExpenses, 0);
      expect(controller.themeMode, ThemeMode.dark);
    });

    test('addCrop trims input, applies defaults and persists', () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      await controller.addCrop(name: '  Maize  ', area: ' 1.2 acres ');

      expect(controller.crops, hasLength(3));
      final crop = controller.crops.last;
      expect(crop.name, 'Maize');
      expect(crop.area, '1.2 acres');
      expect(crop.planted, 'Not specified');
      expect(crop.stage, 'Newly planted');
      expect(crop.id, isNotEmpty);

      final persisted = await store.load();
      expect(persisted!.crops.last, crop);
      expect(store.saveCount, 1);
    });

    test('addCrop keeps an explicit planting date and ignores blanks', () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      await controller.addCrop(
        name: 'Chilli',
        area: '0.5 acre',
        planted: ' 21 Dec 2026 ',
      );
      await controller.addCrop(name: '   ', area: '1 acre');
      await controller.addCrop(name: 'Okra', area: '  ');

      expect(controller.crops, hasLength(3));
      expect(controller.crops.last.planted, '21 Dec 2026');
      expect(store.saveCount, 1);
    });

    test('toggleTask flips completion, updates counts and persists', () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      await controller.toggleTask('task-irrigate');

      expect(controller.pendingTaskCount, 2);
      expect(controller.completedTaskCount, 1);
      expect(
        controller.tasks.firstWhere((task) => task.id == 'task-irrigate').done,
        isTrue,
      );
      final persisted = await store.load();
      expect(
        persisted!.tasks.firstWhere((task) => task.id == 'task-irrigate').done,
        isTrue,
      );

      await controller.toggleTask('task-does-not-exist');
      expect(controller.pendingTaskCount, 2);
      expect(store.saveCount, 1);

      await controller.toggleTask('task-irrigate');
      expect(controller.pendingTaskCount, 3);
      expect(store.saveCount, 2);
    });

    test('addFinanceEntry adds at the top, updates totals and persists',
        () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      await controller.addFinanceEntry(
        title: '  Paddy sale ',
        amount: 1500,
        kind: EntryKind.income,
      );
      await controller.addFinanceEntry(
        title: 'Labour',
        amount: 700,
        kind: EntryKind.expense,
      );

      expect(controller.finances, hasLength(5));
      expect(controller.finances.first.title, 'Labour');
      expect(controller.finances[1].title, 'Paddy sale');
      expect(controller.totalIncome, 6700);
      expect(controller.totalExpenses, 4900);
      expect(controller.netBalance, 1800);

      final persisted = await store.load();
      expect(persisted!.finances, hasLength(5));
      expect(persisted.finances[1].amount, 1500);
      expect(persisted.finances[1].kind, EntryKind.income);
      expect(store.saveCount, 2);
    });

    test('addFinanceEntry ignores invalid input', () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      await controller.addFinanceEntry(
        title: '  ',
        amount: 100,
        kind: EntryKind.expense,
      );
      await controller.addFinanceEntry(
        title: 'Zero',
        amount: 0,
        kind: EntryKind.expense,
      );
      await controller.addFinanceEntry(
        title: 'Negative',
        amount: -50,
        kind: EntryKind.expense,
      );

      expect(controller.finances, hasLength(3));
      expect(store.saveCount, 0);
    });

    test('setThemeMode updates state and persists only on change', () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      await controller.setThemeMode(ThemeMode.system);
      expect(store.saveCount, 0);

      await controller.setThemeMode(ThemeMode.dark);
      expect(controller.themeMode, ThemeMode.dark);
      expect((await store.load())!.themeMode, ThemeMode.dark);
      expect(store.saveCount, 1);

      await controller.setThemeMode(ThemeMode.light);
      expect((await store.load())!.themeMode, ThemeMode.light);
      expect(store.saveCount, 2);
    });

    test('a fresh controller restores everything that was persisted',
        () async {
      final store = MemoryFarmStore();
      final first = FarmController(store: store);
      addTearDown(first.dispose);

      await first.addCrop(name: 'Maize', area: '1 acre');
      await first.toggleTask('task-inspect');
      await first.addFinanceEntry(
        title: 'Paddy sale',
        amount: 1500,
        kind: EntryKind.income,
      );
      await first.setThemeMode(ThemeMode.dark);

      final second = FarmController(store: store);
      addTearDown(second.dispose);
      await second.load();

      expect(second.crops.last.name, 'Maize');
      expect(second.pendingTaskCount, 2);
      expect(second.totalIncome, 6700);
      expect(second.themeMode, ThemeMode.dark);
    });

    test('survives a throwing store on load and save', () async {
      final store = _ThrowingStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      await controller.load();
      expect(controller.isLoaded, isTrue);
      expect(controller.crops, Crop.seed);

      await controller.addCrop(name: 'Maize', area: '1 acre');
      expect(controller.crops, hasLength(3));
    });

    test('updates, deletes and restores crops, tasks and finance entries',
        () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      await controller.updateCropStage('crop-rice', 'Harvest ready');
      expect(controller.crops.first.stage, 'Harvest ready');

      final removedCrop = await controller.deleteCrop('crop-tomato');
      expect(removedCrop, isNotNull);
      expect(controller.crops, hasLength(1));
      await controller.restoreCrop(removedCrop!.$1, removedCrop.$2);
      expect(controller.crops, hasLength(2));

      await controller.addTask(title: 'Weed north plot', detail: 'Today');
      expect(controller.tasks, hasLength(4));
      final removedTask = await controller.deleteTask(controller.tasks.first.id);
      expect(removedTask, isNotNull);
      expect(controller.tasks, hasLength(3));
      await controller.restoreTask(removedTask!.$1, removedTask.$2);
      expect(controller.tasks, hasLength(4));

      await controller.addFinanceEntry(
        title: 'Pump repair',
        amount: 900,
        kind: EntryKind.expense,
        category: 'Equipment',
      );
      expect(controller.finances.first.category, 'Equipment');
      final removedEntry =
          await controller.deleteFinanceEntry(controller.finances.first.id);
      expect(removedEntry, isNotNull);
      expect(controller.finances, hasLength(3));
      await controller.restoreFinanceEntry(removedEntry!.$1, removedEntry.$2);
      expect(controller.finances, hasLength(4));
    });

    test('updates profile and resets demo data without losing theme', () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      await controller.setThemeMode(ThemeMode.dark);
      await controller.updateProfile(
        farmerName: 'Ravi',
        location: 'Madurai',
        language: 'Tamil',
      );
      await controller.addCrop(name: 'Maize', area: '1 acre');

      expect(controller.farmerName, 'Ravi');
      expect(controller.location, 'Madurai');
      expect(controller.language, 'Tamil');

      await controller.resetToDemoData();
      expect(controller.crops, Crop.seed);
      expect(controller.tasks, FarmTask.seed);
      expect(controller.finances, FinanceEntry.seed);
      expect(controller.farmerName, FarmData.defaultFarmerName);
      expect(controller.themeMode, ThemeMode.dark);
    });

    test('exports and imports JSON backups and exposes next pending task',
        () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      expect(controller.nextPendingTask?.id, 'task-irrigate');
      await controller.addCrop(name: 'Groundnut', area: '1.5 acres');
      await controller.updateProfile(
        farmerName: 'Kavin',
        location: 'Erode',
        language: 'Tamil',
      );
      final backup = controller.exportJson();

      await controller.resetToDemoData();
      expect(controller.farmerName, FarmData.defaultFarmerName);

      expect(await controller.importJson('not valid json'), isFalse);
      expect(await controller.importJson('[1, 2, 3]'), isFalse);
      expect(await controller.importJson(backup), isTrue);
      expect(controller.crops.last.name, 'Groundnut');
      expect(controller.farmerName, 'Kavin');
      expect(controller.location, 'Erode');
    });

    test('manages journal notes and exports finances CSV', () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      expect(controller.journal, hasLength(2));
      await controller.addJournalEntry(
        date: '23 Dec 2026',
        crop: 'Rice',
        tag: 'Observation',
        note: 'Added compost to bunds',
      );
      expect(controller.journal, hasLength(3));
      expect(controller.journal.first.note, 'Added compost to bunds');

      final removed = await controller.deleteJournalEntry(controller.journal.first.id);
      expect(removed, isNotNull);
      expect(controller.journal, hasLength(2));
      await controller.restoreJournalEntry(removed!.$1, removed.$2);
      expect(controller.journal, hasLength(3));

      await controller.addFinanceEntry(
        title: 'Water, pump',
        amount: 450,
        kind: EntryKind.expense,
        category: 'Irrigation',
      );
      final csv = controller.exportFinancesCsv();
      expect(csv, contains('Type,Category,Crop,Description,Amount (INR)'));
      expect(csv, contains('Expense,Irrigation,General,"Water, pump",450'));
    });

    test('tracks inventory, low-stock count and undo delete', () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      expect(controller.inventory, hasLength(3));
      expect(controller.lowStockCount, 1); // Urea: 1 <= 2

      await controller.adjustInventoryQty('inv-urea', 2);
      expect(controller.lowStockCount, 0);

      await controller.addInventoryItem(
        name: 'Diesel',
        category: 'Fuel',
        quantity: 2,
        unit: 'L',
        minStock: 5,
      );
      expect(controller.inventory, hasLength(4));
      expect(controller.lowStockCount, 1);

      final removed =
          await controller.deleteInventoryItem(controller.inventory.first.id);
      expect(removed, isNotNull);
      expect(controller.inventory, hasLength(3));
      await controller.restoreInventoryItem(removed!.$1, removed.$2);
      expect(controller.inventory, hasLength(4));
    });

    test('computes category expense breakdown and crop-linked net profit',
        () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      final breakdown = controller.expenseBreakdownByCategory;
      expect(breakdown.first, ('Fertilizer', 2400));
      expect(breakdown[1], ('Seeds', 1800));

      expect(controller.hasTransactionsForCrop('Rice'), isFalse);
      await controller.addFinanceEntry(
        title: 'Rice harvest',
        amount: 6000,
        kind: EntryKind.income,
        category: 'Crop sale',
        cropName: 'Rice',
      );
      await controller.addFinanceEntry(
        title: 'Paddy urea',
        amount: 1200,
        kind: EntryKind.expense,
        category: 'Fertilizer',
        cropName: 'Rice',
      );
      expect(controller.hasTransactionsForCrop('Rice'), isTrue);
      expect(controller.netProfitForCrop('Rice'), 4800);
    });

    test('adds, deletes, restores and backs up map field pins', () async {
      final store = MemoryFarmStore();
      final controller = FarmController(store: store);
      addTearDown(controller.dispose);

      expect(controller.fieldPins, hasLength(2));
      await controller.addFieldPin(
        label: 'North borewell',
        latitude: 13.0901,
        longitude: 80.2755,
        crop: 'Rice',
        note: 'Borewell corner',
      );
      expect(controller.fieldPins, hasLength(3));
      expect(controller.fieldPins.last.label, 'North borewell');

      final backup = controller.exportJson();
      final removed =
          await controller.deleteFieldPin(controller.fieldPins.last.id);
      expect(removed, isNotNull);
      expect(controller.fieldPins, hasLength(2));
      await controller.restoreFieldPin(removed!.$1, removed.$2);
      expect(controller.fieldPins, hasLength(3));

      await controller.resetToDemoData();
      expect(controller.fieldPins, hasLength(2));
      expect(await controller.importJson(backup), isTrue);
      expect(controller.fieldPins, hasLength(3));
      expect(controller.fieldPins.last.label, 'North borewell');
    });
  });
}

class _ThrowingStore implements FarmStore {
  @override
  Future<FarmData?> load() async => throw StateError('storage unavailable');

  @override
  Future<void> save(FarmData data) async => throw StateError('storage full');
}
