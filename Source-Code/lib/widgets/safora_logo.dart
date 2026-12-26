import 'package:flutter/material.dart';

/// Modern vector safety shield logo for Safora, rendered with [CustomPainter]
/// so it stays razor-sharp at any resolution with zero external image assets.
class SaforaLogo extends StatelessWidget {
  const SaforaLogo({
    super.key,
    this.size = 112,
    this.showGlow = true,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: showGlow
            ? BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: const Color(0xFF14B8A6).withValues(alpha: 0.28),
                    blurRadius: size * 0.45,
                    spreadRadius: size * 0.04,
                  ),
                ],
              )
            : const BoxDecoration(),
        child: CustomPaint(
          painter: _SaforaLogoPainter(),
        ),
      ),
    );
  }
}

class _SaforaLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final rect = Offset.zero & size;

    // 1. Sleek faceted outer shield path
    final shield = Path()
      ..moveTo(w * 0.50, h * 0.06)
      ..cubicTo(w * 0.65, h * 0.13, w * 0.78, h * 0.16, w * 0.87, h * 0.17)
      ..quadraticBezierTo(w * 0.90, h * 0.18, w * 0.90, h * 0.22)
      ..cubicTo(w * 0.90, h * 0.56, w * 0.77, h * 0.79, w * 0.52, h * 0.93)
      ..quadraticBezierTo(w * 0.50, h * 0.945, w * 0.48, h * 0.93)
      ..cubicTo(w * 0.23, h * 0.79, w * 0.10, h * 0.56, w * 0.10, h * 0.22)
      ..quadraticBezierTo(w * 0.10, h * 0.18, w * 0.13, h * 0.17)
      ..cubicTo(w * 0.22, h * 0.16, w * 0.35, h * 0.13, w * 0.50, h * 0.06)
      ..close();

    // Subtle dark navy-to-teal translucent fill
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFF103252),
          Color(0xFF0A223A),
          Color(0xFF0A3A40),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    canvas.drawPath(shield, fillPaint);

    // Subtle top-left glass reflection facet
    final facet = Path()
      ..moveTo(w * 0.50, h * 0.085)
      ..cubicTo(w * 0.37, h * 0.145, w * 0.24, h * 0.175, w * 0.145, h * 0.188)
      ..cubicTo(w * 0.145, h * 0.48, w * 0.26, h * 0.70, w * 0.485, h * 0.87)
      ..lineTo(w * 0.50, h * 0.88)
      ..lineTo(w * 0.50, h * 0.085)
      ..close();

    final facetPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          const Color(0xFF5EEAD4).withValues(alpha: 0.14),
          const Color(0xFF14B8A6).withValues(alpha: 0.02),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    canvas.drawPath(facet, facetPaint);

    // Luminous teal shield outline gradient
    final borderPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[
          Color(0xFF5EEAD4),
          Color(0xFF14B8A6),
          Color(0xFF0D9488),
          Color(0xFF2DD4BF),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(shield, borderPaint);

    // 2. Inner safety ring border for refined badge depth
    final innerShield = Path()
      ..moveTo(w * 0.50, h * 0.165)
      ..cubicTo(w * 0.62, h * 0.215, w * 0.72, h * 0.24, w * 0.79, h * 0.248)
      ..cubicTo(w * 0.785, h * 0.52, w * 0.69, h * 0.70, w * 0.50, h * 0.82)
      ..cubicTo(w * 0.31, h * 0.70, w * 0.215, h * 0.52, w * 0.21, h * 0.248)
      ..cubicTo(w * 0.28, h * 0.24, w * 0.38, h * 0.215, w * 0.50, h * 0.165)
      ..close();

    final innerBorderPaint = Paint()
      ..color = const Color(0xFF5EEAD4).withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.014;

    canvas.drawPath(innerShield, innerBorderPaint);

    // 3. Protective Safety Check + Pulse line (Safety Progress + Care)
    final checkPulse = Path()
      ..moveTo(w * 0.30, h * 0.51)
      ..lineTo(w * 0.39, h * 0.51)
      ..lineTo(w * 0.455, h * 0.60)
      ..lineTo(w * 0.57, h * 0.395)
      ..lineTo(w * 0.625, h * 0.48)
      ..lineTo(w * 0.70, h * 0.48);

    final glowStroke = Paint()
      ..color = const Color(0xFF2DD4BF).withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final symbolPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: <Color>[
          Color(0xFF5EEAD4),
          Color(0xFFF0FDFA),
          Color(0xFF2DD4BF),
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.052
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(checkPulse, glowStroke);
    canvas.drawPath(checkPulse, symbolPaint);

    // 4. Small top beacon dot symbolizing readiness & watchfulness
    final beaconGlow = Paint()
      ..color = const Color(0xFF5EEAD4).withValues(alpha: 0.32);
    final beaconCore = Paint()..color = const Color(0xFFF0FDFA);

    canvas.drawCircle(Offset(w * 0.50, h * 0.275), w * 0.052, beaconGlow);
    canvas.drawCircle(Offset(w * 0.50, h * 0.275), w * 0.025, beaconCore);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
