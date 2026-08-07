import 'package:flutter/material.dart';
import '../app_colors.dart';

class DocDashLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? textColor;

  const DocDashLogo({
    super.key,
    this.size = 64,
    this.showText = true,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.3),
            gradient: const LinearGradient(
              colors: AppColors.primaryGradient,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.35),
                blurRadius: size * 0.3,
                offset: Offset(0, size * 0.15),
              ),
            ],
          ),
          child: CustomPaint(
            painter: _DocDashLogoPainter(),
          ),
        ),
        if (showText) ...[
          SizedBox(width: size * 0.2),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: 'Doc',
                  style: TextStyle(
                    fontSize: size * 0.45,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: textColor ?? Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                TextSpan(
                  text: 'Dash',
                  style: TextStyle(
                    fontSize: size * 0.45,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _DocDashLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Draw combined Medical Cross & Calendar Grid icon
    final armWidth = size.width * 0.22;
    final armLength = size.width * 0.6;
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: armLength, height: armWidth),
      Radius.circular(armWidth * 0.35),
    );
    final r2 = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: armWidth, height: armLength),
      Radius.circular(armWidth * 0.35),
    );

    canvas.drawRRect(r, paint);
    canvas.drawRRect(r2, paint);

    // Accent dot in center symbolizing digital speed / calendar slot
    final dotPaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, armWidth * 0.35, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
