import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ReviewCard extends StatefulWidget {
  final String name;
  final String location;
  final String review;
  final int rating;
  final String avatar;

  const ReviewCard({
    super.key,
    required this.name,
    required this.location,
    required this.review,
    required this.rating,
    required this.avatar,
  });

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _isHovered ? -6 : 0, 0),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _isHovered
              ? AppTheme.accentPurple.withValues(alpha: 0.08)
              : AppTheme.accentPurple.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: _isHovered
                ? AppTheme.accentAmber.withValues(alpha: 0.35)
                : AppTheme.accentLavender.withValues(alpha: 0.1),
          ),
          boxShadow: [
            BoxShadow(
              color: _isHovered
                  ? AppTheme.accentAmber.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.15),
              blurRadius: _isHovered ? 25 : 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShaderMask(
              shaderCallback: (bounds) =>
                  AppTheme.accentGradient.createShader(bounds),
              child: const Icon(Icons.format_quote,
                  color: Colors.white, size: 32),
            ),
            const SizedBox(height: 16),
            Text(
              widget.review,
              style: TextStyle(
                fontSize: 15,
                color: Colors.white.withValues(alpha: 0.8),
                height: 1.6,
                fontStyle: FontStyle.italic,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: List.generate(
                5,
                (i) => Icon(
                  i < widget.rating
                      ? Icons.star_rounded
                      : Icons.star_border_rounded,
                  color: AppTheme.accentAmber,
                  size: 20,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Divider(
              color: AppTheme.accentLavender.withValues(alpha: 0.1),
              height: 1,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentPurple.withValues(alpha: 0.3),
                        blurRadius: 8,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      widget.avatar,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      widget.location,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
