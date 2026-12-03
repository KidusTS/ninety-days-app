import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../schedule/day_plan.dart';
import '../schedule/schedule.dart';
import 'run.dart';

/// Overridden in main() once async resources are loaded.
final prefsProvider = Provider<SharedPreferences>(
  (_) => throw UnimplementedError(),
);

/// The original bundled plan (overridden in main()).
final presetScheduleProvider = Provider<Schedule>(
  (_) => throw UnimplementedError(),
);

/// Schedule of the active run: its own generated plan, else the preset.
final scheduleProvider = Provider<Schedule>((ref) {
  final json = ref.watch(appDataProvider.select((d) => d.active?.planJson));
  return json == null
      ? ref.watch(presetScheduleProvider)
      : Schedule.parse(json);
});

class AppData {
  const AppData({this.runs = const [], this.activeId});
  final List<Run> runs;
  final String? activeId;

  Run? get active {
    for (final r in runs) {
      if (r.id == activeId) return r;
    }
    return runs.isEmpty ? null : runs.first;
  }
}

final appDataProvider = NotifierProvider<AppDataNotifier, AppData>(
  AppDataNotifier.new,
);

class AppDataNotifier extends Notifier<AppData> {
  static const _key = 'app_data_v1';

  @override
  AppData build() {
    final raw = ref.read(prefsProvider).getString(_key);
    if (raw == null) return const AppData();
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      return AppData(
        runs: [for (final r in j['runs'] as List) Run.fromJson(r)],
        activeId: j['active'] as String?,
      );
    } catch (_) {
      return const AppData();
    }
  }

  void _commit(AppData next) {
    state = next;
    ref
        .read(prefsProvider)
        .setString(
          _key,
          jsonEncode({
            'runs': [for (final r in next.runs) r.toJson()],
            'active': next.activeId,
          }),
        );
  }

  Run addRun(String name, DateTime start, {String? planJson}) {
    final run = Run(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name,
      startDate: start,
      planJson: planJson,
    );
    _commit(AppData(runs: [...state.runs, run], activeId: run.id));
    return run;
  }

  void setActive(String id) => _commit(AppData(runs: state.runs, activeId: id));

  void deleteRun(String id) {
    final runs = state.runs.where((r) => r.id != id).toList();
    _commit(
      AppData(
        runs: runs,
        activeId: state.activeId == id
            ? (runs.isEmpty ? null : runs.first.id)
            : state.activeId,
      ),
    );
  }

  void updateRun(Run run) => _commit(
    AppData(
      runs: [for (final r in state.runs) r.id == run.id ? run : r],
      activeId: state.activeId,
    ),
  );

  /// Sets (or clears, when [s] is null) the status of one task.
  void setStatus(Run run, int dayIndex, Slot slot, TaskStatus? s) {
    final key = '$dayIndex:${slot.name}';
    final map = Map<String, TaskStatus>.from(run.status);
    if (s == null) {
      map.remove(key);
    } else {
      map[key] = s;
    }
    updateRun(run.copyWith(status: map));
  }

  /// Switches a day to (or back from) the minimum routine.
  void setMinimalMode(Run run, int dayIndex, bool on) {
    final map = Map<int, Set<int>>.from(run.minimal);
    if (on) {
      map.putIfAbsent(dayIndex, () => <int>{});
    } else {
      map.remove(dayIndex);
    }
    updateRun(run.copyWith(minimal: map));
  }

  void toggleMinimalItem(Run run, int dayIndex, int item) {
    final map = Map<int, Set<int>>.from(run.minimal);
    final set = Set<int>.from(map[dayIndex] ?? const <int>{});
    set.contains(item) ? set.remove(item) : set.add(item);
    map[dayIndex] = set;
    updateRun(run.copyWith(minimal: map));
  }

  void toggleExercise(Run run, int dayIndex, int exercise) {
    final key = '$dayIndex:$exercise';
    final set = Set<String>.from(run.exercises);
    set.contains(key) ? set.remove(key) : set.add(key);
    updateRun(run.copyWith(exercises: set));
  }

  /// Logs (or, with null [kg], removes) a weight for [isoDate].
  void setWeight(Run run, String isoDate, double? kg) {
    final map = Map<String, double>.from(run.weights);
    if (kg == null) {
      map.remove(isoDate);
    } else {
      map[isoDate] = kg;
    }
    updateRun(run.copyWith(weights: map));
  }

  /// Adjusts the solved-problem count for a day (never below zero).
  void addProblems(Run run, int dayIndex, int delta) {
    final map = Map<int, int>.from(run.problems);
    final next = (map[dayIndex] ?? 0) + delta;
    if (next <= 0) {
      map.remove(dayIndex);
    } else {
      map[dayIndex] = next;
    }
    updateRun(run.copyWith(problems: map));
  }
}
