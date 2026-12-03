import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:ninety/features/plan/catalog.dart';
import 'package:ninety/features/progress/stats.dart';
import 'package:ninety/features/runs/run.dart';
import 'package:ninety/features/plan/plan_generator.dart';
import 'package:ninety/features/schedule/day_plan.dart';
import 'package:ninety/features/schedule/schedule.dart';

void main() {
  final catalog = Catalog.parse(
    File('assets/catalog/focus_areas.json').readAsStringSync(),
  );
  List<AreaChoice> pick(Map<String, int> m) => [
    for (final e in m.entries) AreaChoice(catalog.byId(e.key), e.value),
  ];

  test('catalog is well formed', () {
    expect(catalog.areas.length, greaterThanOrEqualTo(10));
    for (final a in catalog.areas) {
      expect(catalog.categories.containsKey(a.category), isTrue, reason: a.id);
      expect(['morning', 'main', 'secondary'], contains(a.slot));
      expect(a.phases.length, 3, reason: a.id);
      expect(a.defaultSessions, lessThanOrEqualTo(a.maxSessions));
    }
  });

  test('every requested session is placed, never twice a day', () {
    final choices = pick({
      'programming': 3,
      'strength': 3,
      'reading': 5,
      'drawing': 2,
    });
    final (grid, unplaced) = layoutWeek(choices);
    expect(unplaced, 0);
    for (final c in choices) {
      final days = [
        for (var d = 0; d < 7; d++)
          if (grid.hasArea(d, c.area.id)) d,
      ];
      expect(days.length, c.sessions, reason: c.area.id);
    }
  });

  test('over-capacity requests report unplaced sessions', () {
    final choices = pick({
      'programming': 6,
      'language': 7,
      'exam_study': 6,
      'music': 7,
      'reading': 7,
      'writing': 7,
      'strength': 5,
    });
    final (_, unplaced) = layoutWeek(choices);
    expect(unplaced, greaterThan(0));
  });

  test('generated JSON parses into a working schedule', () {
    final g = generatePlan(
      pick({'programming': 3, 'strength': 3, 'reading': 4}),
    );
    final s = Schedule.parse(g.json);
    expect(s.isGenerated, isTrue);
    expect(s.totalDays, 90);
    expect(s.phases.map((p) => p.startOffset), [0, 28, 56]);
    expect(s.minimumRoutine.length, 3);
    expect(s.trackWeight, isTrue);
    expect(s.trackProblems, isTrue);
    expect(s.readingTarget, isNull);

    final start = DateTime(2026, 11, 23);
    var programming = 0;
    for (var d = 0; d < 7; d++) {
      programming += buildDay(
        s,
        start,
        d,
      ).tasks.where((t) => t.areaId == 'programming').length;
    }
    expect(programming, 3);
  });

  test('weekly targets follow the chosen areas', () {
    final g = generatePlan(pick({'programming': 3, 'reading': 4}));
    final s = Schedule.parse(g.json);
    final start = DateTime(2026, 11, 23); // Monday
    final base = Run(id: '1', name: 'T', startDate: start);
    final t0 = weeklyTargets(s, base, 0);
    expect(t0.map((e) => e.label), ['Programming', 'Reading']);
    expect(t0.map((e) => e.target), [3, 4]);
    expect(t0.every((e) => e.done == 0), isTrue);

    // Mark every Programming task of week 1 done.
    final status = <String, TaskStatus>{};
    for (var d = 0; d < 7; d++) {
      for (final task in buildDay(s, start, d).tasks) {
        if (task.areaId == 'programming') {
          status['$d:${task.slot.name}'] = TaskStatus.done;
        }
      }
    }
    final t1 = weeklyTargets(s, base.copyWith(status: status), 0);
    expect(t1.first.done, 3);
  });
}
