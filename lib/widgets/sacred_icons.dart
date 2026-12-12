import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

enum SacredIconType {
  panchang,
  rashi,
  gita,
  mantra,
  aarti,
  bhajan,
  puja,
  festival,
}

class SacredIcon extends StatelessWidget {
  final SacredIconType type;
  final double size;
  final Color color;
  final Color accentColor;

  const SacredIcon({
    super.key,
    required this.type,
    this.size = 28,
    this.color = AppColors.saffron,
    this.accentColor = AppColors.gold,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _SacredIconPainter(
        type: type,
        color: color,
        accentColor: accentColor,
      ),
    );
  }
}

class _SacredIconPainter extends CustomPainter {
  final SacredIconType type;
  final Color color;
  final Color accentColor;

  _SacredIconPainter({
    required this.type,
    required this.color,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillAccent = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    final fillPrimary = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;
    final c = Offset(w / 2, h / 2);

    switch (type) {
      case SacredIconType.aarti:
        // Brass Diya bowl + glowing flame
        final flame = Path()
          ..moveTo(w * 0.5, h * 0.14)
          ..quadraticBezierTo(w * 0.64, h * 0.34, w * 0.5, h * 0.48)
          ..quadraticBezierTo(w * 0.36, h * 0.34, w * 0.5, h * 0.14);
        canvas.drawPath(flame, fillAccent);
        canvas.drawPath(flame, stroke..strokeWidth = w * 0.05);

        final bowl = Path()
          ..moveTo(w * 0.16, h * 0.56)
          ..quadraticBezierTo(w * 0.5, h * 0.88, w * 0.84, h * 0.56)
          ..close();
        canvas.drawPath(bowl, stroke..strokeWidth = w * 0.075);
        canvas.drawLine(
          Offset(w * 0.32, h * 0.84),
          Offset(w * 0.68, h * 0.84),
          stroke,
        );
        break;

      case SacredIconType.puja:
        // Purna Kalash (pot + coconut + mango leaves)
        canvas.drawOval(
          Rect.fromCenter(center: Offset(w * 0.5, h * 0.66), width: w * 0.48, height: h * 0.42),
          stroke,
        );
        canvas.drawLine(Offset(w * 0.36, h * 0.45), Offset(w * 0.64, h * 0.45), stroke);
        // Coconut
        canvas.drawCircle(Offset(w * 0.5, h * 0.34), w * 0.12, fillAccent);
        // Mango leaves
        canvas.drawLine(Offset(w * 0.38, h * 0.36), Offset(w * 0.22, h * 0.22), stroke);
        canvas.drawLine(Offset(w * 0.62, h * 0.36), Offset(w * 0.78, h * 0.22), stroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.22), Offset(w * 0.5, h * 0.12), stroke);
        break;

      case SacredIconType.gita:
        // Open Sacred Granth (Book) + Tilak
        final leftPage = Path()
          ..moveTo(w * 0.5, h * 0.28)
          ..quadraticBezierTo(w * 0.3, h * 0.2, w * 0.14, h * 0.28)
          ..lineTo(w * 0.14, h * 0.76)
          ..quadraticBezierTo(w * 0.3, h * 0.68, w * 0.5, h * 0.76);
        final rightPage = Path()
          ..moveTo(w * 0.5, h * 0.28)
          ..quadraticBezierTo(w * 0.7, h * 0.2, w * 0.86, h * 0.28)
          ..lineTo(w * 0.86, h * 0.76)
          ..quadraticBezierTo(w * 0.7, h * 0.68, w * 0.5, h * 0.76);
        canvas.drawPath(leftPage, stroke);
        canvas.drawPath(rightPage, stroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.28), Offset(w * 0.5, h * 0.76), stroke);
        canvas.drawCircle(Offset(w * 0.5, h * 0.16), w * 0.06, fillAccent);
        break;

      case SacredIconType.mantra:
        // Rudraksha Japa Mala bead ring
        const count = 10;
        final radius = w * 0.32;
        for (int i = 0; i < count; i++) {
          final angle = (2 * math.pi * i) / count - math.pi / 2;
          final pos = Offset(
            c.dx + radius * math.cos(angle),
            c.dy + radius * math.sin(angle),
          );
          canvas.drawCircle(
            pos,
            i == 0 ? w * 0.08 : w * 0.055,
            i == 0 ? fillAccent : fillPrimary,
          );
        }
        break;

      case SacredIconType.rashi:
        // Surya / Zodiac Chakra wheel
        canvas.drawCircle(c, w * 0.34, stroke);
        canvas.drawCircle(c, w * 0.1, fillAccent);
        for (int i = 0; i < 8; i++) {
          final angle = (math.pi * i) / 4;
          canvas.drawLine(
            Offset(c.dx + w * 0.18 * math.cos(angle), c.dy + w * 0.18 * math.sin(angle)),
            Offset(c.dx + w * 0.44 * math.cos(angle), c.dy + w * 0.44 * math.sin(angle)),
            stroke,
          );
        }
        break;

      case SacredIconType.panchang:
        // Panchang Scroll + Surya dot
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.2, h * 0.18, w * 0.6, h * 0.66),
          Radius.circular(w * 0.1),
        );
        canvas.drawRRect(rect, stroke);
        canvas.drawCircle(Offset(w * 0.5, h * 0.42), w * 0.12, fillAccent);
        canvas.drawLine(Offset(w * 0.32, h * 0.64), Offset(w * 0.68, h * 0.64), stroke);
        canvas.drawLine(Offset(w * 0.32, h * 0.74), Offset(w * 0.58, h * 0.74), stroke);
        break;

      case SacredIconType.bhajan:
        // Sacred Shankha (Conch) / Bell motif
        final bell = Path()
          ..moveTo(w * 0.5, h * 0.16)
          ..quadraticBezierTo(w * 0.26, h * 0.26, w * 0.24, h * 0.64)
          ..lineTo(w * 0.16, h * 0.72)
          ..lineTo(w * 0.84, h * 0.72)
          ..lineTo(w * 0.76, h * 0.64)
          ..quadraticBezierTo(w * 0.74, h * 0.26, w * 0.5, h * 0.16);
        canvas.drawPath(bell, stroke);
        canvas.drawCircle(Offset(w * 0.5, h * 0.80), w * 0.07, fillAccent);
        break;

      case SacredIconType.festival:
        // Temple Gopuram / Kalash spire
        final spire = Path()
          ..moveTo(w * 0.5, h * 0.14)
          ..lineTo(w * 0.26, h * 0.54)
          ..lineTo(w * 0.74, h * 0.54)
          ..close();
        canvas.drawPath(spire, stroke);
        canvas.drawRect(Rect.fromLTWH(w * 0.22, h * 0.54, w * 0.56, h * 0.28), stroke);
        canvas.drawLine(Offset(w * 0.5, h * 0.06), Offset(w * 0.5, h * 0.14), stroke);
        canvas.drawCircle(Offset(w * 0.5, h * 0.38), w * 0.06, fillAccent);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _SacredIconPainter oldDelegate) =>
      oldDelegate.type != type ||
      oldDelegate.color != color ||
      oldDelegate.accentColor != accentColor;
}

class LotusDivider extends StatelessWidget {
  const LotusDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          const Expanded(
            child: Divider(color: AppColors.goldLight, thickness: 0.9),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              '🪷',
              style: TextStyle(
                fontSize: 15,
                color: AppColors.saffron.withValues(alpha: 0.9),
              ),
            ),
          ),
          const Expanded(
            child: Divider(color: AppColors.goldLight, thickness: 0.9),
          ),
        ],
      ),
    );
  }
}
