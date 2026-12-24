/// A farm supply or input item tracked in offline inventory.
class InventoryItem {
  const InventoryItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    this.minStock = 2,
  });

  static const List<String> categories = <String>[
    'Seeds',
    'Fertilizer',
    'Pesticide',
    'Fuel',
    'Tools',
  ];

  static const List<String> units = <String>['kg', 'L', 'bags', 'pcs'];

  final String id;
  final String name;
  final String category;
  final double quantity;
  final String unit;
  final double minStock;

  bool get isLowStock => quantity <= minStock;

  InventoryItem copyWith({double? quantity}) {
    return InventoryItem(
      id: id,
      name: name,
      category: category,
      quantity: quantity ?? this.quantity,
      unit: unit,
      minStock: minStock,
    );
  }

  factory InventoryItem.fromJson(Map<String, dynamic> json) {
    final rawQty = json['quantity'];
    final rawMin = json['minStock'];
    return InventoryItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Item',
      category: json['category'] as String? ?? 'Seeds',
      quantity: rawQty is num ? rawQty.toDouble().clamp(0, 1000000) : 0,
      unit: json['unit'] as String? ?? 'kg',
      minStock: rawMin is num ? rawMin.toDouble().clamp(0, 1000000) : 2,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'category': category,
        'quantity': quantity,
        'unit': unit,
        'minStock': minStock,
      };

  static const List<InventoryItem> seed = <InventoryItem>[
    InventoryItem(
      id: 'inv-paddy-seed',
      name: 'Paddy seed (ADT 43)',
      category: 'Seeds',
      quantity: 25,
      unit: 'kg',
      minStock: 10,
    ),
    InventoryItem(
      id: 'inv-urea',
      name: 'Neem-coated urea',
      category: 'Fertilizer',
      quantity: 1,
      unit: 'bags',
      minStock: 2,
    ),
    InventoryItem(
      id: 'inv-neem-oil',
      name: 'Cold-pressed neem oil',
      category: 'Pesticide',
      quantity: 3,
      unit: 'L',
      minStock: 1,
    ),
  ];

  @override
  bool operator ==(Object other) {
    return other is InventoryItem &&
        other.id == id &&
        other.name == name &&
        other.category == category &&
        other.quantity == quantity &&
        other.unit == unit &&
        other.minStock == minStock;
  }

  @override
  int get hashCode =>
      Object.hash(id, name, category, quantity, unit, minStock);
}
