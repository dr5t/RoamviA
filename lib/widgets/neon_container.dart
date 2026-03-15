import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class NeonContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Gradient? borderGradient;
  final double borderWidth;
  final Color? glowColor;
  final double glowBlur;
  final double glowSpread;
  final VoidCallback? onTap;

  const NeonContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 20,
    this.borderGradient,
    this.borderWidth = 1.5,
    this.glowColor,
    this.glowBlur = 15,
    this.glowSpread = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final finalGlowColor = glowColor ?? AppTheme.accentPurple.withOpacity(0.3);
    final finalGradient = borderGradient ?? AppTheme.accentGradient;

    return Container(
      margin: margin,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: CustomPaint(
          painter: _GradientBorderPainter(
            radius: borderRadius,
            gradient: finalGradient,
            strokeWidth: borderWidth,
          ),
          child: Container(
            padding: padding ?? const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              color: AppTheme.bgSecondary.withOpacity(0.4),
              boxShadow: [
                BoxShadow(
                  color: finalGlowColor,
                  blurRadius: glowBlur,
                  spreadRadius: glowSpread,
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _GradientBorderPainter extends CustomPainter {
  final double radius;
  final Gradient gradient;
  final double strokeWidth;

  _GradientBorderPainter({
    required this.radius,
    required this.gradient,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final RRect rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    
    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
