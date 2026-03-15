import 'dart:math';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';

class NavBar extends StatefulWidget {
  final ScrollController? scrollController;
  final Map<String, GlobalKey>? sectionKeys;

  const NavBar({super.key, this.scrollController, this.sectionKeys});

  @override
  State<NavBar> createState() => _NavBarState();
}

class _NavBarState extends State<NavBar> {
  bool _isScrolled = false;
  bool _mobileMenuOpen = false;
  bool _toolsExpanded = false;

  @override
  void initState() {
    super.initState();
    widget.scrollController?.addListener(_onScroll);
  }

  void _onScroll() {
    final scrolled = (widget.scrollController?.offset ?? 0) > 50;
    if (scrolled != _isScrolled) {
      setState(() => _isScrolled = scrolled);
    }
  }

  void _handleNavTap(String label) {
    setState(() => _mobileMenuOpen = false);
    switch (label) {
      case 'Home':
        if (widget.sectionKeys != null) {
          widget.scrollController?.animateTo(0,
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic);
        } else {
          context.go('/');
        }
        break;
      case 'Destinations':
        if (widget.sectionKeys?['destinations']?.currentContext != null) {
          Scrollable.ensureVisible(
            widget.sectionKeys!['destinations']!.currentContext!,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
          );
        } else {
          context.go('/');
        }
        break;
      case 'Experiences':
        if (widget.sectionKeys?['experiences']?.currentContext != null) {
          Scrollable.ensureVisible(
            widget.sectionKeys!['experiences']!.currentContext!,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
          );
        } else {
          context.go('/');
        }
        break;
      case 'Trips':
        if (widget.sectionKeys?['packages']?.currentContext != null) {
          Scrollable.ensureVisible(
            widget.sectionKeys!['packages']!.currentContext!,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
          );
        } else {
          context.go('/');
        }
        break;
      case 'Tools':
        if (widget.sectionKeys?['features']?.currentContext != null) {
          Scrollable.ensureVisible(
            widget.sectionKeys!['features']!.currentContext!,
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
          );
        } else {
          context.go('/');
        }
        break;
      case 'Crowd & Weather':
        context.push('/crowd-weather');
        break;
      case 'Trip Memories':
        context.push('/trip-memories');
        break;
      case 'About':
        context.push('/about');
        break;
      case 'Contact':
        context.push('/contact');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1150;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: EdgeInsets.only(
        left: Responsive.horizontalPadding(context),
        right: Responsive.horizontalPadding(context),
        top: 12 + MediaQuery.of(context).padding.top,
        bottom: 12,
      ),
      decoration: BoxDecoration(
        color: _isScrolled
            ? AppTheme.bgPrimary.withValues(alpha: 0.85)
            : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: _isScrolled
                ? AppTheme.accentPurple.withValues(alpha: 0.15)
                : Colors.transparent,
          ),
        ),
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: _isScrolled ? 25 : 0,
            sigmaY: _isScrolled ? 25 : 0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  if (GoRouterState.of(context).uri.path != '/' && GoRouterState.of(context).uri.path != '/home')
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
                          onPressed: () {
                            if (context.canPop()) {
                              context.pop();
                            } else {
                              context.go('/');
                            }
                          },
                        ),
                      ),
                    ),
                  GestureDetector(
                    onTap: () => context.go('/'),
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: ShaderMask(
                        shaderCallback: (bounds) =>
                            AppTheme.accentGradient.createShader(bounds),
                        child: Row(
                          children: [
                            Image.asset(
                              'assets/images/app_logo.png',
                              height: 36,
                              fit: BoxFit.contain,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (!isMobile)
                    ...SiteContent.navItems.map((item) {
                      if (item == 'Tools') {
                        return Theme(
                          data: Theme.of(context).copyWith(
                            hoverColor: Colors.transparent,
                            splashColor: Colors.transparent,
                            highlightColor: Colors.transparent,
                          ),
                          child: PopupMenuButton<String>(
                            offset: const Offset(0, 40),
                            color: AppTheme.bgCard,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                    color: AppTheme.accentPurple.withValues(alpha: 0.2))),
                            child: _NavItem(label: item),
                            itemBuilder: (context) => SiteContent.smartFeatures
                                .map((tool) => PopupMenuItem(
                                      value: tool['route']!,
                                      child: Text(tool['title']!,
                                          style: const TextStyle(
                                              color: AppTheme.textSecondary,
                                              fontSize: 14)),
                                    ))
                                .toList(),
                            onSelected: (route) => context.push(route),
                          ),
                        );
                      }
                      return _NavItem(
                        label: item,
                        onTap: () => _handleNavTap(item),
                      );
                    }),
                  if (!isMobile) const SizedBox(width: 16),
                  if (!isMobile) _LoginButton(),
                  if (isMobile)
                    IconButton(
                      icon: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          _mobileMenuOpen ? Icons.close : Icons.menu,
                          key: ValueKey(_mobileMenuOpen),
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      onPressed: () {
                        setState(() => _mobileMenuOpen = !_mobileMenuOpen);
                      },
                    ),
                ],
              ),
              if (isMobile)
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Container(
                    margin: const EdgeInsets.only(top: 16),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.65,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.bgCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.borderWhite),
                    ),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                        ...SiteContent.navItems.map((item) {
                          if (item == 'Tools') {
                            return Column(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() => _toolsExpanded = !_toolsExpanded);
                                  },
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                                    decoration: BoxDecoration(
                                      color: _toolsExpanded 
                                          ? AppTheme.accentPurple.withValues(alpha: 0.15) 
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: _toolsExpanded 
                                            ? AppTheme.accentPurple.withValues(alpha: 0.5) 
                                            : Colors.transparent,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Tools',
                                          style: TextStyle(
                                            color: _toolsExpanded ? AppTheme.accentLavender : AppTheme.textPrimary,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Icon(
                                          _toolsExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                                          color: _toolsExpanded ? AppTheme.accentLavender : AppTheme.textPrimary,
                                          size: 24,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                AnimatedCrossFade(
                                  firstChild: const SizedBox.shrink(),
                                  secondChild: Container(
                                    margin: const EdgeInsets.symmetric(horizontal: 16),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withValues(alpha: 0.03),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: AppTheme.borderWhite),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      children: SiteContent.smartFeatures.map((tool) => InkWell(
                                        onTap: () {
                                          setState(() {
                                            _mobileMenuOpen = false;
                                            _toolsExpanded = false;
                                          });
                                          context.push(tool['route']!);
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
                                          child: Text(
                                            tool['title']!,
                                            textAlign: TextAlign.left,
                                            style: const TextStyle(
                                              color: AppTheme.textSecondary,
                                              fontSize: 15,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      )).toList(),
                                    ),
                                  ),
                                  crossFadeState: _toolsExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                                  duration: const Duration(milliseconds: 250),
                                ),
                              ],
                            );
                          }
                          return GestureDetector(
                            onTap: () => _handleNavTap(item),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Text(
                                item,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 12),
                        _LoginButton(),
                      ],
                    ),
                  ),
                ),
                crossFadeState: _mobileMenuOpen
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 300),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatefulWidget {
  final String label;
  final VoidCallback? onTap;

  const _NavItem({required this.label, this.onTap});

  @override
  State<_NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<_NavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final child = MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                color: _isHovered
                    ? AppTheme.accentLavender
                    : AppTheme.textSecondary,
                fontSize: 15,
                fontWeight: _isHovered ? FontWeight.w600 : FontWeight.w400,
              ),
              child: Text(widget.label),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _isHovered ? 20 : 0,
              height: 2,
              decoration: BoxDecoration(
                gradient: AppTheme.accentGradient,
                borderRadius: BorderRadius.circular(1),
                boxShadow: _isHovered
                    ? [
                        BoxShadow(
                          color: AppTheme.accentPurple.withValues(alpha: 0.5),
                          blurRadius: 6,
                        ),
                      ]
                    : [],
              ),
            ),
          ],
        ),
      ),
    );

    if (widget.onTap == null) return child;
    return GestureDetector(
      onTap: widget.onTap,
      child: child,
    );
  }
}

class _LoginButton extends StatefulWidget {
  @override
  State<_LoginButton> createState() => _LoginButtonState();
}

class _LoginButtonState extends State<_LoginButton> with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isClicked = false;
  late AnimationController _borderController;

  @override
  void initState() {
    super.initState();
    _borderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
  }

  @override
  void dispose() {
    _borderController.dispose();
    super.dispose();
  }

  void _onHoverEnter() {
    setState(() => _isHovered = true);
    _borderController.repeat();
  }

  void _onHoverExit() {
    setState(() => _isHovered = false);
    _borderController.stop();
    _borderController.reset();
  }

  void _handleTap() async {
    if (_isClicked) return;
    setState(() => _isClicked = true);
    await Future.delayed(const Duration(milliseconds: 150));
    
    if (mounted) {
      setState(() => _isClicked = false);
      context.push('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _onHoverEnter(),
      onExit: (_) => _onHoverExit(),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _handleTap,
        child: AnimatedBuilder(
          animation: _borderController,
          builder: (context, child) {
            return AnimatedScale(
              scale: _isClicked ? 0.95 : 1.0,
              duration: const Duration(milliseconds: 100),
              child: Container(
                padding: const EdgeInsets.all(2), 
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(25),
                  gradient: _isHovered
                      ? SweepGradient(
                          colors: const [
                            AppTheme.bgPrimary,
                            AppTheme.bgPrimary,
                            AppTheme.accentPurple,
                            AppTheme.accentPink,
                            Colors.white,
                            AppTheme.bgPrimary,
                          ],
                          stops: const [0.0, 0.2, 0.4, 0.7, 0.85, 1.0],
                          transform: GradientRotation(_borderController.value * 2 * pi),
                        )
                      : null,
                  color: _isHovered ? null : AppTheme.accentPurple.withValues(alpha: 0.6),
                  boxShadow: _isHovered
                      ? [
                          BoxShadow(
                            color: AppTheme.accentPurple.withValues(alpha: 0.4),
                            blurRadius: 18,
                            spreadRadius: 2,
                          ),
                        ]
                      : [],
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(23),
                    color: _isHovered
                        ? AppTheme.bgPrimary 
                        : Colors.transparent, 
                  ),
                  child: Text(
                    SiteContent.signUpButton,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: _isHovered ? 1 : 0,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
