import '../runs/run.dart';
import '../runs/run_providers.dart';
import '../schedule/day_plan.dart';
import '../schedule/schedule.dart';

/// A day with at least this score keeps the streak alive.
const keptThreshold = 0.5;

class RunStats {
  const RunStats({
    required this.elapsed,
    required this.consistency,
    required this.streak,
    required this.perfectDays,
    required this.tasksDone,
  });

  final int elapsed; // days up to and including today (capped)
  final double consistency; // average day score over elapsed days
  final int streak;
  final int perfectDays;
  final int tasksDone;
}

RunStats computeStats(Schedule s, Run run) {
  final today = todayIndexOf(run);
  final last = today.clamp(-1, s.totalDays - 1);
  final elapsed = last + 1;
  var sum = 0.0;
  var perfect = 0;
  final scores = <double>[];
  for (var d = 0; d <= last; d++) {
    final sc = dayScore(s, run, d);
    scores.add(sc);
    sum += sc;
    if (sc >= 1) perfect++;
  }
  // Streak: walk back from today; an unfinished today doesn't break it.
  var streak = 0;
  var i = scores.length - 1;
  if (i >= 0 && scores[i] < keptThreshold && today <= last) i--;
  for (; i >= 0 && scores[i] >= keptThreshold; i--) {
    streak++;
  }
  final done = run.status.values.where((v) => v == TaskStatus.done).length;
  return RunStats(
    elapsed: elapsed,
    consistency: elapsed == 0 ? 0 : sum / elapsed,
    streak: streak,
    perfectDays: perfect,
    tasksDone: done,
  );
}

class WeeklyTarget {
  const WeeklyTarget(this.label, this.done, this.target);
  final String label;
  final int done, target;
}

const _targetKinds = <String, (String, Set<ActivityKind>)>{
  'full_stack_development_sessions': (
    'Full-stack sessions',
    {ActivityKind.fullStack},
  ),
  'manual_coding_sessions': ('Manual coding', {ActivityKind.manualCoding}),
  'software_engineering_fundamentals_sessions': (
    'Fundamentals',
    {ActivityKind.fundamentals},
  ),
  'workouts': ('Workouts', {ActivityKind.workout}),
  'blender_sessions': ('Blender', {ActivityKind.blender}),
  'drawing_sessions': ('Drawing', {ActivityKind.drawing}),
  'reading_sessions': ('Reading', {ActivityKind.reading, ActivityKind.review}),
};

/// Progress against the JSON's weekly targets for the calendar week
/// (Mon-Sun) that contains [dayIndex].
List<WeeklyTarget> weeklyTargets(Schedule s, Run run, int dayIndex) {
  if (s.isGenerated) return _areaTargets(s, run, dayIndex);
  final date = buildDay(s, run.startDate, dayIndex).date;
  final from = dayIndex - (date.weekday - 1);
  final out = <WeeklyTarget>[];
  for (final e in s.weeklyTargets.entries) {
    final spec = _targetKinds[e.key];
    if (spec == null) continue;
    var done = 0;
    for (var d = from; d < from + 7; d++) {
      if (d < 0 || d >= s.totalDays) continue;
      for (final t in buildDay(s, run.startDate, d).tasks) {
        if (spec.$2.contains(t.kind) &&
            statusOf(run, d, t.slot) == TaskStatus.done) {
          done++;
        }
      }
    }
    out.add(WeeklyTarget(spec.$1, done, e.value));
  }
  return out;
}

/// Targets for generated plans: each chosen area's sessions per week, as laid
/// out in the weekly template, against what is done this calendar week.
List<WeeklyTarget> _areaTargets(Schedule s, Run run, int dayIndex) {
  final date = buildDay(s, run.startDate, dayIndex).date;
  final from = dayIndex - (date.weekday - 1);
  final out = <WeeklyTarget>[];
  for (final a in s.areas.values) {
    var planned = 0;
    for (final d in s.week) {
      if (d.morningArea == a.id) planned++;
      if (d.mainArea == a.id) planned++;
      if (d.secondaryArea == a.id) planned++;
    }
    var done = 0;
    for (var d = from; d < from + 7; d++) {
      if (d < 0 || d >= s.totalDays) continue;
      for (final t in buildDay(s, run.startDate, d).tasks) {
        if (t.areaId == a.id && statusOf(run, d, t.slot) == TaskStatus.done) {
          done++;
        }
      }
    }
    out.add(WeeklyTarget(a.name, done, planned));
  }
  return out;
}
