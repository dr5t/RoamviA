import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/experience_service.dart';

class PhotoSpotFinderPage extends StatefulWidget {
  const PhotoSpotFinderPage({super.key});

  @override
  State<PhotoSpotFinderPage> createState() => _PhotoSpotFinderPageState();
}

class _PhotoSpotFinderPageState extends State<PhotoSpotFinderPage> {
  final ExperienceService _expService = ExperienceService();
  SpotType? _selectedFilter;
  List<PhotoSpot> _spots = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSpots();
  }

  Future<void> _loadSpots() async {
    setState(() => _isLoading = true);
    final spots = await _expService.getPhotoSpots(_selectedFilter);
    if (mounted) {
      setState(() {
        _spots = spots;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Photo Spot Finder', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.bgSecondary,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator(color: AppTheme.accentLavender))
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _spots.length,
                  itemBuilder: (context, i) => _buildSpotCard(_spots[i]),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFilterChip(null, 'All Spots'),
          _buildFilterChip(SpotType.sunset, 'Sunsets 🌅'),
          _buildFilterChip(SpotType.instagram, 'Instagrammable 📸'),
          _buildFilterChip(SpotType.hiddenGem, 'Hidden Gems 💎'),
        ],
      ),
    );
  }

  Widget _buildFilterChip(SpotType? type, String label) {
    final isSelected = _selectedFilter == type;
    return Padding(
      padding: const EdgeInsets.only(right: 12),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (v) {
          setState(() => _selectedFilter = type);
          _loadSpots();
        },
        backgroundColor: AppTheme.bgSecondary,
        selectedColor: AppTheme.accentLavender.withOpacity(0.2),
        labelStyle: TextStyle(color: isSelected ? AppTheme.accentLavender : Colors.white, fontSize: 13),
        side: BorderSide(color: isSelected ? AppTheme.accentLavender : AppTheme.borderWhite),
      ),
    );
  }

  Widget _buildSpotCard(PhotoSpot spot) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderWhite),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Image.network(spot.imageUrl, height: 200, width: double.infinity, fit: BoxFit.cover),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(spot.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    _buildTypeTag(spot.type),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: AppTheme.textMuted),
                    const SizedBox(width: 4),
                    Text(spot.location, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                Text(spot.description, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeTag(SpotType type) {
    Color color;
    String label;
    switch (type) {
      case SpotType.sunset: color = Colors.orange; label = 'SUNSET'; break;
      case SpotType.instagram: color = AppTheme.accentPurple; label = 'INSTAGRAM'; break;
      case SpotType.hiddenGem: color = Colors.cyan; label = 'HIDDEN GEM'; break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }
}
