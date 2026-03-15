import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class TripMemoriesPage extends StatefulWidget {
  const TripMemoriesPage({super.key});

  @override
  State<TripMemoriesPage> createState() => _TripMemoriesPageState();
}

class _TripMemoriesPageState extends State<TripMemoriesPage> {
  int? _expandedIndex;

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);
    final memories = SiteContent.sampleTripMemories;

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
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
                  AppTheme.warmGradient.createShader(bounds),
              child: Text(
                '✨ AI Trip Memories',
                style: TextStyle(
                  fontSize: isMobile ? 28 : 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Auto-generated trip summaries, timelines & memories',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 32),

            ...memories.asMap().entries.map((entry) {
              final idx = entry.key;
              final memory = entry.value;
              final timeline =
                  (memory['timeline'] as List).cast<Map<String, String>>();
              final isExpanded = _expandedIndex == idx;

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.accentPurple.withValues(alpha: 0.08),
                      AppTheme.accentPink.withValues(alpha: 0.03),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isExpanded
                        ? AppTheme.accentPurple.withValues(alpha: 0.3)
                        : AppTheme.accentLavender.withValues(alpha: 0.1),
                  ),
                ),
                child: Column(
                  children: [
                    
                    GestureDetector(
                      onTap: () => setState(() =>
                          _expandedIndex = isExpanded ? null : idx),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.warmGradient,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(Icons.auto_awesome,
                                      color: Colors.white, size: 24),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        memory['title'] as String,
                                        style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 20,
                                        ),
                                      ),
                                      Text(memory['dates'] as String,
                                          style: const TextStyle(
                                              color: AppTheme.textMuted,
                                              fontSize: 13)),
                                    ],
                                  ),
                                ),
                                Icon(
                                  isExpanded
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  color: AppTheme.textMuted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            
                            Row(
                              children: [
                                _StatChip(
                                    icon: Icons.calendar_today,
                                    label: '${memory['days']} Days'),
                                const SizedBox(width: 10),
                                _StatChip(
                                    icon: Icons.place,
                                    label: '${memory['places']} Places'),
                                const SizedBox(width: 10),
                                _StatChip(
                                    icon: Icons.photo,
                                    label: '${memory['photos']} Photos'),
                              ],
                            ),
                            const SizedBox(height: 12),

                            
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: AppTheme.accentAmber
                                    .withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                    color: AppTheme.accentAmber
                                        .withValues(alpha: 0.15)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.star,
                                      size: 16,
                                      color: AppTheme.accentAmber),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Highlight: ${memory['highlight']}',
                                      style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.7),
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    if (isExpanded) ...[
                      Container(
                        width: double.infinity,
                        height: 1,
                        color: AppTheme.accentPurple.withValues(alpha: 0.1),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('📝 Trip Timeline',
                                style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18)),
                            const SizedBox(height: 16),

                            
                            ...timeline.map((t) => _TimelineItem(
                                  day: t['day']!,
                                  event: t['event']!,
                                  isLast: t == timeline.last,
                                )),

                            const SizedBox(height: 20),

                            
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.accentGradient,
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.photo_album,
                                              color: Colors.white,
                                              size: 18),
                                          SizedBox(width: 8),
                                          Text('View Collage',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight:
                                                      FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 14),
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.warmGradient,
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: const Center(
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.video_collection,
                                              color: Colors.white,
                                              size: 18),
                                          SizedBox(width: 8),
                                          Text('Travel Video',
                                              style: TextStyle(
                                                  color: Colors.white,
                                                  fontWeight:
                                                      FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceWhite,
                                  borderRadius:
                                      BorderRadius.circular(10),
                                  border: Border.all(
                                      color: AppTheme.borderWhite),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.share,
                                        color: AppTheme.accentLavender,
                                        size: 16),
                                    SizedBox(width: 8),
                                    Text('Share Memories',
                                        style: TextStyle(
                                            color: AppTheme.accentLavender,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _StatChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.accentLavender),
          const SizedBox(width: 6),
          Text(label,
              style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final String day;
  final String event;
  final bool isLast;

  const _TimelineItem({
    required this.day,
    required this.event,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: AppTheme.warmGradient,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: AppTheme.accentPurple.withValues(alpha: 0.2),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Container(
              margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(day,
                      style: const TextStyle(
                          color: AppTheme.accentAmber,
                          fontWeight: FontWeight.w700,
                          fontSize: 14)),
                  const SizedBox(height: 4),
                  Text(event,
                      style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 14,
                          height: 1.5)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
