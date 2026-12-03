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
    this.minimal = const {},
    this.exercises = const {},
    this.weights = const {},
    this.problems = const {},
    this.planJson,
  });

  final String id;
  final String name;
  final DateTime startDate;

  /// `dayIndex:slot` maps to status. Absent means pending.
  final Map<String, TaskStatus> status;

  /// Days switched to the minimum routine -> indices of ticked items.
  final Map<int, Set<int>> minimal;

  /// Checked-off exercises as `dayIndex:exerciseIndex`.
  final Set<String> exercises;

  /// Body weight in kg by ISO date.
  final Map<String, double> weights;

  /// Coding problems solved, by day index.
  final Map<int, int> problems;

  /// A generated plan as schedule JSON; null means the original preset plan.
  final String? planJson;

  Run copyWith({
    String? name,
    Map<String, TaskStatus>? status,
    Map<int, Set<int>>? minimal,
    Set<String>? exercises,
    Map<String, double>? weights,
    Map<int, int>? problems,
  }) => Run(
    id: id,
    name: name ?? this.name,
    startDate: startDate,
    status: status ?? this.status,
    minimal: minimal ?? this.minimal,
    exercises: exercises ?? this.exercises,
    weights: weights ?? this.weights,
    problems: problems ?? this.problems,
    planJson: planJson,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'start': isoDate(startDate),
    'status': {for (final e in status.entries) e.key: e.value.name},
    'minimal': {for (final e in minimal.entries) '${e.key}': e.value.toList()},
    'exercises': exercises.toList(),
    if (planJson != null) 'plan': planJson,
    'weights': weights,
    'problems': {for (final e in problems.entries) '${e.key}': e.value},
  };

  factory Run.fromJson(Map<String, dynamic> j) => Run(
    id: j['id'] as String,
    name: j['name'] as String,
    startDate: DateTime.parse(j['start'] as String),
    status: {
      for (final e in ((j['status'] ?? {}) as Map).entries)
        e.key as String: TaskStatus.values.byName(e.value as String),
    },
    minimal: {
      for (final e in ((j['minimal'] ?? {}) as Map).entries)
        int.parse(e.key as String): Set<int>.from(e.value as List),
    },
    exercises: Set<String>.from((j['exercises'] ?? const []) as List),
    planJson: j['plan'] as String?,
    weights: {
      for (final e in ((j['weights'] ?? {}) as Map).entries)
        e.key as String: (e.value as num).toDouble(),
    },
    problems: {
      for (final e in ((j['problems'] ?? {}) as Map).entries)
        int.parse(e.key as String): e.value as int,
    },
  );
}
