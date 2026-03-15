import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/business_service.dart';
import '../services/booking_service.dart';
import '../services/admin_service.dart';
import '../services/roadmap_service.dart';
import '../widgets/neon_container.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final BusinessService _business = BusinessService();
  int _selectedStep = 0;
  int _selectedInsurance = -1;
  
  
  

  @override
  void initState() {
    super.initState();
    
  }

  @override
  void dispose() {
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: ShaderMask(
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [AppTheme.accentPurple, AppTheme.accentLavender],
                ).createShader(bounds),
                child: Text(
                  'Bookings Hub',
                  style: TextStyle(
                    fontSize: isMobile ? 32 : 40,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            
            _buildStepIndicator(),
            
            const SizedBox(height: 16),

            Expanded(
              
              child: IndexedStack(
                index: _selectedStep,
                children: [
                   _FlightSearchTab(onNext: () => setState(() => _selectedStep = 1)),
                   _HotelSearchTab(onNext: () => setState(() => _selectedStep = 2)),
                   _buildInsuranceSection(),
                   _buildPaymentSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepIndicator() {
    final steps = ['Flights', 'Hotels', 'Insurance', 'Confirm'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(steps.length, (i) {
          final isActive = _selectedStep == i;
          final isCompleted = _selectedStep > i;
          return Expanded(
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isActive ? AppTheme.accentPurple : isCompleted ? Colors.greenAccent : Colors.white10,
                    shape: BoxShape.circle,
                    border: Border.all(color: isActive ? Colors.white24 : Colors.transparent),
                  ),
                  child: Center(
                    child: isCompleted 
                        ? const Icon(Icons.check, size: 16, color: Colors.black)
                        : Text('${i + 1}', style: TextStyle(color: isActive ? Colors.white : Colors.white30, fontWeight: FontWeight.bold)),
                  ),
                ),
                if (i < steps.length - 1)
                  Expanded(
                    child: Container(
                      height: 2,
                      color: isCompleted ? Colors.greenAccent : Colors.white10,
                    ),
                  ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildInsuranceSection() {
    final RoadmapService roadmap = RoadmapService();
    final suggestion = roadmap.suggestInsurance('Maldives Luxury Beach', 150000.0);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NeonContainer(
            glowColor: AppTheme.accentPurple.withOpacity(0.2),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppTheme.accentPurple, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AI RECOMMENDATION', style: TextStyle(color: AppTheme.accentPurple, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      Text(suggestion['reason'], style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold)),
                      Text('Suggested: ${suggestion['plan']} (₹${suggestion['premium'].toStringAsFixed(0)})', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Select Travel Protection', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Recommended by RoamviA for international travel.', style: TextStyle(color: AppTheme.textMuted)),
          const SizedBox(height: 32),
          ..._business.insurancePlans.asMap().entries.map((entry) {
            final i = entry.key;
            final plan = entry.value;
            final isSelected = _selectedInsurance == i;
            return GestureDetector(
              onTap: () => setState(() => _selectedInsurance = i),
              child: Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: isSelected ? AppTheme.accentPurple.withOpacity(0.1) : AppTheme.bgSecondary,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isSelected ? AppTheme.accentPurple : AppTheme.borderWhite),
                ),
                child: Row(
                  children: [
                    Icon(isSelected ? Icons.check_circle : Icons.circle_outlined, color: isSelected ? AppTheme.accentPurple : AppTheme.textMuted),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(plan['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          Text(plan['desc'], style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                        ],
                      ),
                    ),
                    Text('₹${plan['price'].toStringAsFixed(0)}', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 32),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => setState(() => _selectedStep = 3),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentPurple, padding: const EdgeInsets.symmetric(vertical: 16)),
              child: const Text('Continue to Payment', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          Center(
            child: TextButton(
              onPressed: () => setState(() => _selectedStep = 3),
              child: const Text('Skip Insurance', style: TextStyle(color: AppTheme.textMuted)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentSection() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 80),
          const SizedBox(height: 24),
          const Text('Complete Payment', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Scan to pay or select your card', style: TextStyle(color: AppTheme.textMuted)),
          const SizedBox(height: 48),
          Glassmorphism.blurCard(
            padding: const EdgeInsets.all(20),
            child: const Row(
              children: [
                Icon(Icons.credit_card, color: AppTheme.accentLavender),
                SizedBox(width: 16),
                Text('HDFC Bank •••• 4242', style: TextStyle(color: Colors.white)),
                Spacer(),
                Icon(Icons.check_circle, color: Colors.greenAccent),
              ],
            ),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Booking Confirmed! Check your email.'), backgroundColor: Colors.green));
                Navigator.of(context).pop(); 
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.greenAccent, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 20)),
              child: const Text('PAY SECURELY', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}


class _FlightSearchTab extends StatefulWidget {
  final VoidCallback onNext;
  const _FlightSearchTab({required this.onNext, super.key});

  @override
  State<_FlightSearchTab> createState() => _FlightSearchTabState();
}

class _FlightSearchTabState extends State<_FlightSearchTab> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _results = [];
  bool _hasSearched = false;

  final TextEditingController _originCtrl = TextEditingController(text: 'New Delhi (DEL)');
  final TextEditingController _destCtrl = TextEditingController(text: 'Paris (CDG)');
  bool _isMultiCity = false;
  bool _priceAlert = false;

  Future<void> _search() async {
    setState(() => _isLoading = true);
    final res = await BookingService.searchFlights(
      source: _originCtrl.text,
      destination: _destCtrl.text,
      date: DateTime.now(),
      isMultiCity: _isMultiCity,
    );
    if (mounted) {
      setState(() {
        _results = res;
        _isLoading = false;
        _hasSearched = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Glassmorphism.blurCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _originCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'From', icon: Icon(Icons.flight_takeoff, color: AppTheme.accentLavender)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: _destCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(labelText: 'To', icon: Icon(Icons.flight_land, color: AppTheme.accentLavender)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Switch(value: _isMultiCity, activeColor: AppTheme.accentPurple, onChanged: (v) => setState(() => _isMultiCity = v)),
                        const Text('Multi-City', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                      ],
                    ),
                    Row(
                      children: [
                        Switch(value: _priceAlert, activeColor: AppTheme.accentPurple, onChanged: (v) => setState(() => _priceAlert = v)),
                        const Text('Price Alerts', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _search,
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentPurple, padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text('Search Flights', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: AppTheme.accentPurple))
          else if (_hasSearched)
            ..._results.map((f) => _buildFlightCard(f))
        ],
      ),
    );
  }

  Widget _buildFlightCard(Map<String, dynamic> f) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderWhite),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${f['airline']} • ${f['flightNumber']}', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('${f['departureTime']} → ${f['arrivalTime']}', style: const TextStyle(color: Colors.white, fontSize: 14)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₹${f['price']}', style: const TextStyle(color: Colors.greenAccent, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: widget.onNext,
                style: ElevatedButton.styleFrom(backgroundColor: AppTheme.surfaceWhite, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                child: const Text('Select', style: TextStyle(color: Colors.black)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}


class _HotelSearchTab extends StatefulWidget {
  final VoidCallback onNext;
  const _HotelSearchTab({required this.onNext, super.key});

  @override
  State<_HotelSearchTab> createState() => _HotelSearchTabState();
}

class _HotelSearchTabState extends State<_HotelSearchTab> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _results = [];
  bool _hasSearched = false;

  final TextEditingController _locCtrl = TextEditingController(text: 'Paris');

  Future<void> _search() async {
    setState(() => _isLoading = true);
    final res = await BookingService.searchHotels(
      location: _locCtrl.text,
      checkIn: DateTime.now(),
      checkOut: DateTime.now().add(const Duration(days: 3)),
    );
    if (mounted) {
      setState(() {
        _results = res;
        _isLoading = false;
        _hasSearched = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Glassmorphism.blurCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _locCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(labelText: 'Location', icon: Icon(Icons.location_on, color: AppTheme.accentLavender)),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _search,
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentPurple, padding: const EdgeInsets.symmetric(vertical: 16)),
                    child: const Text('Search Hotels', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 32),
          
          
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: AppTheme.accentPurple))
          else if (_hasSearched)
            ..._results.map((h) => _buildHotelCard(h))
        ],
      ),
    );
  }

  Widget _buildHotelCard(Map<String, dynamic> h) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderWhite),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(h['image'], height: 80, width: 80, fit: BoxFit.cover),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(h['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text('${h['stars']} Stars • ₹${h['pricePerNight']}/night', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: widget.onNext,
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.surfaceWhite, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: const Text('Pick', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }
}


class _ActivitySearchTab extends StatefulWidget {
  @override
  State<_ActivitySearchTab> createState() => _ActivitySearchTabState();
}

class _ActivitySearchTabState extends State<_ActivitySearchTab> {
  bool _isLoading = false;
  List<Map<String, dynamic>> _results = [];
  bool _hasSearched = false;
  String _selectedCategory = 'All';

  final List<String> _categories = ['All', 'City Tours', 'Adventure', 'Museums', 'Local Experiences'];


  @override
  void initState() {
    super.initState();
    _search();
  }

  Future<void> _search() async {
    setState(() => _isLoading = true);
    final res = await BookingService.searchActivities(
      location: 'Paris',
      category: _selectedCategory,
    );
    if (mounted) {
      setState(() {
        _results = res;
        _isLoading = false;
        _hasSearched = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((c) => Padding(
                padding: const EdgeInsets.only(right: 8.0),
                child: ChoiceChip(
                  label: Text(c, style: TextStyle(color: _selectedCategory == c ? Colors.white : AppTheme.textSecondary)),
                  selected: _selectedCategory == c,
                  selectedColor: AppTheme.accentPurple,
                  backgroundColor: AppTheme.bgSecondary,
                  onSelected: (val) {
                    if(val) {
                      setState(() => _selectedCategory = c);
                      _search();
                    }
                  },
                ),
              )).toList(),
            ),
          ),
          
          const SizedBox(height: 24),
          
          
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: AppTheme.accentPurple))
          else if (_hasSearched)
            ..._results.map((a) => _buildActivityCard(a))
        ],
      ),
    );
  }

  Widget _buildActivityCard(Map<String, dynamic> a) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderWhite),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          Image.network(a['image'], height: 120, width: 120, fit: BoxFit.cover),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a['title'], style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: AppTheme.accentPurple.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(4)),
                        child: Text(a['category'], style: const TextStyle(color: AppTheme.accentPurple, fontSize: 10)),
                      ),
                      const SizedBox(width: 8),
                      Text('🕒 ${a['duration']}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.star, color: Colors.orangeAccent, size: 14),
                          const SizedBox(width: 4),
                          Text('${a['rating']} (${a['reviews']})', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Text('₹${a['price']}', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
