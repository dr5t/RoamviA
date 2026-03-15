import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class DestinationCard extends StatefulWidget {
  final String name;
  final String description;
  final String imageUrl;
  final String buttonText;
  final VoidCallback? onTap;

  const DestinationCard({
    super.key,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.buttonText,
    this.onTap,
  });

  @override
  State<DestinationCard> createState() => _DestinationCardState();
}

class _DestinationCardState extends State<DestinationCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    );
    _glowAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _controller.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _controller.reverse();
      },
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Container(
              height: 420,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.accentPurple
                        .withValues(alpha: _glowAnimation.value * 0.35),
                    blurRadius: 25 * _glowAnimation.value,
                    spreadRadius: 2 * _glowAnimation.value,
                  ),
                  BoxShadow(
                    color: AppTheme.accentPink
                        .withValues(alpha: _glowAnimation.value * 0.15),
                    blurRadius: 20 * _glowAnimation.value,
                    spreadRadius: 1 * _glowAnimation.value,
                    offset: const Offset(5, 5),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    
                    Transform.scale(
                      scale: _scaleAnimation.value,
                      child: Image.network(
                        widget.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: AppTheme.bgCard,
                          child: const Icon(Icons.image,
                              color: AppTheme.textMuted, size: 48),
                        ),
                      ),
                    ),
                    
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.bgPrimary.withValues(alpha: 0.9),
                            AppTheme.bgPrimary
                                .withValues(alpha: _isHovered ? 0.5 : 0.3),
                            Colors.transparent,
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                    
                    if (_glowAnimation.value > 0)
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.accentPurple
                                .withValues(
                                    alpha: _glowAnimation.value * 0.5),
                            width: 1.5,
                          ),
                        ),
                      ),
                    
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                color: AppTheme.accentAmber,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  widget.name,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.description,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withValues(alpha: 0.7),
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 16),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            padding: EdgeInsets.symmetric(
                              horizontal: _isHovered ? 20 : 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: _isHovered
                                  ? AppTheme.accentGradient
                                  : null,
                              color: _isHovered
                                  ? null
                                  : AppTheme.accentPurple
                                      .withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: _isHovered
                                    ? Colors.transparent
                                    : AppTheme.accentLavender
                                        .withValues(alpha: 0.3),
                              ),
                              boxShadow: _isHovered
                                  ? [
                                      BoxShadow(
                                        color: AppTheme.accentPurple
                                            .withValues(alpha: 0.3),
                                        blurRadius: 10,
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Text(
                              widget.buttonText,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
