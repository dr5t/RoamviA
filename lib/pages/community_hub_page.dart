import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class CommunityHubPage extends StatefulWidget {
  const CommunityHubPage({super.key});

  @override
  State<CommunityHubPage> createState() => _CommunityHubPageState();
}

class _CommunityHubPageState extends State<CommunityHubPage> {
  final List<Map<String, dynamic>> _trendingTravelers = [
    {'name': 'Arjun K.', 'avatar': '🏔️', 'followers': '12.4k', 'isFollowing': false},
    {'name': 'Zoya Malik', 'avatar': '🌴', 'followers': '8.9k', 'isFollowing': true},
    {'name': 'Vikram S.', 'avatar': '🏍️', 'followers': '15k', 'isFollowing': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Traveler Community', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.bgSecondary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Trending Travelers', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _trendingTravelers.length,
                itemBuilder: (context, i) {
                  final user = _trendingTravelers[i];
                  return Container(
                    width: 140,
                    margin: const EdgeInsets.only(right: 16),
                    decoration: BoxDecoration(
                      color: AppTheme.bgSecondary,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppTheme.borderWhite),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        CircleAvatar(radius: 30, backgroundColor: AppTheme.bgPrimary, child: Text(user['avatar'], style: const TextStyle(fontSize: 24))),
                        const SizedBox(height: 8),
                        Text(user['name'], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                        Text('${user['followers']} followers', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
                        const Spacer(),
                        ElevatedButton(
                          onPressed: () => setState(() => user['isFollowing'] = !user['isFollowing']),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: user['isFollowing'] ? Colors.white.withOpacity(0.1) : AppTheme.accentLavender,
                            minimumSize: const Size(double.infinity, 30),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text(user['isFollowing'] ? 'Following' : 'Follow', style: const TextStyle(fontSize: 11, color: Colors.white)),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            
            const SizedBox(height: 32),
            const Text('Expert Travel Tips', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            _buildTipCard('Best time to visit Spiti?', 'August is great, but September has clearer roads and fewer crowds! 🚘', 'Vikram S.'),
            _buildTipCard('Budget stay in Bali?', 'Try Homestays in Ubud! You get amazing hospitality for under ₹1500/night. 🍚', 'Zoya Malik'),
            _buildTipCard('Must carry for Leh?', 'Carry portable oxygen and lots of camphor! Stay hydrated. 🏔️', 'Arjun K.'),
          ],
        ),
      ),
    );
  }

  Widget _buildTipCard(String question, String answer, String user) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderWhite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question, style: const TextStyle(color: AppTheme.accentLavender, fontWeight: FontWeight.bold, fontSize: 15)),
          const SizedBox(height: 8),
          Text(answer, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 14, color: AppTheme.textMuted),
              const SizedBox(width: 4),
              Text('Shared by $user', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
