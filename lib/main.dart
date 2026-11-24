import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'features/plan/catalog.dart';
import 'features/runs/run_store.dart';
import 'features/schedule/schedule.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final prefs = await SharedPreferences.getInstance();
  final schedule = await Schedule.load();
  final catalog = await Catalog.load();
  runApp(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        presetScheduleProvider.overrideWithValue(schedule),
        catalogProvider.overrideWithValue(catalog),
      ],
      child: const NinetyApp(),
    ),
  );
}
