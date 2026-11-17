import '../../core/dates.dart';
import '../runs/run.dart';
import '../runs/run_providers.dart';
import '../schedule/day_plan.dart';
import '../schedule/schedule.dart';

class Reminder {
  const Reminder({
    required this.id,
    required this.at,
    required this.title,
    required this.body,
  });

  final int id;
  final DateTime at;
  final String title, body;
}

/// Keywords locating each slot's time in the schedule's standard routine.
const _slotKeyword = {
  Slot.morning: 'morning activity',
  Slot.main: 'main learning',
  Slot.secondary: 'secondary activity',
  Slot.reading: 'reading',
};

/// Start time (hour, minute) for a slot, taken from the schedule's
/// standard weekday routine. Weekend tasks reuse the same slot times.
(int, int)? slotTime(Schedule s, Slot slot) {
  final key = _slotKeyword[slot]!;
  for (final r in s.routine) {
    if (r.activity.toLowerCase().contains(key)) {
      final m = RegExp(r'^(\d{1,2}):(\d{2})').firstMatch(r.time);
      if (m != null) return (int.parse(m.group(1)!), int.parse(m.group(2)!));
    }
  }
  return null;
}

/// Reminders for tasks still pending, from [now] over the next [horizonDays].
/// Done/skipped tasks, rest slots and hard-day-mode days are left out.
List<Reminder> planReminders(
  Schedule s,
  Run run,
  DateTime now, {
  int horizonDays = 14,
}) {
  final out = <Reminder>[];
  final today = daysBetween(run.startDate, dateOnly(now));
  for (var d = today; d < today + horizonDays; d++) {
    if (d < 0 || d >= s.totalDays) continue;
    if (run.minimal.containsKey(d)) continue;
    final plan = buildDay(s, run.startDate, d);
    for (final t in plan.trackable) {
      if (statusOf(run, d, t.slot) != null) continue;
      final time = slotTime(s, t.slot);
      if (time == null) continue;
      final at = DateTime(
        plan.date.year,
        plan.date.month,
        plan.date.day,
        time.$1,
        time.$2,
      );
      if (!at.isAfter(now)) continue;
      final hh = time.$1.toString().padLeft(2, '0');
      final mm = time.$2.toString().padLeft(2, '0');
      out.add(
        Reminder(
          id: d * 10 + t.slot.index,
          at: at,
          title: t.title,
          body: 'Day ${plan.dayNumber} · $hh:$mm. Show up, even small counts.',
        ),
      );
    }
  }
  return out;
}
