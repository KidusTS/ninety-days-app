import 'package:flutter/material.dart';
import '../../core/theme.dart';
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
