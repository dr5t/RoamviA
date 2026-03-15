import 'dart:ui';
import 'package:flutter/material.dart';
import 'app_theme.dart';

class Glassmorphism {
  static BoxDecoration card({
    double blur = 20,
    double opacity = 0.06,
    double borderOpacity = 0.12,
    double radius = 20,
  }) {
    return BoxDecoration(
      color: AppTheme.accentPurple.withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: AppTheme.accentLavender.withValues(alpha: borderOpacity),
      ),
      boxShadow: [
        BoxShadow(
          color: AppTheme.accentPurple.withValues(alpha: 0.08),
          blurRadius: 30,
          offset: const Offset(0, 10),
        ),
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.15),
          blurRadius: 20,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  static Widget blurCard({
    required Widget child,
    double blur = 20,
    double opacity = 0.06,
    double borderOpacity = 0.12,
    double radius = 20,
    EdgeInsetsGeometry? padding,
    EdgeInsetsGeometry? margin,
  }) {
    return Container(
      margin: margin,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding ?? const EdgeInsets.all(20),
            decoration: card(
              blur: blur,
              opacity: opacity,
              borderOpacity: borderOpacity,
              radius: radius,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  static BoxDecoration glowBorder({
    Color? glowColor,
    double radius = 20,
    double glowSpread = 2,
    double glowBlur = 15,
  }) {
    final color = glowColor ?? AppTheme.accentPurple;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: color.withValues(alpha: 0.5),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: 0.25),
          blurRadius: glowBlur,
          spreadRadius: glowSpread,
        ),
      ],
    );
  }
}
