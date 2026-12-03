import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import '../runs/create_run_screen.dart';
import '../runs/run_store.dart';
import 'plan_builder_screen.dart';

/// Start of every new run: use the ready-made plan or build your own.
/// With [firstRun] it doubles as the app's welcome screen.
class PlanChoiceScreen extends ConsumerWidget {
  const PlanChoiceScreen({super.key, this.firstRun = false});
  final bool firstRun;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final preset = ref.watch(presetScheduleProvider);

    void open(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

    return Scaffold(
      appBar: firstRun ? null : AppBar(title: const Text('New run')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            if (firstRun) ...[
              const SizedBox(height: 24),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: c.accent,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  alignment: Alignment.center,
                  child: const Text(
                    '90',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 22,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                '90 days to grow',
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Pick a plan, choose your start date, and track it all offline.',
                style: TextStyle(color: c.textDim, fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 32),
            ],
            _OptionCard(
              icon: Icons.tune_rounded,
              title: 'Build my own plan',
              body:
                  'Choose the skills and activities you want to focus on and '
                  'how often. A weekly schedule is made for you.',
              highlighted: true,
              onTap: () => open(const PlanBuilderScreen()),
            ),
            const SizedBox(height: 14),
            _OptionCard(
              icon: Icons.auto_awesome_rounded,
              title: preset.title,
              body:
                  'The ready-made plan: full-stack, coding practice, workouts, '
                  'Blender, drawing, reading and more.',
              onTap: () => open(const CreateRunScreen()),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.icon,
    required this.title,
    required this.body,
    required this.onTap,
    this.highlighted = false,
  });

  final IconData icon;
  final String title, body;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Pressable(
      haptic: true,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: highlighted ? c.accent.withValues(alpha: 0.10) : c.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: highlighted ? c.accent : c.line,
            width: highlighted ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: c.accent),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(body, style: TextStyle(color: c.textDim, height: 1.4)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: c.textDim),
          ],
        ),
      ),
    );
  }
}
