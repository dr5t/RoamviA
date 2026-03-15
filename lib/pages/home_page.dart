import 'package:flutter/material.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/hero_section.dart';
import '../widgets/search_bar.dart';
import '../widgets/section_title.dart';
import '../widgets/destination_card.dart';
import '../widgets/experience_card.dart';
import '../widgets/package_card.dart';
import '../widgets/review_card.dart';
import '../widgets/footer.dart';
import '../widgets/scroll_fade_in.dart';
import '../widgets/community_post.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'package:go_router/go_router.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  final _sectionKeys = <String, GlobalKey>{
    'destinations': GlobalKey(),
    'luxury': GlobalKey(),
    'packages': GlobalKey(),
    'community': GlobalKey(),
    'reviews': GlobalKey(),
    'footer': GlobalKey(),
    'features': GlobalKey(),
  };

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  IconData _getExperienceIcon(String type) {
    switch (type) {
      case 'beach':
        return Icons.beach_access;
      case 'mountain':
        return Icons.terrain;
      case 'city':
        return Icons.location_city;
      case 'luxury':
        return Icons.diamond;
      default:
        return Icons.explore;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final isMobile = Responsive.isMobile(context);
    final cols = Responsive.gridColumns(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                const HeroSection(),
                ScrollFadeIn(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: hPad,
                      vertical: isMobile ? 24 : 48,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: isMobile ? double.infinity : 750),
                      child: Container(
                        decoration: BoxDecoration(
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.accentPurple.withValues(alpha: 0.2),
                              blurRadius: 30,
                              spreadRadius: -10,
                            ),
                          ],
                        ),
                        child: const SearchBarWidget(),
                      ),
                    ),
                  ),
                ),
                _buildSection(
                  key: _sectionKeys['destinations']!,
                  child: Column(
                    children: [
                      SectionTitle(
                        title: SiteContent.destinationSectionTitle,
                        subtitle: SiteContent.destinationSectionSubtitle,
                      ),
                      const SizedBox(height: 48),
                      _buildGrid(
                        cols: cols,
                        children: SiteContent.destinations
                            .asMap()
                            .entries
                            .map((entry) => DestinationCard(
                                  name: entry.value['name']!,
                                  description: entry.value['description']!,
                                  imageUrl: entry.value['image']!,
                                  buttonText: entry.value['button']!,
                                  onTap: () => context.push(
                                      '/destination/${entry.key}'),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                  horizontalPadding: hPad,
                ),
                _buildSection(
                  key: _sectionKeys['luxury']!,
                  child: Column(
                    children: [
                      const SectionTitle(
                        title: 'Elite Luxury Experiences',
                        subtitle: 'Exclusive, high-end journeys curated for the ultimate traveler',
                      ),
                      const SizedBox(height: 48),
                      _buildGrid(
                        cols: isMobile ? 1 : 2,
                        children: SiteContent.experiences
                            .where((e) => e['icon'] == 'luxury' || e['title']!.contains('Luxury'))
                            .map((e) => ExperienceCard(
                                  title: e['title']!,
                                  description: e['description']!,
                                  imageUrl: e['image']!,
                                  icon: _getExperienceIcon(e['icon']!),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                  horizontalPadding: hPad,
                ),
                if (isMobile)
                  _buildSection(
                    child: Column(
                      children: [
                        const Text(
                          'About RoamviA',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'We are redefining travel by bringing you the most extraordinary journeys, seamless planning, and unforgettable experiences. RoamviA is your trusted companion for exploring the world like never before.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.textSecondary,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 24),
                        OutlinedButton(
                          onPressed: () => context.push('/about'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.accentLavender,
                            side: const BorderSide(color: AppTheme.accentLavender),
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                          ),
                          child: const Text('Read More About Us'),
                        ),
                      ],
                    ),
                    horizontalPadding: hPad,
                  ),
                _buildSection(
                  key: _sectionKeys['packages']!,
                  child: Column(
                    children: [
                      SectionTitle(
                        title: SiteContent.packageSectionTitle,
                        subtitle: SiteContent.packageSectionSubtitle,
                      ),
                      const SizedBox(height: 48),
                      _buildGrid(
                        cols: cols,
                        children: SiteContent.packages
                            .map((p) => PackageCard(
                                  title: p['title']!,
                                  duration: p['duration']!,
                                  price: p['price']!,
                                  imageUrl: p['image']!,
                                  buttonText: p['button']!,
                                  onTap: () => context.push('/trip-planner'),
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                  horizontalPadding: hPad,
                ),
                _buildSection(
                  key: _sectionKeys['community']!,
                  child: Column(
                    children: [
                      const SectionTitle(
                        title: 'RoamviA Community',
                        subtitle: 'Join thousands of adventurers sharing their global discoveries',
                      ),
                      const SizedBox(height: 48),
                      _buildGrid(
                        cols: cols,
                        children: SiteContent.socialPosts
                            .map((post) => CommunityPostCard(
                                  user: post['user']!,
                                  avatar: post['avatar']!,
                                  location: post['location']!,
                                  caption: post['caption']!,
                                  image: post['image']!,
                                  likes: post['likes']!,
                                  comments: post['comments']!,
                                  time: post['time']!,
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                  horizontalPadding: hPad,
                ),

                _buildSection(
                  key: _sectionKeys['reviews']!,
                  child: Column(
                    children: [
                      SectionTitle(
                        title: SiteContent.reviewSectionTitle,
                        subtitle: SiteContent.reviewSectionSubtitle,
                      ),
                      const SizedBox(height: 48),
                      _buildGrid(
                        cols: isMobile ? 1 : 2,
                        children: SiteContent.reviews
                            .map((r) => ReviewCard(
                                  name: r['name']!,
                                  location: r['location']!,
                                  review: r['review']!,
                                  rating: int.parse(r['rating']!),
                                  avatar: r['avatar']!,
                                ))
                            .toList(),
                      ),
                    ],
                  ),
                  horizontalPadding: hPad,
                ),
                if (!isMobile)
                  _buildSection(
                    child: Column(
                      children: [
                        SectionTitle(
                          title: SiteContent.inspirationSectionTitle,
                          subtitle: SiteContent.inspirationSectionSubtitle,
                        ),
                        const SizedBox(height: 48),
                        _buildGrid(
                          cols: cols,
                          spacing: 12,
                          children: SiteContent.inspirationImages
                              .map((img) => _InspirationTile(
                                    imageUrl: img['image']!,
                                    label: img['label']!,
                                  ))
                              .toList(),
                        ),
                      ],
                    ),
                    horizontalPadding: hPad,
                  ),

                ScrollFadeIn(
                  child: Container(
                    width: double.infinity,
                    margin: EdgeInsets.symmetric(horizontal: hPad, vertical: 40),
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 24 : 60,
                      vertical: isMobile ? 40 : 60,
                    ),
                    decoration: BoxDecoration(
                      gradient: AppTheme.accentGradient,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentPurple.withValues(alpha: 0.3),
                          blurRadius: 40,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Text(
                          'Ready for Your Next Adventure?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isMobile ? 28 : 40,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Join thousands of travelers who trust RoamviA for unforgettable journeys.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: isMobile ? 14 : 18,
                            color: Colors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        const SizedBox(height: 32),
                        GestureDetector(
                          onTap: () => context.push('/login'),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32,
                                vertical: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(30),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.2),
                                    blurRadius: 15,
                                  ),
                                ],
                              ),
                              child: const Text(
                                'Get Started Today',
                                style: TextStyle(
                                  color: AppTheme.bgPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                FooterWidget(key: _sectionKeys['footer']!),
              ],
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NavBar(
              scrollController: _scrollController,
              sectionKeys: _sectionKeys,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required Widget child,
    required double horizontalPadding,
    Key? key,
  }) {
    return ScrollFadeIn(
      child: Padding(
        key: key,
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: 60,
        ),
        child: child,
      ),
    );
  }

  Widget _buildGrid({
    required int cols,
    required List<Widget> children,
    double spacing = 24,
  }) {
    final rows = <Widget>[];
    for (int i = 0; i < children.length; i += cols) {
      final rowItems = children.sublist(
        i,
        i + cols > children.length ? children.length : i + cols,
      );
      rows.add(
        Padding(
          padding: EdgeInsets.only(bottom: spacing),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: rowItems
                .map(
                  (item) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: spacing / 2),
                      child: item,
                    ),
                  ),
                )
                .toList()
              ..addAll(
                List.generate(
                  cols - rowItems.length,
                  (_) => const Expanded(child: SizedBox()),
                ),
              ),
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}
class _InspirationTile extends StatefulWidget {
  final String imageUrl;
  final String label;

  const _InspirationTile({required this.imageUrl, required this.label});

  @override
  State<_InspirationTile> createState() => _InspirationTileState();
}

class _InspirationTileState extends State<_InspirationTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: SizedBox(
          height: 220,
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedScale(
                scale: _isHovered ? 1.1 : 1.0,
                duration: const Duration(milliseconds: 500),
                child: CachedNetworkImage(
                  imageUrl: widget.imageUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, __, ___) => Container(color: AppTheme.bgCard),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black.withValues(alpha: _isHovered ? 0.7 : 0.5),
                      Colors.transparent,
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
              Positioned(
                bottom: 16,
                left: 16,
                child: Text(
                  widget.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
class _FeatureCard extends StatefulWidget {
  final String title;
  final String description;
  final String iconType;
  final String route;

  const _FeatureCard({
    required this.title,
    required this.description,
    required this.iconType,
    required this.route,
  });

  @override
  State<_FeatureCard> createState() => _FeatureCardState();
}

class _FeatureCardState extends State<_FeatureCard> {
  bool _isHovered = false;

  IconData get _icon {
    switch (widget.iconType) {
      case 'planner': return Icons.map_outlined;
      case 'budget': return Icons.calculate_outlined;
      case 'gems': return Icons.diamond_outlined;
      case 'chatbot': return Icons.smart_toy_outlined;
      case 'packing': return Icons.luggage_outlined;
      case 'offline': return Icons.wifi_off_outlined;
      case 'emergency': return Icons.sos;
      case 'social': return Icons.photo_camera_outlined;
      case 'price': return Icons.trending_down;
      case 'crowd': return Icons.groups_outlined;
      case 'documents': return Icons.folder_special_outlined;
      case 'photo': return Icons.camera_enhance_outlined;
      case 'transport': return Icons.directions_subway;
      case 'expense': return Icons.receipt_long_outlined;
      case 'group': return Icons.group_work_outlined;
      case 'translator': return Icons.translate;
      case 'visa': return Icons.card_travel;
      case 'eco': return Icons.eco;
      case 'ar': return Icons.view_in_ar;
      case 'memories': return Icons.auto_awesome;
      default: return Icons.auto_awesome;
    }
  }


  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => GoRouter.of(context).push(widget.route),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, _isHovered ? -8 : 0, 0),
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: _isHovered
                ? AppTheme.accentPurple.withValues(alpha: 0.08)
                : AppTheme.accentPurple.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _isHovered
                  ? AppTheme.accentPurple.withValues(alpha: 0.4)
                  : AppTheme.accentLavender.withValues(alpha: 0.1),
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: AppTheme.accentPurple.withValues(alpha: 0.15),
                      blurRadius: 25,
                      spreadRadius: 2,
                    ),
                  ]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: _isHovered ? AppTheme.accentGradient : null,
                  color: _isHovered
                      ? null
                      : AppTheme.accentPurple.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: _isHovered
                      ? [
                          BoxShadow(
                            color: AppTheme.accentPurple.withValues(alpha: 0.3),
                            blurRadius: 10,
                          ),
                        ]
                      : [],
                ),
                child: Icon(_icon, color: Colors.white, size: 26),
              ),
              const SizedBox(height: 18),
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white.withValues(alpha: 0.6),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    style: TextStyle(
                      color: _isHovered
                          ? AppTheme.accentLavender
                          : AppTheme.textMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                    child: const Text('Try Now'),
                  ),
                  const SizedBox(width: 6),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    transform: Matrix4.translationValues(
                        _isHovered ? 4 : 0, 0, 0),
                    child: Icon(
                      Icons.arrow_forward,
                      size: 16,
                      color: _isHovered
                          ? AppTheme.accentLavender
                          : AppTheme.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
