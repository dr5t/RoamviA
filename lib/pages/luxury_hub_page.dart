import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/business_service.dart';
import '../services/booking_service.dart';
import '../services/concierge_service.dart';

class LuxuryHubPage extends StatefulWidget {
  const LuxuryHubPage({super.key});

  @override
  State<LuxuryHubPage> createState() => _LuxuryHubPageState();
}

class _LuxuryHubPageState extends State<LuxuryHubPage> {
  final ConciergeService _concierge = ConciergeService();
  final BusinessService _business = BusinessService();
  bool _isLoadingStays = true;
  bool _isLoadingExp = true;
  List<Map<String, dynamic>> _luxuryStays = [];
  List<Map<String, dynamic>> _premiumExp = [];

  final TextEditingController _conciergeTypeCtrl = TextEditingController();
  final TextEditingController _conciergeDetailsCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
    _concierge.loadInitialData();
    _business.addListener(_onServiceUpdate);
  }

  @override
  void dispose() {
    _business.removeListener(_onServiceUpdate);
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  Future<void> _loadData() async {
    final stays = await BookingService.searchLuxuryStays();
    final exps = await BookingService.searchPremiumExperiences();
    if (mounted) {
      setState(() {
        _luxuryStays = stays;
        _premiumExp = exps;
        _isLoadingStays = false;
        _isLoadingExp = false;
      });
    }
  }

  void _submitVIPRequest() async {
    if (!_business.isElite) {
      _showUpgradeDialog();
      return;
    }
    if (_conciergeTypeCtrl.text.isEmpty || _conciergeDetailsCtrl.text.isEmpty) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator(color: Colors.amber)),
    );

    await _concierge.submitRequest(_conciergeTypeCtrl.text, _conciergeDetailsCtrl.text);

    if (mounted) {
      Navigator.pop(context);
      _conciergeTypeCtrl.clear();
      _conciergeDetailsCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('VIP Concierge Request Submitted. Expect a call shortly.'),
          backgroundColor: Colors.amber,
        ),
      );
    }
  }

  void _showUpgradeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1D1E33),
        title: const Text('RoamviA Elite Feature', style: TextStyle(color: Colors.amberAccent)),
        content: const Text('VIP Concierge and other premium services are exclusive to RoamviA Elite members.', style: TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text('Maybe later', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            onPressed: () {
              context.pop();
              context.push('/elite-subscription');
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.amber),
            child: const Text('Upgrade Now', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E21), 
      body: CustomScrollView(
        slivers: [
          
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF0A0E21),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'RoamviA Elite',
                style: TextStyle(
                  color: Colors.amberAccent,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.0,
                ),
              ),
              background: Stack(
                fit: StackFit.expand,
                children: [
                   Image.network(
                    'https://images.unsplash.com/photo-1512917774080-9991f1c4c750?w=1200&q=80',
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.3),
                          const Color(0xFF0A0E21),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24.0, horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  
                  _buildSectionHeader('Luxury Stay Finder', 'Villas • Castles • Boutique Stays'),
                  const SizedBox(height: 16),
                  _isLoadingStays 
                    ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                    : _buildLuxuryStayList(),

                  const SizedBox(height: 48),

                  
                  _buildSectionHeader('Premium Experiences', 'Exclusive access for Elite members'),
                  const SizedBox(height: 16),
                  _isLoadingExp
                    ? const Center(child: CircularProgressIndicator(color: Colors.amber))
                    : _buildPremiumExpGrid(isMobile),

                  const SizedBox(height: 48),

                  
                   _buildConciergeSection(),

                  if (!_business.isElite) ...[
                    const SizedBox(height: 48),
                    GestureDetector(
                      onTap: () => context.push('/elite-subscription'),
                      child: Container(
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Colors.amber, Colors.orangeAccent]),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.diamond_rounded, color: Colors.white, size: 40),
                            SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Unlock Everything with Elite', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                                  Text('VIP Concierge, Priority Support, and Zero Ads.', style: TextStyle(color: Colors.white, fontSize: 13)),
                                ],
                              ),
                            ),
                            Icon(Icons.arrow_forward_ios, color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 64),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: Colors.amberAccent,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            color: Colors.amber.withOpacity(0.6),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLuxuryStayList() {
    return SizedBox(
      height: 380,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _luxuryStays.length,
        itemBuilder: (context, i) {
          final stay = _luxuryStays[i];
          return Container(
            width: 300,
            margin: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: const Color(0xFF1D1E33),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.amber.withOpacity(0.2)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Image.network(stay['image'], height: 200, width: double.infinity, fit: BoxFit.cover),
                    Positioned(
                      top: 12, left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(color: Colors.black.withOpacity(0.7), borderRadius: BorderRadius.circular(8)),
                        child: Text(stay['category'], style: const TextStyle(color: Colors.amberAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(stay['name'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))),
                          Row(children: [const Icon(Icons.star, color: Colors.amber, size: 16), const SizedBox(width: 4), Text(stay['rating'].toString(), style: const TextStyle(color: Colors.amber))]),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(stay['location'], style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: (stay['amenities'] as List).take(2).map<Widget>((a) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                          child: Text(a, style: const TextStyle(color: Colors.amber, fontSize: 10)),
                        )).toList(),
                      ),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(stay['price'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                          Text('/ night', style: TextStyle(color: Colors.grey[400], fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPremiumExpGrid(bool isMobile) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile ? 1 : 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.8,
      ),
      itemCount: _premiumExp.length,
      itemBuilder: (context, i) {
        final exp = _premiumExp[i];
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            image: DecorationImage(image: NetworkImage(exp['image']), fit: BoxFit.cover),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.8)]),
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                   decoration: BoxDecoration(color: Colors.amber, borderRadius: BorderRadius.circular(6)),
                   child: Text(exp['category'].toString().toUpperCase(), style: const TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(height: 8),
                Text(exp['title'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(exp['duration'], style: TextStyle(color: Colors.amber.withOpacity(0.8), fontSize: 12)),
                    Text(exp['price'], style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildConciergeSection() {
    return Column(
      children: [
        Glassmorphism.blurCard(
          padding: const EdgeInsets.all(24),
          opacity: 0.1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('What can we do for you today?', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              TextField(
                controller: _conciergeTypeCtrl,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Request Type',
                  hintText: 'e.g. Private Jet, Michelin Table...',
                  labelStyle: const TextStyle(color: Colors.amber),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.amber.withOpacity(0.3))),
                  focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _conciergeDetailsCtrl,
                style: const TextStyle(color: Colors.white),
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Tell us more',
                  hintText: 'Date, location, and specific needs...',
                  labelStyle: const TextStyle(color: Colors.amber),
                  enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.amber.withOpacity(0.3))),
                  focusedBorder: const OutlineInputBorder(borderSide: BorderSide(color: Colors.amber)),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitVIPRequest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('SUBMIT VIP REQUEST', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        const Text('RECENT REQUESTS', style: TextStyle(color: Colors.amberAccent, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        StreamBuilder<List<VIPRequest>>(
          stream: _concierge.requestsStream,
          initialData: _concierge.currentRequests,
          builder: (context, snapshot) {
            final requests = snapshot.data ?? [];
            if (requests.isEmpty) return const Text('No active requests', style: TextStyle(color: Colors.grey));
            return Column(
              children: requests.map((req) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1D1E33),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.amber.withOpacity(0.1)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.amber.withOpacity(0.1), shape: BoxShape.circle),
                      child: const Icon(Icons.verified_user, color: Colors.amber, size: 18),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(req.type, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          Text(req.details, style: TextStyle(color: Colors.grey[400], fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: req.status == ConciergeRequestStatus.confirmed ? Colors.green.withOpacity(0.2) : Colors.amber.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        req.status.name.toUpperCase(),
                        style: TextStyle(color: req.status == ConciergeRequestStatus.confirmed ? Colors.greenAccent : Colors.amberAccent, fontSize: 9, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              )).toList(),
            );
          },
        ),
      ],
    );
  }
}
