import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class SmartToolsHubPage extends StatelessWidget {
  const SmartToolsHubPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Smart Travel Tools', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.bgSecondary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Travel Smarter', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('AI-powered utilities to simplify your journey.', style: TextStyle(color: AppTheme.textMuted, fontSize: 16)),
            const SizedBox(height: 32),

            _buildToolCard(
              context,
              'Packing Assistant',
              'Generate an AI-curated checklist for your trip.',
              '🎒',
              AppTheme.accentLavender,
              '/packing-assistant',
            ),
            _buildToolCard(
              context,
              'Price Predictor',
              'Know exactly when to buy flights & hotels.',
              '📊',
              AppTheme.accentAmber,
              '/price-predictor',
            ),
            _buildToolCard(
              context,
              'Currency Converter',
              'Real-time exchange rates for global travel.',
              '🪙',
              AppTheme.accentPurple,
              '/currency-converter',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolCard(BuildContext context, String title, String subtitle, String icon, Color color, String route) {
    return GestureDetector(
      onTap: () => context.push(route),
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.bgSecondary,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.borderWhite),
          boxShadow: [
            BoxShadow(color: color.withOpacity(0.05), blurRadius: 20, spreadRadius: 2),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(16)),
              child: Text(icon, style: const TextStyle(fontSize: 32)),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, color: color.withOpacity(0.5), size: 16),
          ],
        ),
      ),
    );
  }
}
