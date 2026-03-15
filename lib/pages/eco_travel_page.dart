import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

class EcoTravelPage extends StatelessWidget {
  const EcoTravelPage({super.key});

  IconData _getIcon(String type) {
    switch (type) {
      case 'train': return Icons.train;
      case 'hotel': return Icons.hotel;
      case 'plastic': return Icons.delete_sweep;
      case 'food': return Icons.restaurant;
      case 'cycle': return Icons.directions_bike;
      case 'community': return Icons.people;
      case 'nature': return Icons.park;
      case 'offset': return Icons.eco;
      default: return Icons.eco;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_back_ios,
                      size: 16, color: AppTheme.accentLavender),
                  const SizedBox(width: 8),
                  const Text('Back to Home',
                      style: TextStyle(color: AppTheme.accentLavender)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Colors.greenAccent, Colors.tealAccent],
              ).createShader(bounds),
              child: Text(
                '🌱 Sustainable Travel',
                style: TextStyle(
                  fontSize: isMobile ? 28 : 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Travel responsibly — eco-friendly tips for a greener planet',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 16),

            
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.greenAccent.withValues(alpha: 0.08),
                    Colors.tealAccent.withValues(alpha: 0.03),
                  ],
                ),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                    color: Colors.greenAccent.withValues(alpha: 0.2)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Colors.greenAccent, Colors.tealAccent]),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.eco,
                        color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Your Eco Score',
                            style: TextStyle(
                                color: AppTheme.textMuted, fontSize: 13)),
                        const SizedBox(height: 4),
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              const LinearGradient(colors: [
                            Colors.greenAccent,
                            Colors.tealAccent,
                          ]).createShader(bounds),
                          child: const Text(
                            '🌿 Green Traveler',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('Follow these tips to reduce your footprint',
                            style: TextStyle(
                                color: AppTheme.textMuted, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            ...SiteContent.ecoTips.map((tip) => _EcoCard(
                  tip: tip,
                  icon: _getIcon(tip['icon']!),
                )),
          ],
        ),
      ),
    );
  }
}

class _EcoCard extends StatefulWidget {
  final Map<String, String> tip;
  final IconData icon;

  const _EcoCard({required this.tip, required this.icon});

  @override
  State<_EcoCard> createState() => _EcoCardState();
}

class _EcoCardState extends State<_EcoCard> {
  bool _isHovered = false;
  bool _committed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(20),
        transform: Matrix4.translationValues(0, _isHovered ? -4 : 0, 0),
        decoration: BoxDecoration(
          color: _committed
              ? Colors.greenAccent.withValues(alpha: 0.06)
              : AppTheme.accentPurple.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _committed
                ? Colors.greenAccent.withValues(alpha: 0.2)
                : _isHovered
                    ? Colors.greenAccent.withValues(alpha: 0.2)
                    : AppTheme.accentLavender.withValues(alpha: 0.1),
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: Colors.greenAccent.withValues(alpha: 0.08),
                    blurRadius: 16,
                  ),
                ]
              : [],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.greenAccent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(widget.icon,
                  color: Colors.greenAccent, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(widget.tip['category']!,
                            style: const TextStyle(
                                color: Colors.greenAccent,
                                fontSize: 11,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(widget.tip['title']!,
                      style: const TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(widget.tip['description']!,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 14,
                          height: 1.4)),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.tealAccent.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.eco,
                            size: 14, color: Colors.tealAccent),
                        const SizedBox(width: 6),
                        Text(widget.tip['impact']!,
                            style: const TextStyle(
                                color: Colors.tealAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => setState(() => _committed = !_committed),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: _committed
                      ? const LinearGradient(
                          colors: [Colors.greenAccent, Colors.tealAccent])
                      : null,
                  color: _committed ? null : AppTheme.surfaceWhite,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _committed
                        ? Colors.transparent
                        : AppTheme.borderWhite,
                  ),
                ),
                child: Text(
                  _committed ? '✓ Committed' : 'I\'ll do this',
                  style: TextStyle(
                    color: _committed ? Colors.white : AppTheme.textMuted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
