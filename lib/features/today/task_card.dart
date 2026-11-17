import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import '../runs/run.dart';
import '../schedule/day_plan.dart';
import '../schedule/kind_style.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.plan,
    required this.status,
    required this.accent,
    required this.onToggleDone,
    required this.onToggleSkip,
    required this.onTap,
  });

  final TaskItem task;
  final DayPlan plan;
  final TaskStatus? status;
  final Color accent;
  final VoidCallback onToggleDone;
  final VoidCallback onToggleSkip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = styleOf(task.kind);
    final done = status == TaskStatus.done;
    final skipped = status == TaskStatus.skipped;

    return Pressable(
      scale: 0.98,
      onTap: onTap,
      onLongPress: onToggleSkip,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.easeOut,
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: done ? c.success.withValues(alpha: 0.5) : c.line,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(style.icon, color: accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: AnimatedOpacity(
                duration: Motion.base,
                opacity: skipped ? 0.5 : 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        if (task.time != null) task.time!,
                        style.label,
                        if (skipped) 'Skipped',
                      ].join(' · '),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.textDim,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                        decoration: done ? TextDecoration.lineThrough : null,
                        decorationColor: c.textDim,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (!task.isRest)
              Pressable(
                scale: 0.88,
                onTap: () {
                  HapticFeedback.lightImpact();
                  onToggleDone();
                },
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: Center(
                    child: _Check(done: done, skipped: skipped),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.done, required this.skipped});
  final bool done, skipped;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return AnimatedContainer(
      duration: Motion.fast,
      curve: Motion.easeOut,
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? c.success : Colors.transparent,
        border: Border.all(
          color: done ? c.success : (skipped ? c.textDim : c.line),
          width: 2,
        ),
      ),
      child: AnimatedScale(
        scale: done || skipped ? 1 : 0.5,
        duration: Motion.fast,
        curve: Motion.easeOut,
        child: AnimatedOpacity(
          duration: Motion.fast,
          opacity: done || skipped ? 1 : 0,
          child: Icon(
            done ? Icons.check_rounded : Icons.remove_rounded,
            size: 18,
            color: done ? Colors.white : c.textDim,
          ),
        ),
      ),
    );
  }
}
