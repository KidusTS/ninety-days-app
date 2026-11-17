import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:ninety/features/reminders/reminder_plan.dart';
import 'package:ninety/features/runs/run.dart';
import 'package:ninety/features/schedule/day_plan.dart';
import 'package:ninety/features/schedule/schedule.dart';

void main() {
  final s = Schedule.parse(
    File('90_day_personal_development_schedule.json').readAsStringSync(),
  );
  final start = DateTime(2026, 11, 23); // Monday
  final run = Run(id: '1', name: 'T', startDate: start);

  test('slot times come from the routine', () {
    expect(slotTime(s, Slot.morning), (6, 45));
    expect(slotTime(s, Slot.main), (19, 0));
    expect(slotTime(s, Slot.secondary), (20, 30));
  });

  test('only future, pending tasks are planned', () {
    // Monday 8:00: morning workout already passed, main + secondary remain.
    final r = planReminders(s, run, DateTime(2026, 11, 23, 8), horizonDays: 1);
    expect(r.map((e) => e.at.hour), [19, 20]);
  });

  test('done and skipped tasks are not reminded', () {
    final r2 = run.copyWith(
      status: {'0:main': TaskStatus.done, '0:secondary': TaskStatus.skipped},
    );
    expect(
      planReminders(s, r2, DateTime(2026, 11, 23, 8), horizonDays: 1),
      isEmpty,
    );
  });

  test('hard-day mode silences the day; ids are unique', () {
    final r2 = run.copyWith(minimal: {0: <int>{}});
    expect(
      planReminders(s, r2, DateTime(2026, 11, 23, 8), horizonDays: 1),
      isEmpty,
    );
    final all = planReminders(s, run, DateTime(2026, 11, 22));
    expect(all.map((e) => e.id).toSet().length, all.length);
  });
}
