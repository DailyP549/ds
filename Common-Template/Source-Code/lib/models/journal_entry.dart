/// A dated farm observation or activity log entry.
class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.date,
    required this.note,
    this.crop = 'General',
    this.tag = 'Observation',
  });

  static const List<String> tags = <String>[
    'Observation',
    'Irrigation',
    'Fertilizer',
    'Pest check',
    'Harvest',
  ];

  final String id;
  final String date;
  final String note;
  final String crop;
  final String tag;

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    final rawCrop = json['crop'] as String?;
    final rawTag = json['tag'] as String?;
    return JournalEntry(
      id: json['id'] as String? ?? '',
      date: json['date'] as String? ?? '',
      note: json['note'] as String? ?? '',
      crop: (rawCrop == null || rawCrop.trim().isEmpty)
          ? 'General'
          : rawCrop.trim(),
      tag: (rawTag == null || rawTag.trim().isEmpty)
          ? 'Observation'
          : rawTag.trim(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'date': date,
        'note': note,
        'crop': crop,
        'tag': tag,
      };

  static const List<JournalEntry> seed = <JournalEntry>[
    JournalEntry(
      id: 'journal-rice-water',
      date: '22 Dec 2026',
      crop: 'Rice',
      tag: 'Irrigation',
      note: 'Maintained shallow standing water across the east paddy plot.',
    ),
    JournalEntry(
      id: 'journal-tomato-check',
      date: '20 Dec 2026',
      crop: 'Tomato',
      tag: 'Pest check',
      note: 'Checked lower leaves; healthy growth with no visible leaf miners.',
    ),
  ];

  @override
  bool operator ==(Object other) {
    return other is JournalEntry &&
        other.id == id &&
        other.date == date &&
        other.note == note &&
        other.crop == crop &&
        other.tag == tag;
  }

  @override
  int get hashCode => Object.hash(id, date, note, crop, tag);
}
