import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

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
                '🔒 Privacy Policy',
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

            _section('1. Information We Collect', [
              'Personal information you provide when creating an account (name, email, phone number)',
              'Location data when you use our trip planning and navigation features',
              'Travel preferences and itinerary data to personalize your experience',
              'Device information and usage analytics to improve our services',
              'Photos and documents you voluntarily upload to the Travel Document Organizer',
            ]),

            _section('2. How We Use Your Information', [
              'To provide and personalize AI-powered trip planning and recommendations',
              'To generate budget calculations, crowd predictions, and weather-aware itineraries',
              'To enable features like Emergency SOS, live location sharing, and travel social networking',
              'To send you price alerts, travel updates, and relevant notifications',
              'To improve our platform through aggregated, anonymized analytics',
            ]),

            _section('3. Data Sharing & Third Parties', [
              'We do NOT sell your personal data to any third party',
              'We may share anonymized, aggregated data with analytics partners',
              'Social features (Travel Social Network) let you share content publicly — this is opt-in',
              'Emergency SOS data is shared only with your designated emergency contacts',
              'Payment information is processed securely through certified payment processors',
            ]),

            _section('4. Data Storage & Security', [
              'All data is encrypted in transit (TLS 1.3) and at rest (AES-256)',
              'Travel documents are stored with end-to-end encryption',
              'Biometric and face data (if used) is processed locally on device',
              'We retain your data only as long as your account is active, or as required by law',
              'You can request full data export or deletion at any time',
            ]),

            _section('5. Your Rights', [
              'Access: Request a copy of all your personal data',
              'Correction: Update or correct any inaccurate information',
              'Deletion: Request permanent deletion of your account and data',
              'Portability: Export your trips, itineraries, and bookmarks in standard formats',
              'Opt-out: Disable tracking, notifications, and personalization at any time',
            ]),

            _section('6. Cookies & Tracking', [
              'We use essential cookies for authentication and session management',
              'Analytics cookies help us understand how you use our features (opt-out available)',
              'We do NOT use third-party advertising trackers',
              'You can manage cookie preferences from your browser settings',
            ]),

            _section('7. Children\'s Privacy', [
              'RoamviA is not intended for children under 13',
              'We do not knowingly collect data from children',
              'If we discover such data has been collected, we will delete it immediately',
            ]),

            _section('8. Contact Us', [
              'Email: privacy@roamvia.com',
              'Support: Help Center via the website',
              'Address: RoamviA Pvt. Ltd., Bengaluru, India',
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
