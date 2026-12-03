import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import '../runs/create_run_screen.dart';
import '../schedule/kind_style.dart';
import 'catalog.dart';
import 'plan_generator.dart';

/// Lets the user pick the skills and activities to focus on, and how often.
class PlanBuilderScreen extends ConsumerStatefulWidget {
  const PlanBuilderScreen({super.key});

  @override
  ConsumerState<PlanBuilderScreen> createState() => _PlanBuilderScreenState();
}

class _PlanBuilderScreenState extends ConsumerState<PlanBuilderScreen> {
  /// area id -> sessions per week.
  final Map<String, int> _picked = {};

  int get _load => _picked.values.fold(0, (a, b) => a + b);
  bool get _tooMuch => _load > weeklyCapacity;

  void _toggle(FocusArea a) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_picked.containsKey(a.id)) {
        _picked.remove(a.id);
      } else {
        _picked[a.id] = a.defaultSessions;
      }
    });
  }

  void _step(FocusArea a, int delta) {
    HapticFeedback.lightImpact();
    setState(() {
      final next = (_picked[a.id]! + delta).clamp(1, a.maxSessions);
      _picked[a.id] = next;
    });
  }

  void _continue(Catalog catalog) {
    final choices = [
      for (final e in _picked.entries) AreaChoice(catalog.byId(e.key), e.value),
    ];
    final plan = generatePlan(choices);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CreateRunScreen(planJson: plan.json)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final catalog = ref.watch(catalogProvider);
    final canGo = _picked.isNotEmpty && !_tooMuch;

    return Scaffold(
      appBar: AppBar(title: const Text('Build your plan')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                Text(
                  'Choose what you want to focus on for 90 days. Fewer is '
                  'better: 3 to 5 areas is a good start.',
                  style: TextStyle(color: c.textDim, height: 1.4),
                ),
                const SizedBox(height: 16),
                for (final cat in catalog.categories.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 8),
                    child: Text(
                      cat.value.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w700,
                        color: c.textDim,
                      ),
                    ),
                  ),
                  for (final a in catalog.areas.where(
                    (x) => x.category == cat.key,
                  ))
                    _AreaTile(
                      area: a,
                      sessions: _picked[a.id],
                      onToggle: () => _toggle(a),
                      onMinus: () => _step(a, -1),
                      onPlus: () => _step(a, 1),
                    ),
                ],
              ],
            ),
          ),
          _Footer(
            count: _picked.length,
            load: _load,
            tooMuch: _tooMuch,
            enabled: canGo,
            onContinue: () => _continue(catalog),
          ),
        ],
      ),
    );
  }
}

class _AreaTile extends StatelessWidget {
  const _AreaTile({
    required this.area,
    required this.sessions,
    required this.onToggle,
    required this.onMinus,
    required this.onPlus,
  });

  final FocusArea area;
  final int? sessions;
  final VoidCallback onToggle, onMinus, onPlus;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final color = colorForCategory(area.category);
    final on = sessions != null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: onToggle,
        scale: 0.98,
        child: AnimatedContainer(
          duration: Motion.base,
          curve: Motion.easeOut,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: on ? color.withValues(alpha: 0.09) : c.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: on ? color : c.line, width: on ? 1.5 : 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(iconForArea(area.icon), color: color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          area.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${area.summary}  ·  ~${area.minutes} min',
                          style: TextStyle(
                            color: c.textDim,
                            fontSize: 13,
                            height: 1.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: Motion.fast,
                    child: Icon(
                      on
                          ? Icons.check_circle_rounded
                          : Icons.add_circle_outline_rounded,
                      key: ValueKey(on),
                      color: on ? color : c.textDim,
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: Motion.base,
                curve: Motion.easeOut,
                alignment: Alignment.topCenter,
                child: on
                    ? Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Row(
                          children: [
                            Text(
                              'Sessions per week',
                              style: TextStyle(color: c.textDim, fontSize: 13),
                            ),
                            const Spacer(),
                            _RoundBtn(Icons.remove_rounded, onMinus, c),
                            SizedBox(
                              width: 40,
                              child: Center(
                                child: Text(
                                  '$sessions',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            _RoundBtn(Icons.add_rounded, onPlus, c),
                          ],
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundBtn extends StatelessWidget {
  const _RoundBtn(this.icon, this.onTap, this.c);
  final IconData icon;
  final VoidCallback onTap;
  final AppColors c;

  @override
  Widget build(BuildContext context) => Pressable(
    scale: 0.88,
    onTap: onTap,
    child: Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(color: c.surfaceHigh, shape: BoxShape.circle),
      child: Icon(icon, size: 20),
    ),
  );
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.count,
    required this.load,
    required this.tooMuch,
    required this.enabled,
    required this.onContinue,
  });

  final int count, load;
  final bool tooMuch, enabled;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final String msg;
    if (count == 0) {
      msg = 'Pick at least one area';
    } else if (tooMuch) {
      msg = '$load sessions a week is more than fits. Lower some.';
    } else {
      msg = '$count area${count == 1 ? '' : 's'} · $load sessions a week';
    }
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: c.surface,
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                msg,
                style: TextStyle(
                  color: tooMuch ? c.accent : c.textDim,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Pressable(
              onTap: enabled ? onContinue : null,
              haptic: true,
              child: AnimatedContainer(
                duration: Motion.fast,
                height: 52,
                padding: const EdgeInsets.symmetric(horizontal: 28),
                decoration: BoxDecoration(
                  color: enabled ? c.accent : c.surfaceHigh,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Continue',
                  style: TextStyle(
                    color: enabled ? Colors.white : c.textDim,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
