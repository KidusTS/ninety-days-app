import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/dates.dart';
import '../schedule/day_plan.dart';
import 'run.dart';
import '../schedule/schedule.dart';
import 'run_store.dart';

final activeRunProvider = Provider<Run?>(
  (ref) => ref.watch(appDataProvider).active,
);

/// Which day of the active run is being viewed. Null follows today.
class SelectedDay extends Notifier<int?> {
  @override
  int? build() => null;
  void set(int? v) => state = v;
}

final selectedDayProvider = NotifierProvider<SelectedDay, int?>(
  SelectedDay.new,
);

/// Day index of "today" relative to the run start (negative = not started).
int todayIndexOf(Run run) =>
    daysBetween(run.startDate, dateOnly(DateTime.now()));

/// The viewed day, clamped into [0, totalDays-1].
final viewedDayProvider = Provider<int>((ref) {
  final run = ref.watch(activeRunProvider);
  final total = ref.watch(scheduleProvider).totalDays;
  final sel = ref.watch(selectedDayProvider);
  if (run == null) return 0;
  return (sel ?? todayIndexOf(run)).clamp(0, total - 1);
});

String statusKey(int dayIndex, Slot slot) => '$dayIndex:${slot.name}';

TaskStatus? statusOf(Run run, int dayIndex, Slot slot) =>
    run.status[statusKey(dayIndex, slot)];

/// Completion of a day in [0, 1]. On hard days the minimum routine counts:
/// any ticked item earns at least half credit.
double dayScore(Schedule s, Run run, int dayIndex) {
  final min = run.minimal[dayIndex];
  if (min != null && s.minimumRoutine.isNotEmpty) {
    if (min.isEmpty) return 0;
    return 0.5 + 0.5 * min.length / s.minimumRoutine.length;
  }
  final tracked = buildDay(s, run.startDate, dayIndex).trackable;
  if (tracked.isEmpty) return 0;
  final done = tracked
      .where((t) => statusOf(run, dayIndex, t.slot) == TaskStatus.done)
      .length;
  return done / tracked.length;
}

class TabIndex extends Notifier<int> {
  @override
  int build() => 0;
  void set(int v) => state = v;
}

final tabIndexProvider = NotifierProvider<TabIndex, int>(TabIndex.new);
