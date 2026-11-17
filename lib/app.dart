import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'features/home/shell.dart';
import 'features/runs/run_store.dart';

class NinetyApp extends ConsumerWidget {
  const NinetyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            systemNavigationBarIconBrightness:
                dark ? Brightness.light : Brightness.dark,
          ),
          child: child!,
        );
      },
      home: hasRun ? const Shell() : const _EmptyHome(),
    );
  }
}

/// Replaced by the create-run flow.
class _EmptyHome extends StatelessWidget {
  const _EmptyHome();
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('No runs yet')));
}
