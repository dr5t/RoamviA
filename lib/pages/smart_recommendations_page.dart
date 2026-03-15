import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/ai_recommendation_service.dart';
import '../services/user_preferences_service.dart';

class SmartRecommendationsPage extends StatefulWidget {
  const SmartRecommendationsPage({super.key});
  @override
  State<SmartRecommendationsPage> createState() => _SmartRecommendationsPageState();
}

class _SmartRecommendationsPageState extends State<SmartRecommendationsPage> {
  List<Map<String, dynamic>> _recommendations = [];
  bool _loading = true;
  Set<String> _userInterests = {};
  String _selectedCategory = 'All';

  final List<String> _categories = ['All', 'For You', 'Based on Past Trips', 'Budget Picks', 'Trending', 'Seasonal', 'Hidden Gems'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    await UserPreferencesService().load();
    _userInterests = UserPreferencesService().interests;
    try {
      final recs = await AIRecommendationService().getRecommendations();
      if (mounted) setState(() { _recommendations = recs; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _filteredRecs {
    if (_selectedCategory == 'All') return _recommendations;
    return _recommendations.where((r) => r['category'] == _selectedCategory).toList();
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
          ShaderMask(
            shaderCallback: (bounds) => AppTheme.accentGradient.createShader(bounds),
            child: Text('🧠 Smart Recommendations', style: TextStyle(fontSize: isMobile ? 28 : 40, fontWeight: FontWeight.w800, color: Colors.white)),
          ),
          const SizedBox(height: 8),
          const Text('AI-powered picks based on your interests, past trips & budget',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
          const SizedBox(height: 24),

          
          Glassmorphism.blurCard(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.auto_awesome, color: AppTheme.accentLavender, size: 20),
                const SizedBox(width: 10),
                const Text('Your Travel Profile', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
                const Spacer(),
                GestureDetector(
                  onTap: _showInterestEditor,
                  child: const Text('Edit', style: TextStyle(color: AppTheme.accentLavender, fontSize: 13, fontWeight: FontWeight.w600)),
                ),
              ]),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: _userInterests.map((interest) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(interest, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
              )).toList()),
            ]),
          ),
          const SizedBox(height: 24),

          
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              itemBuilder: (context, i) {
                final cat = _categories[i];
                final isSelected = cat == _selectedCategory;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedCategory = cat),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: isSelected ? AppTheme.accentGradient : null,
                        color: isSelected ? null : AppTheme.surfaceWhite,
                        borderRadius: BorderRadius.circular(20),
                        border: isSelected ? null : Border.all(color: AppTheme.borderWhite),
                      ),
                      child: Text(cat, style: TextStyle(color: isSelected ? Colors.white : AppTheme.textMuted, fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          
          if (_loading)
            Center(child: Column(children: [
              const SizedBox(height: 60),
              const CircularProgressIndicator(color: AppTheme.accentLavender),
              const SizedBox(height: 16),
              const Text('AI is analyzing your preferences...', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
            ]))
          else if (_filteredRecs.isEmpty)
            Center(child: Column(children: [
              const SizedBox(height: 60),
              const Icon(Icons.explore_off, color: AppTheme.textMuted, size: 64),
              const SizedBox(height: 16),
              const Text('No recommendations in this category', style: TextStyle(color: AppTheme.textMuted, fontSize: 15)),
            ]))
          else
            ..._filteredRecs.map((rec) => _RecommendationCard(rec: rec)),

          const SizedBox(height: 120),
        ]),
      ),
    );
  }

  void _showInterestEditor() {
    final selected = Set<String>.from(_userInterests);
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(builder: (ctx, setDialogState) => AlertDialog(
        backgroundColor: AppTheme.bgSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Edit Your Interests', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: SizedBox(
          width: 400,
          child: Wrap(spacing: 8, runSpacing: 8, children: UserPreferencesService.allInterests.map((interest) {
            final isOn = selected.contains(interest);
            return GestureDetector(
              onTap: () => setDialogState(() { isOn ? selected.remove(interest) : selected.add(interest); }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  gradient: isOn ? AppTheme.accentGradient : null,
                  color: isOn ? null : AppTheme.surfaceWhite,
                  borderRadius: BorderRadius.circular(20),
                  border: isOn ? null : Border.all(color: AppTheme.borderWhite),
                ),
                child: Text(interest, style: TextStyle(color: isOn ? Colors.white : AppTheme.textMuted, fontSize: 13)),
              ),
            );
          }).toList()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted))),
          ElevatedButton(
            onPressed: () async {
              await UserPreferencesService().setInterests(selected);
              setState(() => _userInterests = selected);
              if (ctx.mounted) Navigator.pop(ctx);
              _loadData();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentLavender, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Save'),
          ),
        ],
      )),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final Map<String, dynamic> rec;
  const _RecommendationCard({required this.rec});

  @override
  Widget build(BuildContext context) {
    final matchPercent = rec['match_percent'] ?? 0;
    final highlights = (rec['highlights'] as List<dynamic>?)?.cast<String>() ?? [];
    final matchColor = matchPercent >= 90 ? Colors.greenAccent : matchPercent >= 80 ? Colors.orangeAccent : Colors.blueAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.accentLavender.withValues(alpha: 0.1)),
      ),
      child: Column(children: [
        
        Stack(children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.network(
              rec['image']?.toString() ?? '',
              width: double.infinity, height: 200, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(height: 200, color: AppTheme.bgCard),
            ),
          ),
          
          Positioned(
            top: 12, right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: matchColor.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text('$matchPercent% Match', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12)),
            ),
          ),
          
          Positioned(
            top: 12, left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(12)),
              child: Text(rec['category']?.toString() ?? '', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(rec['destination']?.toString() ?? '', style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 20)),
                Text(rec['country']?.toString() ?? '', style: const TextStyle(color: AppTheme.textMuted, fontSize: 14)),
              ])),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(rec['estimated_budget']?.toString() ?? '', style: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w700, fontSize: 18)),
                Text('est. budget', style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
              ]),
            ]),
            const SizedBox(height: 10),
            Text(rec['reason']?.toString() ?? '', style: const TextStyle(color: AppTheme.accentLavender, fontSize: 13, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            
            Wrap(spacing: 6, runSpacing: 6, children: highlights.map((h) => Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(color: AppTheme.surfaceWhite, borderRadius: BorderRadius.circular(12)),
              child: Text(h, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
            )).toList()),
            const SizedBox(height: 12),
            Row(children: [
              Icon(Icons.wb_sunny, color: AppTheme.accentAmber, size: 14),
              const SizedBox(width: 6),
              Text('Best: ${rec['best_season'] ?? ''}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              const Spacer(),
              GestureDetector(
                onTap: () => context.push('/trip-planner?dest=${rec['destination']}'),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  decoration: BoxDecoration(gradient: AppTheme.accentGradient, borderRadius: BorderRadius.circular(20)),
                  child: const Text('Plan Trip →', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ),
            ]),
          ]),
        ),
      ]),
    );
  }
}
