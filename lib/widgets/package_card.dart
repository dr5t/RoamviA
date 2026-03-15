import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class PackageCard extends StatefulWidget {
  final String title;
  final String duration;
  final String price;
  final String imageUrl;
  final String buttonText;
  final VoidCallback? onTap;

  const PackageCard({
    super.key,
    required this.title,
    required this.duration,
    required this.price,
    required this.imageUrl,
    required this.buttonText,
    this.onTap,
  });

  @override
  State<PackageCard> createState() => _PackageCardState();
}

class _PackageCardState extends State<PackageCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isHovered ? -8 : 0, 0),
          decoration: BoxDecoration(
            color: AppTheme.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isHovered
                  ? AppTheme.accentPurple.withValues(alpha: 0.4)
                  : AppTheme.borderWhite,
            ),
            boxShadow: [
              BoxShadow(
                color: _isHovered
                    ? AppTheme.accentPurple.withValues(alpha: 0.2)
                    : Colors.black.withValues(alpha: 0.2),
                blurRadius: _isHovered ? 30 : 15,
                spreadRadius: _isHovered ? 2 : 0,
                offset: const Offset(0, 8),
              ),
              if (_isHovered)
                BoxShadow(
                  color: AppTheme.accentPink.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(5, 5),
                ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20)),
                child: SizedBox(
                  height: 200,
                  width: double.infinity,
                  child: AnimatedScale(
                    scale: _isHovered ? 1.05 : 1.0,
                    duration: const Duration(milliseconds: 500),
                    child: Image.network(
                      widget.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppTheme.bgSecondary,
                        child: const Icon(Icons.image,
                            color: AppTheme.textMuted),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.schedule,
                            size: 16, color: AppTheme.textMuted),
                        const SizedBox(width: 6),
                        Text(
                          widget.duration,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Starting from',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textMuted,
                              ),
                            ),
                            ShaderMask(
                              shaderCallback: (bounds) => AppTheme
                                  .warmGradient
                                  .createShader(bounds),
                              child: Text(
                                widget.price,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            gradient: _isHovered
                                ? AppTheme.accentGradient
                                : null,
                            color: _isHovered
                                ? null
                                : AppTheme.surfaceWhite,
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: _isHovered
                                ? [
                                    BoxShadow(
                                      color: AppTheme.accentPurple
                                          .withValues(alpha: 0.3),
                                      blurRadius: 12,
                                      spreadRadius: 1,
                                    ),
                                  ]
                                : [],
                          ),
                          child: Text(
                            widget.buttonText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
