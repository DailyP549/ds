/// A crop growing on the farm.
class Crop {
  const Crop({
    required this.id,
    required this.name,
    required this.area,
    required this.planted,
    required this.stage,
  });

  final String id;
  final String name;
  final String area;
  final String planted;
  final String stage;

  Crop copyWith({String? name, String? area, String? planted, String? stage}) {
    return Crop(
      id: id,
      name: name ?? this.name,
      area: area ?? this.area,
      planted: planted ?? this.planted,
      stage: stage ?? this.stage,
    );
  }

  factory Crop.fromJson(Map<String, dynamic> json) {
    return Crop(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Crop',
      area: json['area'] as String? ?? '',
      planted: json['planted'] as String? ?? 'Not specified',
      stage: json['stage'] as String? ?? 'Newly planted',
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'name': name,
        'area': area,
        'planted': planted,
        'stage': stage,
      };

  /// Standard growth stages shown when adding or updating a crop.
  static const List<String> stages = <String>[
    'Newly planted',
    'Vegetative',
    'Flowering',
    'Harvest ready',
  ];

  /// Demo crops shown on first launch, carried over from the Kotlin starter.
  static const List<Crop> seed = <Crop>[
    Crop(
      id: 'crop-rice',
      name: 'Rice',
      area: '2.5 acres',
      planted: '10 Dec 2026',
      stage: 'Vegetative',
    ),
    Crop(
      id: 'crop-tomato',
      name: 'Tomato',
      area: '0.8 acres',
      planted: '02 Dec 2026',
      stage: 'Flowering',
    ),
  ];

  @override
  bool operator ==(Object other) {
    return other is Crop &&
        other.id == id &&
        other.name == name &&
        other.area == area &&
        other.planted == planted &&
        other.stage == stage;
  }

  @override
  int get hashCode => Object.hash(id, name, area, planted, stage);

  @override
  String toString() => 'Crop($id, $name, $area, $planted, $stage)';
}
