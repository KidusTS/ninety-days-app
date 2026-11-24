import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'features/home/shell.dart';
import 'features/plan/plan_choice_screen.dart';
import 'features/reminders/reminder_service.dart';
import 'features/runs/run_store.dart';
import 'features/splash/splash_gate.dart';

class NinetyApp extends ConsumerStatefulWidget {
  const NinetyApp({super.key});

  @override
  ConsumerState<NinetyApp> createState() => _NinetyAppState();
}

class _NinetyAppState extends ConsumerState<NinetyApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _sync());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  void _sync() => ref.read(reminderServiceProvider).sync();

  @override
  Widget build(BuildContext context) {
    // Keep reminders in step with progress and the on/off setting.
    ref.listen(appDataProvider, (_, _) => _sync());
    ref.listen(remindersEnabledProvider, (_, _) => _sync());
    final hasRun = ref.watch(appDataProvider.select((d) => d.runs.isNotEmpty));
    return MaterialApp(
      title: '90 Days',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      builder: (context, child) {
        final dark = Theme.of(context).brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            systemNavigationBarColor: context.c.surface,
            statusBarIconBrightness: dark ? Brightness.light : Brightness.dark,
            systemNavigationBarIconBrightness: dark
                ? Brightness.light
                : Brightness.dark,
          ),
          child: SplashGate(child: child!),
        );
      },
      home: hasRun ? const Shell() : const PlanChoiceScreen(firstRun: true),
    );
  }
}
