import 'package:agrismart/models/crop.dart';
import 'package:agrismart/models/farm_data.dart';
import 'package:agrismart/models/farm_task.dart';
import 'package:agrismart/models/finance_entry.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Crop', () {
    test('round-trips through JSON', () {
      const crop = Crop(
        id: 'crop-1',
        name: 'Maize',
        area: '1.2 acres',
        planted: '20 Dec 2026',
        stage: 'Newly planted',
      );
      expect(Crop.fromJson(crop.toJson()), crop);
    });

    test('copyWith keeps the id and updates fields', () {
      const crop = Crop(
        id: 'crop-1',
        name: 'Rice',
        area: '2 acres',
        planted: '10 Dec 2026',
        stage: 'Vegetative',
      );
      final updated = crop.copyWith(stage: 'Flowering');
      expect(updated.id, 'crop-1');
      expect(updated.name, 'Rice');
      expect(updated.stage, 'Flowering');
    });

    test('seed matches the Kotlin starter data', () {
      expect(Crop.seed, hasLength(2));
      expect(Crop.seed.first.name, 'Rice');
      expect(Crop.seed.first.area, '2.5 acres');
      expect(Crop.seed.last.name, 'Tomato');
      expect(Crop.seed.last.stage, 'Flowering');
    });

    test('fromJson tolerates missing values', () {
      final crop = Crop.fromJson(<String, dynamic>{'name': 'Chilli'});
      expect(crop.name, 'Chilli');
      expect(crop.planted, 'Not specified');
      expect(crop.stage, 'Newly planted');
    });
  });

  group('FarmTask', () {
    test('round-trips through JSON and toggles done', () {
      const task = FarmTask(
        id: 'task-1',
        title: 'Irrigate field',
        detail: 'Today · 6:00 AM',
      );
      expect(FarmTask.fromJson(task.toJson()), task);
      final done = task.copyWith(done: true);
      expect(done.done, isTrue);
      expect(FarmTask.fromJson(done.toJson()), done);
    });

    test('seed has three pending tasks', () {
      expect(FarmTask.seed, hasLength(3));
      expect(FarmTask.seed.every((task) => !task.done), isTrue);
    });
  });

  group('FinanceEntry', () {
    test('round-trips income and expense through JSON', () {
      const income = FinanceEntry(
        id: 'entry-1',
        title: 'Vegetable sale',
        amount: 5200,
        kind: EntryKind.income,
      );
      const expense = FinanceEntry(
        id: 'entry-2',
        title: 'Seeds',
        amount: 1800,
        kind: EntryKind.expense,
      );
      expect(FinanceEntry.fromJson(income.toJson()), income);
      expect(FinanceEntry.fromJson(expense.toJson()), expense);
      expect(income.isIncome, isTrue);
      expect(expense.isIncome, isFalse);
    });

    test('unknown or missing kind defaults to expense', () {
      expect(EntryKind.fromJson('something'), EntryKind.expense);
      expect(EntryKind.fromJson(null), EntryKind.expense);
      expect(EntryKind.fromJson('Income'), EntryKind.income);
    });

    test('seed totals match the starter demo', () {
      final income = FinanceEntry.seed
          .where((entry) => entry.isIncome)
          .fold(0, (sum, entry) => sum + entry.amount);
      final expenses = FinanceEntry.seed
          .where((entry) => !entry.isIncome)
          .fold(0, (sum, entry) => sum + entry.amount);
      expect(income, 5200);
      expect(expenses, 4200);
    });
  });

  group('FarmData', () {
    test('round-trips the complete snapshot', () {
      const data = FarmData(
        crops: Crop.seed,
        tasks: <FarmTask>[
          FarmTask(
            id: 'task-1',
            title: 'Irrigate field',
            detail: 'Today · 6:00 AM',
            done: true,
          ),
        ],
        finances: FinanceEntry.seed,
        themeMode: ThemeMode.dark,
      );
      final decoded = FarmData.fromJson(data.toJson());
      expect(decoded.crops, data.crops);
      expect(decoded.tasks, data.tasks);
      expect(decoded.finances, data.finances);
      expect(decoded.themeMode, ThemeMode.dark);
    });

    test('unknown theme mode falls back to system', () {
      final decoded = FarmData.fromJson(<String, dynamic>{
        'themeMode': 'sepia',
        'crops': 'not-a-list',
      });
      expect(decoded.themeMode, ThemeMode.system);
      expect(decoded.crops, isEmpty);
      expect(decoded.tasks, isEmpty);
      expect(decoded.finances, isEmpty);
    });

    test('seed contains the demo data', () {
      final data = FarmData.seed();
      expect(data.crops, hasLength(2));
      expect(data.tasks, hasLength(3));
      expect(data.finances, hasLength(3));
      expect(data.themeMode, ThemeMode.system);
    });
  });
}
