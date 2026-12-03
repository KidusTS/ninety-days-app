import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../runs/run_providers.dart';
import '../runs/run_store.dart';
import 'problems_card.dart';
import 'stats.dart';
import 'weight_card.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final run = ref.watch(activeRunProvider);
    if (run == null) return const SizedBox.shrink();
    final s = ref.watch(scheduleProvider);
    final c = context.c;
    final stats = computeStats(s, run);
    final today = todayIndexOf(run).clamp(0, s.totalDays - 1);
    final targets = weeklyTargets(s, run, today);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const Text(
            'Progress',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 20),
          _Hero(stats: stats, total: s.totalDays),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Tile(
                  icon: Icons.local_fire_department_rounded,
                  color: CategoryColors.workout,
                  value: '${stats.streak}',
                  label: 'Day streak',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Tile(
                  icon: Icons.verified_rounded,
                  color: c.success,
                  value: '${stats.perfectDays}',
                  label: 'Perfect days',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _Tile(
                  icon: Icons.task_alt_rounded,
                  color: c.accent,
                  value: '${stats.tasksDone}',
                  label: 'Tasks done',
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Text(
            'This week',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Targets from your plan',
            style: TextStyle(color: c.textDim, fontSize: 13),
          ),
          const SizedBox(height: 14),
          for (final t in targets) _TargetRow(t: t),
          if (s.trackWeight) ...[
            const SizedBox(height: 14),
            WeightCard(run: run),
          ],
          if (s.trackProblems) ...[
            const SizedBox(height: 14),
            ProblemsCard(run: run, schedule: s),
          ],
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.stats, required this.total});
  final RunStats stats;
  final int total;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.line),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            height: 104,
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: stats.consistency),
              duration: Motion.slow,
              curve: Motion.easeOut,
              builder: (_, v, _) => CustomPaint(
                painter: _RingPainter(v, c.accent, c.surfaceHigh),
                child: Center(
                  child: Text(
                    '${(v * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Consistency',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Day ${stats.elapsed.clamp(0, total)} of $total.\n'
                  'Aim for 70-80%, not perfection.',
                  style: TextStyle(color: c.textDim, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.value, this.color, this.track);
  final double value;
  final Color color, track;

  @override
  void paint(Canvas canvas, Size size) {
    const w = 10.0;
    final r = (Offset.zero & size).deflate(w / 2);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, base..color = track);
    canvas.drawArc(
      r,
      -math.pi / 2,
      math.pi * 2 * value.clamp(0, 1),
      false,
      base..color = color,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });
  final IconData icon;
  final Color color;
  final String value, label;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          Text(label, style: TextStyle(color: c.textDim, fontSize: 12)),
        ],
      ),
    );
  }
}

class _TargetRow extends StatelessWidget {
  const _TargetRow({required this.t});
  final WeeklyTarget t;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final frac = t.target == 0 ? 0.0 : (t.done / t.target).clamp(0.0, 1.0);
    final met = t.done >= t.target;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                '${t.done} / ${t.target}',
                style: TextStyle(
                  color: met ? c.success : c.textDim,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: frac),
              duration: Motion.slow,
              curve: Motion.easeOut,
              builder: (_, v, _) => LinearProgressIndicator(
                value: v,
                minHeight: 8,
                backgroundColor: c.surfaceHigh,
                color: met ? c.success : c.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
