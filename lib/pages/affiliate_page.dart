import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../services/business_service.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class AffiliatePage extends StatefulWidget {
  const AffiliatePage({super.key});
  @override
  State<AffiliatePage> createState() => _AffiliatePageState();
}

class _AffiliatePageState extends State<AffiliatePage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  
  final Map<String, List<Map<String, dynamic>>> _partners = {
    'Hotels & Stays': [
      {'name': 'Taj Hotels', 'type': 'Luxury Chain', 'rating': 4.9, 'price': '₹8,000/night', 'commission': '12%', 'image': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=400',
       'featured': true, 'desc': 'India\'s premier luxury hotel chain with heritage properties'},
      {'name': 'OYO Rooms', 'type': 'Budget Hotel', 'rating': 4.2, 'price': '₹999/night', 'commission': '8%', 'image': 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=400',
       'featured': false, 'desc': 'Affordable stays across 800+ cities'},
      {'name': 'Zostel', 'type': 'Backpacker Hostel', 'rating': 4.5, 'price': '₹499/bed', 'commission': '10%', 'image': 'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?w=400',
       'featured': false, 'desc': 'India\'s largest chain of backpacker hostels'},
      {'name': 'Airbnb Experiences', 'type': 'Unique Stays', 'rating': 4.7, 'price': '₹3,000/night', 'commission': '15%', 'image': 'https://images.unsplash.com/photo-1522708323590-d24dbb6b0267?w=400',
       'featured': true, 'desc': 'Unique homestays & experiences'},
    ],
    'Tour Operators': [
      {'name': 'MakeMyTrip', 'type': 'Full Service', 'rating': 4.6, 'price': 'From ₹5,000', 'commission': '10%', 'image': 'https://images.unsplash.com/photo-1488646953014-85cb44e25828?w=400',
       'featured': true, 'desc': 'India\'s leading online travel company'},
      {'name': 'Thrillophilia', 'type': 'Adventure Tours', 'rating': 4.7, 'price': 'From ₹3,500', 'commission': '12%', 'image': 'https://images.unsplash.com/photo-1533130061792-64b345e4a833?w=400',
       'featured': false, 'desc': 'Adventure activities & unique experiences'},
      {'name': 'SOTC Travel', 'type': 'Group Tours', 'rating': 4.4, 'price': 'From ₹15,000', 'commission': '8%', 'image': 'https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?w=400',
       'featured': false, 'desc': 'Curated international & domestic group tours'},
    ],
    'Local Guides': [
      {'name': 'Heritage Walk Delhi', 'type': 'Cultural Guide', 'rating': 4.9, 'price': '₹1,500/tour', 'commission': '20%', 'image': 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=400',
       'featured': true, 'desc': 'Expert-led heritage walks through Old Delhi'},
      {'name': 'Goa Beach Tours', 'type': 'Adventure Guide', 'rating': 4.6, 'price': '₹2,000/tour', 'commission': '18%', 'image': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400',
       'featured': false, 'desc': 'Hidden beaches, water sports & sunset tours'},
      {'name': 'Kerala Backwater Guide', 'type': 'Nature Guide', 'rating': 4.8, 'price': '₹3,000/tour', 'commission': '15%', 'image': 'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=400',
       'featured': false, 'desc': 'Authentic backwater houseboat experiences'},
    ],
    'Food & Dining': [
      {'name': 'EatWith Locals', 'type': 'Home Dining', 'rating': 4.8, 'price': '₹800/meal', 'commission': '15%', 'image': 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400',
       'featured': true, 'desc': 'Authentic home-cooked meals with local families'},
      {'name': 'Zomato Pro', 'type': 'Restaurant Deals', 'rating': 4.5, 'price': '₹500/meal avg', 'commission': '8%', 'image': 'https://images.unsplash.com/photo-1414235077428-338989a2e8c0?w=400',
       'featured': false, 'desc': 'Exclusive discounts at top restaurants'},
      {'name': 'Street Food Tours', 'type': 'Food Walks', 'rating': 4.7, 'price': '₹1,200/tour', 'commission': '18%', 'image': 'https://images.unsplash.com/photo-1601050690597-df0568f70950?w=400',
       'featured': false, 'desc': 'Curated street food crawls in major cities'},
    ],
    'Transport': [
      {'name': 'RedBus', 'type': 'Bus Service', 'rating': 4.4, 'price': 'From ₹300', 'commission': '6%', 'image': 'https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?w=400',
       'featured': false, 'desc': 'Online bus booking across India'},
      {'name': 'Ola/Uber', 'type': 'Ride Hailing', 'rating': 4.3, 'price': 'Variable', 'commission': '5%', 'image': 'https://images.unsplash.com/photo-1449965408869-eaa3f722e40d?w=400',
       'featured': false, 'desc': 'On-demand ride services'},
      {'name': 'Zoomcar', 'type': 'Self-Drive', 'rating': 4.5, 'price': 'From ₹1,500/day', 'commission': '10%', 'image': 'https://images.unsplash.com/photo-1502877338535-766e1452684a?w=400',
       'featured': true, 'desc': 'Self-drive car rentals for road trips'},
    ],
  };

  
  final List<Map<String, dynamic>> _earnings = [
    {'partner': 'Taj Hotels', 'amount': '₹2,400', 'date': 'Mar 5', 'status': 'Confirmed'},
    {'partner': 'Thrillophilia', 'amount': '₹1,050', 'date': 'Mar 3', 'status': 'Pending'},
    {'partner': 'Heritage Walk', 'amount': '₹600', 'date': 'Feb 28', 'status': 'Paid'},
    {'partner': 'EatWith Locals', 'amount': '₹360', 'date': 'Feb 25', 'status': 'Paid'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _partners.keys.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);
    final categories = _partners.keys.toList();

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 100),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GestureDetector(
            onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.arrow_back_ios, size: 16, color: AppTheme.accentLavender),
              const SizedBox(width: 8),
              const Text('Back to Home', style: TextStyle(color: AppTheme.accentLavender)),
            ]),
          ),
          const SizedBox(height: 32),
          ShaderMask(
            shaderCallback: (bounds) => const LinearGradient(colors: [Colors.orangeAccent, Colors.amber]).createShader(bounds),
            child: Text('💰 Travel Partners & Deals', style: TextStyle(fontSize: isMobile ? 28 : 40, fontWeight: FontWeight.w800, color: Colors.white)),
          ),
          const SizedBox(height: 8),
          const Text('Exclusive deals from hotels, tour operators, guides & food vendors',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
          const SizedBox(height: 24),

          
          GestureDetector(
            onTap: () => context.push('/affiliate-dashboard'),
            child: Glassmorphism.blurCard(
              padding: const EdgeInsets.all(20),
              child: Column(children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.account_balance_wallet, color: Colors.amber, size: 24),
                ),
                const SizedBox(width: 16),
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Your Earnings', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 18)),
                  Text('Commission from referrals & bookings', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                ])),
                const Icon(Icons.chevron_right_rounded, color: AppTheme.textMuted),
                const SizedBox(width: 16),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  const Text('₹4,410', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w800, fontSize: 22)),
                  const Text('This month', style: TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                ]),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _EarningsStat(label: 'Total Bookings', value: '23', color: Colors.blueAccent)),
                const SizedBox(width: 12),
                Expanded(child: _EarningsStat(label: 'Conversion Rate', value: '8.2%', color: Colors.greenAccent)),
                const SizedBox(width: 12),
                Expanded(child: _EarningsStat(label: 'Lifetime', value: '₹24,350', color: Colors.amber)),
              ]),
              const SizedBox(height: 16),
              
              ...List.generate(_earnings.length, (i) {
                final e = _earnings[i];
                final statusColor = e['status'] == 'Paid' ? Colors.greenAccent : e['status'] == 'Confirmed' ? Colors.blueAccent : Colors.orangeAccent;
                return Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(color: AppTheme.surfaceWhite, borderRadius: BorderRadius.circular(10)),
                  child: Row(children: [
                    Text(e['partner'] as String, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Text(e['amount'] as String, style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w700, fontSize: 13)),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
                      child: Text(e['status'] as String, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.w700)),
                    ),
                  ]),
                );
              }),
            ]), 
          ), 
          ), 
          const SizedBox(height: 32),

          
          Container(
            decoration: BoxDecoration(color: AppTheme.surfaceWhite, borderRadius: BorderRadius.circular(14)),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: Colors.amber,
              labelColor: Colors.amber,
              unselectedLabelColor: AppTheme.textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              tabAlignment: TabAlignment.start,
              tabs: categories.map((c) => Tab(text: c)).toList(),
            ),
          ),
          const SizedBox(height: 24),

          
          SizedBox(
            height: 800,
            child: TabBarView(
              controller: _tabController,
              children: categories.map((cat) {
                final partners = _partners[cat]!;
                return Column(children: partners.map((partner) => _PartnerCard(partner: partner)).toList());
              }).toList(),
            ),
          ),

          
          const SizedBox(height: 32),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1a1a2e), Color(0xFF16213e)]),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
            ),
            child: Column(children: [
              const Icon(Icons.handshake, color: Colors.amber, size: 48),
              const SizedBox(height: 16),
              const Text('Become a RoamviA Partner', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 22)),
              const SizedBox(height: 8),
              const Text('List your hotel, tours, or services on RoamviA and earn through our affiliate program',
                  textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.amber, Colors.orangeAccent]), borderRadius: BorderRadius.circular(30)),
                child: const Text('Partner With Us', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ]),
          ),
          const SizedBox(height: 120),
        ],
      ),
    ),
  );
}
}

class _EarningsStat extends StatelessWidget {
  final String label, value;
  final Color color;
  const _EarningsStat({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12), border: Border.all(color: color.withValues(alpha: 0.15))),
      child: Column(children: [
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 10), textAlign: TextAlign.center),
      ]),
    );
  }
}

class _PartnerCard extends StatelessWidget {
  final Map<String, dynamic> partner;
  const _PartnerCard({required this.partner});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: partner['featured'] == true ? Colors.amber.withValues(alpha: 0.04) : AppTheme.accentPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: partner['featured'] == true ? Colors.amber.withValues(alpha: 0.2) : AppTheme.accentLavender.withValues(alpha: 0.1)),
      ),
      child: Column(children: [
        Stack(children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.network(partner['image'] as String, width: double.infinity, height: 160, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(height: 160, color: AppTheme.bgCard)),
          ),
          if (partner['featured'] == true)
            Positioned(top: 12, left: 12, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(gradient: const LinearGradient(colors: [Colors.amber, Colors.orangeAccent]), borderRadius: BorderRadius.circular(12)),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.star, color: Colors.white, size: 14),
                SizedBox(width: 4),
                Text('Featured', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
              ]),
            )),
          Positioned(top: 12, right: 12, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: Colors.greenAccent.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(12)),
            child: Text('${partner['commission']} commission', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
          )),
        ]),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(partner['name'] as String, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 18)),
              Text(partner['type'] as String, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
              const SizedBox(height: 4),
              Text(partner['desc'] as String, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.star, color: Colors.amber, size: 16),
                Text(' ${partner['rating']}', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14)),
                const SizedBox(width: 16),
                Text(partner['price'] as String, style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w700, fontSize: 14)),
              ]),
            ])),
            Column(children: [
              GestureDetector(
                onTap: () => launchUrl(Uri.parse('https://www.roamvia.com/book')),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Colors.amber, Colors.orangeAccent]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text('Book Now', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () {
                  final link = BusinessService().generateReferralLink(partner['name'], partner['type']);
                  Clipboard.setData(ClipboardData(text: link));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Affiliate link copied!'), backgroundColor: Colors.greenAccent),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: AppTheme.surfaceWhite, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppTheme.borderWhite)),
                  child: const Row(
                    children: [
                      Icon(Icons.share_rounded, size: 12, color: AppTheme.textMuted),
                      SizedBox(width: 4),
                      Text('Share', style: TextStyle(color: AppTheme.textMuted, fontSize: 12, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
