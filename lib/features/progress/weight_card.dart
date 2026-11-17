import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/dates.dart';
import '../../core/pressable.dart';
import '../../core/theme.dart';
import '../runs/run.dart';
import '../runs/run_store.dart';

/// Body-weight tracker: latest value, change since first entry, sparkline.
class WeightCard extends ConsumerWidget {
  const WeightCard({super.key, required this.run});
  final Run run;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.c;
    final keys = run.weights.keys.toList()..sort();
    final values = [for (final k in keys) run.weights[k]!];
    final latest = values.isEmpty ? null : values.last;
    final delta = values.length < 2 ? null : values.last - values.first;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.monitor_weight_rounded,
                color: CategoryColors.workout,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Body weight',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
              Pressable(
                haptic: true,
                onTap: () => _log(context, ref),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: c.accent,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: const Text(
                    'Log',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (latest == null)
            Text(
              'Weigh in once or twice a week under similar conditions.',
              style: TextStyle(color: c.textDim, height: 1.4),
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${_fmt(latest)} kg',
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(width: 10),
                if (delta != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '${delta >= 0 ? '+' : ''}${_fmt(delta)} kg since start',
                      style: TextStyle(
                        color: delta >= 0 ? c.success : c.textDim,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
          if (values.length >= 2) ...[
            const SizedBox(height: 14),
            SizedBox(
              height: 56,
              width: double.infinity,
              child: CustomPaint(painter: _Spark(values, c.accent)),
            ),
          ],
          if (keys.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Last: ${fmtShort(DateTime.parse(keys.last))}',
              style: TextStyle(color: c.textDim, fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  static String _fmt(double v) =>
      v.toStringAsFixed(1).replaceFirst(RegExp(r'\.0$'), '');

  Future<void> _log(BuildContext context, WidgetRef ref) async {
    final today = isoDate(dateOnly(DateTime.now()));
    final existing = run.weights[today];
    final ctrl = TextEditingController(
      text: existing == null ? '' : _fmt(existing),
    );
    final kg = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.c.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          4,
          24,
          24 + MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Today's weight",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: ctrl,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
              decoration: const InputDecoration(
                suffixText: 'kg',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (v) => Navigator.pop(ctx, double.tryParse(v)),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton(
                onPressed: () => Navigator.pop(ctx, double.tryParse(ctrl.text)),
                child: const Text('Save'),
              ),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
    if (kg != null && kg > 0 && kg < 500) {
      ref.read(appDataProvider.notifier).setWeight(run, today, kg);
    }
  }
}

class _Spark extends CustomPainter {
  _Spark(this.v, this.color);
  final List<double> v;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final lo = v.reduce((a, b) => a < b ? a : b);
    final hi = v.reduce((a, b) => a > b ? a : b);
    final range = (hi - lo) == 0 ? 1.0 : hi - lo;
    final path = Path();
    for (var i = 0; i < v.length; i++) {
      final x = size.width * i / (v.length - 1);
      final y = size.height - 4 - (size.height - 8) * (v[i] - lo) / range;
      i == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_Spark old) => old.v != v || old.color != color;
}
