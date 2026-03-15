import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';


class UserPreferencesService {
  static final UserPreferencesService _instance = UserPreferencesService._internal();
  factory UserPreferencesService() => _instance;
  UserPreferencesService._internal();

  static const String _prefsKey = 'roamvia_user_preferences';
  static const String _tripsKey = 'roamvia_past_trips';
  static const String _searchKey = 'roamvia_recent_searches';

  Map<String, dynamic> _prefs = {};
  bool _loaded = false;

  
  static const List<String> allInterests = [
    'Beaches', 'Mountains', 'Nightlife', 'Culture', 'Adventure',
    'Food & Cuisine', 'Wildlife', 'History', 'Shopping', 'Wellness & Spa',
    'Photography', 'Art & Museums', 'Water Sports', 'Trekking', 'Road Trips',
    'Festivals', 'Religious', 'Eco Tourism', 'Luxury', 'Budget',
  ];

  Future<void> load() async {
    if (_loaded) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_prefsKey);
      if (jsonStr != null) {
        _prefs = jsonDecode(jsonStr);
      }
    } catch (e) {
      debugPrint('Prefs load error: $e');
    }
    _loaded = true;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(_prefs));
  }

  
  Set<String> get interests {
    final list = _prefs['interests'] as List<dynamic>?;
    return list?.cast<String>().toSet() ?? {'Beaches', 'Culture', 'Food & Cuisine'};
  }

  Future<void> setInterests(Set<String> interests) async {
    _prefs['interests'] = interests.toList();
    await _save();
  }

  
  double get minBudget => (_prefs['min_budget'] as num?)?.toDouble() ?? 5000;
  double get maxBudget => (_prefs['max_budget'] as num?)?.toDouble() ?? 50000;

  Future<void> setBudgetRange(double min, double max) async {
    _prefs['min_budget'] = min;
    _prefs['max_budget'] = max;
    await _save();
  }

  
  String get bio => _prefs['bio'] as String? ?? 'Exploring the world, one journey at a time.';

  Future<void> setBio(String newBio) async {
    _prefs['bio'] = newBio;
    await _save();
  }

  
  List<Map<String, dynamic>> get pastTrips {
    final list = _prefs['past_trips'] as List<dynamic>?;
    return list?.cast<Map<String, dynamic>>() ?? _defaultPastTrips;
  }

  Future<void> addPastTrip(Map<String, dynamic> trip) async {
    final trips = List<Map<String, dynamic>>.from(pastTrips);
    trips.insert(0, trip);
    if (trips.length > 20) trips.removeLast();
    _prefs['past_trips'] = trips;
    await _save();
  }

  
  List<String> get recentSearches {
    final list = _prefs['recent_searches'] as List<dynamic>?;
    return list?.cast<String>() ?? [];
  }

  Future<void> addSearch(String query) async {
    final searches = List<String>.from(recentSearches);
    searches.remove(query);
    searches.insert(0, query);
    if (searches.length > 15) searches.removeLast();
    _prefs['recent_searches'] = searches;
    await _save();
  }

  
  String get travelStyle => _prefs['travel_style'] as String? ?? 'Solo';

  Future<void> setTravelStyle(String style) async {
    _prefs['travel_style'] = style;
    await _save();
  }

  
  static const List<Map<String, dynamic>> _defaultPastTrips = [
    {
      'destination': 'Goa',
      'date': '2025-12',
      'rating': 4.5,
      'tags': ['Beaches', 'Nightlife', 'Food & Cuisine'],
    },
    {
      'destination': 'Manali',
      'date': '2025-08',
      'rating': 4.8,
      'tags': ['Mountains', 'Adventure', 'Trekking'],
    },
    {
      'destination': 'Jaipur',
      'date': '2025-03',
      'rating': 4.2,
      'tags': ['Culture', 'History', 'Shopping'],
    },
  ];
}
