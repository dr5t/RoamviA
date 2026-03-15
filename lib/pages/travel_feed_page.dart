import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../services/business_service.dart';
import '../utils/responsive.dart';
import '../services/social_service.dart';

class TravelFeedPage extends StatefulWidget {
  const TravelFeedPage({super.key});

  @override
  State<TravelFeedPage> createState() => _TravelFeedPageState();
}

class _TravelFeedPageState extends State<TravelFeedPage> {
  final SocialService _socialService = SocialService();
  List<travelPost> _posts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFeed();
  }

  Future<void> _loadFeed() async {
    final feed = await _socialService.getFeed();
    if (mounted) {
      setState(() {
        _posts = feed;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: AppTheme.accentLavender))
        : RefreshIndicator(
            onRefresh: _loadFeed,
            color: AppTheme.accentLavender,
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  floating: true,
                  backgroundColor: AppTheme.bgPrimary,
                  title: ShaderMask(
                    shaderCallback: (bounds) => AppTheme.accentGradient.createShader(bounds),
                    child: const Text('Travel Feed', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                  actions: [
                    IconButton(icon: const Icon(Icons.add_box_outlined, color: Colors.white), onPressed: () {}),
                    IconButton(icon: const Icon(Icons.favorite_border_rounded, color: Colors.white), onPressed: () {}),
                  ],
                ),
                
                
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 100,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: 8,
                      itemBuilder: (context, i) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 16),
                          child: Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3),
                                decoration: const BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: AppTheme.accentGradient,
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(color: AppTheme.bgPrimary, shape: BoxShape.circle),
                                  child: const CircleAvatar(radius: 28, backgroundColor: AppTheme.bgSecondary, child: Text('👤')),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text('User $i', style: const TextStyle(color: Colors.white, fontSize: 10)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 16)),

                
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => _buildPostCard(_posts[i]),
                    childCount: _posts.length,
                  ),
                ),
                
                const SliverToBoxAdapter(child: SizedBox(height: 100)),
              ],
            ),
          ),
    );
  }

  Widget _buildPostCard(travelPost post) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: const BoxDecoration(
        color: AppTheme.bgPrimary,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                CircleAvatar(backgroundColor: AppTheme.bgSecondary, child: Text(post.userAvatar)),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(post.userName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    Text(post.location, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                  ],
                ),
                const Spacer(),
                const Icon(Icons.more_horiz, color: Colors.white),
              ],
            ),
          ),

          
          GestureDetector(
            onDoubleTap: () => setState(() => _socialService.likePost(post.id)),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Image.network(post.imageUrl, width: double.infinity, fit: BoxFit.cover),
                if (post.type == PostType.video)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.black38, borderRadius: BorderRadius.circular(40)),
                    child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 40),
                  ),
              ],
            ),
          ),

          
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      icon: Icon(post.isLiked ? Icons.favorite : Icons.favorite_border, color: post.isLiked ? Colors.red : Colors.white),
                      onPressed: () => setState(() => _socialService.likePost(post.id)),
                    ),
                    IconButton(icon: const Icon(Icons.chat_bubble_outline, color: Colors.white), onPressed: () {}),
                    IconButton(icon: const Icon(Icons.send_outlined, color: Colors.white), onPressed: () {}),
                    const Spacer(),
                    IconButton(icon: const Icon(Icons.bookmark_border, color: Colors.white), onPressed: () {}),
                  ],
                ),
                Text('${post.likes} likes', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    children: [
                      TextSpan(text: '${post.userName} ', style: const TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: post.caption),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 8,
                  children: post.tags.map((tag) => Text('#$tag', style: const TextStyle(color: AppTheme.accentLavender, fontSize: 12))).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSponsoredAd(Map<String, dynamic> ad) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accentPurple.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.accentPurple.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                child: const Text('SPONSORED', style: TextStyle(color: AppTheme.accentPurple, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
              Text(ad['brand'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
            ],
          ),
          const SizedBox(height: 16),
          Text(ad['title'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: Text(ad['cta']),
            ),
          ),
        ],
      ),
    );
  }
}
