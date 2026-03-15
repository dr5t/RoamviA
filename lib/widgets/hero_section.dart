import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'glow_button.dart';
import 'floating_particles.dart';
import 'package:cached_network_image/cached_network_image.dart';

class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with TickerProviderStateMixin {
  int _currentSlide = 0;
  late Timer _timer;
  late AnimationController _fadeController;
  late AnimationController _ambientGlow;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..forward();

    _ambientGlow = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);

    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      _fadeController.reverse().then((_) {
        setState(() {
          _currentSlide =
              (_currentSlide + 1) % SiteContent.heroSlides.length;
        });
        _fadeController.forward();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    _fadeController.dispose();
    _ambientGlow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = SiteContent.heroSlides[_currentSlide];
    final isMobile = Responsive.isMobile(context);
    final screenHeight = MediaQuery.of(context).size.height;

    return SizedBox(
      height: screenHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 1400),
            child: CachedNetworkImage(
              imageUrl: slide['image']!,
              key: ValueKey(slide['image']),
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorWidget: (_, __, ___) => Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFF1A0E30),
                      Color(0xFF2D1B4E),
                      Color(0xFF1A0E30),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ),
          ),
          Container(
            decoration: const BoxDecoration(gradient: AppTheme.heroOverlay),
          ),
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.2,
                colors: [
                  Colors.transparent,
                  AppTheme.bgPrimary.withValues(alpha: 0.5),
                ],
              ),
            ),
          ),

          AnimatedBuilder(
            animation: _ambientGlow,
            builder: (context, child) {
              return Stack(
                children: [
                  Positioned(
                    left: -60,
                    top: screenHeight * 0.2,
                    child: Opacity(
                      opacity: 0.15 + (_ambientGlow.value * 0.1),
                      child: Container(
                        width: 300,
                        height: 300,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppTheme.accentPurple,
                              AppTheme.accentPurple.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: -80,
                    bottom: screenHeight * 0.15,
                    child: Opacity(
                      opacity: 0.12 + (_ambientGlow.value * 0.08),
                      child: Container(
                        width: 350,
                        height: 350,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppTheme.accentPink,
                              AppTheme.accentPink.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: MediaQuery.of(context).size.width * 0.3,
                    top: 80,
                    child: Opacity(
                      opacity: 0.08 + (_ambientGlow.value * 0.06),
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppTheme.accentAmber,
                              AppTheme.accentAmber.withValues(alpha: 0),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const FloatingParticles(particleCount: 35),
          Center(
            child: FadeTransition(
              opacity: _fadeController,
              child: Opacity(
                opacity: 0.05,
                child: Text(
                  'RoamviA',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: isMobile ? 80 : 200,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                    letterSpacing: isMobile ? 5 : 20,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),

          FadeTransition(
            opacity: _fadeController,
            child: Center(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: Responsive.horizontalPadding(context),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(flex: 3),
                    
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.accentPurple.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color:
                              AppTheme.accentLavender.withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.auto_awesome,
                              color: AppTheme.accentAmber, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            'DISCOVER EXTRAORDINARY JOURNEYS',
                            style: TextStyle(
                              fontSize: isMobile ? 10 : 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.accentLavender,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      slide['title']!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Responsive.heroFontSize(context),
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textPrimary,
                        height: 1.1,
                        letterSpacing: -2,
                        shadows: [
                          Shadow(
                            color:
                                AppTheme.accentPurple.withValues(alpha: 0.5),
                            blurRadius: 30,
                          ),
                          Shadow(
                            color:
                                AppTheme.accentPink.withValues(alpha: 0.3),
                            blurRadius: 50,
                          ),
                          Shadow(
                            color: Colors.black.withValues(alpha: 0.5),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                   
                    SizedBox(
                      width: isMobile ? double.infinity : 600,
                      child: Text(
                        slide['subtitle']!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isMobile ? 15 : 19,
                          color: AppTheme.textSecondary,
                          height: 1.7,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    
                    GlowButton(
                      text: slide['cta']!,
                      width: isMobile ? 240 : 280,
                      onPressed: () {
                        final routes = ['/trip-planner', '/hidden-gems', '/budget-calculator'];
                        context.push(routes[_currentSlide % routes.length]);
                      },
                    ),
                    const Spacer(flex: 2),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        SiteContent.heroSlides.length,
                        (i) => GestureDetector(
                          onTap: () {
                            _fadeController.reverse().then((_) {
                              setState(() => _currentSlide = i);
                              _fadeController.forward();
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(horizontal: 6),
                            width: i == _currentSlide ? 32 : 10,
                            height: 10,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              gradient: i == _currentSlide
                                  ? AppTheme.accentGradient
                                  : null,
                              color: i == _currentSlide
                                  ? null
                                  : AppTheme.textMuted.withValues(alpha: 0.4),
                              boxShadow: i == _currentSlide
                                  ? [
                                      BoxShadow(
                                        color: AppTheme.accentPurple
                                            .withValues(alpha: 0.4),
                                        blurRadius: 8,
                                      ),
                                    ]
                                  : [],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: _ScrollIndicator(),
          ),
        ],
      ),
    );
  }
}

class _ScrollIndicator extends StatefulWidget {
  @override
  State<_ScrollIndicator> createState() => _ScrollIndicatorState();
}

class _ScrollIndicatorState extends State<_ScrollIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _bounceController;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _bounceController,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(0, _bounceController.value * 10),
          child: Column(
            children: [
              Text(
                'SCROLL DOWN',
                style: TextStyle(
                  color: AppTheme.textMuted.withValues(alpha: 0.6),
                  fontSize: 11,
                  letterSpacing: 3,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                width: 20,
                height: 30,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: AppTheme.accentLavender.withValues(alpha: 0.3),
                  ),
                ),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: Container(
                    margin: const EdgeInsets.only(top: 6),
                    width: 3,
                    height: 8,
                    decoration: BoxDecoration(
                      gradient: AppTheme.accentGradient,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
