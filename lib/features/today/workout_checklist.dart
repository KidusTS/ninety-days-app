import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import '../runs/run_providers.dart';
import '../runs/run_store.dart';
import '../schedule/schedule.dart';

/// Exercise-by-exercise checklist for a gym session.
class WorkoutChecklist extends ConsumerWidget {
  const WorkoutChecklist({
    super.key,
    required this.workoutKey,
    required this.dayIndex,
  });

  final String workoutKey;
  final int dayIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final run = ref.watch(activeRunProvider);
    final s = ref.watch(scheduleProvider);
    final exercises = s.workouts[workoutKey] ?? const <Exercise>[];
    if (run == null) return const SizedBox.shrink();
    final doneCount = [
      for (var i = 0; i < exercises.length; i++)
        if (run.exercises.contains('$dayIndex:$i')) i,
    ].length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surfaceHigh,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                workoutKey == 'full_body_A' ? 'Full Body A' : 'Full Body B',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                '$doneCount / ${exercises.length}',
                style: TextStyle(
                  color: CategoryColors.workout,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          Text(
            s.workoutDuration,
            style: TextStyle(color: c.textDim, fontSize: 13),
          ),
          const SizedBox(height: 6),
          for (var i = 0; i < exercises.length; i++)
            Pressable(
              onTap: () {
                HapticFeedback.lightImpact();
                ref
                    .read(appDataProvider.notifier)
                    .toggleExercise(run, dayIndex, i);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    _box(c, run.exercises.contains('$dayIndex:$i')),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        exercises[i].name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          decoration: run.exercises.contains('$dayIndex:$i')
                              ? TextDecoration.lineThrough
                              : null,
                          decorationColor: c.textDim,
                        ),
                      ),
                    ),
                    Text(
                      '${exercises[i].sets} × ${exercises[i].reps}',
                      style: TextStyle(color: c.textDim, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 6),
          Text(
            s.workoutProgression,
            style: TextStyle(color: c.textDim, fontSize: 12.5, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _box(AppColors c, bool on) => AnimatedContainer(
    duration: Motion.fast,
    curve: Motion.easeOut,
    width: 24,
    height: 24,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      color: on ? CategoryColors.workout : Colors.transparent,
      border: Border.all(color: on ? CategoryColors.workout : c.line, width: 2),
    ),
    child: on
        ? const Icon(Icons.check_rounded, size: 16, color: Colors.white)
        : null,
  );
}
