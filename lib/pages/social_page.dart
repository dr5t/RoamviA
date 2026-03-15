import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/ai_recommendation_service.dart';

class SocialPage extends StatefulWidget {
  const SocialPage({super.key});
  @override
  State<SocialPage> createState() => _SocialPageState();
}

class _SocialPageState extends State<SocialPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final Map<int, bool> _liked = {};
  final Map<int, bool> _saved = {};
  final Map<int, bool> _following = {};
  final Map<int, bool> _showComments = {};
  final Map<int, List<String>> _comments = {};
  final _commentController = TextEditingController();
  List<Map<String, dynamic>> _aiSuggestions = [];
  bool _loadingAI = true;

  
  final List<Map<String, dynamic>> _guides = [
    {'name': 'Priya Sharma', 'avatar': '🧭', 'specialty': 'Heritage & Culture', 'rating': 4.9, 'tours': 156, 'location': 'Rajasthan', 'verified': true,
     'image': 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=400'},
    {'name': 'Alex Chen', 'avatar': '🏔️', 'specialty': 'Adventure & Trekking', 'rating': 4.8, 'tours': 89, 'location': 'Himachal Pradesh', 'verified': true,
     'image': 'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=400'},
    {'name': 'Maya Patel', 'avatar': '🌊', 'specialty': 'Beach & Coastal', 'rating': 4.7, 'tours': 203, 'location': 'Goa & Kerala', 'verified': true,
     'image': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=400'},
    {'name': 'Raj Verma', 'avatar': '🍜', 'specialty': 'Food & Street Tours', 'rating': 4.9, 'tours': 312, 'location': 'Delhi & Mumbai', 'verified': false,
     'image': 'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400'},
  ];

  
  final List<Map<String, String>> _trending = [
    {'user': 'NomadNisha', 'avatar': '✈️', 'location': 'Santorini, Greece', 'image': 'https://images.unsplash.com/photo-1613395877344-13d4a8e0d49e?w=600',
     'caption': 'Blue domes and golden sunsets 🌅 #SantoriniDreams', 'likes': '12.4k', 'comments': '342', 'time': '2h'},
    {'user': 'WanderDev', 'avatar': '🎒', 'location': 'Bali, Indonesia', 'image': 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=600',
     'caption': 'Found paradise at the rice terraces 🌴', 'likes': '8.9k', 'comments': '256', 'time': '5h'},
    {'user': 'SoloSakshi', 'avatar': '🗺️', 'location': 'Ladakh, India', 'image': 'https://images.unsplash.com/photo-1626621341517-bbf3d9990a23?w=600',
     'caption': 'The road less traveled... and it was worth every mile 🏔️', 'likes': '15.2k', 'comments': '489', 'time': '8h'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAISuggestions();
  }

  Future<void> _loadAISuggestions() async {
    try {
      final suggestions = await AIRecommendationService().getFeedSuggestions();
      if (mounted) setState(() { _aiSuggestions = suggestions; _loadingAI = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingAI = false);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 100),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          GestureDetector(
            onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.arrow_back_ios, size: 16, color: AppTheme.accentLavender),
              const SizedBox(width: 8),
              const Text('Back to Home', style: TextStyle(color: AppTheme.accentLavender)),
            ]),
          ),
          const SizedBox(height: 32),
          Row(children: [
            Expanded(
              child: ShaderMask(
                shaderCallback: (bounds) => AppTheme.accentGradient.createShader(bounds),
                child: Text('📸 Travel Community', style: TextStyle(fontSize: isMobile ? 28 : 40, fontWeight: FontWeight.w800, color: Colors.white)),
              ),
            ),
            GestureDetector(
              onTap: () {},
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(gradient: AppTheme.accentGradient, borderRadius: BorderRadius.circular(20)),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.add_photo_alternate, color: Colors.white, size: 18),
                  SizedBox(width: 6),
                  Text('Create Post', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                ]),
              ),
            ),
          ]),
          const SizedBox(height: 8),
          const Text('Share journeys, follow guides & travelers, discover AI-curated content',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
          const SizedBox(height: 24),

          
          SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: SiteContent.socialPosts.length + 1 + _guides.length,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: Column(children: [
                      Container(
                        width: 64, height: 64,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.surfaceWhite, border: Border.all(color: AppTheme.borderWhite, width: 2)),
                        child: const Icon(Icons.add, color: AppTheme.accentLavender, size: 28),
                      ),
                      const SizedBox(height: 6),
                      const Text('Your Story', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                    ]),
                  );
                }
                final isGuide = i > SiteContent.socialPosts.length;
                final data = isGuide
                    ? _guides[i - SiteContent.socialPosts.length - 1]
                    : SiteContent.socialPosts[i - 1];
                return Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Column(children: [
                    Container(
                      width: 64, height: 64, padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(shape: BoxShape.circle, gradient: isGuide ? const LinearGradient(colors: [Colors.orangeAccent, Colors.redAccent]) : AppTheme.accentGradient),
                      child: Container(
                        decoration: BoxDecoration(shape: BoxShape.circle, color: AppTheme.bgPrimary),
                        padding: const EdgeInsets.all(2),
                        child: Container(
                          decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppTheme.warmGradient),
                          child: Center(child: Text(data['avatar']! as String, style: const TextStyle(fontSize: 20))),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isGuide ? (data['name'] as String).split(' ').first : (data['user']! as String).split(' ').first,
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 12),
                    ),
                  ]),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          
          Container(
            decoration: BoxDecoration(color: AppTheme.surfaceWhite, borderRadius: BorderRadius.circular(14)),
            child: TabBar(
              controller: _tabController,
              indicatorColor: AppTheme.accentLavender,
              labelColor: AppTheme.accentLavender,
              unselectedLabelColor: AppTheme.textMuted,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              tabs: const [
                Tab(text: '✨ For You'),
                Tab(text: '👥 Following'),
                Tab(text: '🔥 Trending'),
                Tab(text: '🧭 Guides'),
              ],
            ),
          ),
          const SizedBox(height: 24),

          
          SizedBox(
            height: 1200,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildForYouTab(),
                _buildFollowingTab(),
                _buildTrendingTab(),
                _buildGuidesTab(),
              ],
            ),
          ),
          const SizedBox(height: 120),
        ]),
      ),
    );
  }

  
  Widget _buildForYouTab() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      
      Glassmorphism.blurCard(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppTheme.accentPurple.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.auto_awesome, color: AppTheme.accentLavender, size: 22),
          ),
          const SizedBox(width: 14),
          const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('AI-Curated Feed', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
            Text('Posts tailored to your travel interests', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          ])),
          if (_loadingAI) const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.accentLavender)),
        ]),
      ),
      const SizedBox(height: 20),
      
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Column(children: [
            if (_aiSuggestions.isNotEmpty) ...[
              ...List.generate(_aiSuggestions.length, (i) => _buildAISuggestedPost(i, _aiSuggestions[i])),
              const SizedBox(height: 16),
            ],
            ...SiteContent.socialPosts.asMap().entries.map((entry) => _SocialPost(
              index: entry.key + 100,
              post: entry.value,
              isLiked: _liked[entry.key + 100] ?? false,
              isSaved: _saved[entry.key + 100] ?? false,
              isFollowing: _following[entry.key] ?? false,
              showComments: _showComments[entry.key + 100] ?? false,
              comments: _comments[entry.key + 100] ?? [],
              onLike: () => setState(() => _liked[entry.key + 100] = !(_liked[entry.key + 100] ?? false)),
              onSave: () => setState(() => _saved[entry.key + 100] = !(_saved[entry.key + 100] ?? false)),
              onFollow: () => setState(() => _following[entry.key] = !(_following[entry.key] ?? false)),
              onToggleComments: () => setState(() => _showComments[entry.key + 100] = !(_showComments[entry.key + 100] ?? false)),
              onAddComment: (text) => setState(() {
                _comments[entry.key + 100] = [...(_comments[entry.key + 100] ?? []), text];
              }),
            )),
          ]),
        ),
      ),
    ]);
  }

  Widget _buildAISuggestedPost(int index, Map<String, dynamic> post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accentLavender.withValues(alpha: 0.2)),
        color: AppTheme.accentPurple.withValues(alpha: 0.04),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppTheme.accentPurple.withValues(alpha: 0.1),
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
          ),
          child: Row(children: [
            const Icon(Icons.auto_awesome, color: AppTheme.accentLavender, size: 14),
            const SizedBox(width: 6),
            Text(post['reason']?.toString() ?? 'Suggested for you', style: const TextStyle(color: AppTheme.accentLavender, fontSize: 12, fontWeight: FontWeight.w600)),
          ]),
        ),
        
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppTheme.accentGradient),
              child: Center(child: Text(post['avatar']?.toString() ?? '✈️', style: const TextStyle(fontSize: 16))),
            ),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(post['user']?.toString() ?? 'Traveler', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 15)),
              Row(children: [
                const Icon(Icons.location_on, size: 12, color: AppTheme.accentAmber),
                const SizedBox(width: 4),
                Text(post['location']?.toString() ?? '', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ]),
            ]),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(gradient: AppTheme.accentGradient, borderRadius: BorderRadius.circular(16)),
              child: const Text('Follow', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
        
        ClipRRect(
          child: Image.network(
            post['image']?.toString() ?? '',
            width: double.infinity, height: 300, fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(height: 300, color: AppTheme.bgCard),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.favorite_border, color: AppTheme.textSecondary, size: 26),
              const SizedBox(width: 16),
              const Icon(Icons.chat_bubble_outline, color: AppTheme.textSecondary, size: 24),
              const SizedBox(width: 16),
              const Icon(Icons.share_outlined, color: AppTheme.textSecondary, size: 24),
              const Spacer(),
              const Icon(Icons.bookmark_border, color: AppTheme.textSecondary, size: 26),
            ]),
            const SizedBox(height: 10),
            Text('${post['likes']} likes', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 6),
            Text(post['caption']?.toString() ?? '', style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontSize: 14)),
          ]),
        ),
      ]),
    );
  }

  
  Widget _buildFollowingTab() {
    final followedPosts = SiteContent.socialPosts.asMap().entries.where((e) => _following[e.key] == true).toList();

    if (followedPosts.isEmpty) {
      return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const SizedBox(height: 80),
        const Icon(Icons.people_outline, color: AppTheme.textMuted, size: 64),
        const SizedBox(height: 16),
        const Text('No Followed Travelers Yet', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 18)),
        const SizedBox(height: 8),
        const Text('Follow travelers and guides to see their posts here', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: () => _tabController.animateTo(3),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(gradient: AppTheme.accentGradient, borderRadius: BorderRadius.circular(20)),
            child: const Text('Discover Guides', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ),
      ]));
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Column(
          children: followedPosts.map((entry) => _SocialPost(
            index: entry.key + 200,
            post: entry.value,
            isLiked: _liked[entry.key + 200] ?? false,
            isSaved: _saved[entry.key + 200] ?? false,
            isFollowing: true,
            showComments: _showComments[entry.key + 200] ?? false,
            comments: _comments[entry.key + 200] ?? [],
            onLike: () => setState(() => _liked[entry.key + 200] = !(_liked[entry.key + 200] ?? false)),
            onSave: () => setState(() => _saved[entry.key + 200] = !(_saved[entry.key + 200] ?? false)),
            onFollow: () => setState(() => _following[entry.key] = !(_following[entry.key] ?? false)),
            onToggleComments: () => setState(() => _showComments[entry.key + 200] = !(_showComments[entry.key + 200] ?? false)),
            onAddComment: (text) => setState(() {
              _comments[entry.key + 200] = [...(_comments[entry.key + 200] ?? []), text];
            }),
          )).toList(),
        ),
      ),
    );
  }

  
  Widget _buildTrendingTab() {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 540),
        child: Column(children: [
          ..._trending.asMap().entries.map((entry) {
            final post = entry.value;
            final i = entry.key + 300;
            return _SocialPost(
              index: i,
              post: post,
              isLiked: _liked[i] ?? false,
              isSaved: _saved[i] ?? false,
              isFollowing: false,
              showComments: _showComments[i] ?? false,
              comments: _comments[i] ?? [],
              onLike: () => setState(() => _liked[i] = !(_liked[i] ?? false)),
              onSave: () => setState(() => _saved[i] = !(_saved[i] ?? false)),
              onFollow: () {},
              onToggleComments: () => setState(() => _showComments[i] = !(_showComments[i] ?? false)),
              onAddComment: (text) => setState(() {
                _comments[i] = [...(_comments[i] ?? []), text];
              }),
            );
          }),
        ]),
      ),
    );
  }

  
  Widget _buildGuidesTab() {
    return Column(children: _guides.asMap().entries.map((entry) {
      final guide = entry.value;
      final isFollowing = _following[entry.key + 500] ?? false;
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppTheme.accentPurple.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.accentLavender.withValues(alpha: 0.1)),
        ),
        child: Column(children: [
          
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.network(guide['image'] as String, width: double.infinity, height: 160, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(height: 160, color: AppTheme.bgCard)),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Colors.orangeAccent, Colors.redAccent]),
                ),
                child: Center(child: Text(guide['avatar'] as String, style: const TextStyle(fontSize: 22))),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(guide['name'] as String, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
                  if (guide['verified'] == true) ...[
                    const SizedBox(width: 6),
                    const Icon(Icons.verified, color: Colors.blueAccent, size: 16),
                  ],
                ]),
                Text('${guide['specialty']} • ${guide['location']}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                Row(children: [
                  const Icon(Icons.star, color: Colors.amber, size: 14),
                  Text(' ${guide['rating']}', style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                  Text(' • ${guide['tours']} tours', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                ]),
              ])),
              Column(children: [
                GestureDetector(
                  onTap: () => setState(() => _following[entry.key + 500] = !isFollowing),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: isFollowing ? null : AppTheme.accentGradient,
                      color: isFollowing ? AppTheme.surfaceWhite : null,
                      borderRadius: BorderRadius.circular(16),
                      border: isFollowing ? Border.all(color: AppTheme.borderWhite) : null,
                    ),
                    child: Text(isFollowing ? 'Following' : 'Follow', style: TextStyle(color: isFollowing ? AppTheme.textMuted : Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Colors.orangeAccent, Colors.redAccent]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Text('Book Tour', style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ]),
            ]),
          ),
        ]),
      );
    }).toList());
  }
}


class _SocialPost extends StatelessWidget {
  final int index;
  final Map<String, String> post;
  final bool isLiked, isSaved, isFollowing, showComments;
  final List<String> comments;
  final VoidCallback onLike, onSave, onFollow, onToggleComments;
  final Function(String) onAddComment;

  const _SocialPost({
    required this.index, required this.post, required this.isLiked,
    required this.isSaved, required this.isFollowing, required this.showComments,
    required this.comments, required this.onLike, required this.onSave,
    required this.onFollow, required this.onToggleComments, required this.onAddComment,
  });

  @override
  Widget build(BuildContext context) {
    final likes = int.tryParse(post['likes'] ?? '0') ?? 0;
    final commentController = TextEditingController();

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accentLavender.withValues(alpha: 0.1)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: AppTheme.accentGradient),
              child: Center(child: Text(post['avatar']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(post['user']!, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 15)),
              Row(children: [
                const Icon(Icons.location_on, size: 12, color: AppTheme.accentAmber),
                const SizedBox(width: 4),
                Flexible(child: Text(post['location']!, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12))),
                if (post['time'] != null) Text(' • ${post['time']}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ]),
            ])),
            GestureDetector(
              onTap: onFollow,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: isFollowing ? null : AppTheme.accentGradient,
                  color: isFollowing ? AppTheme.surfaceWhite : null,
                  borderRadius: BorderRadius.circular(14),
                  border: isFollowing ? Border.all(color: AppTheme.borderWhite) : null,
                ),
                child: Text(isFollowing ? 'Following' : 'Follow', style: TextStyle(color: isFollowing ? AppTheme.textMuted : Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
        
        GestureDetector(
          onDoubleTap: onLike,
          child: ClipRRect(
            child: Image.network(
              post['image']!, width: double.infinity, height: 300, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 300, color: AppTheme.bgCard),
            ),
          ),
        ),
        
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              GestureDetector(onTap: onLike, child: Icon(isLiked ? Icons.favorite : Icons.favorite_border, color: isLiked ? Colors.redAccent : AppTheme.textSecondary, size: 26)),
              const SizedBox(width: 16),
              GestureDetector(onTap: onToggleComments, child: const Icon(Icons.chat_bubble_outline, color: AppTheme.textSecondary, size: 24)),
              const SizedBox(width: 16),
              const Icon(Icons.share_outlined, color: AppTheme.textSecondary, size: 24),
              const Spacer(),
              GestureDetector(onTap: onSave, child: Icon(isSaved ? Icons.bookmark : Icons.bookmark_border, color: isSaved ? AppTheme.accentAmber : AppTheme.textSecondary, size: 26)),
            ]),
            const SizedBox(height: 10),
            Text('${isLiked ? likes + 1 : likes} likes', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(height: 6),
            RichText(text: TextSpan(style: const TextStyle(fontSize: 14, height: 1.4), children: [
              TextSpan(text: '${post['user']!.split(' ').first} ', style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
              TextSpan(text: post['caption'], style: TextStyle(color: Colors.white.withValues(alpha: 0.7))),
            ])),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: onToggleComments,
              child: Text('View all ${post['comments']} comments', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
            ),
            
            if (showComments) ...[
              const SizedBox(height: 12),
              ...comments.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(children: [
                  const Icon(Icons.person, color: AppTheme.textMuted, size: 14),
                  const SizedBox(width: 6),
                  Expanded(child: Text(c, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13))),
                ]),
              )),
              Row(children: [
                Expanded(child: TextField(
                  controller: commentController,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                  decoration: InputDecoration(
                    hintText: 'Add a comment...',
                    hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 13),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: AppTheme.borderWhite)),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: AppTheme.accentLavender)),
                    filled: true, fillColor: AppTheme.bgSecondary, isDense: true,
                  ),
                )),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    if (commentController.text.isNotEmpty) {
                      onAddComment(commentController.text);
                      commentController.clear();
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(gradient: AppTheme.accentGradient, shape: BoxShape.circle),
                    child: const Icon(Icons.send, color: Colors.white, size: 16),
                  ),
                ),
              ]),
            ],
          ]),
        ),
      ]),
    );
  }
}
