/// Whether a finance entry adds to or subtracts from the farm balance.
enum EntryKind {
  income('Income'),
  expense('Expense');

  const EntryKind(this.label);

  final String label;

  static EntryKind fromJson(Object? value) {
    if (value is String) {
      for (final kind in EntryKind.values) {
        if (kind.name == value.toLowerCase()) return kind;
      }
    }
    return EntryKind.expense;
  }
}

/// A single farm income or expense record. Amounts are whole rupees.
class FinanceEntry {
  const FinanceEntry({
    required this.id,
    required this.title,
    required this.amount,
    required this.kind,
    this.category = 'General',
    this.cropName = 'General',
  });

  final String id;
  final String title;
  final int amount;
  final EntryKind kind;
  final String category;
  final String cropName;

  /// Categories available when adding a transaction.
  static const List<String> categories = <String>[
    'General',
    'Seeds',
    'Fertilizer',
    'Labour',
    'Equipment',
    'Irrigation',
    'Crop sale',
  ];

  bool get isIncome => kind == EntryKind.income;

  factory FinanceEntry.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'];
    final rawCategory = json['category'] as String?;
    final rawCrop = json['cropName'] as String?;
    return FinanceEntry(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Transaction',
      amount: rawAmount is num ? rawAmount.abs().toInt() : 0,
      kind: EntryKind.fromJson(json['kind']),
      category: (rawCategory == null || rawCategory.trim().isEmpty)
          ? 'General'
          : rawCategory.trim(),
      cropName: (rawCrop == null || rawCrop.trim().isEmpty)
          ? 'General'
          : rawCrop.trim(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'amount': amount,
        'kind': kind.name,
        'category': category,
        'cropName': cropName,
      };

  /// Demo transactions shown on first launch, carried over from the Kotlin starter.
  static const List<FinanceEntry> seed = <FinanceEntry>[
    FinanceEntry(
      id: 'entry-seeds',
      title: 'Seeds',
      amount: 1800,
      kind: EntryKind.expense,
      category: 'Seeds',
    ),
    FinanceEntry(
      id: 'entry-fertilizer',
      title: 'Fertilizer',
      amount: 2400,
      kind: EntryKind.expense,
      category: 'Fertilizer',
    ),
    FinanceEntry(
      id: 'entry-vegetable-sale',
      title: 'Vegetable sale',
      amount: 5200,
      kind: EntryKind.income,
      category: 'Crop sale',
    ),
  ];

  @override
  bool operator ==(Object other) {
    return other is FinanceEntry &&
        other.id == id &&
        other.title == title &&
        other.amount == amount &&
        other.kind == kind &&
        other.category == category &&
        other.cropName == cropName;
  }

  @override
  int get hashCode =>
      Object.hash(id, title, amount, kind, category, cropName);

  @override
  String toString() =>
      'FinanceEntry($id, $title, $amount, ${kind.name}, $category, $cropName)';
}
