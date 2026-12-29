import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Classic 8-point Islamic star (Rub el Hizb) badge for Surah / Juz numbers.
class IslamicStarBadge extends StatelessWidget {
  final String label;
  final double size;
  final Color color;
  final Color textColor;

  const IslamicStarBadge({
    super.key,
    required this.label,
    this.size = 44,
    this.color = AppColors.tealPrimary,
    this.textColor = AppColors.tealPrimary,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RubElHizbPainter(color: color),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: size * 0.30,
              fontWeight: FontWeight.w700,
              height: 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _RubElHizbPainter extends CustomPainter {
  final Color color;
  const _RubElHizbPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final side = size.shortestSide * 0.64;

    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = color.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final rect = Rect.fromCenter(center: center, width: side, height: side);
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(3));

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.drawRRect(rrect.shift(-center), fillPaint);
    canvas.drawRRect(rrect.shift(-center), strokePaint);
    canvas.rotate(math.pi / 4);
    canvas.drawRRect(rrect.shift(-center), fillPaint);
    canvas.drawRRect(rrect.shift(-center), strokePaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _RubElHizbPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

/// Minimal gold-accented ornamental divider.
class GoldDivider extends StatelessWidget {
  final double horizontalPadding;
  final Color color;

  const GoldDivider({
    super.key,
    this.horizontalPadding = 24,
    this.color = AppColors.gold,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 0.8,
              color: color.withValues(alpha: 0.35),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
          ),
          Expanded(
            child: Container(
              height: 0.8,
              color: color.withValues(alpha: 0.35),
            ),
          ),
        ],
      ),
    );
  }
}
