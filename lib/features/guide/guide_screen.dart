import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../runs/run_store.dart';

/// Reference material straight from the schedule file.
class GuideScreen extends ConsumerWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(scheduleProvider);
    final c = context.c;
    final n = s.nutrition;
    final foods =
        ((n?['food_examples'] ?? <String, dynamic>{}) as Map<String, dynamic>);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const Text(
            'Guide',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            s.principle,
            style: TextStyle(color: c.textDim, fontSize: 15, height: 1.4),
          ),
          const SizedBox(height: 20),
          _Section(
            icon: Icons.gavel_rounded,
            color: c.accent,
            title: 'Rules',
            initiallyOpen: true,
            children: [for (final r in s.rules) _Bullet(r)],
          ),
          _Section(
            icon: Icons.flag_rounded,
            color: c.success,
            title: 'Success targets',
            children: [for (final t in s.successTargets) _Bullet(t)],
          ),
          _Section(
            icon: Icons.schedule_rounded,
            color: CategoryColors.code,
            title: 'Standard weekday routine',
            children: [
              for (final r in s.routine) _Row(left: r.time, right: r.activity),
            ],
          ),
          if (n != null)
            _Section(
              icon: Icons.restaurant_rounded,
              color: CategoryColors.reading,
              title: 'Nutrition',
              children: [
                _Bullet('Goal: ${n['goal']}'),
                _Bullet('Suggested rate: ${n['suggested_rate']}'),
                for (final h in (n['habits'] as List)) _Bullet('$h'),
                const SizedBox(height: 6),
                for (final e in foods.entries)
                  _Row(left: _cap(e.key), right: (e.value as List).join(', ')),
              ],
            ),
          if (s.socialTarget != null || s.socialActivities.isNotEmpty)
            _Section(
              icon: Icons.groups_rounded,
              color: CategoryColors.social,
              title: 'Social',
              children: [
                if (s.socialTarget != null) _Bullet(s.socialTarget!),
                for (final a in s.socialActivities) _Bullet(a),
              ],
            ),
          if (s.healthNote != null)
            _Section(
              icon: Icons.favorite_rounded,
              color: CategoryColors.creative,
              title: 'Health note',
              children: [_Bullet(s.healthNote!)],
            ),
        ],
      ),
    );
  }

  static String _cap(String s) => s[0].toUpperCase() + s.substring(1);
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.color,
    required this.title,
    required this.children,
    this.initiallyOpen = false,
  });

  final IconData icon;
  final Color color;
  final String title;
  final List<Widget> children;
  final bool initiallyOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: c.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Theme(
          data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
          child: ExpansionTile(
            initiallyExpanded: initiallyOpen,
            onExpansionChanged: (_) => HapticFeedback.selectionClick(),
            tilePadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            leading: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
            children: children,
          ),
        ),
      ),
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8, right: 10),
            child: Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: c.textDim,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.left, required this.right});
  final String left, right;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(
              left,
              style: TextStyle(
                color: c.textDim,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(child: Text(right, style: const TextStyle(height: 1.35))),
        ],
      ),
    );
  }
}
