import '../../core/dates.dart';

/// Completion state of a single task.
enum TaskStatus { done, skipped }

/// A "run" (container): the same fixed schedule, started on its own date.
class Run {
  const Run({
    required this.id,
    required this.name,
    required this.startDate,
    this.status = const {},
  });

  final String id;
  final String name;
  final DateTime startDate;

  /// `dayIndex:slot` maps to status. Absent means pending.
  final Map<String, TaskStatus> status;

  Run copyWith({String? name, Map<String, TaskStatus>? status}) => Run(
        id: id,
        name: name ?? this.name,
        startDate: startDate,
        status: status ?? this.status,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'start': isoDate(startDate),
        'status': {for (final e in status.entries) e.key: e.value.name},
      };

  factory Run.fromJson(Map<String, dynamic> j) => Run(
        id: j['id'] as String,
        name: j['name'] as String,
        startDate: DateTime.parse(j['start'] as String),
        status: {
          for (final e in ((j['status'] ?? {}) as Map).entries)
            e.key as String:
                TaskStatus.values.byName(e.value as String),
        },
      );
}
