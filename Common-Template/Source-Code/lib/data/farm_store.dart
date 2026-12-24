import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/farm_data.dart';

/// Local, offline-first persistence boundary for AgriSmart.
abstract interface class FarmStore {
  Future<FarmData?> load();

  Future<void> save(FarmData data);
}

/// Stores the whole app snapshot as one JSON document in shared preferences.
class SharedPreferencesFarmStore implements FarmStore {
  SharedPreferencesFarmStore({SharedPreferences? preferences})
      : _preferences = preferences;

  static const String dataKey = 'agrismart.farm.v1';

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _prefs async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  @override
  Future<FarmData?> load() async {
    final prefs = await _prefs;
    final raw = prefs.getString(dataKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return FarmData.fromJson(Map<String, dynamic>.from(decoded));
    } catch (_) {
      // Corrupt or outdated local data falls back to seed values.
      return null;
    }
  }

  @override
  Future<void> save(FarmData data) async {
    final prefs = await _prefs;
    await prefs.setString(dataKey, jsonEncode(data.toJson()));
  }
}

/// In-memory store used by tests and previews.
class MemoryFarmStore implements FarmStore {
  MemoryFarmStore([this._data]);

  FarmData? _data;
  int saveCount = 0;

  @override
  Future<FarmData?> load() async => _data;

  @override
  Future<void> save(FarmData data) async {
    _data = data;
    saveCount++;
  }
}
