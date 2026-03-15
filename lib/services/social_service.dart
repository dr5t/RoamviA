import 'dart:async';

enum PostType { photo, video, story }

class travelPost {
  final String id;
  final String userName;
  final String userAvatar;
  final String location;
  final String imageUrl;
  final String caption;
  final PostType type;
  int likes;
  bool isLiked;
  final List<String> tags;

  travelPost({
    required this.id,
    required this.userName,
    required this.userAvatar,
    required this.location,
    required this.imageUrl,
    required this.caption,
    required this.type,
    this.likes = 0,
    this.isLiked = false,
    this.tags = const [],
  });
}

class SocialService {
  static final SocialService _instance = SocialService._internal();
  factory SocialService() => _instance;
  SocialService._internal();

  final List<travelPost> _mockFeed = [
    travelPost(
      id: 'p1',
      userName: 'Aarav Sharma',
      userAvatar: '👤',
      location: 'Manali, India',
      imageUrl: 'https://images.unsplash.com/photo-1626621341517-bbf3d9990a23?w=800&q=80',
      caption: 'Waking up to this view is a dream come true! 🏔️ #Himalayas #Peace',
      type: PostType.photo,
      likes: 1240,
      tags: ['Adventure', 'Mountains'],
    ),
    travelPost(
      id: 'p2',
      userName: 'Ishani Roy',
      userAvatar: '💃',
      location: 'Goa, India',
      imageUrl: 'https://images.unsplash.com/photo-1512343879784-a960bf40e7f2?w=800&q=80',
      caption: 'Beach days are the best days. 🌊🍹',
      type: PostType.photo,
      likes: 856,
      tags: ['Beach', 'Nightlife'],
    ),
    travelPost(
      id: 'p3',
      userName: 'Rohan Gupta',
      userAvatar: '👨‍💻',
      location: 'Leh Ladakh',
      imageUrl: 'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=800&q=80',
      caption: 'Biking through the highest motorable road! 🏍️💨',
      type: PostType.video,
      likes: 3100,
      tags: ['Biking', 'Adventure'],
    ),
  ];

  Future<List<travelPost>> getFeed() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return _mockFeed;
  }

  Future<void> likePost(String postId) async {
    final post = _mockFeed.firstWhere((p) => p.id == postId);
    post.isLiked = !post.isLiked;
    post.isLiked ? post.likes++ : post.likes--;
  }
}
