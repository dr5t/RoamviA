import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/discovery_service.dart';
import '../widgets/destination_card.dart';
import 'package:cached_network_image/cached_network_image.dart';

class TravelDiscoveryPage extends StatefulWidget {
  final String? initialQuery;
  const TravelDiscoveryPage({super.key, this.initialQuery});

  @override
  State<TravelDiscoveryPage> createState() => _TravelDiscoveryPageState();
}

class _TravelDiscoveryPageState extends State<TravelDiscoveryPage> {
  final DiscoveryService _service = DiscoveryService();
  final TextEditingController _searchController = TextEditingController();
  
  double _maxBudget = 50000;
  double _maxDuration = 14;
  String _selectedWeather = 'All';
  List<DiscoveryResult> _results = [];

  final List<String> _weatherOptions = ['All', 'Sunny', 'Cold', 'Rainy', 'Misty'];

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.initialQuery ?? '';
    _performSearch();
  }

  void _performSearch() {
    setState(() {
      _results = _service.search(
        query: _searchController.text,
        maxBudget: _maxBudget.toInt(),
        maxDuration: _maxDuration.toInt(),
        weather: _selectedWeather,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    final isMobile = Responsive.isMobile(context);
    final cols = Responsive.gridColumns(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: CustomScrollView(
        slivers: [
          
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(hPad, 80, hPad, 20),
              child: Column(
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
                    'Travel Discovery',
                    style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900),
                  ),
                  const Text(
                    'Find your perfect trip with advanced AI filtering',
                    style: TextStyle(color: AppTheme.textMuted, fontSize: 16),
                  ),
                ],
              ),
            ),
          ),

          
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: hPad),
              child: Glassmorphism.blurCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => _performSearch(),
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Search by city or activity...',
                        hintStyle: const TextStyle(color: AppTheme.textMuted),
                        prefixIcon: const Icon(Icons.search, color: AppTheme.accentPurple),
                        filled: true,
                        fillColor: Colors.white.withValues(alpha: 0.05),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    if (!isMobile)
                      Row(
                        children: [
                          Expanded(child: _buildBudgetSlider()),
                          const SizedBox(width: 40),
                          Expanded(child: _buildDurationSlider()),
                        ],
                      )
                    else 
                      Column(
                        children: [
                          _buildBudgetSlider(),
                          const SizedBox(height: 24),
                          _buildDurationSlider(),
                        ],
                      ),
                    
                    const SizedBox(height: 24),
                    _buildWeatherFilter(),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 40)),

          
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: hPad),
            sliver: _results.isEmpty 
              ? const SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(60),
                      child: Text('No matching trips found. Try adjusting filters!', style: TextStyle(color: AppTheme.textMuted)),
                    ),
                  ),
                )
              : SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    mainAxisSpacing: 24,
                    crossAxisSpacing: 24,
                    childAspectRatio: 0.85,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = _results[index];
                      return DestinationCard(
                        name: item.name,
                        description: '${item.category} • ${item.duration}',
                        imageUrl: item.image,
                        buttonText: 'View Details',
                        onTap: () => context.push('/destination/$index'),
                      );
                    },
                    childCount: _results.length,
                  ),
                ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildBudgetSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Max Budget', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
            Text('₹${_maxBudget.toInt()}', style: const TextStyle(color: AppTheme.accentAmber, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: _maxBudget,
          min: 5000,
          max: 100000,
          divisions: 19,
          activeColor: AppTheme.accentPurple,
          inactiveColor: Colors.white10,
          onChanged: (val) {
            setState(() => _maxBudget = val);
            _performSearch();
          },
        ),
      ],
    );
  }

  Widget _buildDurationSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Max Duration', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
            Text('${_maxDuration.toInt()} Days', style: const TextStyle(color: AppTheme.accentLavender, fontWeight: FontWeight.bold)),
          ],
        ),
        Slider(
          value: _maxDuration,
          min: 1,
          max: 21,
          divisions: 20,
          activeColor: AppTheme.accentLavender,
          inactiveColor: Colors.white10,
          onChanged: (val) {
            setState(() => _maxDuration = val);
            _performSearch();
          },
        ),
      ],
    );
  }

  Widget _buildWeatherFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Preferred Weather', style: TextStyle(color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: _weatherOptions.map((w) => ChoiceChip(
            label: Text(w),
            selected: _selectedWeather == w,
            onSelected: (val) {
              if (val) {
                setState(() => _selectedWeather = w);
                _performSearch();
              }
            },
            selectedColor: AppTheme.accentPurple,
            backgroundColor: Colors.white.withValues(alpha: 0.05),
            labelStyle: TextStyle(color: _selectedWeather == w ? Colors.white : AppTheme.textMuted),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          )).toList(),
        ),
      ],
    );
  }
}
