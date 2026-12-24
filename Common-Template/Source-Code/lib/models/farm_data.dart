import 'package:material_ui/material_ui.dart';

import 'crop.dart';
import 'farm_task.dart';
import 'field_pin.dart';
import 'finance_entry.dart';
import 'inventory_item.dart';
import 'journal_entry.dart';

/// Everything AgriSmart stores locally as one versioned snapshot.
class FarmData {
  const FarmData({
    required this.crops,
    required this.tasks,
    required this.finances,
    this.journal = const <JournalEntry>[],
    this.inventory = const <InventoryItem>[],
    this.fieldPins = const <FieldPin>[],
    this.themeMode = ThemeMode.system,
    this.farmerName = defaultFarmerName,
    this.location = defaultLocation,
    this.language = defaultLanguage,
  });

  static const String defaultFarmerName = 'Farm Owner';
  static const String defaultLocation = 'Chennai region';
  static const String defaultLanguage = 'English';

  final List<Crop> crops;
  final List<FarmTask> tasks;
  final List<FinanceEntry> finances;
  final List<JournalEntry> journal;
  final List<InventoryItem> inventory;
  final List<FieldPin> fieldPins;
  final ThemeMode themeMode;
  final String farmerName;
  final String location;
  final String language;

  factory FarmData.seed() => const FarmData(
        crops: Crop.seed,
        tasks: FarmTask.seed,
        finances: FinanceEntry.seed,
        journal: JournalEntry.seed,
        inventory: InventoryItem.seed,
        fieldPins: FieldPin.seed,
      );

  FarmData copyWith({
    List<Crop>? crops,
    List<FarmTask>? tasks,
    List<FinanceEntry>? finances,
    List<JournalEntry>? journal,
    List<InventoryItem>? inventory,
    List<FieldPin>? fieldPins,
    ThemeMode? themeMode,
    String? farmerName,
    String? location,
    String? language,
  }) {
    return FarmData(
      crops: crops ?? this.crops,
      tasks: tasks ?? this.tasks,
      finances: finances ?? this.finances,
      journal: journal ?? this.journal,
      inventory: inventory ?? this.inventory,
      fieldPins: fieldPins ?? this.fieldPins,
      themeMode: themeMode ?? this.themeMode,
      farmerName: farmerName ?? this.farmerName,
      location: location ?? this.location,
      language: language ?? this.language,
    );
  }

  factory FarmData.fromJson(Map<String, dynamic> json) {
    return FarmData(
      crops: _parseList(json['crops'], Crop.fromJson),
      tasks: _parseList(json['tasks'], FarmTask.fromJson),
      finances: _parseList(json['finances'], FinanceEntry.fromJson),
      journal: _parseList(json['journal'], JournalEntry.fromJson),
      inventory: _parseList(json['inventory'], InventoryItem.fromJson),
      fieldPins: _parseList(json['fieldPins'], FieldPin.fromJson),
      themeMode: _parseThemeMode(json['themeMode']),
      farmerName: _parseText(json['farmerName'], defaultFarmerName),
      location: _parseText(json['location'], defaultLocation),
      language: _parseText(json['language'], defaultLanguage),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'crops': crops.map((crop) => crop.toJson()).toList(),
        'tasks': tasks.map((task) => task.toJson()).toList(),
        'finances': finances.map((entry) => entry.toJson()).toList(),
        'journal': journal.map((entry) => entry.toJson()).toList(),
        'inventory': inventory.map((item) => item.toJson()).toList(),
        'fieldPins': fieldPins.map((pin) => pin.toJson()).toList(),
        'themeMode': themeMode.name,
        'farmerName': farmerName,
        'location': location,
        'language': language,
      };

  static String _parseText(Object? value, String fallback) {
    if (value is String && value.trim().isNotEmpty) return value.trim();
    return fallback;
  }

  static List<T> _parseList<T>(
    Object? value,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (value is! List) return <T>[];
    return value
        .whereType<Map>()
        .map((item) => fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  static ThemeMode _parseThemeMode(Object? value) {
    if (value is String) {
      for (final mode in ThemeMode.values) {
        if (mode.name == value.toLowerCase()) return mode;
      }
    }
    return ThemeMode.system;
  }
}
