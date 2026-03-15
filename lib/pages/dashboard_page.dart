import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../widgets/glow_button.dart';
import '../services/safety_service.dart';
import '../services/user_preferences_service.dart';
import '../services/auth_service.dart';
import '../services/user_settings_service.dart';
import 'dart:async';
import 'booking_page.dart';
import 'ai_assistant_page.dart';
import 'travel_feed_page.dart';
import 'community_hub_page.dart';
import 'smart_tools_hub_page.dart';
import 'affiliate_dashboard_page.dart';
import 'elite_subscription_page.dart';
import '../services/business_service.dart';
import '../widgets/sos_button.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;
  Timer? _uiRefreshTimer;

  @override
  void initState() {
    super.initState();
    
    _uiRefreshTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      bool needRefresh = false;
      if (SafetyService().getRemainingSafetyTime() != null) needRefresh = true;
      if (SafetyService().isGuardianModeActive) needRefresh = true;

      if (needRefresh) {
        setState(() {}); 
      }
    });
    BusinessService().addListener(_onBusinessUpdate);
  }

  void _onBusinessUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    BusinessService().removeListener(_onBusinessUpdate);
    _uiRefreshTimer?.cancel();
    super.dispose();
  }

  final List<_DashTab> _tabs = [
    _DashTab(SiteContent.dashboardSavedTrips, Icons.bookmark_rounded),
    _DashTab('Explore AI', Icons.auto_awesome_rounded),
    _DashTab('Travel Feed', Icons.public_rounded),
    _DashTab('Bookings', Icons.explore_rounded),
    _DashTab(SiteContent.dashboardCreateTrip, Icons.add_circle_outline_rounded),
    _DashTab(SiteContent.dashboardProfile, Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          Row(
            children: [
              
              if (!isMobile) _buildSidebar(),
    
              
              Expanded(
                child: Column(
                  children: [
                    
                    _buildTopBar(isMobile, hPad),
                    
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(isMobile ? 16 : 32),
                        child: Column(
                          children: [
                            _buildAIServiceCard(
                              'AI Discovery Hub',
                              'Explore mood-based trips & trends',
                              Icons.explore_rounded,
                              () => context.push('/ai-discovery'),
                            ),
                            _buildAIServiceCard(
                              'VR Preview',
                              'Immersive 360° global previews',
                              Icons.vrpano_rounded,
                              () => context.push('/vr-preview/vr1'),
                            ),
                            _buildAIServiceCard(
                              'Digital Vault',
                              'Blockchain identity verification',
                              Icons.security_rounded,
                              () => context.push('/blockchain-identity'),
                            ),
                            _buildTabContent(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      
      bottomNavigationBar: isMobile ? _buildBottomNav() : null,
    );
  }

  Widget _buildSidebar() {
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        border: const Border(
          right: BorderSide(color: AppTheme.borderWhite),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 32),
          
          GestureDetector(
            onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/app_logo.png',
                        height: 32,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
            ),
          ),
          const SizedBox(height: 40),
          
          ...List.generate(_tabs.length, (i) {
            final tab = _tabs[i];
            final isSelected = i == _selectedIndex;
            return _SidebarItem(
              icon: tab.icon,
              label: tab.label,
              isSelected: isSelected,
              onTap: () => setState(() => _selectedIndex = i),
            );
          }),
          const Spacer(),
          
          Padding(
            padding: const EdgeInsets.all(20),
            child: GestureDetector(
              onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 12),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.borderWhite),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.home, color: AppTheme.textSecondary, size: 18),
                    SizedBox(width: 8),
                    Text(
                      'Back to Home',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          _buildSafetyTimerCard(context),
          const SizedBox(height: 24),
          _buildGuardianModeCard(context),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildTopBar(bool isMobile, double hPad) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 32,
        vertical: 16,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.bgSecondary,
        border: Border(bottom: BorderSide(color: AppTheme.borderWhite)),
      ),
      child: Row(
        children: [
          Text(
            _tabs[_selectedIndex].label,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const Spacer(),
          
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppTheme.accentGradient,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Text(
                'U',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.bgSecondary,
        border: Border(top: BorderSide(color: AppTheme.borderWhite)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(_tabs.length, (i) {
          final tab = _tabs[i];
          final isSelected = i == _selectedIndex;
          return GestureDetector(
            onTap: () => setState(() => _selectedIndex = i),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  tab.icon,
                  color:
                      isSelected ? AppTheme.accentPurple : AppTheme.textMuted,
                  size: 24,
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 60,
                  child: Text(
                    tab.label,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      color: isSelected ? AppTheme.accentPurple : AppTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildSavedTrips();
      case 1:
        return const AIAssistantPage();
      case 2:
        return const TravelFeedPage();
      case 3:
        return const BookingPage();
      case 4:
        return _buildCreateTrip();
      case 5:
        return _buildProfile();
      default:
        return _buildSavedTrips();
    }
  }

  Widget _buildSavedTrips() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        
        GestureDetector(
          onTap: () => context.push(BusinessService().isElite ? '/luxury' : '/elite-subscription'),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            margin: const EdgeInsets.only(bottom: 32),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: BusinessService().isElite 
                    ? [const Color(0xFF1E293B), const Color(0xFF0F172A)]
                    : [const Color(0xFF0F172A), const Color(0xFF1E293B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.amber.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(color: Colors.amber.withOpacity(0.1), blurRadius: 20, spreadRadius: 2),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(
                    BusinessService().isElite ? Icons.verified_rounded : Icons.diamond_rounded, 
                    color: Colors.amberAccent, 
                    size: 32
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        BusinessService().isElite ? 'RoamviA Elite Member' : 'Upgrade to RoamviA Elite',
                        style: const TextStyle(color: Colors.amberAccent, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.1),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        BusinessService().isElite 
                            ? 'Your premium benefits are active. Enjoy the journey!'
                            : 'Exclusive access to castles, private jets, and VIP concierge.',
                        style: TextStyle(color: Colors.amber.withOpacity(0.7), fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(
                  BusinessService().isElite ? Icons.check_circle_outline : Icons.arrow_forward_ios, 
                  color: Colors.amberAccent, 
                  size: 20
                ),
              ],
            ),
          ),
        ),

        
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('✨ Smart Picks For You', style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w700)),
                Text('AI recommendations based on your profile', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
              ],
            ),
            TextButton(
              onPressed: () => context.push('/smart-recommendations'),
              child: const Text('View All', style: TextStyle(color: AppTheme.accentLavender)),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (context, i) {
              final recs = [
                {'name': 'Bali, Indonesia', 'match': '95%', 'image': 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=400'},
                {'name': 'Udaipur, India', 'match': '90%', 'image': 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=400'},
                {'name': 'Vietnam', 'match': '85%', 'image': 'https://images.unsplash.com/photo-1528127269322-539801943592?w=400'},
              ];
              final r = recs[i];
              return Container(
                width: 220,
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  image: DecorationImage(image: NetworkImage(r['image']!), fit: BoxFit.cover),
                ),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Colors.black.withOpacity(0.8)]),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.9), borderRadius: BorderRadius.circular(8)),
                        child: Text('${r['match']} Match', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 4),
                      Text(r['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 32),
        
        
        const Text(
          'Your saved destinations and wish list',
          style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        ...SiteContent.destinations.take(4).map((d) => _TripListItem(
              title: d['name']!,
              subtitle: d['description']!,
              imageUrl: d['image']!,
              trailing: const Icon(Icons.bookmark,
                  color: AppTheme.accentAmber, size: 20),
            )),
      ],
    );
  }

  Widget _buildUpcomingJourneys() {
    final trips = [
      {'dest': 'Santorini, Greece', 'date': 'Apr 15 – Apr 22, 2026', 'status': 'Confirmed'},
      {'dest': 'Bali, Indonesia', 'date': 'Jun 10 – Jun 15, 2026', 'status': 'Pending'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your upcoming travel plans',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
        ),
        const SizedBox(height: 24),
        ...trips.map((t) => Glassmorphism.blurCard(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: AppTheme.accentGradient,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.flight, color: Colors.white),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t['dest']!,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          t['date']!,
                          style: const TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: t['status'] == 'Confirmed'
                          ? Colors.green.withOpacity(0.15)
                          : Colors.orange.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      t['status']!,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: t['status'] == 'Confirmed'
                            ? Colors.greenAccent
                            : Colors.orangeAccent,
                      ),
                    ),
                  ),
                ],
              ),
            )),
      ],
    );
  }

  Widget _buildCreateTrip() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'How would you like to plan?',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
        ),
        const SizedBox(height: 24),
        
        
        GestureDetector(
          onTap: () => context.push('/trip-planner'),
          child: Glassmorphism.blurCard(
            padding: const EdgeInsets.all(32),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.auto_awesome, color: Colors.white, size: 32),
                ),
                const SizedBox(width: 24),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Plan with AI',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Let our intelligent assistant build a personalized, day-by-day itinerary instantly.',
                        style: TextStyle(fontSize: 13, color: AppTheme.textMuted, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary, size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        
        
        GestureDetector(
          onTap: () => context.push('/custom-trip-builder'),
          child: Glassmorphism.blurCard(
            padding: const EdgeInsets.all(32),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.accentPurple.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.accentPurple.withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.edit_document, color: AppTheme.accentLavender, size: 32),
                ),
                const SizedBox(width: 24),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Build Manually',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Start from scratch and use our drag-and-drop tool to craft your perfect custom trip.',
                        style: TextStyle(fontSize: 13, color: AppTheme.textMuted, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProfile() {
    final auth = AuthService();
    final settings = UserSettingsService();
    final prefs = UserPreferencesService();

    
    
    final user = auth.currentUser;
    final fullName = user?['fullName'] ?? 'Traveler';
    final email = user?['email'] ?? 'Not set';
    final phone = user?['phone'] ?? 'Not set';

    final nameCtrl = TextEditingController(text: fullName);
    final bioCtrl = TextEditingController(text: prefs.bio);
    final emailCtrl = TextEditingController(text: email);
    final phoneCtrl = TextEditingController(text: phone);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Profile & Settings',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 15),
          ),
          const SizedBox(height: 24),
          
          Center(
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: AppTheme.accentGradient,
                        borderRadius: BorderRadius.circular(50),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.accentPurple.withValues(alpha: 0.3),
                            blurRadius: 20,
                            spreadRadius: 3,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          fullName.isNotEmpty ? fullName[0].toUpperCase() : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    if (BusinessService().isElite)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.amber,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.diamond_rounded, size: 16, color: Colors.black),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppTheme.surfaceWhite,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.camera_alt, size: 20, color: AppTheme.textPrimary),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  fullName,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () => context.push('/affiliate'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Colors.orangeAccent, Colors.amber]),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.amber.withValues(alpha: 0.3)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.handshake, color: Colors.white, size: 20),
                        SizedBox(width: 8),
                        Text('Partner Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          
          const Text('Account Details', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Glassmorphism.blurCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _FormField(key: const ValueKey('name'), controller: nameCtrl, label: 'Full Name', hint: 'Enter your name'),
                const SizedBox(height: 16),
                _FormField(key: const ValueKey('bio'), controller: bioCtrl, label: 'Bio', hint: 'Write a short bio...', maxLines: 2),
                const SizedBox(height: 16),
                _FormField(key: const ValueKey('email'), controller: emailCtrl, label: 'Email', hint: 'Enter your email'),
                const SizedBox(height: 16),
                _FormField(key: const ValueKey('phone'), controller: phoneCtrl, label: 'Phone', hint: 'Enter your phone number'),
                const SizedBox(height: 24),
                GlowButton(
                  text: 'Save Details',
                  width: double.infinity,
                  onPressed: () {
                    auth.updateProfile(fullName: nameCtrl.text, phone: phoneCtrl.text);
                    prefs.setBio(bioCtrl.text);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully!')));
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          
          const Text('Travel Identity', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Glassmorphism.blurCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildManagementShortcut('Travel Wallet', Icons.account_balance_wallet_outlined, () => context.push('/documents')),
                _buildManagementShortcut('Expense Tracker', Icons.receipt_long_outlined, () => context.push('/expenses')),
                _buildManagementShortcut('Smart Travel Tools', Icons.architecture_rounded, () => context.push('/smart-tools')),
                _buildManagementShortcut('Photo Spot Finder', Icons.camera_alt_outlined, () => context.push('/photo-spots')),
                _buildManagementShortcut('AR Travel Guide', Icons.auto_awesome_rounded, () => context.push('/ar-guide')),
                _buildManagementShortcut('Affiliate Dashboard', Icons.monetization_on_outlined, () => context.push('/affiliate-dashboard')),
                if (!BusinessService().isElite)
                  _buildManagementShortcut('RoamviA Elite', Icons.diamond_outlined, () => context.push('/elite-subscription')),
                _buildManagementShortcut('Admin Console', Icons.admin_panel_settings_outlined, () => context.push('/admin-dashboard')),
                const SizedBox(height: 24),
                const Text('Safety & Emergency', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _buildManagementShortcut('Safety Alerts', Icons.gpp_maybe_outlined, () => context.push('/safety-alerts')),
                _buildManagementShortcut('Trusted Contacts', Icons.people_outline, () => context.push('/trusted-contacts')),
                const SizedBox(height: 32),
                const Text('Your Interests', style: TextStyle(color: AppTheme.textMuted)),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: prefs.interests.map((i) => Chip(
                    label: Text(i, style: const TextStyle(fontSize: 12, color: Colors.white)),
                    backgroundColor: AppTheme.accentPurple.withValues(alpha: 0.2),
                    side: BorderSide(color: AppTheme.accentPurple.withValues(alpha: 0.5)),
                  )).toList(),
                ),
                const SizedBox(height: 16),
                _buildAIServiceCard('Smart Recommendations', 'Personalized for you', Icons.auto_awesome_outlined, () => context.push('/smart-recommendations')),
                _buildAIServiceCard('Discovery Hub', 'Moods & Trends', Icons.explore_outlined, () => context.push('/ai-discovery')),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => context.push('/smart-recommendations'),
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Edit Travel Profile'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accentLavender,
                      side: BorderSide(color: AppTheme.accentLavender.withValues(alpha: 0.3)),
                    )
                  ),
                ),
                const Divider(height: 32, color: Colors.white10),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.badge, color: AppTheme.accentPurple),
                  title: const Text('Linked Identity (Passport/Visa)', style: TextStyle(color: Colors.white)),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16, color: AppTheme.textMuted),
                  onTap: () => context.push('/travel-wallet'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          
          const Text('Settings', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Glassmorphism.blurCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildSettingDropdown('Currency', settings.currency, ['USD', 'EUR', 'INR', 'GBP', 'AUD'], (v) {
                  settings.setCurrency(v!);
                  setState(() {});
                }),
                const SizedBox(height: 16),
                _buildSettingDropdown('Language', settings.language, ['English', 'Spanish', 'French', 'Hindi', 'Arabic'], (v) {
                  settings.setLanguage(v!);
                  setState(() {});
                }),
                const Divider(height: 32, color: Colors.white10),
                _buildSettingSwitch('Push Notifications', settings.notifyPush, (v) {
                  settings.setNotifyPush(v);
                  setState(() {});
                }),
                _buildSettingSwitch('Email Notifications', settings.notifyEmail, (v) {
                  settings.setNotifyEmail(v);
                  setState(() {});
                }),
              ],
            ),
          ),
          const SizedBox(height: 24),

          
          const Text('Security & Privacy', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Glassmorphism.blurCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                _buildSettingSwitch('Public Profile', settings.privacyPublic, (v) {
                  settings.setPrivacyPublic(v);
                  setState(() {});
                }),
                _buildSettingSwitch('Location Sharing', settings.privacyLocation, (v) {
                  settings.setPrivacyLocation(v);
                  setState(() {});
                }),
                const Divider(height: 32, color: Colors.white10),
                _buildSettingSwitch('Two-Factor Auth (2FA)', auth.isTfaEnabled, (v) {
                  auth.setTfaEnabled(v);
                  setState(() {});
                }),
                const SizedBox(height: 16),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.lock, color: AppTheme.accentAmber),
                  title: const Text('Reset Password', style: TextStyle(color: Colors.white)),
                  onTap: () async {
                    if (email.isNotEmpty && email != 'Not set') {
                      await auth.resetPassword(email);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reset link sent to $email')));
                      }
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please link an email first.')));
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          
          
          Center(
            child: TextButton.icon(
              onPressed: () {
                auth.logout();
                context.pushReplacement('/auth');
              },
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              label: const Text('Logout', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSettingDropdown(String label, String value, List<String> options, ValueChanged<String?> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 15)),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              dropdownColor: AppTheme.bgCard,
              style: const TextStyle(color: AppTheme.accentLavender, fontWeight: FontWeight.w600),
              items: options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingSwitch(String label, bool value, ValueChanged<bool> onChanged) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 15)),
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.accentPurple,
          activeTrackColor: AppTheme.accentPurple.withValues(alpha: 0.3),
        ),
      ],
    );
  }

  Widget _buildSafetyTimerCard(BuildContext context) {
    final remaining = SafetyService().getRemainingSafetyTime();
    final isActive = remaining != null;

    return Glassmorphism.blurCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.timer, color: Colors.orangeAccent, size: 24),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Safety Timer', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Auto-trigger SOS if timer expires', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (isActive) ...[
            Center(
              child: Text(
                '${remaining.inMinutes}:${(remaining.inSeconds % 60).toString().padLeft(2, '0')}',
                style: const TextStyle(color: Colors.orangeAccent, fontSize: 40, fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  SafetyService().cancelSafetyTimer();
                  setState(() {});
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.surfaceWhite,
                  foregroundColor: AppTheme.textPrimary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Cancel Timer', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: _TimerButton(label: '15 Min', onTap: () {
                    SafetyService().startSafetyTimer(15);
                    setState(() {});
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimerButton(label: '30 Min', onTap: () {
                    SafetyService().startSafetyTimer(30);
                    setState(() {});
                  }),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _TimerButton(label: '1 Hour', onTap: () {
                    SafetyService().startSafetyTimer(60);
                    setState(() {});
                  }),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGuardianModeCard(BuildContext context) {
    final isActive = SafetyService().isGuardianModeActive;

    return Glassmorphism.blurCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.greenAccent.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.shield, color: Colors.greenAccent, size: 24),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Travel Guardian Mode', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Smart tracking & anomaly detection for your route', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                  ],
                ),
              ),
              Switch(
                value: isActive,
                activeColor: Colors.greenAccent,
                onChanged: (val) {
                  if (val) {
                    SafetyService().startGuardianMode();
                  } else {
                    SafetyService().stopGuardianMode();
                  }
                  setState(() {});
                },
              ),
            ],
          ),
          if (isActive) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.bgSecondary.withOpacity(0.5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.greenAccent.withOpacity(0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.satellite_alt, color: Colors.green, size: 20),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Status: Active Tracking', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                        SizedBox(height: 2),
                        Text('Scanning for route deviations & unusual stops...', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildAIServiceCard(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Glassmorphism.blurCard(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: AppTheme.accentGradient,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: AppTheme.textMuted, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildManagementShortcut(String title, IconData icon, VoidCallback onTap) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppTheme.accentPurple),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
      trailing: const Icon(Icons.chevron_right, color: AppTheme.textMuted, size: 18),
      contentPadding: EdgeInsets.zero,
    );
  }
}

class _DashTab {
  final String label;
  final IconData icon;
  const _DashTab(this.label, this.icon);
}

class _TimerButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _TimerButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.borderWhite),
        ),
        alignment: Alignment.center,
        child: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _SidebarItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isSelected || _isHovered;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? AppTheme.accentPurple.withValues(alpha: 0.1)
                : _isHovered
                    ? Colors.white.withValues(alpha: 0.05)
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: widget.isSelected
                ? Border.all(
                    color: AppTheme.accentPurple.withValues(alpha: 0.3))
                : null,
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                color: active ? AppTheme.accentPurple : AppTheme.textMuted,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                widget.label,
                style: TextStyle(
                  color:
                      active ? AppTheme.textPrimary : AppTheme.textSecondary,
                  fontSize: 14,
                  fontWeight:
                      widget.isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TripListItem extends StatefulWidget {
  final String title;
  final String subtitle;
  final String imageUrl;
  final Widget? trailing;

  const _TripListItem({
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.trailing,
  });

  @override
  State<_TripListItem> createState() => _TripListItemState();
}

class _TripListItemState extends State<_TripListItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _isHovered
              ? Colors.white.withValues(alpha: 0.08)
              : Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered
                ? AppTheme.accentPurple.withValues(alpha: 0.3)
                : AppTheme.borderWhite,
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                widget.imageUrl,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 64,
                  height: 64,
                  color: AppTheme.bgCard,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppTheme.textMuted,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (widget.trailing != null) widget.trailing!,
          ],
        ),
      ),
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final String hint;
  final int maxLines;
  final TextEditingController? controller;

  const _FormField({
    super.key,
    required this.label,
    required this.hint,
    this.maxLines = 1,
    this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppTheme.textMuted),
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.06),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderWhite),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.borderWhite),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.accentPurple),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }
}
