import '../../core/dates.dart';
import 'schedule.dart';

enum Slot { morning, main, secondary, reading }

class TaskItem {
  const TaskItem({
    required this.slot,
    required this.title,
    required this.kind,
    this.areaId,
    this.time,
    this.workoutKey,
  });

  final Slot slot;
  final String title;
  final ActivityKind kind;

  /// Focus-area id in generated plans; null in the original plan.
  final String? areaId;
  final String? time;

  /// Key into Schedule.workouts when this task is a gym session.
  final String? workoutKey;

  bool get isRest => kind == ActivityKind.rest;
}

class DayPlan {
  const DayPlan({
    required this.dayIndex,
    required this.date,
    required this.phase,
    required this.tasks,
  });

  final int dayIndex; // 0-based
  final DateTime date;
  final Phase phase;
  final List<TaskItem> tasks;

  int get dayNumber => dayIndex + 1;
  int get weekNumber => dayIndex ~/ 7 + 1;

  /// Rest tasks are not tracked as obligations.
  List<TaskItem> get trackable => tasks.where((t) => !t.isRest).toList();
}

String? _timeFor(Schedule s, String keyword) {
  for (final r in s.routine) {
    if (r.activity.toLowerCase().contains(keyword)) return r.time;
  }
  return null;
}

/// Builds the plan for [dayIndex] of a run that begins on [start].
/// Weekday decides the daily template; day index decides the phase.
DayPlan buildDay(Schedule s, DateTime start, int dayIndex) {
  final date = addDays(start, dayIndex);
  final wp = s.week[date.weekday - 1];
  final weekday = date.weekday <= 5;
  // Calendar-aligned week counter so Fri/Sat alternate predictably.
  final weekIdx = (dayIndex + (start.weekday - 1)) ~/ 7;

  ActivityKind kindOf(String text, String? areaId) =>
      areaId != null ? ActivityKind.custom : classifyActivity(text);

  String? workoutKey(String morning) {
    final m = morning.toLowerCase();
    if (!m.contains('workout') || s.workouts.isEmpty) return null;
    if (m.contains('full body a') && !m.contains('/')) return 'full_body_A';
    if (m.contains('full body b') && !m.contains('/')) return 'full_body_B';
    final friIsA = weekIdx.isEven;
    if (m.contains('alternate')) return friIsA ? 'full_body_A' : 'full_body_B';
    return friIsA ? 'full_body_B' : 'full_body_A'; // optional Saturday
  }

  final tasks = <TaskItem>[
    TaskItem(
      slot: Slot.morning,
      title: wp.morning,
      kind: kindOf(wp.morning, wp.morningArea),
      areaId: wp.morningArea,
      time: weekday ? _timeFor(s, 'morning activity') : null,
      workoutKey: wp.morningArea == null ? workoutKey(wp.morning) : null,
    ),
    TaskItem(
      slot: Slot.main,
      title: wp.main,
      kind: kindOf(wp.main, wp.mainArea),
      areaId: wp.mainArea,
      time: weekday ? _timeFor(s, 'main learning') : null,
    ),
    TaskItem(
      slot: Slot.secondary,
      title: wp.secondary,
      kind: kindOf(wp.secondary, wp.secondaryArea),
      areaId: wp.secondaryArea,
      time: weekday ? _timeFor(s, 'secondary activity') : null,
    ),
  ];

  // Daily reading habit, unless the day's template already includes reading.
  final hasReading = [
    wp.morning,
    wp.main,
    wp.secondary,
  ].any((t) => t.toLowerCase().contains('reading'));
  final phase = s.phaseForDay(dayIndex);
  if (!hasReading && s.readingTarget != null) {
    tasks.add(
      TaskItem(
        slot: Slot.reading,
        title: 'Reading · ${s.readingTarget}',
        kind: ActivityKind.reading,
        time: weekday ? _timeFor(s, 'reading') : null,
      ),
    );
  }
  return DayPlan(dayIndex: dayIndex, date: date, phase: phase, tasks: tasks);
}
