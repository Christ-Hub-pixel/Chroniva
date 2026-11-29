import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/chroniva_colors.dart';

/// Logo officiel Chroniva : arc "C" dégradé cyan -> bleu -> violet + aiguilles d'horloge,
/// fidèle à chroniva-favicon.svg et à la planche de marque.
class ChronivaLogoBadge extends StatelessWidget {
  final double size;
  final bool darkBackground;

  const ChronivaLogoBadge({
    super.key,
    this.size = 40,
    this.darkBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: darkBackground ? ChronivaColors.midnight : Colors.white,
        borderRadius: BorderRadius.circular(size * 0.24),
        border: Border.all(
          color: darkBackground
              ? Colors.white.withValues(alpha: 0.12)
              : ChronivaColors.borderLight,
        ),
        boxShadow: [
          BoxShadow(
            color: ChronivaColors.primaryBlue.withValues(alpha: 0.22),
            blurRadius: size * 0.35,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _ChronivaMarkPainter(darkBackground: darkBackground),
      ),
    );
  }
}

class _ChronivaMarkPainter extends CustomPainter {
  final bool darkBackground;
  _ChronivaMarkPainter({required this.darkBackground});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.31;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final arcPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          ChronivaColors.skyAccent,
          ChronivaColors.primaryBlue,
          ChronivaColors.accentViolet,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.115
      ..strokeCap = StrokeCap.round;

    // Arc "C" ouvert vers la droite (comme chroniva-favicon.svg)
    canvas.drawArc(rect, math.pi * 0.22, math.pi * 1.56, false, arcPaint);

    // Aiguilles d'horloge (verticale + horizontale à 3h)
    final handsPaint = Paint()
      ..color = darkBackground ? Colors.white : ChronivaColors.primaryBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.072
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(center.dx, center.dy - radius * 0.62)
      ..lineTo(center.dx, center.dy)
      ..lineTo(center.dx + radius * 0.56, center.dy);
    canvas.drawPath(path, handsPaint);
  }

  @override
  bool shouldRepaint(covariant _ChronivaMarkPainter oldDelegate) =>
      oldDelegate.darkBackground != darkBackground;
}

/// Vrai logo vectoriel officiel Google "G" 4 couleurs (#4285F4, #34A853, #FBBC05, #EA4335).
class GoogleGLogo extends StatelessWidget {
  final double size;
  const GoogleGLogo({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleGPainter()),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.19;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    Paint makePaint(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    // Rouge (haut)
    canvas.drawArc(rect, -math.pi * 0.80, math.pi * 0.58, false, makePaint(const Color(0xFFEA4335)));
    // Jaune (gauche)
    canvas.drawArc(rect, math.pi * 0.78, math.pi * 0.42, false, makePaint(const Color(0xFFFBBC05)));
    // Vert (bas)
    canvas.drawArc(rect, math.pi * 0.20, math.pi * 0.58, false, makePaint(const Color(0xFF34A853)));
    // Bleu (droite)
    canvas.drawArc(rect, -math.pi * 0.02, math.pi * 0.24, false, makePaint(const Color(0xFF4285F4)));

    // Barre horizontale bleue du G
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          center.dx - stroke * 0.05,
          center.dy - stroke * 0.48,
          radius + stroke * 0.55,
          stroke * 0.96,
        ),
        Radius.circular(stroke * 0.15),
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Arrière-plan subtil et épuré pour les écrans Chroniva (mode clair, sombre ou Midnight).
class ChronivaBackdrop extends StatelessWidget {
  final Widget child;
  final bool midnightMode;

  const ChronivaBackdrop({
    super.key,
    required this.child,
    this.midnightMode = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = midnightMode || Theme.of(context).brightness == Brightness.dark;
    final baseColor = midnightMode
        ? ChronivaColors.midnight
        : isDark
            ? ChronivaColors.backgroundDark
            : ChronivaColors.backgroundLight;

    return Stack(
      children: [
        Positioned.fill(child: ColoredBox(color: baseColor)),
        Positioned(
          top: -110,
          right: -80,
          child: IgnorePointer(
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    ChronivaColors.primaryBlue.withValues(alpha: isDark ? 0.18 : 0.08),
                    ChronivaColors.primaryBlue.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -120,
          left: -90,
          child: IgnorePointer(
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    ChronivaColors.accentViolet.withValues(alpha: isDark ? 0.16 : 0.07),
                    ChronivaColors.accentViolet.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}
