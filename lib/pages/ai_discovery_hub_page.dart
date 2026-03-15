import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/ai_recommendation_service.dart';

class AIDiscoveryHubPage extends StatefulWidget {
  const AIDiscoveryHubPage({super.key});

  @override
  State<AIDiscoveryHubPage> createState() => _AIDiscoveryHubPageState();
}

class _AIDiscoveryHubPageState extends State<AIDiscoveryHubPage> {
  final AIRecommendationService _ai = AIRecommendationService();
  String _selectedMood = 'Relax';
  bool _isLoadingMood = false;
  List<Map<String, dynamic>> _moodResults = [];
  List<Map<String, dynamic>> _trends = [];

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final trends = await _ai.predictTrendingDestinations();
    final results = await _ai.detectMoodRecommendation(_selectedMood);
    if (mounted) {
      setState(() {
        _trends = trends;
        _moodResults = results;
      });
    }
  }

  Future<void> _updateMood(String mood) async {
    setState(() {
      _selectedMood = mood;
      _isLoadingMood = true;
    });
    final results = await _ai.detectMoodRecommendation(mood);
    if (mounted) {
      setState(() {
        _moodResults = results;
        _isLoadingMood = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 48),
            _buildMoodSelector(),
            const SizedBox(height: 32),
            _buildMoodResults(),
            const SizedBox(height: 64),
            _buildTrendingSection(),
            const SizedBox(height: 64),
            _buildPersonalizedFeedTeaser(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => context.pop(),
          child: const Row(
            children: [
              Icon(Icons.arrow_back_ios, color: AppTheme.accentLavender, size: 14),
              SizedBox(width: 4),
              Text('Back', style: TextStyle(color: AppTheme.accentLavender)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'AI Discovery Hub',
          style: TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900),
        ),
        const Text(
          'Personalized insights powered by RoamviA AI',
          style: TextStyle(color: AppTheme.textMuted, fontSize: 16),
        ),
      ],
    );
  }

  Widget _buildMoodSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('How are you feeling?', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _ai.moods.map((mood) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ChoiceChip(
                label: Text(mood),
                selected: _selectedMood == mood,
                onSelected: (val) => val ? _updateMood(mood) : null,
                selectedColor: AppTheme.accentPurple,
                backgroundColor: AppTheme.bgSecondary,
                labelStyle: TextStyle(color: _selectedMood == mood ? Colors.white : AppTheme.textMuted),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMoodResults() {
    if (_isLoadingMood) {
      return const SizedBox(height: 100, child: Center(child: CircularProgressIndicator(color: AppTheme.accentPurple)));
    }
    return Column(
      children: _moodResults.map((res) => Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppTheme.bgSecondary,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.borderWhite),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(res['name'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                        child: Text(res['match'], style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(res['reason'], style: const TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: AppTheme.textMuted, size: 16),
          ],
        ),
      )).toList(),
    );
  }

  Widget _buildTrendingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.trending_up_rounded, color: Colors.orangeAccent),
            SizedBox(width: 12),
            Text('Travel Trends 2026', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: _trends.length,
            itemBuilder: (context, i) {
              final trend = _trends[i];
              return Container(
                width: 250,
                margin: const EdgeInsets.only(right: 20),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [Colors.purple.withOpacity(0.1), Colors.blue.withOpacity(0.1)]),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(trend['increase'], style: const TextStyle(color: Colors.greenAccent, fontSize: 28, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text(trend['name'], style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(trend['topic'], style: const TextStyle(color: AppTheme.accentLavender, fontSize: 12, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(trend['desc'], style: const TextStyle(color: AppTheme.textMuted, fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalizedFeedTeaser() {
    return Glassmorphism.blurCard(
      padding: const EdgeInsets.all(32),
      child: Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Unique suggestions for you', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('We learn from your likes, saves, and bookings to show you what you’ll love next.', style: TextStyle(color: AppTheme.textMuted)),
              ],
            ),
          ),
          const SizedBox(width: 24),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentPurple, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('See Feed'),
          ),
        ],
      ),
    );
  }
}
