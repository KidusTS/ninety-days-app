import 'package:flutter/material.dart';
import '../../core/theme.dart';
import '../schedule/day_plan.dart';
import '../schedule/kind_style.dart';
import '../schedule/schedule.dart';

/// Bottom sheet with this month's focus for the tapped task.
Future<void> showTaskSheet(
  BuildContext context, {
  required TaskItem task,
  required DayPlan plan,
  required Schedule schedule,
  Widget? extra,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.c.surface,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) =>
        TaskSheet(task: task, plan: plan, schedule: schedule, extra: extra),
  );
}

class TaskSheet extends StatelessWidget {
  const TaskSheet({
    super.key,
    required this.task,
    required this.plan,
    required this.schedule,
    this.extra,
  });

  final TaskItem task;
  final DayPlan plan;
  final Schedule schedule;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final style = styleOfTask(schedule, task);
    final key = task.areaId ?? Schedule.sectionFor[task.kind];
    final section = key == null ? null : plan.phase.sections[key];

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (_, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 32),
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: style.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(style.icon, color: style.color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      style.label.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: c.textDim,
                      ),
                    ),
                    Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (extra != null) ...[extra!, const SizedBox(height: 20)],
          if ((task.kind == ActivityKind.reading ||
                  task.kind == ActivityKind.review) &&
              plan.phase.book.isNotEmpty)
            _block(context, 'Current book', [
              '${plan.phase.book} — ${plan.phase.bookAuthor}',
              if (schedule.readingTarget != null) schedule.readingTarget!,
            ], style.color),
          if (section != null && section.items.isNotEmpty)
            _block(
              context,
              'Month ${plan.phase.month} focus · ${plan.phase.theme}',
              section.items,
              style.color,
            ),
          if (task.kind == ActivityKind.rest &&
              schedule.workoutRecovery.isNotEmpty)
            _block(context, 'Recovery', [
              schedule.workoutRecovery,
            ], style.color),
        ],
      ),
    );
  }

  Widget _block(
    BuildContext context,
    String title,
    List<String> items,
    Color color,
  ) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          for (final i in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 7, right: 10),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      i,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.4,
                        color: c.text,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
