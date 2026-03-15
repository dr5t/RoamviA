import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CommunityPostCard extends StatelessWidget {
  final String user;
  final String avatar;
  final String location;
  final String caption;
  final String image;
  final String likes;
  final String comments;
  final String time;

  const CommunityPostCard({
    super.key,
    required this.user,
    required this.avatar,
    required this.location,
    required this.caption,
    required this.image,
    required this.likes,
    required this.comments,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderWhite),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.accentPurple,
                  child: Text(avatar, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold)),
                      Row(
                        children: [
                          const Icon(Icons.location_on, color: AppTheme.accentAmber, size: 12),
                          const SizedBox(width: 4),
                          Text(location, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                Text(time, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ],
            ),
          ),
          
          
          ClipRRect(
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: CachedNetworkImage(
                imageUrl: image,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: AppTheme.bgPrimary, child: const Center(child: CircularProgressIndicator())),
              ),
            ),
          ),
          
          
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.favorite, color: Colors.redAccent, size: 20),
                    const SizedBox(width: 6),
                    Text(likes, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                    const SizedBox(width: 16),
                    const Icon(Icons.chat_bubble_outline, color: AppTheme.textMuted, size: 20),
                    const SizedBox(width: 6),
                    Text(comments, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    const Icon(Icons.bookmark_border, color: AppTheme.textMuted, size: 20),
                  ],
                ),
                const SizedBox(height: 12),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.4),
                    children: [
                      TextSpan(text: '$user ', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
                      TextSpan(text: caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
