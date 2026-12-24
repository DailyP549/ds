/// A scheduled piece of farm work that can be marked complete.
class FarmTask {
  const FarmTask({
    required this.id,
    required this.title,
    required this.detail,
    this.done = false,
  });

  final String id;
  final String title;
  final String detail;
  final bool done;

  FarmTask copyWith({bool? done}) {
    return FarmTask(
      id: id,
      title: title,
      detail: detail,
      done: done ?? this.done,
    );
  }

  factory FarmTask.fromJson(Map<String, dynamic> json) {
    return FarmTask(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Task',
      detail: json['detail'] as String? ?? '',
      done: json['done'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'detail': detail,
        'done': done,
      };

  /// Demo tasks shown on first launch, carried over from the Kotlin starter.
  static const List<FarmTask> seed = <FarmTask>[
    FarmTask(
      id: 'task-irrigate',
      title: 'Irrigate rice field',
      detail: 'Today · 6:00 AM',
    ),
    FarmTask(
      id: 'task-fertilizer',
      title: 'Apply organic fertilizer',
      detail: 'Tomorrow · 8:00 AM',
    ),
    FarmTask(
      id: 'task-inspect',
      title: 'Inspect tomato leaves',
      detail: 'Friday · 7:30 AM',
    ),
  ];

  @override
  bool operator ==(Object other) {
    return other is FarmTask &&
        other.id == id &&
        other.title == title &&
        other.detail == detail &&
        other.done == done;
  }

  @override
  int get hashCode => Object.hash(id, title, detail, done);

  @override
  String toString() => 'FarmTask($id, $title, done: $done)';
}
