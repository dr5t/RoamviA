import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class VisaCheckerPage extends StatefulWidget {
  const VisaCheckerPage({super.key});

  @override
  State<VisaCheckerPage> createState() => _VisaCheckerPageState();
}

class _VisaCheckerPageState extends State<VisaCheckerPage> {
  String? _selected;

  List<String> get _countries => SiteContent.visaRequirements.keys.toList();

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);
    final info = _selected != null
        ? SiteContent.visaRequirements[_selected]
        : null;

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
                '🛂 Visa & Travel Requirements',
                style: TextStyle(
                  fontSize: isMobile ? 28 : 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check visa, passport & vaccination requirements instantly',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 32),

            
            const Text('Select Destination',
                style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _countries.map((country) {
                final selected = country == _selected;
                return GestureDetector(
                  onTap: () => setState(() => _selected = country),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                    decoration: BoxDecoration(
                      gradient:
                          selected ? AppTheme.accentGradient : null,
                      color: selected ? null : AppTheme.surfaceWhite,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: selected
                            ? Colors.transparent
                            : AppTheme.borderWhite,
                      ),
                      boxShadow: selected
                          ? [
                              BoxShadow(
                                color: AppTheme.accentPurple
                                    .withValues(alpha: 0.3),
                                blurRadius: 10,
                              ),
                            ]
                          : [],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.flag,
                            size: 16,
                            color: selected
                                ? Colors.white
                                : AppTheme.textMuted),
                        const SizedBox(width: 6),
                        Text(
                          country,
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppTheme.textSecondary,
                            fontWeight: selected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            if (info != null) ...[
              const SizedBox(height: 32),

              
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.accentPurple.withValues(alpha: 0.15),
                      AppTheme.accentPink.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                      color: AppTheme.accentPurple.withValues(alpha: 0.3)),
                ),
                child: Column(
                  children: [
                    Icon(
                      info['visa']!.contains('on Arrival') ||
                              info['visa']!.contains('Free')
                          ? Icons.check_circle
                          : Icons.pending,
                      color: info['visa']!.contains('on Arrival') ||
                              info['visa']!.contains('Free')
                          ? Colors.greenAccent
                          : AppTheme.accentAmber,
                      size: 36,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      info['visa']!,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'for Indian passport holders',
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.5),
                          fontSize: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              
              _InfoRow(icon: Icons.badge, label: 'Passport Validity',
                  value: 'Min ${info['validity']!} from travel date'),
              _InfoRow(icon: Icons.calendar_today, label: 'Max Stay',
                  value: info['stay']!),
              _InfoRow(icon: Icons.vaccines, label: 'Vaccination',
                  value: info['vaccination']!),
              _InfoRow(icon: Icons.currency_exchange, label: 'Currency',
                  value: info['currency']!),
              _InfoRow(icon: Icons.info_outline, label: 'Important Note',
                  value: info['note']!, isHighlight: true),
            ],
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool isHighlight;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlight
            ? AppTheme.accentAmber.withValues(alpha: 0.06)
            : AppTheme.accentPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isHighlight
              ? AppTheme.accentAmber.withValues(alpha: 0.15)
              : AppTheme.accentLavender.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: (isHighlight ? AppTheme.accentAmber : AppTheme.accentPurple)
                  .withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon,
                color: isHighlight ? AppTheme.accentAmber : AppTheme.accentLavender,
                size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 12)),
                const SizedBox(height: 4),
                Text(value,
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
