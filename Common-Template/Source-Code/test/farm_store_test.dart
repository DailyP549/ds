import 'package:agrismart/data/farm_store.dart';
import 'package:agrismart/models/crop.dart';
import 'package:agrismart/models/farm_data.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SharedPreferencesFarmStore', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('returns null before anything is saved', () async {
      final store = SharedPreferencesFarmStore();
      expect(await store.load(), isNull);
    });

    test('saves and reloads a snapshot', () async {
      final store = SharedPreferencesFarmStore();
      final data = FarmData(
        crops: const <Crop>[
          Crop(
            id: 'crop-maize',
            name: 'Maize',
            area: '1 acre',
            planted: '20 Dec 2026',
            stage: 'Newly planted',
          ),
        ],
        tasks: FarmData.seed().tasks,
        finances: FarmData.seed().finances,
        themeMode: ThemeMode.dark,
      );

      await store.save(data);

      final reloaded = await SharedPreferencesFarmStore().load();
      expect(reloaded, isNotNull);
      expect(reloaded!.crops, data.crops);
      expect(reloaded.tasks, data.tasks);
      expect(reloaded.finances, data.finances);
      expect(reloaded.themeMode, ThemeMode.dark);
    });

    test('corrupt JSON falls back to null instead of throwing', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        SharedPreferencesFarmStore.dataKey: '{not valid json',
      });
      expect(await SharedPreferencesFarmStore().load(), isNull);
    });

    test('non-object JSON falls back to null', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        SharedPreferencesFarmStore.dataKey: '[1, 2, 3]',
      });
      expect(await SharedPreferencesFarmStore().load(), isNull);
    });
  });

  group('MemoryFarmStore', () {
    test('keeps the latest snapshot and counts saves', () async {
      final store = MemoryFarmStore();
      expect(await store.load(), isNull);
      final data = FarmData.seed();
      await store.save(data);
      expect(await store.load(), same(data));
      expect(store.saveCount, 1);
    });
  });
}
