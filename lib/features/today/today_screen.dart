import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/dates.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import '../runs/run.dart';
import '../runs/run_providers.dart';
import '../runs/run_store.dart';
import '../schedule/day_plan.dart';
import '../schedule/kind_style.dart';
import '../reminders/reminder_service.dart';
import '../reminders/reminders_sheet.dart';
import '../runs/runs_sheet.dart';
import 'minimal_card.dart';
import 'task_card.dart';
import 'task_sheet.dart';
import 'workout_checklist.dart';

class TodayScreen extends ConsumerWidget {
  const TodayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final run = ref.watch(activeRunProvider);
    if (run == null) return const SizedBox.shrink();
    final schedule = ref.watch(scheduleProvider);
    final dayIndex = ref.watch(viewedDayProvider);
    final todayIdx = todayIndexOf(run);
    final plan = buildDay(schedule, run.startDate, dayIndex);
    final c = context.c;

    final notStarted = todayIdx < 0;
    final finished = todayIdx >= schedule.totalDays;
    final isToday = dayIndex == todayIdx;

    final minimalOn = run.minimal.containsKey(dayIndex);
    final tracked = plan.trackable;
    final done = tracked
        .where((t) => statusOf(run, dayIndex, t.slot) == TaskStatus.done)
        .length;

    void go(int delta) {
      HapticFeedback.selectionClick();
      ref
          .read(selectedDayProvider.notifier)
          .set((dayIndex + delta).clamp(0, schedule.totalDays - 1));
    }

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Pressable(
                    haptic: true,
                    onTap: () => showRunsSheet(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              run.name.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                letterSpacing: 1,
                                fontWeight: FontWeight.w700,
                                color: c.textDim,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.unfold_more_rounded,
                            size: 16,
                            color: c.textDim,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              _navButton(
                c,
                ref.watch(remindersEnabledProvider)
                    ? Icons.notifications_active_rounded
                    : Icons.notifications_none_rounded,
                () => showRemindersSheet(context),
              ),
              _navButton(
                c,
                Icons.chevron_left_rounded,
                dayIndex > 0 ? () => go(-1) : null,
              ),
              _navButton(
                c,
                Icons.chevron_right_rounded,
                dayIndex < schedule.totalDays - 1 ? () => go(1) : null,
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            layoutBuilder: (current, previous) => Stack(
              alignment: Alignment.topLeft,
              children: [...previous, ?current],
            ),
            duration: Motion.base,
            switchInCurve: Motion.easeOut,
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween(
                  begin: const Offset(0, 0.06),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Column(
              key: ValueKey(dayIndex),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Day ${plan.dayNumber}',
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    height: 1.05,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${weekdayName(plan.date)}, ${fmtShort(plan.date)}'
                  '${isToday ? ' · Today' : ''}',
                  style: TextStyle(
                    fontSize: 16,
                    color: c.textDim,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _pill(
                c,
                'Month ${plan.phase.month} · ${plan.phase.theme}',
                c.accent,
              ),
              _pill(c, 'Week ${plan.weekNumber}', c.textDim),
            ],
          ),
          if (notStarted)
            _banner(
              c,
              Icons.hourglass_top_rounded,
              'Your run starts in ${-todayIdx} day${-todayIdx == 1 ? '' : 's'}.',
            ),
          if (finished)
            _banner(
              c,
              Icons.flag_rounded,
              'Run complete. Review it on the Progress tab.',
            ),
          if (!isToday && !notStarted && !finished)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Pressable(
                onTap: () => ref.read(selectedDayProvider.notifier).set(null),
                child: Text(
                  'Jump to today',
                  style: TextStyle(
                    color: c.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          const SizedBox(height: 20),
          if (schedule.minimumRoutine.isNotEmpty) ...[
            _MinimalToggle(
              on: minimalOn,
              onChanged: (v) => ref
                  .read(appDataProvider.notifier)
                  .setMinimalMode(run, dayIndex, v),
            ),
            const SizedBox(height: 16),
          ],
          if (minimalOn)
            MinimalCard(
              items: schedule.minimumRoutine,
              checked: run.minimal[dayIndex] ?? const {},
              onToggle: (i) => ref
                  .read(appDataProvider.notifier)
                  .toggleMinimalItem(run, dayIndex, i),
            )
          else ...[
            _DayProgress(done: done, total: tracked.length),
            const SizedBox(height: 20),
            for (final t in plan.tasks)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TaskCard(
                  task: t,
                  plan: plan,
                  status: statusOf(run, dayIndex, t.slot),
                  style: styleOfTask(schedule, t),
                  onTap: () => showTaskSheet(
                    context,
                    task: t,
                    plan: plan,
                    schedule: schedule,
                    extra: t.workoutKey == null
                        ? null
                        : WorkoutChecklist(
                            workoutKey: t.workoutKey!,
                            dayIndex: dayIndex,
                          ),
                  ),
                  onToggleDone: () => ref
                      .read(appDataProvider.notifier)
                      .setStatus(
                        run,
                        dayIndex,
                        t.slot,
                        statusOf(run, dayIndex, t.slot) == TaskStatus.done
                            ? null
                            : TaskStatus.done,
                      ),
                  onToggleSkip: () => ref
                      .read(appDataProvider.notifier)
                      .setStatus(
                        run,
                        dayIndex,
                        t.slot,
                        statusOf(run, dayIndex, t.slot) == TaskStatus.skipped
                            ? null
                            : TaskStatus.skipped,
                      ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Tap the circle to complete · long-press a card to skip.\n'
                'Skipping is fine: never double up the next day.',
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textDim, fontSize: 12, height: 1.5),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _navButton(AppColors c, IconData icon, VoidCallback? onTap) =>
      Pressable(
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: onTap == null ? c.line : c.text, size: 28),
        ),
      );

  Widget _pill(AppColors c, String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: color),
    ),
  );

  Widget _banner(AppColors c, IconData icon, String text) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: c.surface,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: c.line),
    ),
    child: Row(
      children: [
        Icon(icon, color: c.accent, size: 20),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: const TextStyle(height: 1.3))),
      ],
    ),
  );
}

class _DayProgress extends StatelessWidget {
  const _DayProgress({required this.done, required this.total});
  final int done, total;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final frac = total == 0 ? 0.0 : done / total;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Today's plan",
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            Text(
              '$done / $total',
              style: TextStyle(
                color: done == total && total > 0 ? c.success : c.textDim,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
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
              color: frac >= 1 ? c.success : c.accent,
            ),
          ),
        ),
      ],
    );
  }
}

class _MinimalToggle extends StatelessWidget {
  const _MinimalToggle({required this.on, required this.onChanged});
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      haptic: true,
      onTap: () => onChanged(!on),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: on ? c.accent : c.line),
        ),
        child: Row(
          children: [
            Icon(Icons.spa_rounded, size: 20, color: on ? c.accent : c.textDim),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                on ? 'Hard day mode is on' : 'Having a hard day?',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Switch(value: on, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}
