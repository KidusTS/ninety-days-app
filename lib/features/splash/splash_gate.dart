import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme.dart';

/// Branded intro that hands off seamlessly from the native splash:
/// the ring draws in, then the whole thing fades into [child].
class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});
  final Widget child;

  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate>
    with SingleTickerProviderStateMixin {
  static const _bg = Color(0xFF0B0B10); // matches the native splash
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _ctrl.forward().whenComplete(() {
      if (mounted) setState(() => _done = true);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        IgnorePointer(
          ignoring: _done,
          child: AnimatedOpacity(
            opacity: _done ? 0 : 1,
            duration: Motion.slow,
            curve: Motion.easeOut,
            child: ColoredBox(
              color: _bg,
              child: Center(
                child: AnimatedBuilder(
                  animation: _ctrl,
                  builder: (_, _) {
                    final t = Motion.easeOut.transform(_ctrl.value);
                    return SizedBox(
                      width: 168,
                      height: 168,
                      child: CustomPaint(
                        painter: _MarkPainter(t),
                        child: Center(
                          child: Opacity(
                            opacity: Curves.easeOut.transform(
                              ((_ctrl.value - 0.15) / 0.5).clamp(0, 1),
                            ),
                            child: const Text(
                              '90',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 60,
                                fontWeight: FontWeight.w800,
                                decoration: TextDecoration.none,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    const w = 14.0;
    final r = (Offset.zero & size).deflate(w / 2);
    final track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = const Color(0x33FFFFFF);
    canvas.drawArc(r, 0, math.pi * 2, false, track);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: math.pi * 1.5,
        colors: [Color(0xFF3DDC97), Color(0xFFFFFFFF)],
        transform: GradientRotation(-math.pi / 2),
      ).createShader(r);
    canvas.drawArc(r, -math.pi / 2, math.pi * 1.5 * t, false, arc);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.t != t;
}
