import 'package:flutter/material.dart';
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
  });

  final TaskItem task;
  final DayPlan plan;
  final TaskStatus? status;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = styleOf(task.kind);
    final done = status == TaskStatus.done;
    final skipped = status == TaskStatus.skipped;

    return Pressable(
      scale: 0.98,
      child: AnimatedContainer(
        duration: Motion.base,
        curve: Motion.easeOut,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: done ? c.success.withValues(alpha: 0.5) : c.line),
        ),
        child: Row(children: [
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
            child: Opacity(
              opacity: skipped ? 0.5 : 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    [if (task.time != null) task.time!, style.label].join(' · '),
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: c.textDim),
                  ),
                  const SizedBox(height: 3),
                  Text(task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                        decoration:
                            done ? TextDecoration.lineThrough : null,
                        decorationColor: c.textDim,
                      )),
                ],
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
