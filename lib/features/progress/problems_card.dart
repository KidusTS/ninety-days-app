import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import '../runs/run.dart';
import '../runs/run_providers.dart';
import '../runs/run_store.dart';
import '../schedule/schedule.dart';

/// Counts coding problems solved, against the plan's monthly and overall goals.
class ProblemsCard extends ConsumerWidget {
  const ProblemsCard({super.key, required this.run, required this.schedule});
  final Run run;
  final Schedule schedule;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final today = todayIndexOf(run).clamp(0, schedule.totalDays - 1);
    final phase = schedule.phaseForDay(today);

    final total = run.problems.values.fold<int>(0, (a, b) => a + b);
    final month = run.problems.entries
        .where((e) => schedule.phaseForDay(e.key).month == phase.month)
        .fold<int>(0, (a, e) => a + e.value);
    final todayCount = run.problems[today] ?? 0;

    final monthTarget = _range(
      phase.sections['manual_coding']?.items.firstWhere(
            (i) => i.toLowerCase().startsWith('target problems'),
            orElse: () => '',
          ) ??
          '',
    );
    final overall = _range(
      schedule.successTargets.firstWhere(
        (t) => t.toLowerCase().contains('coding problems'),
        orElse: () => '',
      ),
    );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.psychology_alt_rounded,
                      color: CategoryColors.code,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Problems solved',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  '$total${overall == null ? '' : ' / $overall'}',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Month ${phase.month}: $month'
                  '${monthTarget == null ? '' : ' / $monthTarget'}',
                  style: TextStyle(color: c.textDim, fontSize: 13),
                ),
              ],
            ),
          ),
          _Stepper(
            value: todayCount,
            onMinus: () =>
                ref.read(appDataProvider.notifier).addProblems(run, today, -1),
            onPlus: () =>
                ref.read(appDataProvider.notifier).addProblems(run, today, 1),
          ),
        ],
      ),
    );
  }

  /// First "a-b" range in [text], if any.
  String? _range(String text) =>
      RegExp(r'\d+\s*-\s*\d+').firstMatch(text)?.group(0)?.replaceAll(' ', '');
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });
  final int value;
  final VoidCallback onMinus, onPlus;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget btn(IconData i, VoidCallback f, bool primary) => Pressable(
      scale: 0.88,
      onTap: () {
        HapticFeedback.lightImpact();
        f();
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: primary ? c.accent : c.surfaceHigh,
          shape: BoxShape.circle,
        ),
        child: Icon(i, color: primary ? Colors.white : c.text),
      ),
    );
    return Column(
      children: [
        btn(Icons.add_rounded, onPlus, true),
        const SizedBox(height: 6),
        Text(
          'Today $value',
          style: TextStyle(
            color: c.textDim,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        btn(Icons.remove_rounded, onMinus, false),
      ],
    );
  }
}
