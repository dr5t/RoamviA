import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';


class FloatingParticles extends StatefulWidget {
  final int particleCount;
  final Color? color;

  const FloatingParticles({
    super.key,
    this.particleCount = 30,
    this.color,
  });

  @override
  State<FloatingParticles> createState() => _FloatingParticlesState();
}

class _FloatingParticlesState extends State<FloatingParticles>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late List<_Particle> _particles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _particles = List.generate(widget.particleCount, (_) => _generateParticle());
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  _Particle _generateParticle() {
    return _Particle(
      x: _random.nextDouble(),
      y: _random.nextDouble(),
      size: _random.nextDouble() * 4 + 1,
      speedX: (_random.nextDouble() - 0.5) * 0.3,
      speedY: -_random.nextDouble() * 0.5 - 0.1, 
      opacity: _random.nextDouble() * 0.6 + 0.2,
      wobblePhase: _random.nextDouble() * pi * 2,
      wobbleSpeed: _random.nextDouble() * 2 + 1,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          painter: _ParticlePainter(
            particles: _particles,
            progress: _controller.value,
            baseColor: widget.color ?? AppTheme.accentPink,
          ),
          size: Size.infinite,
        );
      },
    );
  }
}

class _Particle {
  double x, y, size, speedX, speedY, opacity, wobblePhase, wobbleSpeed;

  _Particle({
    required this.x,
    required this.y,
    required this.size,
    required this.speedX,
    required this.speedY,
    required this.opacity,
    required this.wobblePhase,
    required this.wobbleSpeed,
  });
}

class _ParticlePainter extends CustomPainter {
  final List<_Particle> particles;
  final double progress;
  final Color baseColor;

  _ParticlePainter({
    required this.particles,
    required this.progress,
    required this.baseColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final p in particles) {
      
      final t = progress;
      final wobble = sin(t * pi * 2 * p.wobbleSpeed + p.wobblePhase) * 0.02;
      var px = (p.x + p.speedX * t + wobble) % 1.0;
      var py = (p.y + p.speedY * t) % 1.0;
      if (px < 0) px += 1.0;
      if (py < 0) py += 1.0;

      
      final pulseOpacity =
          p.opacity * (0.5 + 0.5 * sin(t * pi * 4 + p.wobblePhase));

      final paint = Paint()
        ..color = baseColor.withValues(alpha: pulseOpacity)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, p.size * 0.8);

      canvas.drawCircle(
        Offset(px * size.width, py * size.height),
        p.size,
        paint,
      );

      
      final corePaint = Paint()
        ..color = Colors.white.withValues(alpha: pulseOpacity * 0.5);
      canvas.drawCircle(
        Offset(px * size.width, py * size.height),
        p.size * 0.3,
        corePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ParticlePainter oldDelegate) => true;
}
