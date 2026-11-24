import 'package:flutter/material.dart';
import '../../core/theme.dart';
import 'day_plan.dart';
import 'schedule.dart';

class KindStyle {
  const KindStyle(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;
}

KindStyle styleOf(ActivityKind k) => switch (k) {
  ActivityKind.fullStack => const KindStyle(
    'Build',
    Icons.code_rounded,
    CategoryColors.code,
  ),
  ActivityKind.manualCoding => const KindStyle(
    'Problem solving',
    Icons.psychology_alt_rounded,
    CategoryColors.code,
  ),
  ActivityKind.fundamentals => const KindStyle(
    'Fundamentals',
    Icons.account_tree_rounded,
    CategoryColors.code,
  ),
  ActivityKind.blender => const KindStyle(
    'Blender',
    Icons.view_in_ar_rounded,
    CategoryColors.creative,
  ),
  ActivityKind.drawing => const KindStyle(
    'Drawing',
    Icons.brush_rounded,
    CategoryColors.creative,
  ),
  ActivityKind.workout => const KindStyle(
    'Workout',
    Icons.fitness_center_rounded,
    CategoryColors.workout,
  ),
  ActivityKind.rest => const KindStyle(
    'Recovery',
    Icons.self_improvement_rounded,
    CategoryColors.rest,
  ),
  ActivityKind.reading => const KindStyle(
    'Reading',
    Icons.auto_stories_rounded,
    CategoryColors.reading,
  ),
  ActivityKind.social => const KindStyle(
    'Social',
    Icons.groups_rounded,
    CategoryColors.social,
  ),
  ActivityKind.review => const KindStyle(
    'Review',
    Icons.fact_check_rounded,
    CategoryColors.reading,
  ),
  ActivityKind.custom => const KindStyle(
    'Focus',
    Icons.star_rounded,
    CategoryColors.code,
  ),
};

const _areaIcons = <String, IconData>{
  'code': Icons.code_rounded,
  'translate': Icons.translate_rounded,
  'school': Icons.school_rounded,
  'rocket': Icons.rocket_launch_rounded,
  'edit': Icons.edit_rounded,
  'brush': Icons.brush_rounded,
  'music': Icons.music_note_rounded,
  'cube': Icons.view_in_ar_rounded,
  'fitness': Icons.fitness_center_rounded,
  'run': Icons.directions_run_rounded,
  'yoga': Icons.self_improvement_rounded,
  'book': Icons.auto_stories_rounded,
  'spa': Icons.spa_rounded,
  'groups': Icons.groups_rounded,
};

IconData iconForArea(String key) => _areaIcons[key] ?? Icons.star_rounded;

Color colorForCategory(String category) => switch (category) {
  'fitness' => CategoryColors.workout,
  'creative' => CategoryColors.creative,
  'mind' => CategoryColors.reading,
  'social' => CategoryColors.social,
  _ => CategoryColors.code,
};

/// Style for a task, honouring focus areas in generated plans.
KindStyle styleOfTask(Schedule s, TaskItem t) {
  final area = t.areaId == null ? null : s.areas[t.areaId];
  if (area == null) return styleOf(t.kind);
  return KindStyle(
    area.category[0].toUpperCase() + area.category.substring(1),
    iconForArea(area.icon),
    colorForCategory(area.category),
  );
}
