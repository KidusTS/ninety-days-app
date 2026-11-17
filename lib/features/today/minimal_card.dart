import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';

/// The minimum routine for difficult days, taken from the schedule's rules.
class MinimalCard extends StatelessWidget {
  const MinimalCard({
    super.key,
    required this.items,
    required this.checked,
    required this.onToggle,
  });

  final List<String> items;
  final Set<int> checked;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: c.accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.spa_rounded, color: c.accent, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Minimum routine',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Showing up counts. Do the small version today.',
            style: TextStyle(color: c.textDim, fontSize: 13),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < items.length; i++)
            Pressable(
              onTap: () {
                HapticFeedback.lightImpact();
                onToggle(i);
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: Motion.fast,
                      curve: Motion.easeOut,
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: checked.contains(i)
                            ? c.success
                            : Colors.transparent,
                        border: Border.all(
                          color: checked.contains(i) ? c.success : c.line,
                          width: 2,
                        ),
                      ),
                      child: checked.contains(i)
                          ? const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: Colors.white,
                            )
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _cap(items[i]),
                        style: const TextStyle(fontSize: 15, height: 1.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _cap(String s) => s[0].toUpperCase() + s.substring(1);
}
