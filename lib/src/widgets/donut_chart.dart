import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Two-segment ring (principal vs interest) that animates between values.
/// Hand-painted to avoid pulling a charting dependency in for one shape.
class DonutChart extends StatelessWidget {
  const DonutChart({
    super.key,
    required this.principalShare,
    required this.principalColor,
    required this.interestColor,
    required this.center,
    this.size = 168,
    this.stroke = 20,
  });

  /// 0–1 share of total payment that is principal.
  final double principalShare;
  final Color principalColor;
  final Color interestColor;
  final Widget center;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          'Principal ${(principalShare * 100).round()} percent, interest ${(100 - principalShare * 100).round()} percent',
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: principalShare.clamp(0.0, 1.0)),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, share, _) => SizedBox.square(
          dimension: size,
          child: CustomPaint(
            painter: _DonutPainter(
              share: share,
              principal: principalColor,
              interest: interestColor,
              stroke: stroke,
            ),
            child: Center(child: center),
          ),
        ),
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  _DonutPainter({
    required this.share,
    required this.principal,
    required this.interest,
    required this.stroke,
  });

  final double share;
  final Color principal;
  final Color interest;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    const start = -math.pi / 2;
    const full = 2 * math.pi;
    // Small visual gap between segments, only when both are visible.
    final gap = share > 0.01 && share < 0.99 ? 0.06 : 0.0;

    Paint p(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = gap > 0 ? StrokeCap.round : StrokeCap.butt;

    final principalSweep = full * share;
    if (principalSweep > 0) {
      canvas.drawArc(
        rect,
        start + gap / 2,
        math.max(0, principalSweep - gap),
        false,
        p(principal),
      );
    }
    final interestSweep = full - principalSweep;
    if (interestSweep > 0) {
      canvas.drawArc(
        rect,
        start + principalSweep + gap / 2,
        math.max(0, interestSweep - gap),
        false,
        p(interest),
      );
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) =>
      old.share != share ||
      old.principal != principal ||
      old.interest != interest ||
      old.stroke != stroke;
}
