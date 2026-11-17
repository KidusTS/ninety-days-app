import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../guide/guide_screen.dart';
import '../journey/journey_screen.dart';
import '../progress/progress_screen.dart';
import '../runs/run_providers.dart';
import '../today/today_screen.dart';

class Shell extends ConsumerWidget {
  const Shell({super.key});

  static const _pages = <Widget>[
    TodayScreen(),
    JourneyScreen(),
    ProgressScreen(),
    GuideScreen(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(tabIndexProvider);
    return Scaffold(
      body: IndexedStack(index: index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: context.c.line)),
        ),
        child: NavigationBar(
          selectedIndex: index,
          animationDuration: Motion.base,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (i) {
            HapticFeedback.selectionClick();
            ref.read(tabIndexProvider.notifier).set(i);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.today_outlined),
              selectedIcon: Icon(Icons.today_rounded),
              label: 'Today',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Journey',
            ),
            NavigationDestination(
              icon: Icon(Icons.insights_outlined),
              selectedIcon: Icon(Icons.insights_rounded),
              label: 'Progress',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Guide',
            ),
          ],
        ),
      ),
    );
  }
}
