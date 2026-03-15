import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';
import '../widgets/scroll_fade_in.dart';
import '../widgets/glow_button.dart';
import '../widgets/review_card.dart';
import '../widgets/section_title.dart';

class DestinationDetailPage extends StatefulWidget {
  final String destinationId;

  const DestinationDetailPage({super.key, required this.destinationId});

  @override
  State<DestinationDetailPage> createState() => _DestinationDetailPageState();
}

class _DestinationDetailPageState extends State<DestinationDetailPage> {
  final ScrollController _scrollController = ScrollController();

  Map<String, String> get _destination {
    final idx = int.tryParse(widget.destinationId) ?? 0;
    if (idx >= 0 && idx < SiteContent.destinations.length) {
      return SiteContent.destinations[idx];
    }
    return SiteContent.destinations[0];
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dest = _destination;
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: [
                
                SizedBox(
                  height: isMobile ? 400 : 550,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        dest['image']!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            Container(color: AppTheme.bgSecondary),
                      ),
                      Container(
                        decoration: const BoxDecoration(
                          gradient: AppTheme.heroOverlay,
                        ),
                      ),
                      Positioned(
                        bottom: 40,
                        left: hPad,
                        right: hPad,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            GestureDetector(
                              onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.arrow_back,
                                        color: Colors.white, size: 16),
                                    SizedBox(width: 8),
                                    Text(
                                      'Back to Home',
                                      style: TextStyle(
                                          color: Colors.white, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    color: AppTheme.accentPurple, size: 22),
                                const SizedBox(width: 8),
                                Text(
                                  dest['name']!,
                                  style: TextStyle(
                                    fontSize: isMobile ? 32 : 48,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                    letterSpacing: -1,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                
                ScrollFadeIn(
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: hPad, vertical: 60),
                    child: Glassmorphism.blurCard(
                      padding: EdgeInsets.all(isMobile ? 24 : 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            SiteContent.detailOverviewTitle,
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            width: 40,
                            height: 3,
                            decoration: BoxDecoration(
                              gradient: AppTheme.accentGradient,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            dest['description']!,
                            style: const TextStyle(
                              fontSize: 16,
                              color: AppTheme.textSecondary,
                              height: 1.7,
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Experience the beauty and culture of this incredible destination. From stunning landscapes to rich heritage, every moment here becomes a cherished memory. Our curated trips ensure you experience the very best, with expert local guides, premium accommodations, and handpicked activities that showcase the true essence of this remarkable place.',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppTheme.textSecondary,
                              height: 1.7,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: [
                              _InfoChip(
                                  icon: Icons.wb_sunny, label: 'Best Weather'),
                              _InfoChip(
                                  icon: Icons.groups, label: 'Group Tours'),
                              _InfoChip(
                                  icon: Icons.restaurant,
                                  label: 'Local Cuisine'),
                              _InfoChip(
                                  icon: Icons.camera_alt,
                                  label: 'Photo Spots'),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                
                ScrollFadeIn(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Column(
                      children: [
                        SectionTitle(
                          title: SiteContent.detailGalleryTitle,
                          subtitle: 'Stunning views from this destination',
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          height: 250,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: 6,
                            itemBuilder: (context, index) {
                              final images = [
                                dest['image']!,
                                ...SiteContent.inspirationImages
                                    .map((e) => e['image']!)
                                    .take(5),
                              ];
                              return _GalleryTile(
                                imageUrl: images[index % images.length],
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 60),

                
                ScrollFadeIn(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Column(
                      children: [
                        SectionTitle(
                          title: SiteContent.detailItineraryTitle,
                          subtitle: 'Your day-by-day adventure plan',
                        ),
                        const SizedBox(height: 40),
                        ..._buildItinerary(),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 60),

                
                ScrollFadeIn(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Container(
                      height: 300,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.bgCard,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.borderWhite),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.map_outlined,
                              size: 48, color: AppTheme.accentPurple),
                          const SizedBox(height: 16),
                          Text(
                            dest['name']!,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Interactive map coming soon',
                            style: TextStyle(
                              color: AppTheme.textMuted,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 60),

                
                ScrollFadeIn(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: hPad),
                    child: Column(
                      children: [
                        SectionTitle(
                          title: SiteContent.detailReviewsTitle,
                          subtitle: 'Hear from those who\'ve been here',
                        ),
                        const SizedBox(height: 40),
                        _buildReviewGrid(context),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 60),

                
                ScrollFadeIn(
                  child: Center(
                    child: GlowButton(
                      text: SiteContent.detailBookButton,
                      width: 280,
                      height: 60,
                      fontSize: 18,
                      onPressed: () {},
                    ),
                  ),
                ),
                const SizedBox(height: 80),

                const FooterWidget(),
              ],
            ),
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NavBar(scrollController: _scrollController),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildItinerary() {
    final days = [
      {
        'day': 'Day 1',
        'title': 'Arrival & Welcome',
        'desc':
            'Airport pickup, hotel check-in, and welcome dinner at a local restaurant.',
      },
      {
        'day': 'Day 2',
        'title': 'Cultural Exploration',
        'desc':
            'Visit iconic landmarks, museums, and historical sites with a local guide.',
      },
      {
        'day': 'Day 3',
        'title': 'Adventure Day',
        'desc':
            'Outdoor activities — hiking, water sports, or wildlife safari depending on destination.',
      },
      {
        'day': 'Day 4',
        'title': 'Local Experience',
        'desc': 'Cooking class, market tour, and immersive cultural workshops.',
      },
      {
        'day': 'Day 5',
        'title': 'Leisure & Departure',
        'desc':
            'Free morning for shopping or relaxation, followed by airport transfer.',
      },
    ];

    return days.asMap().entries.map((entry) {
      final i = entry.key;
      final d = entry.value;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            Column(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Center(
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                if (i < days.length - 1)
                  Container(
                    width: 2,
                    height: 60,
                    color: AppTheme.borderWhite,
                  ),
              ],
            ),
            const SizedBox(width: 20),
            
            Expanded(
              child: Glassmorphism.blurCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ShaderMask(
                      shaderCallback: (bounds) =>
                          AppTheme.accentGradient.createShader(bounds),
                      child: Text(
                        d['day']!,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      d['title']!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      d['desc']!,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildReviewGrid(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final reviews = SiteContent.reviews.take(2).toList();
    if (isMobile) {
      return Column(
        children: reviews
            .map((r) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ReviewCard(
                    name: r['name']!,
                    location: r['location']!,
                    review: r['review']!,
                    rating: int.parse(r['rating']!),
                    avatar: r['avatar']!,
                  ),
                ))
            .toList(),
      );
    }
    return Row(
      children: reviews
          .map((r) => Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: ReviewCard(
                    name: r['name']!,
                    location: r['location']!,
                    review: r['review']!,
                    rating: int.parse(r['rating']!),
                    avatar: r['avatar']!,
                  ),
                ),
              ))
          .toList(),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceWhite,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: AppTheme.borderWhite),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.accentPurple),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _GalleryTile extends StatefulWidget {
  final String imageUrl;

  const _GalleryTile({required this.imageUrl});

  @override
  State<_GalleryTile> createState() => _GalleryTileState();
}

class _GalleryTileState extends State<_GalleryTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(right: 16),
        width: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isHovered
                ? AppTheme.accentPurple.withValues(alpha: 0.5)
                : Colors.transparent,
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: AppTheme.accentPurple.withValues(alpha: 0.2),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ]
              : [],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: AnimatedScale(
            scale: _isHovered ? 1.05 : 1.0,
            duration: const Duration(milliseconds: 400),
            child: Image.network(
              widget.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(color: AppTheme.bgCard),
            ),
          ),
        ),
      ),
    );
  }
}
