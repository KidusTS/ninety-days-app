import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/dates.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import '../runs/run_providers.dart';
import '../runs/run_store.dart';

/// All days of the run in a weekday-aligned grid, grouped by phase.
class JourneyScreen extends ConsumerWidget {
  const JourneyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final run = ref.watch(activeRunProvider);
    if (run == null) return const SizedBox.shrink();
    final s = ref.watch(scheduleProvider);
    final c = context.c;
    final todayIdx = todayIndexOf(run);
    final end = addDays(run.startDate, s.totalDays - 1);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const Text(
            'Journey',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${fmtShort(run.startDate)} → ${fmtDate(end)}',
            style: TextStyle(color: c.textDim, fontSize: 15),
          ),
          const SizedBox(height: 20),
          for (var i = 0; i < s.phases.length; i++) ...[
            _PhaseGrid(
              title: 'Month ${s.phases[i].month} · ${s.phases[i].theme}',
              from: s.phases[i].startOffset,
              to: i + 1 < s.phases.length
                  ? s.phases[i + 1].startOffset
                  : s.totalDays,
              todayIdx: todayIdx,
              startWeekday: run.startDate.weekday,
              onOpen: (d) {
                HapticFeedback.selectionClick();
                ref.read(selectedDayProvider.notifier).set(d);
                ref.read(tabIndexProvider.notifier).set(0);
              },
              score: (d) => dayScore(s, run, d),
            ),
            const SizedBox(height: 24),
          ],
          const _Legend(),
        ],
      ),
    );
  }
}

class _PhaseGrid extends StatelessWidget {
  const _PhaseGrid({
    required this.title,
    required this.from,
    required this.to,
    required this.todayIdx,
    required this.startWeekday,
    required this.onOpen,
    required this.score,
  });

  final String title;
  final int from, to, todayIdx, startWeekday;
  final ValueChanged<int> onOpen;
  final double Function(int) score;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    // Blank cells so columns line up with real weekdays (Mon..Sun).
    final lead = (startWeekday - 1 + from) % 7;
    const heads = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (final h in heads)
              Expanded(
                child: Center(
                  child: Text(
                    h,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: c.textDim,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          children: [
            for (var i = 0; i < lead; i++) const SizedBox.shrink(),
            for (var d = from; d < to; d++)
              _DayCell(
                number: d + 1,
                isToday: d == todayIdx,
                isFuture: d > todayIdx,
                score: score(d),
                onTap: () => onOpen(d),
              ),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.number,
    required this.isToday,
    required this.isFuture,
    required this.score,
    required this.onTap,
  });

  final int number;
  final bool isToday, isFuture;
  final double score;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final Color bg;
    final Color fg;
    if (score >= 1) {
      bg = c.success;
      fg = Colors.white;
    } else if (score > 0) {
      bg = c.accent.withValues(alpha: 0.25 + 0.5 * score);
      fg = c.text;
    } else {
      bg = c.surface;
      fg = isFuture ? c.textDim : c.text;
    }
    return Pressable(
      onTap: onTap,
      scale: 0.92,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.easeOut,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isToday ? c.accent : c.line,
            width: isToday ? 2 : 1,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: fg,
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    Widget dot(Color col, String t) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: col,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(t, style: TextStyle(color: c.textDim, fontSize: 12)),
      ],
    );
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        dot(c.success, 'All done'),
        dot(c.accent.withValues(alpha: 0.5), 'Partly'),
        dot(c.surface, 'Open'),
      ],
    );
  }
}
