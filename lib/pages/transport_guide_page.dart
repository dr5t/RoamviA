import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

class TransportGuidePage extends StatefulWidget {
  const TransportGuidePage({super.key});

  @override
  State<TransportGuidePage> createState() => _TransportGuidePageState();
}

class _TransportGuidePageState extends State<TransportGuidePage> {
  String _selectedCity = 'All';

  List<Map<String, String>> get _filtered {
    if (_selectedCity == 'All') return SiteContent.transportData;
    return SiteContent.transportData
        .where((t) => t['city'] == _selectedCity)
        .toList();
  }

  List<String> get _cities {
    return ['All', ...SiteContent.transportData.map((t) => t['city']!).toSet()];
  }

  IconData _modeIcon(String mode) {
    switch (mode) {
      case 'Metro': return Icons.subway;
      case 'Local Train': return Icons.train;
      case 'Auto': return Icons.electric_rickshaw;
      case 'BEST Bus': return Icons.directions_bus;
      case 'KSRTC Bus': return Icons.directions_bus;
      case 'Local Bus': return Icons.directions_bus;
      case 'Scooter Rental': return Icons.two_wheeler;
      default: return Icons.directions;
    }
  }

  Color _modeColor(String mode) {
    switch (mode) {
      case 'Metro': return AppTheme.accentPurple;
      case 'Local Train': return AppTheme.accentPink;
      case 'Auto': return AppTheme.accentAmber;
      case 'Scooter Rental': return Colors.greenAccent;
      default: return AppTheme.accentLavender;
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
              shaderCallback: (bounds) =>
                  AppTheme.accentGradient.createShader(bounds),
              child: Text(
                '🚇 Local Transport Guide',
                style: TextStyle(
                  fontSize: isMobile ? 28 : 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Navigate like a local — metro, bus, auto & taxi info for every city',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 32),

            
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _cities.map((city) {
                  final selected = city == _selectedCity;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedCity = city),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          gradient:
                              selected ? AppTheme.accentGradient : null,
                          color: selected ? null : AppTheme.surfaceWhite,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? Colors.transparent
                                : AppTheme.borderWhite,
                          ),
                        ),
                        child: Text(
                          city,
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppTheme.textSecondary,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            ..._filtered.map((t) {
              final color = _modeColor(t['mode']!);
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.accentLavender.withValues(alpha: 0.1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(_modeIcon(t['mode']!),
                              color: color, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(t['mode']!,
                                      style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16)),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color:
                                          color.withValues(alpha: 0.1),
                                      borderRadius:
                                          BorderRadius.circular(6),
                                    ),
                                    child: Text(t['city']!,
                                        style: TextStyle(
                                            color: color, fontSize: 11)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(t['info']!,
                                  style: const TextStyle(
                                      color: AppTheme.textMuted,
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: AppTheme.warmGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(t['fare']!,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentAmber.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                            color: AppTheme.accentAmber.withValues(alpha: 0.12)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.lightbulb_outline,
                              size: 14, color: AppTheme.accentAmber),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(t['tip']!,
                                style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.6),
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
