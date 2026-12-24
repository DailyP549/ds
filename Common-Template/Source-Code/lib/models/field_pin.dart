/// A saved GPS pin marking a farm plot or landmark on the map.
class FieldPin {
  const FieldPin({
    required this.id,
    required this.label,
    required this.latitude,
    required this.longitude,
    this.crop = 'General',
    this.note = '',
  });

  final String id;
  final String label;
  final double latitude;
  final double longitude;
  final String crop;
  final String note;

  factory FieldPin.fromJson(Map<String, dynamic> json) {
    final rawLat = json['latitude'];
    final rawLng = json['longitude'];
    final rawCrop = json['crop'] as String?;
    return FieldPin(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? 'Plot',
      latitude: rawLat is num ? rawLat.toDouble().clamp(-90.0, 90.0) : 13.0827,
      longitude:
          rawLng is num ? rawLng.toDouble().clamp(-180.0, 180.0) : 80.2707,
      crop: (rawCrop == null || rawCrop.trim().isEmpty)
          ? 'General'
          : rawCrop.trim(),
      note: json['note'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'label': label,
        'latitude': latitude,
        'longitude': longitude,
        'crop': crop,
        'note': note,
      };

  /// Sample Chennai-region plot markers carried alongside the starter crops.
  static const List<FieldPin> seed = <FieldPin>[
    FieldPin(
      id: 'pin-east-paddy',
      label: 'East paddy plot',
      latitude: 13.0827,
      longitude: 80.2707,
      crop: 'Rice',
      note: '2.5 acres · Main irrigation channel on north edge',
    ),
    FieldPin(
      id: 'pin-tomato-bed',
      label: 'Tomato block',
      latitude: 13.0852,
      longitude: 80.2738,
      crop: 'Tomato',
      note: '0.8 acres · Drip lines installed',
    ),
  ];

  @override
  bool operator ==(Object other) {
    return other is FieldPin &&
        other.id == id &&
        other.label == label &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.crop == crop &&
        other.note == note;
  }

  @override
  int get hashCode =>
      Object.hash(id, label, latitude, longitude, crop, note);
}
