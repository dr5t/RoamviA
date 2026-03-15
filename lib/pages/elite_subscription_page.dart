import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/business_service.dart';

class EliteSubscriptionPage extends StatefulWidget {
  const EliteSubscriptionPage({super.key});

  @override
  State<EliteSubscriptionPage> createState() => _EliteSubscriptionPageState();
}

class _EliteSubscriptionPageState extends State<EliteSubscriptionPage> {
  final BusinessService _business = BusinessService();
  bool _isProcessing = false;

  void _handleSubscribe() async {
    setState(() => _isProcessing = true);
    await _business.upgradeToElite();
    if (mounted) {
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Welcome to RoamviA Elite! 💎'),
          backgroundColor: Colors.amber,
        ),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: Stack(
        children: [
          
          Container(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topRight,
                radius: 1.5,
                colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
              ),
            ),
          ),
          
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 80),
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 48),
                _buildEliteCard(isMobile),
                const SizedBox(height: 48),
                _buildBenefitsGrid(isMobile),
                const SizedBox(height: 48),
                _buildComparisonTable(isMobile),
                const SizedBox(height: 64),
                _buildFAQSection(),
                const SizedBox(height: 100),
              ],
            ),
          ),
          
          if (_isProcessing)
            Container(
              color: Colors.black54,
              child: const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.amber),
                    SizedBox(height: 16),
                    Text('Securing your Elite status...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => context.pop(),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.close, color: AppTheme.textMuted),
              SizedBox(width: 8),
              Text('Close', style: TextStyle(color: AppTheme.textMuted)),
            ],
          ),
        ),
        const SizedBox(height: 32),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(colors: [Colors.amber, Colors.orangeAccent, Colors.yellowAccent]).createShader(bounds),
          child: const Text(
            'RoamviA Elite',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -1,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Elevate your travel to extraordinary heights',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 18),
        ),
      ],
    );
  }

  Widget _buildEliteCard(bool isMobile) {
    return Container(
      width: isMobile ? double.infinity : 400,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.amber.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(color: Colors.amber.withOpacity(0.1), blurRadius: 40, spreadRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.amber.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'MOST POPULAR',
              style: TextStyle(color: Colors.amber, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1.2),
            ),
          ),
          const SizedBox(height: 24),
          const Text('Unlimited Access', style: TextStyle(color: AppTheme.textMuted, fontSize: 16)),
          const SizedBox(height: 8),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('₹', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, height: 1.5)),
              Text('1,499', style: TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.w900)),
              Text('/mo', style: TextStyle(color: AppTheme.textMuted, fontSize: 18, height: 3.5)),
            ],
          ),
          const SizedBox(height: 32),
          _buildFeature('Everything in Free plan'),
          _buildFeature('24/7 VIP Concierge Support'),
          _buildFeature('Exclusive Luxury Deals (up to 40% off)'),
          _buildFeature('AR Monument Guide - Unlimited'),
          _buildFeature('Priority Booking & No Ads'),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _handleSubscribe,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 0,
              ),
              child: const Text('UPGRADE TO ELITE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 1.1)),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Cancel anytime. No hidden fees.', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildFeature(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded, color: Colors.amber, size: 20),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 14))),
        ],
      ),
    );
  }

  Widget _buildBenefitsGrid(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Why RoamviA Elite?', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 32),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: isMobile ? 1 : 3,
          mainAxisSpacing: 24,
          crossAxisSpacing: 24,
          childAspectRatio: isMobile ? 2.5 : 1.2,
          children: [
            _buildBenefitItem(Icons.support_agent_rounded, 'VIP Concierge', 'Personal travel assistant to handle bookings and requests.'),
            _buildBenefitItem(Icons.diamond_rounded, 'Luxury Stays', 'Exclusive access to private villas, castles, and mansions.'),
            _buildBenefitItem(Icons.auto_awesome_rounded, 'AI Optimization+', 'Enhanced AI itinerary tools with real-time flight data.'),
            _buildBenefitItem(Icons.verified_user_rounded, 'Elite Safety', 'Priority emergency response and insurance integration.'),
            _buildBenefitItem(Icons.block_rounded, 'No Ads', 'Clean, focused experience across all platforms.'),
            _buildBenefitItem(Icons.loyalty_rounded, 'Hidden Deals', 'Access secret discounts not available to public users.'),
          ],
        ),
      ],
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String desc) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.amber, size: 32),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(desc, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildComparisonTable(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Compare Plans', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
        const SizedBox(height: 32),
        Table(
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(1),
            2: FlexColumnWidth(1),
          },
          border: TableBorder(bottom: BorderSide(color: Colors.white.withOpacity(0.1))),
          children: [
            _buildTableRow('Feature', 'Free', 'Elite', isHeader: true),
            _buildTableRow('Trip Planning', 'Basic', 'Advanced'),
            _buildTableRow('AI Assistant', 'Standard', 'Premium'),
            _buildTableRow('Ads', 'Yes', 'None'),
            _buildTableRow('Concierge', 'No', '24/7 VIP'),
            _buildTableRow('Luxury Hub', 'View Only', 'Full Access'),
            _buildTableRow('AR Guide', 'Limited', 'Unlimited'),
          ],
        ),
      ],
    );
  }

  TableRow _buildTableRow(String feature, String free, String elite, {bool isHeader = false}) {
    final style = TextStyle(
      color: isHeader ? AppTheme.textMuted : Colors.white,
      fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
      fontSize: 14,
    );
    return TableRow(
      children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Text(feature, style: style)),
        Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Center(child: Text(free, style: style))),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Center(
            child: Text(
              elite,
              style: style.copyWith(
                color: isHeader ? style.color : Colors.amberAccent,
                fontWeight: isHeader ? style.fontWeight : FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFAQSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Frequently Asked Questions', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        _buildFAQItem('Can I cancel my subscription anytime?', 'Yes, you can cancel your subscription at any time through the app settings. You will remain Elite until the end of your billing cycle.'),
        _buildFAQItem('What is the VIP Concierge?', 'It is a personalized service where our travel experts assist you with booking flights, hotels, luxury experiences, and handling special requests.'),
        _buildFAQItem('Are there any hidden fees?', 'No hidden fees. The monthly price includes all mentioned benefits.'),
      ],
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Text(answer, style: const TextStyle(color: AppTheme.textMuted, fontSize: 14, height: 1.5)),
        ],
      ),
    );
  }
}
