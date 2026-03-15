import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';

class CancellationTermsPage extends StatelessWidget {
  const CancellationTermsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(
            child: NavBar(),
          ),
          SliverToBoxAdapter(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 60, horizontal: 24),
              decoration: BoxDecoration(
                color: AppTheme.bgCard,
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.borderWhite,
                  ),
                ),
              ),
              child: const Column(
                children: [
                  Text(
                    'Cancellation Terms',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Understanding your cancellation rights and refund eligibility.',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppTheme.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 800),
                child: const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _PolicySection(
                        title: '1. Standard Cancellation',
                        content: 'For most standard bookings, you can cancel up to 48 hours before the start of the trip for a full refund minus any non-refundable deposits. Cancellations made within 48 hours are generally non-refundable.',
                      ),
                      _PolicySection(
                        title: '2. Non-Refundable Rates',
                        content: 'Certain discounted rates or special promotional packages may be fully non-refundable at the time of booking. This will always be explicitly clearly stated before you complete your purchase.',
                      ),
                      _PolicySection(
                        title: '3. Processing Time',
                        content: 'Refunds for eligible cancellations are typically processed within 5-10 business days, depending on your original payment method and financial institution.',
                      ),
                      _PolicySection(
                        title: '4. Force Majeure Options',
                        content: 'In the event of severe weather, natural disasters, or other uncontrollable events that force a cancellation of your trip by us, you will receive either a complete refund or a travel credit for a future date of your choosing.',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: FooterWidget(),
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String content;

  const _PolicySection({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.textSecondary,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}
