import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

class TermsPage extends StatelessWidget {
  const TermsPage({super.key});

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
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.arrow_back_ios, size: 16, color: AppTheme.accentLavender),
                    const SizedBox(width: 8),
                    const Text('Back to Home', style: TextStyle(color: AppTheme.accentLavender)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            ShaderMask(
              shaderCallback: (bounds) => AppTheme.accentGradient.createShader(bounds),
              child: Text(
                '📜 Terms of Service',
                style: TextStyle(
                  fontSize: isMobile ? 28 : 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Last updated: March 5, 2026',
              style: TextStyle(color: AppTheme.textMuted, fontSize: 14),
            ),
            const SizedBox(height: 32),

            _section('1. Acceptance of Terms', [
              'By accessing or using RoamviA, you agree to be bound by these Terms of Service',
              'If you do not agree to these terms, you must not use the platform',
              'We reserve the right to modify these terms at any time with prior notice',
            ]),

            _section('2. Account Registration', [
              'You must provide accurate and complete information when creating an account',
              'You are responsible for maintaining the confidentiality of your credentials',
              'You must be at least 13 years old to create an account',
              'One person may not maintain more than one active account',
            ]),

            _section('3. Use of Services', [
              'RoamviA provides AI-powered travel planning, budgeting, and social networking tools',
              'All AI-generated itineraries and recommendations are suggestions — verify details independently',
              'You agree not to use the platform for any illegal or unauthorized purpose',
              'Automated scraping, data mining, or bot access is strictly prohibited',
              'You may not upload harmful, offensive, or misleading content to the social features',
            ]),

            _section('4. Travel & Safety Disclaimer', [
              'RoamviA is a planning tool — we are NOT a travel agency or booking service',
              'All prices shown in the Smart Price Tracker and Budget Calculator are estimates',
              'Crowd predictions and weather data are approximations based on historical patterns',
              'The Emergency SOS feature is an aid, not a replacement for local emergency services (dial 112/911)',
              'Always verify visa requirements with the official embassy before traveling',
            ]),

            _section('5. Intellectual Property', [
              'All content, designs, logos, and code on RoamviA are our intellectual property',
              'User-generated content (posts, reviews, photos) remains your property',
              'By posting content, you grant us a non-exclusive license to display it on the platform',
              'You may not reproduce, modify, or distribute our content without permission',
            ]),

            _section('6. Payment & Billing', [
              'Certain premium features may require a subscription or one-time payment',
              'All payments are processed through secure, PCI-compliant payment processors',
              'Refunds are handled on a case-by-case basis within 14 days of purchase',
              'Prices may change with 30 days\' advance notice to existing subscribers',
            ]),

            _section('7. Data & Privacy', [
              'Your use of RoamviA is also governed by our Privacy Policy',
              'We collect only the data necessary to provide and improve our services',
              'You can request data export or deletion at any time via account settings',
            ]),

            _section('8. Limitation of Liability', [
              'RoamviA is provided "as is" without warranties of any kind',
              'We are not liable for any damages arising from the use of our platform',
              'We are not responsible for third-party services linked from our platform',
              'Our total liability shall not exceed the amount you paid in the last 12 months',
            ]),

            _section('9. Termination', [
              'We may suspend or terminate accounts that violate these terms',
              'You may delete your account at any time from your profile settings',
              'Upon termination, your data will be deleted within 30 days unless legally required',
            ]),

            _section('10. Governing Law', [
              'These terms are governed by the laws of India',
              'Any disputes shall be resolved in the courts of Bengaluru, Karnataka',
              'For support, contact us at legal@roamvia.com',
            ]),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<String> points) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w700,
              fontSize: 20,
            ),
          ),
          const SizedBox(height: 12),
          ...points.map((point) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 7),
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppTheme.accentGradient,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        point,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.65),
                          fontSize: 15,
                          height: 1.6,
                        ),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }
}
