import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../runs/run_store.dart';
import '../schedule/day_plan.dart';
import 'reminder_plan.dart';
import 'reminder_service.dart';

Future<void> showRemindersSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: context.c.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _RemindersSheet(),
  );
}

class _RemindersSheet extends ConsumerStatefulWidget {
  const _RemindersSheet();

  @override
  ConsumerState<_RemindersSheet> createState() => _RemindersSheetState();
}

class _RemindersSheetState extends ConsumerState<_RemindersSheet> {
  String? _error;

  Future<void> _toggle(bool on) async {
    HapticFeedback.selectionClick();
    final svc = ref.read(reminderServiceProvider);
    if (on) {
      final ok = await svc.requestPermission();
      if (!ok) {
        setState(
          () => _error =
              'Notifications are blocked. Enable them for this app in Android settings.',
        );
        return;
      }
    }
    setState(() => _error = null);
    ref.read(remindersEnabledProvider.notifier).set(on);
    await svc.sync();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final on = ref.watch(remindersEnabledProvider);
    final s = ref.watch(scheduleProvider);
    final times = <(String, Slot)>[
      ('Morning activity', Slot.morning),
      ('Main session', Slot.main),
      ('Secondary activity', Slot.secondary),
      ('Reading', Slot.reading),
    ];

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Reminders',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'A nudge at the start of each task you have not finished. '
              'Works offline.',
              style: TextStyle(color: c.textDim, height: 1.4),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: c.surfaceHigh,
                borderRadius: BorderRadius.circular(16),
              ),
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Daily task reminders',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                value: on,
                onChanged: _toggle,
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(_error!, style: TextStyle(color: c.accent)),
              ),
            const SizedBox(height: 20),
            const Text(
              'When you will be reminded',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
            ),
            const SizedBox(height: 8),
            for (final t in times)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(t.$1),
                    Text(
                      _fmt(slotTime(s, t.$2)),
                      style: TextStyle(
                        color: c.textDim,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            Text(
              'Times come from your schedule. Done, skipped and hard-day '
              'tasks are not reminded.',
              style: TextStyle(color: c.textDim, fontSize: 12.5, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt((int, int)? t) => t == null
      ? '-'
      : '${t.$1.toString().padLeft(2, '0')}:${t.$2.toString().padLeft(2, '0')}';
}
