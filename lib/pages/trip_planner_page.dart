import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../widgets/glow_button.dart';
import '../services/ai_recommendation_service.dart';

class TripPlannerPage extends StatefulWidget {
  final String? initialDestination;

  const TripPlannerPage({super.key, this.initialDestination});

  @override
  State<TripPlannerPage> createState() => _TripPlannerPageState();
}

class _TripPlannerPageState extends State<TripPlannerPage>
    with TickerProviderStateMixin {
  late TextEditingController _sourceController;
  late TextEditingController _destinationController;
  double _budget = 15000;
  int _days = 3;
  final Set<String> _selectedInterests = {'Beaches', 'Culture'};
  Map<String, dynamic>? _tripResult;
  bool _isGenerating = false;
  String? _errorMessage;

  late AnimationController _shimmerController;

  @override
  void initState() {
    super.initState();
    _sourceController = TextEditingController();
    _destinationController = TextEditingController(
      text: widget.initialDestination ?? '',
    );
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
  }

  @override
  void dispose() {
    _sourceController.dispose();
    _destinationController.dispose();
    _shimmerController.dispose();
    super.dispose();
  }

  void _generateItinerary() async {
    final destination = _destinationController.text.trim();

    if (destination.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a Destination.';
      });
      return;
    }

    setState(() {
      _isGenerating = true;
      _errorMessage = null;
      _tripResult = null;
    });

    try {
      final style = _selectedInterests.join(', ');
      final budgetStr = '₹${_budget.toInt().toString()}';
      
      final aiService = AIRecommendationService();
      final result = await aiService.generateTripItinerary(
        destination,
        _days,
        budgetStr,
        style,
      );
      
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
        
        if (result != null) {
          context.push('/custom-trip-builder', extra: result);
        } else {
          setState(() {
            _errorMessage = 'Received an empty or invalid response from the AI.';
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Could not generate the trip plan. Please check your internet connection.\n\nError: $e';
          _isGenerating = false;
        });
      }
    }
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
            top: 100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentPurple.withValues(alpha: 0.08),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 100),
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
                          style: TextStyle(color: AppTheme.accentLavender)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                ShaderMask(
                  shaderCallback: (bounds) =>
                      AppTheme.accentGradient.createShader(bounds),
                  child: Text(
                    '✨ Smart Trip Planner',
                    style: TextStyle(
                      fontSize: isMobile ? 28 : 40,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'AI-powered trip planning with real-time routes & pricing',
                  style:
                      TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                const SizedBox(height: 40),
                Glassmorphism.blurCard(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Where do you want to go?',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: _destinationController,
                        hint: 'e.g. Hyderabad, Paris, Goa, Tokyo...',
                        icon: Icons.flight_land,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Budget',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                          ShaderMask(
                            shaderCallback: (bounds) =>
                                AppTheme.warmGradient.createShader(bounds),
                            child: Text(
                              '₹${_budget.toInt().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18),
                            ),
                          ),
                        ],
                      ),
                      SliderTheme(
                        data: SliderThemeData(
                          activeTrackColor: AppTheme.accentPurple,
                          inactiveTrackColor:
                              AppTheme.accentPurple.withValues(alpha: 0.15),
                          thumbColor: AppTheme.accentPink,
                          overlayColor:
                              AppTheme.accentPink.withValues(alpha: 0.2),
                        ),
                        child: Slider(
                          value: _budget,
                          min: 3000,
                          max: 200000,
                          divisions: 197,
                          onChanged: (v) => setState(() => _budget = v),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Number of Days',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                          Row(
                            children: [
                              _CounterButton(
                                icon: Icons.remove,
                                onTap: () {
                                  if (_days > 1) setState(() => _days--);
                                },
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Text(
                                  '$_days',
                                  style: const TextStyle(
                                      color: AppTheme.textPrimary,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              _CounterButton(
                                icon: Icons.add,
                                onTap: () {
                                  if (_days < 14) setState(() => _days++);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      const Text('Your Interests',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            SiteContent.plannerInterests.map((interest) {
                          final selected =
                              _selectedInterests.contains(interest);
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                if (selected) {
                                  _selectedInterests.remove(interest);
                                } else {
                                  _selectedInterests.add(interest);
                                }
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                gradient:
                                    selected ? AppTheme.accentGradient : null,
                                color: selected
                                    ? null
                                    : AppTheme.surfaceWhite,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: selected
                                      ? Colors.transparent
                                      : AppTheme.borderWhite,
                                ),
                                boxShadow: selected
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.accentPurple
                                              .withValues(alpha: 0.3),
                                          blurRadius: 8,
                                        ),
                                      ]
                                    : [],
                              ),
                              child: Text(
                                interest,
                                style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : AppTheme.textSecondary,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 32),

                      if (_errorMessage != null)
                        Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: Colors.red.withValues(alpha: 0.3)),
                          ),
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                                color: Colors.redAccent, fontSize: 14),
                          ),
                        ),

                      Center(
                        child: GlowButton(
                          text: _isGenerating
                              ? 'Generating...'
                              : '🪄 Generate Itinerary',
                          width: isMobile ? double.infinity : 300,
                          onPressed:
                              _isGenerating ? null : _generateItinerary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
                if (_isGenerating) _buildShimmerLoading(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.borderWhite),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 16),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle:
              const TextStyle(color: AppTheme.textMuted, fontSize: 15),
          border: InputBorder.none,
          icon: Icon(icon, color: AppTheme.accentLavender, size: 20),
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildShimmerLoading() {
    return AnimatedBuilder(
      animation: _shimmerController,
      builder: (context, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(3, (index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.accentPurple.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                    color:
                        AppTheme.accentLavender.withValues(alpha: 0.1)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _shimmerBar(width: 120),
                  const SizedBox(height: 12),
                  _shimmerBar(width: 260),
                  const SizedBox(height: 8),
                  _shimmerBar(width: 200),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  Widget _shimmerBar({required double width}) {
    return Container(
      width: width,
      height: 14,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        gradient: LinearGradient(
          colors: [
            AppTheme.accentPurple.withValues(alpha: 0.08),
            AppTheme.accentPurple.withValues(alpha: 0.18),
            AppTheme.accentPurple.withValues(alpha: 0.08),
          ],
          stops: [
            (_shimmerController.value - 0.3).clamp(0.0, 1.0),
            _shimmerController.value,
            (_shimmerController.value + 0.3).clamp(0.0, 1.0),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(bool isMobile) {
    final summary = _tripResult!['summary'] ?? '';
    final transport = _tripResult!['transportRecommendation'] ?? '';
    final totalCost = _tripResult!['totalEstimatedCost'] ?? '';
    final itinerary = _tripResult!['itinerary'] as List<dynamic>? ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Glassmorphism.blurCard(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ShaderMask(
                    shaderCallback: (bounds) =>
                        AppTheme.warmGradient.createShader(bounds),
                    child: const Icon(Icons.auto_awesome,
                        color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '${_sourceController.text.trim()} → ${_destinationController.text.trim()}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (summary.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    summary,
                    style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 15,
                        height: 1.5),
                  ),
                ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color:
                          AppTheme.accentPurple.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.directions,
                        color: AppTheme.accentAmber, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Recommended Travel Route',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.accentLavender,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            transport,
                            style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 14,
                                height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.account_balance_wallet,
                        color: Colors.white, size: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Estimated Cost',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 12),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            totalCost,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '$_days days • Budget ₹${_budget.toInt()} • ${_selectedInterests.join(', ')}',
                style:
                    const TextStyle(color: AppTheme.textMuted, fontSize: 13),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        ...itinerary.map((day) {
          final dayNum = day['day'] as int? ?? 0;
          final places = (day['places'] as List<dynamic>?) ?? [];
          return _DayCard(
            day: dayNum,
            places: places
                .map((p) => Map<String, String>.from(
                    (p as Map).map((k, v) => MapEntry(k.toString(), v.toString()))))
                .toList(),
          );
        }),
      ],
    );
  }
}

class _CounterButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _CounterButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderWhite),
        ),
        child: Icon(icon, color: AppTheme.accentLavender, size: 18),
      ),
    );
  }
}

class _DayCard extends StatelessWidget {
  final int day;
  final List<Map<String, String>> places;

  const _DayCard({required this.day, required this.places});

  IconData _iconForType(String type) {
    switch (type) {
      case 'Beaches':
        return Icons.beach_access;
      case 'Nightlife':
        return Icons.nightlife;
      case 'Culture':
        return Icons.account_balance;
      case 'Adventure':
        return Icons.hiking;
      case 'Food':
        return Icons.restaurant;
      case 'Nature':
        return Icons.park;
      case 'Temples':
        return Icons.temple_hindu;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Sightseeing':
        return Icons.visibility;
      case 'History':
        return Icons.museum;
      case 'Entertainment':
        return Icons.theater_comedy;
      case 'Relaxation':
        return Icons.spa;
      default:
        return Icons.place;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.accentLavender.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.accentPurple.withValues(alpha: 0.15),
                  AppTheme.accentPink.withValues(alpha: 0.05),
                ],
              ),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Day $day',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  '${places.length} activities',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          ...places.asMap().entries.map((entry) {
            final i = entry.key;
            final place = entry.value;
            final isLast = i == places.length - 1;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                  24, i == 0 ? 16 : 0, 24, isLast ? 16 : 0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.accentPurple
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _iconForType(place['type'] ?? ''),
                          color: AppTheme.accentAmber,
                          size: 20,
                        ),
                      ),
                      if (!isLast)
                        Container(
                          width: 2,
                          height: 40,
                          color: AppTheme.accentPurple
                              .withValues(alpha: 0.15),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            place['place'] ?? '',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.schedule,
                                  size: 14,
                                  color: AppTheme.textMuted),
                              const SizedBox(width: 4),
                              Text(
                                place['time'] ?? '',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textMuted,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentPurple
                                      .withValues(alpha: 0.1),
                                  borderRadius:
                                      BorderRadius.circular(6),
                                ),
                                child: Text(
                                  place['type'] ?? '',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.accentLavender,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
