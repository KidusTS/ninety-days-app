import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/dates.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import '../plan/plan_choice_screen.dart';
import 'run.dart';
import 'run_providers.dart';
import 'run_store.dart';

/// Switch between runs, start a new one, or delete one.
Future<void> showRunsSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    backgroundColor: context.c.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => const _RunsSheet(),
  );
}

class _RunsSheet extends ConsumerWidget {
  const _RunsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final data = ref.watch(appDataProvider);
    final total = ref.watch(scheduleProvider).totalDays;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your runs',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Same schedule, different start dates.',
              style: TextStyle(color: c.textDim),
            ),
            const SizedBox(height: 16),
            for (final r in data.runs)
              _RunTile(
                run: r,
                active: r.id == data.active?.id,
                total: total,
                onTap: () {
                  HapticFeedback.selectionClick();
                  ref.read(selectedDayProvider.notifier).set(null);
                  ref.read(appDataProvider.notifier).setActive(r.id);
                  Navigator.pop(context);
                },
                onDelete: () => _confirmDelete(context, ref, r),
              ),
            const SizedBox(height: 8),
            Pressable(
              haptic: true,
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const PlanChoiceScreen()),
                );
              },
              child: Container(
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.accent, width: 1.5),
                ),
                alignment: Alignment.center,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, color: c.accent),
                    const SizedBox(width: 6),
                    Text(
                      'New run',
                      style: TextStyle(
                        color: c.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Run r,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${r.name}"?'),
        content: const Text(
          'All progress logged in this run will be removed. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      HapticFeedback.mediumImpact();
      ref.read(selectedDayProvider.notifier).set(null);
      ref.read(appDataProvider.notifier).deleteRun(r.id);
      // Last run deleted -> back to onboarding, so close the sheet.
      if (ref.read(appDataProvider).runs.isEmpty && context.mounted) {
        Navigator.pop(context);
      }
    }
  }
}

class _RunTile extends StatelessWidget {
  const _RunTile({
    required this.run,
    required this.active,
    required this.total,
    required this.onTap,
    required this.onDelete,
  });

  final Run run;
  final bool active;
  final int total;
  final VoidCallback onTap, onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final idx = todayIndexOf(run);
    final status = idx < 0
        ? 'Starts in ${-idx} day${-idx == 1 ? '' : 's'}'
        : idx >= total
        ? 'Completed'
        : 'Day ${idx + 1} of $total';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          decoration: BoxDecoration(
            color: active ? c.accent.withValues(alpha: 0.10) : c.surfaceHigh,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: active ? c.accent : Colors.transparent),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      run.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${fmtDate(run.startDate)} · $status',
                      style: TextStyle(color: c.textDim, fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (active) Icon(Icons.check_circle_rounded, color: c.accent),
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete run',
                icon: Icon(Icons.delete_outline_rounded, color: c.textDim),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
