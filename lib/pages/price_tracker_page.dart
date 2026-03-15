import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class PriceTrackerPage extends StatefulWidget {
  const PriceTrackerPage({super.key});

  @override
  State<PriceTrackerPage> createState() => _PriceTrackerPageState();
}

class _PriceTrackerPageState extends State<PriceTrackerPage> {
  String _filter = 'All';
  final Set<int> _alerts = {};

  List<Map<String, dynamic>> get _filtered {
    if (_filter == 'All') return SiteContent.priceTrackerItems;
    return SiteContent.priceTrackerItems
        .where((i) => i['type'] == _filter)
        .toList();
  }

  String _formatCurrency(int amount) {
    return '₹${amount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}';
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
                  AppTheme.warmGradient.createShader(bounds),
              child: Text(
                '📉 Smart Price Tracker',
                style: TextStyle(
                  fontSize: isMobile ? 28 : 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Track flight & hotel prices — get alerts on price drops',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 32),

            
            Row(
              children: ['All', 'Flight', 'Hotel'].map((f) {
                final selected = f == _filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _filter = f),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        gradient:
                            selected ? AppTheme.warmGradient : null,
                        color: selected ? null : AppTheme.surfaceWhite,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: selected
                              ? Colors.transparent
                              : AppTheme.borderWhite,
                        ),
                      ),
                      child: Text(
                        f,
                        style: TextStyle(
                          color: selected
                              ? Colors.white
                              : AppTheme.textSecondary,
                          fontWeight:
                              selected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            
            ..._filtered.asMap().entries.map((entry) {
              final i = entry.key;
              final item = entry.value;
              final current = item['current'] as int;
              final expected = item['expected'] as int;
              final isDown = item['trend'] == 'down';
              final savings = current - expected;
              final hasAlert = _alerts.contains(i);

              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: hasAlert
                        ? AppTheme.accentAmber.withValues(alpha: 0.3)
                        : AppTheme.accentLavender.withValues(alpha: 0.1),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: (item['type'] == 'Flight'
                                    ? AppTheme.accentPurple
                                    : AppTheme.accentPink)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            item['type'] == 'Flight'
                                ? Icons.flight
                                : Icons.hotel,
                            color: item['type'] == 'Flight'
                                ? AppTheme.accentPurple
                                : AppTheme.accentPink,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item['route'] as String,
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16)),
                              Text(
                                '${item['type']} • ${item['airline']}',
                                style: const TextStyle(
                                    color: AppTheme.textMuted, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: (isDown ? Colors.greenAccent : Colors.redAccent)
                                .withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isDown
                                    ? Icons.trending_down
                                    : Icons.trending_up,
                                size: 16,
                                color: isDown
                                    ? Colors.greenAccent
                                    : Colors.redAccent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isDown ? 'Price Drop' : 'Rising',
                                style: TextStyle(
                                  color: isDown
                                      ? Colors.greenAccent
                                      : Colors.redAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Current Price',
                                  style: TextStyle(
                                      color: AppTheme.textMuted,
                                      fontSize: 12)),
                              const SizedBox(height: 4),
                              Text(_formatCurrency(current),
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 22)),
                            ],
                          ),
                        ),
                        Icon(Icons.arrow_forward,
                            color: AppTheme.textMuted, size: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text('Expected Price',
                                  style: TextStyle(
                                      color: AppTheme.textMuted,
                                      fontSize: 12)),
                              const SizedBox(height: 4),
                              ShaderMask(
                                shaderCallback: (bounds) =>
                                    (isDown
                                            ? const LinearGradient(colors: [
                                                Colors.greenAccent,
                                                Colors.tealAccent
                                              ])
                                            : const LinearGradient(colors: [
                                                Colors.redAccent,
                                                Colors.orangeAccent
                                              ]))
                                        .createShader(bounds),
                                child: Text(
                                  _formatCurrency(expected),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 22),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (isDown) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '💰 Save ${_formatCurrency(savings)} — wait for the drop!',
                          style: const TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 13,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () => setState(() {
                        if (hasAlert)
                          _alerts.remove(i);
                        else
                          _alerts.add(i);
                      }),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          gradient: hasAlert
                              ? null
                              : AppTheme.accentGradient,
                          color: hasAlert
                              ? AppTheme.accentAmber.withValues(alpha: 0.12)
                              : null,
                          borderRadius: BorderRadius.circular(12),
                          border: hasAlert
                              ? Border.all(
                                  color: AppTheme.accentAmber
                                      .withValues(alpha: 0.3))
                              : null,
                        ),
                        child: Center(
                          child: Text(
                            hasAlert
                                ? '🔔 Alert Set!'
                                : '🔔 Set Price Alert',
                            style: TextStyle(
                              color: hasAlert
                                  ? AppTheme.accentAmber
                                  : Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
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
