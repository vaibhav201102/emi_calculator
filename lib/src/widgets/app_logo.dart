import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// The app mark: the results donut (principal ring + interest segment)
/// around a ₹ glyph, on the brand gradient.
///
/// Drawn in code so one source produces the in-app header logo *and* every
/// web icon (see `tool/generate_icons.dart`), and stays crisp at any size.
class AppLogoPainter extends CustomPainter {
  const AppLogoPainter({
    this.fullBleed = false,
    this.glyphScale = 1.0,
    this.background = true,
  });

  /// Fill the whole square (maskable / iOS icons, which the OS masks itself).
  /// Otherwise draws a rounded square with transparent corners.
  final bool fullBleed;

  /// Shrinks the glyph to keep it inside a maskable icon's safe zone.
  final double glyphScale;

  /// False draws the glyph alone on transparent, for Android adaptive-icon
  /// foreground layers (the gradient is a separate background drawable).
  final bool background;

  static const gradientStart = Color(0xFF2338C9);
  static const gradientEnd = Color(0xFF5B3FD9);
  static const interest = Color(0xFFFF8A4C);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & Size.square(s);

    final bg = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [gradientStart, gradientEnd],
      ).createShader(rect);
    if (!background) {
      // glyph only
    } else if (fullBleed) {
      canvas.drawRect(rect, bg);
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, Radius.circular(s * 0.23)),
        bg,
      );
    }

    final c = rect.center;
    final g = s * glyphScale;

    // Donut ring: white principal, orange interest (~28%), small gaps.
    final ringR = g * 0.30;
    final ringW = g * 0.085;
    final ringRect = Rect.fromCircle(center: c, radius: ringR);
    Paint ring(Color col) => Paint()
      ..color = col
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringW
      ..strokeCap = StrokeCap.round;
    const start = -math.pi / 2;
    const interestSweep = 2 * math.pi * 0.28;
    const gap = 0.34;
    canvas.drawArc(
      ringRect,
      start + gap / 2,
      interestSweep - gap,
      false,
      ring(interest),
    );
    canvas.drawArc(
      ringRect,
      start + interestSweep + gap / 2,
      2 * math.pi - interestSweep - gap,
      false,
      ring(Colors.white),
    );

    // ₹ glyph built from strokes so it needs no font.
    final h = g * 0.27;
    final w = h * 0.66;
    final left = c.dx - w / 2;
    final top = c.dy - h / 2;
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = g * 0.042
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bowlR = h * 0.215;
    final bowlCx = left + w * 0.42;
    final rupee = Path()
      // top bar
      ..moveTo(left, top)
      ..lineTo(left + w, top)
      // second bar
      ..moveTo(left, top + bowlR)
      ..lineTo(left + w, top + bowlR)
      // bowl
      ..moveTo(left, top)
      ..lineTo(bowlCx, top)
      ..arcTo(
        Rect.fromCircle(center: Offset(bowlCx, top + bowlR), radius: bowlR),
        -math.pi / 2,
        math.pi,
        false,
      )
      ..lineTo(left, top + 2 * bowlR)
      // leg
      ..lineTo(left + w * 0.92, top + h);
    canvas.drawPath(rupee, stroke);
  }

  @override
  bool shouldRepaint(AppLogoPainter old) =>
      old.fullBleed != fullBleed ||
      old.glyphScale != glyphScale ||
      old.background != background;
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loan EMI Calculator logo',
    child: CustomPaint(
      size: Size.square(size),
      painter: const AppLogoPainter(),
    ),
  );
}
