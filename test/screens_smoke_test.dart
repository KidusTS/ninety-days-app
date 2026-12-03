import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ninety/core/dates.dart';
import 'package:ninety/core/theme.dart';
import 'package:ninety/features/guide/guide_screen.dart';
import 'package:ninety/features/journey/journey_screen.dart';
import 'package:ninety/features/plan/catalog.dart';
import 'package:ninety/features/plan/plan_generator.dart';
import 'package:ninety/features/progress/progress_screen.dart';
import 'package:ninety/features/runs/run.dart';
import 'package:ninety/features/runs/run_store.dart';
import 'package:ninety/features/schedule/schedule.dart';
import 'package:ninety/features/today/today_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Renders every main tab for a given plan so a crash on any of them
/// (like a bad type cast on optional sections) fails the build.
Future<void> _pumpAll(
  WidgetTester tester, {
  required Schedule preset,
  String? planJson,
}) async {
  final run = Run(
    id: '1',
    name: 'Test',
    startDate: dateOnly(DateTime.now()),
    planJson: planJson,
  );
  SharedPreferences.setMockInitialValues({
    'app_data_v1': jsonEncode({
      'runs': [run.toJson()],
      'active': '1',
    }),
  });
  final prefs = await SharedPreferences.getInstance();

  for (final screen in <Widget>[
    const TodayScreen(),
    const JourneyScreen(),
    const ProgressScreen(),
    const GuideScreen(),
  ]) {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          prefsProvider.overrideWithValue(prefs),
          presetScheduleProvider.overrideWithValue(preset),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(body: screen),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull, reason: '${screen.runtimeType}');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final preset = Schedule.parse(
    File('90_day_personal_development_schedule.json').readAsStringSync(),
  );
  final catalog = Catalog.parse(
    File('assets/catalog/focus_areas.json').readAsStringSync(),
  );

  testWidgets('all tabs render for the original plan', (tester) async {
    await _pumpAll(tester, preset: preset);
  });

  testWidgets('all tabs render for a generated plan', (tester) async {
    final plan = generatePlan([
      AreaChoice(catalog.byId('programming'), 3),
      AreaChoice(catalog.byId('strength'), 3),
      AreaChoice(catalog.byId('reading'), 5),
    ]);
    await _pumpAll(tester, preset: preset, planJson: plan.json);
  });

  testWidgets('all tabs render for a plan with no trackers', (tester) async {
    final plan = generatePlan([AreaChoice(catalog.byId('drawing'), 2)]);
    await _pumpAll(tester, preset: preset, planJson: plan.json);
  });
}
