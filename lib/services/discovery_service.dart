import '../config/site_content.dart';

class DiscoveryResult {
  final String name;
  final String category;
  final String image;
  final String budget;
  final int budgetValue;
  final String duration;
  final String weather;
  final List<String> highlights;
  final String? originalType; 

  DiscoveryResult({
    required this.name,
    required this.category,
    required this.image,
    required this.budget,
    required this.budgetValue,
    required this.duration,
    required this.weather,
    required this.highlights,
    this.originalType,
  });
}

class DiscoveryService {
  static final DiscoveryService _instance = DiscoveryService._internal();
  factory DiscoveryService() => _instance;
  DiscoveryService._internal();

  List<DiscoveryResult> getAllResults() {
    List<DiscoveryResult> results = [];

    
    for (final d in SiteContent.destinations) {
      results.add(DiscoveryResult(
        name: d['name']!,
        category: 'Destination',
        image: d['image']!,
        budget: '₹15,000 - ₹30,000',
        budgetValue: 20000,
        duration: '3-5 Days',
        weather: 'Sunny',
        highlights: ['Sightseeing', 'Culture', 'Local Food'],
        originalType: 'destination',
      ));
    }

    
    for (final e in SiteContent.experiences) {
      results.add(DiscoveryResult(
        name: e['title']!,
        category: 'Experience',
        image: e['image']!,
        budget: '₹5,000 - ₹15,000',
        budgetValue: 10000,
        duration: '1-2 Days',
        weather: 'Any',
        highlights: [e['description']!],
        originalType: 'experience',
      ));
    }

    
    for (final p in SiteContent.packages) {
      final priceNum = int.tryParse(p['price']!.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
      results.add(DiscoveryResult(
        name: p['title']!,
        category: 'Tour Package',
        image: p['image']!,
        budget: p['price']!,
        budgetValue: priceNum,
        duration: p['duration']!,
        weather: 'Seasonal',
        highlights: ['All Inclusive', 'Guide', 'Transport'],
        originalType: 'package',
      ));
    }

    return results;
  }

  List<DiscoveryResult> search({
    String? query,
    int? maxBudget,
    int? maxDuration,
    String? weather,
  }) {
    final all = getAllResults();
    return all.where((item) {
      bool matches = true;

      if (query != null && query.isNotEmpty) {
        final q = query.toLowerCase();
        matches = matches && (item.name.toLowerCase().contains(q) || item.category.toLowerCase().contains(q));
      }

      if (maxBudget != null && maxBudget > 0) {
        matches = matches && item.budgetValue <= maxBudget;
      }

      
      if (maxDuration != null && maxDuration > 0) {
        final durationMatch = RegExp(r'(\d+)').firstMatch(item.duration);
        if (durationMatch != null) {
          final days = int.parse(durationMatch.group(1)!);
          matches = matches && days <= maxDuration;
        }
      }

      if (weather != null && weather != 'All') {
        matches = matches && (item.weather == weather || item.weather == 'Any' || item.weather == 'Seasonal');
      }

      return matches;
    }).toList();
  }

  List<DiscoveryResult> getRecommendations() {
    return getAllResults().take(5).toList();
  }
}
