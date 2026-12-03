import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:ninety/features/progress/stats.dart';
import 'package:ninety/features/runs/run.dart';
import 'package:ninety/features/schedule/day_plan.dart';
import 'package:ninety/features/schedule/schedule.dart';

void main() {
  final schedule = Schedule.parse(
    File('90_day_personal_development_schedule.json').readAsStringSync(),
  );

  group('schedule parsing', () {
    test('reads plan basics from the JSON', () {
      expect(schedule.totalDays, 90);
      expect(schedule.week.length, 7);
      expect(schedule.week.first.day, 'Monday');
      expect(schedule.phases.length, 3);
      expect(schedule.phases.map((p) => p.startOffset), [0, 28, 56]);
      expect(schedule.workouts['full_body_A']!.length, 5);
      expect(schedule.minimumRoutine.length, 3);
    });

    test('phase follows day index', () {
      expect(schedule.phaseForDay(0).month, 1);
      expect(schedule.phaseForDay(27).month, 1);
      expect(schedule.phaseForDay(28).month, 2);
      expect(schedule.phaseForDay(89).month, 3);
    });
  });

  group('day plan', () {
    test('weekday of the actual date picks the template', () {
      final monday = DateTime(2026, 11, 23);
      expect(
        buildDay(schedule, monday, 0).tasks.first.title,
        'Workout - Full Body A',
      );
      // Same schedule started on a Wednesday: day 1 is the Wednesday template.
      final wed = DateTime(2026, 11, 25);
      expect(
        buildDay(schedule, wed, 0).tasks.first.title,
        'Workout - Full Body B',
      );
    });

    test('daily reading added only when template lacks it', () {
      final monday = DateTime(2026, 11, 23);
      // Monday secondary is Reading -> no extra reading slot.
      expect(
        buildDay(schedule, monday, 0).tasks.any((t) => t.slot == Slot.reading),
        isFalse,
      );
      // Tuesday has Drawing -> reading slot appended.
      expect(
        buildDay(schedule, monday, 1).tasks.any((t) => t.slot == Slot.reading),
        isTrue,
      );
    });

    test('workout sessions resolve', () {
      final monday = DateTime(2026, 11, 23);
      expect(
        buildDay(schedule, monday, 0).tasks.first.workoutKey,
        'full_body_A',
      );
      expect(
        buildDay(schedule, monday, 2).tasks.first.workoutKey,
        'full_body_B',
      );
      expect(buildDay(schedule, monday, 1).tasks.first.workoutKey, isNull);
    });
  });

  group('run persistence', () {
    test('every field round-trips through JSON', () {
      final run = Run(
        id: '1',
        name: 'Test',
        startDate: DateTime(2026, 11, 23),
        status: {'0:main': TaskStatus.done, '1:secondary': TaskStatus.skipped},
        minimal: {
          3: {0, 2},
        },
        exercises: {'0:1'},
        weights: {'2026-11-23': 60.5},
        problems: {4: 2},
        planJson: '{"plan":1}',
      );
      final back = Run.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
      );
      expect(back.name, 'Test');
      expect(back.startDate, DateTime(2026, 11, 23));
      expect(back.status, run.status);
      expect(back.minimal[3], {0, 2});
      expect(back.exercises, {'0:1'});
      expect(back.weights['2026-11-23'], 60.5);
      expect(back.problems[4], 2);
      expect(back.planJson, '{"plan":1}');
    });

    test('copyWith keeps untouched fields', () {
      final run = Run(
        id: '1',
        name: 'A',
        startDate: DateTime(2026, 1, 1),
        exercises: {'0:0'},
        weights: {'x': 1},
        problems: {1: 1},
      ).copyWith(name: 'B');
      expect(run.exercises, {'0:0'});
      expect(run.weights, {'x': 1.0});
      expect(run.problems, {1: 1});
    });
  });

  test('weekly targets count completed tasks of that kind', () {
    final start = DateTime(2026, 11, 23); // Monday
    final run = Run(
      id: '1',
      name: 'T',
      startDate: start,
      status: {'0:main': TaskStatus.done, '2:main': TaskStatus.done},
    );
    final t = weeklyTargets(
      schedule,
      run,
      0,
    ).firstWhere((e) => e.label == 'Full-stack sessions');
    expect(t.done, 2);
    expect(t.target, 3);
  });
}
