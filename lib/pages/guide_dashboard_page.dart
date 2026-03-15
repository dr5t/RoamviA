import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class GuideDashboardPage extends StatefulWidget {
  const GuideDashboardPage({super.key});

  @override
  State<GuideDashboardPage> createState() => _GuideDashboardPageState();
}

class _GuideDashboardPageState extends State<GuideDashboardPage>
    with TickerProviderStateMixin {
  int _selectedTab = 0;

  late AnimationController _pulseController;
  late AnimationController _entranceController;
  late Animation<double> _entranceFade;
  late Animation<Offset> _entranceSlide;
  final _guideData = const _GuideProfile(
    name: 'Rajesh Kumar',
    city: 'Jaipur, Rajasthan',
    rating: 4.8,
    totalReviews: 142,
    totalTours: 387,
    yearsExp: 6,
    languages: ['English', 'Hindi', 'French'],
    specializations: ['Historical Tours', 'Cultural Experiences', 'Photography Tours'],
    isVerified: true,
    responseRate: 96,
    completionRate: 99,
  );

  final List<_BookingRequest> _bookings = [
    _BookingRequest(
      travelerName: 'Sarah Johnson',
      tourType: 'Full-Day Historical Tour',
      date: 'Mar 12, 2026',
      guests: 4,
      budget: '₹12,000',
      status: _BookingStatus.pending,
      avatarColor: Colors.pinkAccent,
    ),
    _BookingRequest(
      travelerName: 'Mike Chen',
      tourType: 'Overnight Desert Safari',
      date: 'Mar 15, 2026',
      guests: 2,
      budget: '₹18,500',
      status: _BookingStatus.confirmed,
      avatarColor: Colors.blueAccent,
    ),
    _BookingRequest(
      travelerName: 'Priya Sharma',
      tourType: 'Half-Day Food Tour',
      date: 'Mar 10, 2026',
      guests: 6,
      budget: '₹9,000',
      status: _BookingStatus.completed,
      avatarColor: Colors.amberAccent,
    ),
    _BookingRequest(
      travelerName: 'James Williams',
      tourType: 'City Walking Tour',
      date: 'Mar 18, 2026',
      guests: 3,
      budget: '₹6,000',
      status: _BookingStatus.pending,
      avatarColor: Colors.greenAccent,
    ),
  ];

  final List<_ReviewData> _reviews = [
    _ReviewData(
      name: 'Emily Carter',
      rating: 5,
      comment: 'Rajesh was an incredible guide! His knowledge of Jaipur\'s history is unmatched.',
      date: '2 days ago',
      tourType: 'Historical Tour',
    ),
    _ReviewData(
      name: 'David Kim',
      rating: 5,
      comment: 'Best food tour experience ever. He took us to places we\'d never find on our own.',
      date: '1 week ago',
      tourType: 'Food Tour',
    ),
    _ReviewData(
      name: 'Anna Mueller',
      rating: 4,
      comment: 'Very professional and punctual. Great photography tips along the way!',
      date: '2 weeks ago',
      tourType: 'Photography Tour',
    ),
  ];

  final List<_UpcomingTour> _upcomingTours = [
    _UpcomingTour(
      title: 'Amber Fort & Nahargarh Trek',
      date: 'Tomorrow, 8:00 AM',
      guests: 4,
      type: 'Adventure',
      duration: 'Full Day',
    ),
    _UpcomingTour(
      title: 'Old City Heritage Walk',
      date: 'Mar 14, 10:00 AM',
      guests: 8,
      type: 'Heritage',
      duration: 'Half Day',
    ),
    _UpcomingTour(
      title: 'Desert Camping Experience',
      date: 'Mar 16, 4:00 PM',
      guests: 2,
      type: 'Overnight',
      duration: '2 Days',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _entranceFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOut),
    );
    _entranceSlide = Tween<Offset>(
      begin: const Offset(0, 0.03),
      end: Offset.zero,
    ).animate(CurvedAnimation(
        parent: _entranceController, curve: Curves.easeOutCubic));

    _entranceController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _entranceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          Positioned(
            right: -100,
            top: 80,
            child: _AmbientOrb(
                color: AppTheme.accentPurple, size: 300, opacity: 0.07),
          ),
          Positioned(
            left: -60,
            bottom: 200,
            child: _AmbientOrb(
                color: AppTheme.accentPink, size: 250, opacity: 0.05),
          ),
          Positioned(
            right: 100,
            bottom: -50,
            child: _AmbientOrb(
                color: AppTheme.accentAmber, size: 200, opacity: 0.04),
          ),

          FadeTransition(
            opacity: _entranceFade,
            child: SlideTransition(
              position: _entranceSlide,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(
                    horizontal: hPad, vertical: isMobile ? 50 : 60),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.of(context).canPop()
                          ? Navigator.of(context).pop()
                          : context.go('/'),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.arrow_back_ios,
                              size: 16, color: AppTheme.accentLavender),
                          const SizedBox(width: 8),
                          const Text('Back to Home',
                              style: TextStyle(
                                  color: AppTheme.accentLavender)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    _buildProfileHeader(isMobile),
                    const SizedBox(height: 24),

                    _buildStatsRow(isMobile),
                    const SizedBox(height: 28),

                    
                    _buildTabBar(),
                    const SizedBox(height: 24),

                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      switchInCurve: Curves.easeOutCubic,
                      child: _buildTabContent(isMobile),
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildProfileHeader(bool isMobile) {
    return Glassmorphism.blurCard(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: const [
                      AppTheme.accentPurple,
                      AppTheme.accentPink,
                      AppTheme.accentAmber,
                      AppTheme.accentPurple,
                    ],
                    transform:
                        GradientRotation(_pulseController.value * 2 * pi),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentPurple.withValues(alpha: 0.3),
                      blurRadius: 16,
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: Container(
              width: isMobile ? 64 : 80,
              height: isMobile ? 64 : 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.bgPrimary,
                border: Border.all(color: AppTheme.bgPrimary, width: 3),
              ),
              child: Center(
                child: Text(
                  _guideData.name.substring(0, 1),
                  style: TextStyle(
                    color: AppTheme.accentLavender,
                    fontSize: isMobile ? 26 : 32,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _guideData.name,
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontSize: isMobile ? 20 : 24,
                          fontWeight: FontWeight.w800,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_guideData.isVerified) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          gradient: AppTheme.accentGradient,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified,
                                color: Colors.white, size: 12),
                            SizedBox(width: 4),
                            Text('Verified',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600)),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on,
                        size: 14, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text(_guideData.city,
                        style: const TextStyle(
                            color: AppTheme.textSecondary, fontSize: 14)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _MiniStat(
                        icon: Icons.star,
                        value: '${_guideData.rating}',
                        label: '(${_guideData.totalReviews})',
                        color: AppTheme.accentAmber),
                    const SizedBox(width: 16),
                    _MiniStat(
                        icon: Icons.explore,
                        value: '${_guideData.totalTours}',
                        label: 'tours',
                        color: AppTheme.accentLavender),
                    const SizedBox(width: 16),
                    _MiniStat(
                        icon: Icons.calendar_today,
                        value: '${_guideData.yearsExp}',
                        label: 'yrs',
                        color: AppTheme.accentPink),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ..._guideData.languages.map((l) => _SmallChip(
                        text: l, color: AppTheme.accentPurple)),
                    ..._guideData.specializations.take(2).map((s) =>
                        _SmallChip(
                            text: s, color: AppTheme.accentPink)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(bool isMobile) {
    return isMobile
        ? Column(
            children: [
              Row(
                children: [
                  Expanded(
                      child: _StatCard(
                          icon: Icons.currency_rupee,
                          title: 'This Month',
                          value: '₹1,24,500',
                          trend: '+18%',
                          trendUp: true,
                          gradient: AppTheme.accentGradient)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _StatCard(
                          icon: Icons.pending_actions,
                          title: 'Pending',
                          value: '7',
                          trend: 'Requests',
                          trendUp: true,
                          gradient: AppTheme.warmGradient)),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                      child: _StatCard(
                          icon: Icons.check_circle_outline,
                          title: 'Completion',
                          value: '${_guideData.completionRate}%',
                          trend: 'Rate',
                          trendUp: true,
                          gradient: const LinearGradient(
                              colors: [Color(0xFF00C9A7), Color(0xFF00897B)]))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _StatCard(
                          icon: Icons.speed,
                          title: 'Response',
                          value: '${_guideData.responseRate}%',
                          trend: '<1hr avg',
                          trendUp: true,
                          gradient: const LinearGradient(
                              colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)]))),
                ],
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                  child: _StatCard(
                      icon: Icons.currency_rupee,
                      title: 'This Month',
                      value: '₹1,24,500',
                      trend: '+18%',
                      trendUp: true,
                      gradient: AppTheme.accentGradient)),
              const SizedBox(width: 12),
              Expanded(
                  child: _StatCard(
                      icon: Icons.pending_actions,
                      title: 'Pending',
                      value: '7',
                      trend: 'Requests',
                      trendUp: true,
                      gradient: AppTheme.warmGradient)),
              const SizedBox(width: 12),
              Expanded(
                  child: _StatCard(
                      icon: Icons.check_circle_outline,
                      title: 'Completion',
                      value: '${_guideData.completionRate}%',
                      trend: 'Rate',
                      trendUp: true,
                      gradient: const LinearGradient(
                          colors: [Color(0xFF00C9A7), Color(0xFF00897B)]))),
              const SizedBox(width: 12),
              Expanded(
                  child: _StatCard(
                      icon: Icons.speed,
                      title: 'Response',
                      value: '${_guideData.responseRate}%',
                      trend: '<1hr avg',
                      trendUp: true,
                      gradient: const LinearGradient(
                          colors: [Color(0xFF7C4DFF), Color(0xFF536DFE)]))),
            ],
          );
  }
  Widget _buildTabBar() {
    const tabs = ['Bookings', 'Schedule', 'Reviews', 'Earnings'];
    const icons = [
      Icons.book_online,
      Icons.calendar_month,
      Icons.star_outline,
      Icons.analytics_outlined,
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border:
            Border.all(color: AppTheme.accentPurple.withValues(alpha: 0.1)),
      ),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final isActive = i == _selectedTab;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  gradient: isActive ? AppTheme.accentGradient : null,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: AppTheme.accentPurple
                                .withValues(alpha: 0.3),
                            blurRadius: 10,
                          ),
                        ]
                      : [],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icons[i],
                        size: 16,
                        color: isActive ? Colors.white : AppTheme.textMuted),
                    const SizedBox(width: 6),
                    Text(
                      tabs[i],
                      style: TextStyle(
                        color: isActive ? Colors.white : AppTheme.textMuted,
                        fontWeight:
                            isActive ? FontWeight.w600 : FontWeight.w400,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildTabContent(bool isMobile) {
    switch (_selectedTab) {
      case 0:
        return _buildBookingsTab(isMobile);
      case 1:
        return _buildScheduleTab();
      case 2:
        return _buildReviewsTab();
      case 3:
        return _buildEarningsTab(isMobile);
      default:
        return const SizedBox.shrink();
    }
  }
  Widget _buildBookingsTab(bool isMobile) {
    return Column(
      key: const ValueKey('bookings'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _FilterChip(label: 'All', isActive: true),
            const SizedBox(width: 8),
            _FilterChip(label: 'Pending', isActive: false),
            const SizedBox(width: 8),
            _FilterChip(label: 'Confirmed', isActive: false),
            const SizedBox(width: 8),
            _FilterChip(label: 'Completed', isActive: false),
          ],
        ),
        const SizedBox(height: 20),
        ..._bookings.map((b) => _BookingCard(booking: b)),
      ],
    );
  }
  Widget _buildScheduleTab() {
    return Column(
      key: const ValueKey('schedule'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Glassmorphism.blurCard(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.today,
                    color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Today\'s Status',
                        style: TextStyle(
                            color: AppTheme.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Color(0xFF00E676),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text('Available for bookings',
                            style: TextStyle(
                                color: Color(0xFF00E676), fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('2 Tours Today',
                    style: TextStyle(
                        color: AppTheme.accentLavender,
                        fontSize: 12,
                        fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ..._upcomingTours.map((tour) => _ScheduleCard(tour: tour)),
      ],
    );
  }

  Widget _buildReviewsTab() {
    return Column(
      key: const ValueKey('reviews'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Glassmorphism.blurCard(
          padding: const EdgeInsets.all(24),
          child: Row(
            children: [
              Column(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        AppTheme.warmGradient.createShader(bounds),
                    child: Text(
                      '${_guideData.rating}',
                      style: const TextStyle(
                        fontSize: 48,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Row(
                    children: List.generate(
                        5,
                        (i) => Icon(Icons.star,
                            size: 16,
                            color: i < _guideData.rating.floor()
                                ? AppTheme.accentAmber
                                : AppTheme.textMuted.withValues(alpha: 0.3))),
                  ),
                  const SizedBox(height: 4),
                  Text('${_guideData.totalReviews} reviews',
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 12)),
                ],
              ),
              const SizedBox(width: 28),
              Expanded(
                child: Column(
                  children: [
                    _RatingBar(label: '5★', value: 0.72, count: 102),
                    _RatingBar(label: '4★', value: 0.20, count: 28),
                    _RatingBar(label: '3★', value: 0.06, count: 8),
                    _RatingBar(label: '2★', value: 0.01, count: 2),
                    _RatingBar(label: '1★', value: 0.01, count: 2),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ..._reviews.map((r) => _ReviewCard(review: r)),
      ],
    );
  }
  Widget _buildEarningsTab(bool isMobile) {
    return Column(
      key: const ValueKey('earnings'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Glassmorphism.blurCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Earnings Overview',
                  style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 20),
              SizedBox(
                height: 160,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _EarningsBar(label: 'Oct', value: 0.5, amount: '₹68K'),
                    _EarningsBar(label: 'Nov', value: 0.7, amount: '₹89K'),
                    _EarningsBar(label: 'Dec', value: 0.9, amount: '₹1.1L'),
                    _EarningsBar(label: 'Jan', value: 0.6, amount: '₹78K'),
                    _EarningsBar(label: 'Feb', value: 0.8, amount: '₹98K'),
                    _EarningsBar(
                        label: 'Mar',
                        value: 1.0,
                        amount: '₹1.2L',
                        isHighlighted: true),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.trending_up,
                        color: Colors.white, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Earnings (FY 2025-26)',
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 12)),
                          const SizedBox(height: 4),
                          const Text('₹5,58,500',
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Glassmorphism.blurCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Recent Payouts',
                  style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              _PayoutRow(date: 'Mar 1, 2026', amount: '₹42,500', status: 'Paid'),
              _PayoutRow(date: 'Feb 15, 2026', amount: '₹38,000', status: 'Paid'),
              _PayoutRow(date: 'Feb 1, 2026', amount: '₹44,000', status: 'Paid'),
              _PayoutRow(date: 'Jan 15, 2026', amount: '₹35,500', status: 'Paid'),
            ],
          ),
        ),
      ],
    );
  }
}


class _GuideProfile {
  final String name, city;
  final double rating;
  final int totalReviews, totalTours, yearsExp, responseRate, completionRate;
  final List<String> languages, specializations;
  final bool isVerified;

  const _GuideProfile({
    required this.name,
    required this.city,
    required this.rating,
    required this.totalReviews,
    required this.totalTours,
    required this.yearsExp,
    required this.languages,
    required this.specializations,
    required this.isVerified,
    required this.responseRate,
    required this.completionRate,
  });
}

enum _BookingStatus { pending, confirmed, completed, cancelled }

class _BookingRequest {
  final String travelerName, tourType, date, budget;
  final int guests;
  final _BookingStatus status;
  final Color avatarColor;

  _BookingRequest({
    required this.travelerName,
    required this.tourType,
    required this.date,
    required this.guests,
    required this.budget,
    required this.status,
    required this.avatarColor,
  });
}

class _ReviewData {
  final String name, comment, date, tourType;
  final int rating;

  _ReviewData({
    required this.name,
    required this.rating,
    required this.comment,
    required this.date,
    required this.tourType,
  });
}

class _UpcomingTour {
  final String title, date, type, duration;
  final int guests;

  _UpcomingTour({
    required this.title,
    required this.date,
    required this.guests,
    required this.type,
    required this.duration,
  });
}


class _AmbientOrb extends StatelessWidget {
  final Color color;
  final double size, opacity;
  const _AmbientOrb(
      {required this.color, required this.size, required this.opacity});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
            colors: [color.withValues(alpha: opacity), Colors.transparent]),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String value, label;
  final Color color;
  const _MiniStat(
      {required this.icon,
      required this.value,
      required this.label,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(value,
            style: TextStyle(
                color: color, fontSize: 13, fontWeight: FontWeight.w700)),
        const SizedBox(width: 2),
        Text(label,
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
      ],
    );
  }
}

class _SmallChip extends StatelessWidget {
  final String text;
  final Color color;
  const _SmallChip({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w500)),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title, value, trend;
  final bool trendUp;
  final Gradient gradient;
  const _StatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.trend,
    required this.trendUp,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: AppTheme.accentLavender.withValues(alpha: 0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: gradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: Colors.white, size: 18),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: trendUp
                      ? const Color(0xFF00E676).withValues(alpha: 0.1)
                      : Colors.redAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  trend,
                  style: TextStyle(
                    color: trendUp
                        ? const Color(0xFF00E676)
                        : Colors.redAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(value,
              style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 2),
          Text(title,
              style: const TextStyle(
                  color: AppTheme.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isActive;
  const _FilterChip({required this.label, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        gradient: isActive ? AppTheme.accentGradient : null,
        color: isActive ? null : AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: isActive ? Colors.transparent : AppTheme.borderWhite),
      ),
      child: Text(label,
          style: TextStyle(
              color: isActive ? Colors.white : AppTheme.textMuted,
              fontSize: 12,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400)),
    );
  }
}

class _BookingCard extends StatelessWidget {
  final _BookingRequest booking;
  const _BookingCard({required this.booking});

  Color get _statusColor {
    switch (booking.status) {
      case _BookingStatus.pending:
        return AppTheme.accentAmber;
      case _BookingStatus.confirmed:
        return const Color(0xFF00E676);
      case _BookingStatus.completed:
        return AppTheme.accentLavender;
      case _BookingStatus.cancelled:
        return Colors.redAccent;
    }
  }

  String get _statusText {
    switch (booking.status) {
      case _BookingStatus.pending:
        return 'Pending';
      case _BookingStatus.confirmed:
        return 'Confirmed';
      case _BookingStatus.completed:
        return 'Completed';
      case _BookingStatus.cancelled:
        return 'Cancelled';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: AppTheme.accentLavender.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: booking.avatarColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                booking.travelerName.substring(0, 1),
                style: TextStyle(
                    color: booking.avatarColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(booking.travelerName,
                          style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 15),
                          overflow: TextOverflow.ellipsis),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: _statusColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(_statusText,
                          style: TextStyle(
                              color: _statusColor,
                              fontSize: 11,
                              fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(booking.tourType,
                    style: const TextStyle(
                        color: AppTheme.textSecondary, fontSize: 13)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.calendar_today,
                        size: 12, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text(booking.date,
                        style: const TextStyle(
                            color: AppTheme.textMuted, fontSize: 12)),
                    const SizedBox(width: 12),
                    Icon(Icons.group, size: 12, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text('${booking.guests} guests',
                        style: const TextStyle(
                            color: AppTheme.textMuted, fontSize: 12)),
                    const Spacer(),
                    Text(booking.budget,
                        style: const TextStyle(
                            color: AppTheme.accentAmber,
                            fontWeight: FontWeight.w700,
                            fontSize: 14)),
                  ],
                ),
                if (booking.status == _BookingStatus.pending) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            gradient: AppTheme.accentGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Center(
                            child: Text('Accept',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color:
                                    Colors.redAccent.withValues(alpha: 0.3)),
                          ),
                          child: const Center(
                            child: Text('Decline',
                                style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final _UpcomingTour tour;
  const _ScheduleCard({required this.tour});

  IconData get _icon {
    switch (tour.type) {
      case 'Adventure':
        return Icons.hiking;
      case 'Heritage':
        return Icons.account_balance;
      case 'Overnight':
        return Icons.nights_stay;
      case 'Food':
        return Icons.restaurant;
      default:
        return Icons.explore;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: AppTheme.accentLavender.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: AppTheme.accentGradient,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(_icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tour.title,
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 15)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.schedule,
                        size: 13, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text(tour.date,
                        style: const TextStyle(
                            color: AppTheme.textMuted, fontSize: 13)),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(tour.duration,
                    style: const TextStyle(
                        color: AppTheme.accentLavender,
                        fontSize: 11,
                        fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.group, size: 12, color: AppTheme.textMuted),
                  const SizedBox(width: 4),
                  Text('${tour.guests}',
                      style: const TextStyle(
                          color: AppTheme.textMuted, fontSize: 12)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final _ReviewData review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: AppTheme.accentLavender.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  gradient: AppTheme.warmGradient,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(review.name.substring(0, 1),
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(review.name,
                        style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 14)),
                    Row(
                      children: [
                        ...List.generate(
                            review.rating,
                            (i) => const Icon(Icons.star,
                                size: 12, color: AppTheme.accentAmber)),
                        const SizedBox(width: 6),
                        Text(review.date,
                            style: const TextStyle(
                                color: AppTheme.textMuted, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(review.tourType,
                    style: const TextStyle(
                        color: AppTheme.accentLavender,
                        fontSize: 11,
                        fontWeight: FontWeight.w500)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(review.comment,
              style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 14,
                  height: 1.5)),
        ],
      ),
    );
  }
}

class _RatingBar extends StatelessWidget {
  final String label;
  final double value;
  final int count;
  const _RatingBar(
      {required this.label, required this.value, required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
              width: 24,
              child: Text(label,
                  style: const TextStyle(
                      color: AppTheme.textMuted, fontSize: 11))),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value,
                backgroundColor:
                    AppTheme.accentPurple.withValues(alpha: 0.1),
                valueColor: const AlwaysStoppedAnimation<Color>(
                    AppTheme.accentAmber),
                minHeight: 6,
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
              width: 24,
              child: Text('$count',
                  style: const TextStyle(
                      color: AppTheme.textMuted, fontSize: 11),
                  textAlign: TextAlign.right)),
        ],
      ),
    );
  }
}

class _EarningsBar extends StatelessWidget {
  final String label, amount;
  final double value;
  final bool isHighlighted;
  const _EarningsBar({
    required this.label,
    required this.value,
    required this.amount,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(amount,
                style: TextStyle(
                    color: isHighlighted
                        ? AppTheme.accentAmber
                        : AppTheme.textMuted,
                    fontSize: 10,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              height: value * 100,
              decoration: BoxDecoration(
                gradient: isHighlighted
                    ? AppTheme.accentGradient
                    : LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                            AppTheme.accentPurple.withValues(alpha: 0.5),
                            AppTheme.accentPurple.withValues(alpha: 0.2),
                          ]),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(6)),
                boxShadow: isHighlighted
                    ? [
                        BoxShadow(
                          color: AppTheme.accentPurple
                              .withValues(alpha: 0.3),
                          blurRadius: 10,
                        )
                      ]
                    : [],
              ),
            ),
            const SizedBox(height: 8),
            Text(label,
                style: TextStyle(
                    color: isHighlighted
                        ? AppTheme.accentLavender
                        : AppTheme.textMuted,
                    fontSize: 11,
                    fontWeight: isHighlighted
                        ? FontWeight.w600
                        : FontWeight.w400)),
          ],
        ),
      ),
    );
  }
}

class _PayoutRow extends StatelessWidget {
  final String date, amount, status;
  const _PayoutRow(
      {required this.date, required this.amount, required this.status});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF00E676).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.check_circle,
                color: Color(0xFF00E676), size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date,
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
                Text(status,
                    style: const TextStyle(
                        color: Color(0xFF00E676), fontSize: 12)),
              ],
            ),
          ),
          Text(amount,
              style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 15)),
        ],
      ),
    );
  }
}
