import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/dates.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import 'run_store.dart';

/// Creates a new run: same fixed schedule, any start date.
/// When [firstRun] is true this is the onboarding screen.
class CreateRunScreen extends ConsumerStatefulWidget {
  const CreateRunScreen({super.key, this.firstRun = false});
  final bool firstRun;

  @override
  ConsumerState<CreateRunScreen> createState() => _CreateRunScreenState();
}

class _CreateRunScreenState extends ConsumerState<CreateRunScreen> {
  late final TextEditingController _name;
  late DateTime _start = dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    final n = ref.read(appDataProvider).runs.length + 1;
    _name = TextEditingController(text: n == 1 ? 'My 90 days' : 'Run $n');
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  DateTime get _today => dateOnly(DateTime.now());
  DateTime get _nextMonday {
    final t = _today;
    return addDays(t, (8 - t.weekday) % 7 == 0 ? 7 : (8 - t.weekday) % 7);
  }

  Future<void> _pick() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: addDays(_today, -365),
      lastDate: addDays(_today, 365 * 2),
      helpText: 'Day 1 starts on',
    );
    if (d != null) setState(() => _start = dateOnly(d));
  }

  void _create() {
    HapticFeedback.mediumImpact();
    final name = _name.text.trim().isEmpty ? 'My 90 days' : _name.text.trim();
    ref.read(appDataProvider.notifier).addRun(name, _start);
    if (!widget.firstRun) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final s = ref.watch(scheduleProvider);
    final end = addDays(_start, s.totalDays - 1);
    final first = s.week[_start.weekday - 1];
    final before = _start.isBefore(_today);

    return Scaffold(
      appBar: widget.firstRun ? null : AppBar(title: const Text('New run')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          children: [
            if (widget.firstRun) ...[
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
              Text(
                s.title,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                s.principle,
                style: TextStyle(color: c.textDim, fontSize: 16, height: 1.4),
              ),
              const SizedBox(height: 32),
            ],
            _label(context, 'Name'),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: _decoration(c),
            ),
            const SizedBox(height: 24),
            _label(context, 'Day 1 starts'),
            Row(
              children: [
                _chip(
                  context,
                  'Today',
                  _start == _today,
                  () => setState(() => _start = _today),
                ),
                const SizedBox(width: 8),
                _chip(
                  context,
                  'Tomorrow',
                  _start == addDays(_today, 1),
                  () => setState(() => _start = addDays(_today, 1)),
                ),
                const SizedBox(width: 8),
                _chip(
                  context,
                  'Next Monday',
                  _start == _nextMonday,
                  () => setState(() => _start = _nextMonday),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Pressable(
              onTap: _pick,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: c.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.line),
                ),
                child: Row(
                  children: [
                    Icon(Icons.event_rounded, color: c.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${weekdayName(_start)}, ${fmtDate(_start)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: c.textDim),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            AnimatedContainer(
              duration: Motion.base,
              curve: Motion.easeOut,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: c.accent.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ends ${fmtDate(end)}',
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Day 1 follows the ${weekdayName(_start)} template: '
                    '${first.main}.'
                    '${before ? ' Earlier days will show as missed until you mark them.' : ''}',
                    style: TextStyle(color: c.textDim, height: 1.4),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            Pressable(
              onTap: _create,
              child: Container(
                height: 56,
                decoration: BoxDecoration(
                  color: c.accent,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: const Text(
                  'Start run',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String t) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      t.toUpperCase(),
      style: TextStyle(
        fontSize: 12,
        letterSpacing: 1,
        fontWeight: FontWeight.w700,
        color: context.c.textDim,
      ),
    ),
  );

  InputDecoration _decoration(AppColors c) => InputDecoration(
    filled: true,
    fillColor: c.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c.accent, width: 1.5),
    ),
  );

  Widget _chip(BuildContext context, String label, bool sel, VoidCallback tap) {
    final c = context.c;
    return Pressable(
      haptic: true,
      onTap: tap,
      child: AnimatedContainer(
        duration: Motion.fast,
        curve: Motion.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: sel ? c.accent : c.surface,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: sel ? c.accent : c.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: sel ? Colors.white : c.text,
          ),
        ),
      ),
    );
  }
}
