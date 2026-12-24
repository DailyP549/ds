import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../data/farm_store.dart';
import '../models/crop.dart';
import '../models/farm_data.dart';
import '../models/farm_task.dart';
import '../models/field_pin.dart';
import '../models/finance_entry.dart';
import '../models/inventory_item.dart';
import '../models/journal_entry.dart';

/// Holds all farm data in memory and persists a local snapshot after each change.
class FarmController extends ChangeNotifier {
  FarmController({FarmStore? store})
      : _store = store ?? SharedPreferencesFarmStore();

  final FarmStore _store;

  List<Crop> _crops = Crop.seed;
  List<FarmTask> _tasks = FarmTask.seed;
  List<FinanceEntry> _finances = FinanceEntry.seed;
  List<JournalEntry> _journal = JournalEntry.seed;
  List<InventoryItem> _inventory = InventoryItem.seed;
  List<FieldPin> _fieldPins = FieldPin.seed;
  ThemeMode _themeMode = ThemeMode.system;
  String _farmerName = FarmData.defaultFarmerName;
  String _location = FarmData.defaultLocation;
  String _language = FarmData.defaultLanguage;
  bool _isLoaded = false;
  bool _disposed = false;
  int _idCounter = 0;

  List<Crop> get crops => _crops;
  List<FarmTask> get tasks => _tasks;
  List<FinanceEntry> get finances => _finances;
  List<JournalEntry> get journal => _journal;
  List<InventoryItem> get inventory => _inventory;
  List<FieldPin> get fieldPins => _fieldPins;
  ThemeMode get themeMode => _themeMode;
  String get farmerName => _farmerName;
  String get location => _location;
  String get language => _language;
  bool get isLoaded => _isLoaded;

  int get pendingTaskCount => _tasks.where((task) => !task.done).length;

  int get completedTaskCount => _tasks.where((task) => task.done).length;

  int get lowStockCount => _inventory.where((item) => item.isLowStock).length;

  FarmTask? get nextPendingTask {
    for (final task in _tasks) {
      if (!task.done) return task;
    }
    return null;
  }

  int get totalIncome => _finances
      .where((entry) => entry.isIncome)
      .fold(0, (sum, entry) => sum + entry.amount);

  int get totalExpenses => _finances
      .where((entry) => !entry.isIncome)
      .fold(0, (sum, entry) => sum + entry.amount);

  int get netBalance => totalIncome - totalExpenses;

  /// Total expense amount grouped by category, sorted largest first.
  List<(String, int)> get expenseBreakdownByCategory {
    final totals = <String, int>{};
    for (final entry in _finances) {
      if (entry.isIncome) continue;
      totals[entry.category] = (totals[entry.category] ?? 0) + entry.amount;
    }
    final rows = totals.entries.map((e) => (e.key, e.value)).toList();
    rows.sort((a, b) => b.$2.compareTo(a.$2));
    return rows;
  }

  /// Net income minus expense for transactions tagged with [cropName].
  int netProfitForCrop(String cropName) {
    var net = 0;
    for (final entry in _finances) {
      if (entry.cropName.toLowerCase() != cropName.toLowerCase()) continue;
      net += entry.isIncome ? entry.amount : -entry.amount;
    }
    return net;
  }

  bool hasTransactionsForCrop(String cropName) {
    return _finances.any(
      (entry) => entry.cropName.toLowerCase() == cropName.toLowerCase(),
    );
  }

  /// Loads the saved snapshot, or keeps seed data when none exists.
  Future<void> load() async {
    FarmData? data;
    try {
      data = await _store.load();
    } catch (_) {
      data = null;
    }
    if (_disposed) return;
    if (data != null) {
      _crops = List<Crop>.unmodifiable(data.crops);
      _tasks = List<FarmTask>.unmodifiable(data.tasks);
      _finances = List<FinanceEntry>.unmodifiable(data.finances);
      _journal = List<JournalEntry>.unmodifiable(data.journal);
      _inventory = List<InventoryItem>.unmodifiable(data.inventory);
      _fieldPins = List<FieldPin>.unmodifiable(data.fieldPins);
      _themeMode = data.themeMode;
      _farmerName = data.farmerName;
      _location = data.location;
      _language = data.language;
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> addCrop({
    required String name,
    required String area,
    String planted = '',
    String stage = 'Newly planted',
  }) async {
    final trimmedName = name.trim();
    final trimmedArea = area.trim();
    if (trimmedName.isEmpty || trimmedArea.isEmpty) return;
    final trimmedPlanted = planted.trim();
    final crop = Crop(
      id: _newId('crop'),
      name: trimmedName,
      area: trimmedArea,
      planted: trimmedPlanted.isEmpty ? 'Not specified' : trimmedPlanted,
      stage: stage,
    );
    _crops = List<Crop>.unmodifiable(<Crop>[..._crops, crop]);
    notifyListeners();
    await _persist();
  }

  Future<void> updateCrop({
    required String id,
    required String name,
    required String area,
    required String planted,
    required String stage,
  }) async {
    final index = _crops.indexWhere((crop) => crop.id == id);
    final trimmedName = name.trim();
    final trimmedArea = area.trim();
    if (index == -1 || trimmedName.isEmpty || trimmedArea.isEmpty) return;
    final trimmedPlanted = planted.trim();
    final updated = <Crop>[..._crops];
    updated[index] = updated[index].copyWith(
      name: trimmedName,
      area: trimmedArea,
      planted: trimmedPlanted.isEmpty ? 'Not specified' : trimmedPlanted,
      stage: stage,
    );
    _crops = List<Crop>.unmodifiable(updated);
    notifyListeners();
    await _persist();
  }

  Future<void> updateCropStage(String id, String stage) async {
    final index = _crops.indexWhere((crop) => crop.id == id);
    if (index == -1 || _crops[index].stage == stage) return;
    final updated = <Crop>[..._crops];
    updated[index] = updated[index].copyWith(stage: stage);
    _crops = List<Crop>.unmodifiable(updated);
    notifyListeners();
    await _persist();
  }

  Future<(int, Crop)?> deleteCrop(String id) async {
    final index = _crops.indexWhere((crop) => crop.id == id);
    if (index == -1) return null;
    final removed = _crops[index];
    final updated = <Crop>[..._crops]..removeAt(index);
    _crops = List<Crop>.unmodifiable(updated);
    notifyListeners();
    await _persist();
    return (index, removed);
  }

  Future<void> restoreCrop(int index, Crop crop) async {
    final updated = <Crop>[..._crops];
    final safeIndex = index.clamp(0, updated.length);
    updated.insert(safeIndex, crop);
    _crops = List<Crop>.unmodifiable(updated);
    notifyListeners();
    await _persist();
  }

  Future<void> addTask({
    required String title,
    String detail = '',
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty) return;
    final trimmedDetail = detail.trim();
    final task = FarmTask(
      id: _newId('task'),
      title: trimmedTitle,
      detail: trimmedDetail.isEmpty ? 'Scheduled' : trimmedDetail,
    );
    _tasks = List<FarmTask>.unmodifiable(<FarmTask>[task, ..._tasks]);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return;
    final updated = <FarmTask>[..._tasks];
    final task = updated[index];
    updated[index] = task.copyWith(done: !task.done);
    _tasks = List<FarmTask>.unmodifiable(updated);
    notifyListeners();
    await _persist();
  }

  Future<(int, FarmTask)?> deleteTask(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index == -1) return null;
    final removed = _tasks[index];
    final updated = <FarmTask>[..._tasks]..removeAt(index);
    _tasks = List<FarmTask>.unmodifiable(updated);
    notifyListeners();
    await _persist();
    return (index, removed);
  }

  Future<void> restoreTask(int index, FarmTask task) async {
    final updated = <FarmTask>[..._tasks];
    final safeIndex = index.clamp(0, updated.length);
    updated.insert(safeIndex, task);
    _tasks = List<FarmTask>.unmodifiable(updated);
    notifyListeners();
    await _persist();
  }

  Future<void> addFinanceEntry({
    required String title,
    required int amount,
    required EntryKind kind,
    String category = 'General',
    String cropName = 'General',
  }) async {
    final trimmedTitle = title.trim();
    if (trimmedTitle.isEmpty || amount <= 0) return;
    final trimmedCategory = category.trim();
    final trimmedCrop = cropName.trim();
    final entry = FinanceEntry(
      id: _newId('entry'),
      title: trimmedTitle,
      amount: amount,
      kind: kind,
      category: trimmedCategory.isEmpty ? 'General' : trimmedCategory,
      cropName: trimmedCrop.isEmpty ? 'General' : trimmedCrop,
    );
    _finances = List<FinanceEntry>.unmodifiable(<FinanceEntry>[
      entry,
      ..._finances,
    ]);
    notifyListeners();
    await _persist();
  }

  Future<(int, FinanceEntry)?> deleteFinanceEntry(String id) async {
    final index = _finances.indexWhere((entry) => entry.id == id);
    if (index == -1) return null;
    final removed = _finances[index];
    final updated = <FinanceEntry>[..._finances]..removeAt(index);
    _finances = List<FinanceEntry>.unmodifiable(updated);
    notifyListeners();
    await _persist();
    return (index, removed);
  }

  Future<void> restoreFinanceEntry(int index, FinanceEntry entry) async {
    final updated = <FinanceEntry>[..._finances];
    final safeIndex = index.clamp(0, updated.length);
    updated.insert(safeIndex, entry);
    _finances = List<FinanceEntry>.unmodifiable(updated);
    notifyListeners();
    await _persist();
  }

  Future<void> addJournalEntry({
    required String date,
    required String note,
    String crop = 'General',
    String tag = 'Observation',
  }) async {
    final trimmedNote = note.trim();
    if (trimmedNote.isEmpty) return;
    final entry = JournalEntry(
      id: _newId('journal'),
      date: date.trim().isEmpty ? 'Today' : date.trim(),
      note: trimmedNote,
      crop: crop.trim().isEmpty ? 'General' : crop.trim(),
      tag: tag.trim().isEmpty ? 'Observation' : tag.trim(),
    );
    _journal = List<JournalEntry>.unmodifiable(<JournalEntry>[
      entry,
      ..._journal,
    ]);
    notifyListeners();
    await _persist();
  }

  Future<(int, JournalEntry)?> deleteJournalEntry(String id) async {
    final index = _journal.indexWhere((entry) => entry.id == id);
    if (index == -1) return null;
    final removed = _journal[index];
    final updated = <JournalEntry>[..._journal]..removeAt(index);
    _journal = List<JournalEntry>.unmodifiable(updated);
    notifyListeners();
    await _persist();
    return (index, removed);
  }

  Future<void> restoreJournalEntry(int index, JournalEntry entry) async {
    final updated = <JournalEntry>[..._journal];
    final safeIndex = index.clamp(0, updated.length);
    updated.insert(safeIndex, entry);
    _journal = List<JournalEntry>.unmodifiable(updated);
    notifyListeners();
    await _persist();
  }

  Future<void> addInventoryItem({
    required String name,
    required String category,
    required double quantity,
    required String unit,
    double minStock = 2,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty || quantity < 0) return;
    final item = InventoryItem(
      id: _newId('inv'),
      name: trimmedName,
      category: category,
      quantity: quantity,
      unit: unit,
      minStock: minStock < 0 ? 0 : minStock,
    );
    _inventory = List<InventoryItem>.unmodifiable(<InventoryItem>[
      item,
      ..._inventory,
    ]);
    notifyListeners();
    await _persist();
  }

  Future<void> adjustInventoryQty(String id, double delta) async {
    final index = _inventory.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final current = _inventory[index];
    final nextQty = (current.quantity + delta).clamp(0.0, 1000000.0);
    if (nextQty == current.quantity) return;
    final updated = <InventoryItem>[..._inventory];
    updated[index] = current.copyWith(quantity: nextQty);
    _inventory = List<InventoryItem>.unmodifiable(updated);
    notifyListeners();
    await _persist();
  }

  Future<(int, InventoryItem)?> deleteInventoryItem(String id) async {
    final index = _inventory.indexWhere((item) => item.id == id);
    if (index == -1) return null;
    final removed = _inventory[index];
    final updated = <InventoryItem>[..._inventory]..removeAt(index);
    _inventory = List<InventoryItem>.unmodifiable(updated);
    notifyListeners();
    await _persist();
    return (index, removed);
  }

  Future<void> restoreInventoryItem(int index, InventoryItem item) async {
    final updated = <InventoryItem>[..._inventory];
    final safeIndex = index.clamp(0, updated.length);
    updated.insert(safeIndex, item);
    _inventory = List<InventoryItem>.unmodifiable(updated);
    notifyListeners();
    await _persist();
  }

  Future<void> addFieldPin({
    required String label,
    required double latitude,
    required double longitude,
    String crop = 'General',
    String note = '',
  }) async {
    final trimmedLabel = label.trim();
    if (trimmedLabel.isEmpty) return;
    final pin = FieldPin(
      id: _newId('pin'),
      label: trimmedLabel,
      latitude: latitude.clamp(-90.0, 90.0),
      longitude: longitude.clamp(-180.0, 180.0),
      crop: crop.trim().isEmpty ? 'General' : crop.trim(),
      note: note.trim(),
    );
    _fieldPins = List<FieldPin>.unmodifiable(<FieldPin>[..._fieldPins, pin]);
    notifyListeners();
    await _persist();
  }

  Future<(int, FieldPin)?> deleteFieldPin(String id) async {
    final index = _fieldPins.indexWhere((pin) => pin.id == id);
    if (index == -1) return null;
    final removed = _fieldPins[index];
    final updated = <FieldPin>[..._fieldPins]..removeAt(index);
    _fieldPins = List<FieldPin>.unmodifiable(updated);
    notifyListeners();
    await _persist();
    return (index, removed);
  }

  Future<void> restoreFieldPin(int index, FieldPin pin) async {
    final updated = <FieldPin>[..._fieldPins];
    final safeIndex = index.clamp(0, updated.length);
    updated.insert(safeIndex, pin);
    _fieldPins = List<FieldPin>.unmodifiable(updated);
    notifyListeners();
    await _persist();
  }

  /// Exports all finance transactions as CSV text.
  String exportFinancesCsv() {
    String escape(String value) {
      if (value.contains(',') || value.contains('"') || value.contains('\n')) {
        return '"${value.replaceAll('"', '""')}"';
      }
      return value;
    }

    final buffer = StringBuffer('Type,Category,Crop,Description,Amount (INR)\n');
    for (final entry in _finances) {
      buffer.writeln(
        '${entry.kind.label},${escape(entry.category)},'
        '${escape(entry.cropName)},${escape(entry.title)},${entry.amount}',
      );
    }
    return buffer.toString();
  }

  Future<void> updateProfile({
    required String farmerName,
    required String location,
    required String language,
  }) async {
    final nextName = farmerName.trim().isEmpty
        ? FarmData.defaultFarmerName
        : farmerName.trim();
    final nextLocation = location.trim().isEmpty
        ? FarmData.defaultLocation
        : location.trim();
    final nextLanguage = language.trim().isEmpty
        ? FarmData.defaultLanguage
        : language.trim();
    if (nextName == _farmerName &&
        nextLocation == _location &&
        nextLanguage == _language) {
      return;
    }
    _farmerName = nextName;
    _location = nextLocation;
    _language = nextLanguage;
    notifyListeners();
    await _persist();
  }

  /// Returns a formatted JSON backup of all local farm data.
  String exportJson() => const JsonEncoder.withIndent('  ').convert(
        _snapshot().toJson(),
      );

  /// Restores farm data from a JSON backup string. Returns false if invalid.
  Future<bool> importJson(String raw) async {
    try {
      final decoded = jsonDecode(raw.trim());
      if (decoded is! Map) return false;
      final data = FarmData.fromJson(Map<String, dynamic>.from(decoded));
      _crops = List<Crop>.unmodifiable(data.crops);
      _tasks = List<FarmTask>.unmodifiable(data.tasks);
      _finances = List<FinanceEntry>.unmodifiable(data.finances);
      _journal = List<JournalEntry>.unmodifiable(data.journal);
      _inventory = List<InventoryItem>.unmodifiable(data.inventory);
      _fieldPins = List<FieldPin>.unmodifiable(data.fieldPins);
      _themeMode = data.themeMode;
      _farmerName = data.farmerName;
      _location = data.location;
      _language = data.language;
      notifyListeners();
      await _persist();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> resetToDemoData() async {
    _crops = Crop.seed;
    _tasks = FarmTask.seed;
    _finances = FinanceEntry.seed;
    _journal = JournalEntry.seed;
    _inventory = InventoryItem.seed;
    _fieldPins = FieldPin.seed;
    _farmerName = FarmData.defaultFarmerName;
    _location = FarmData.defaultLocation;
    _language = FarmData.defaultLanguage;
    notifyListeners();
    await _persist();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _persist();
  }

  FarmData _snapshot() => FarmData(
        crops: _crops,
        tasks: _tasks,
        finances: _finances,
        journal: _journal,
        inventory: _inventory,
        fieldPins: _fieldPins,
        themeMode: _themeMode,
        farmerName: _farmerName,
        location: _location,
        language: _language,
      );

  Future<void> _persist() async {
    try {
      await _store.save(_snapshot());
    } catch (_) {
      // Keep the in-memory state usable even if local storage is unavailable.
    }
  }

  String _newId(String prefix) {
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
