import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';
import '../config/api_keys.dart';
import 'user_preferences_service.dart';


class AIRecommendationService {
  static final AIRecommendationService _instance = AIRecommendationService._internal();
  factory AIRecommendationService() => _instance;
  AIRecommendationService._internal();

  final List<String> _moods = ['Relax', 'Adventure', 'Party', 'Luxury'];

  List<String> get moods => _moods;

  Future<List<Map<String, dynamic>>> detectMoodRecommendation(String mood) async {
    await Future.delayed(const Duration(seconds: 1));
    switch (mood) {
      case 'Relax':
        return [
          {'name': 'Udaipur, Rajasthan', 'reason': 'Serene boat rides and tranquil palaces.', 'match': '98%'},
          {'name': 'Varkala, Kerala', 'reason': 'Quiet beaches and meditation centers.', 'match': '92%'},
        ];
      case 'Adventure':
        return [
          {'name': 'Rishikesh, Uttarakhand', 'reason': 'World-class rafting and bungee jumping.', 'match': '99%'},
          {'name': 'Leh, Ladakh', 'reason': 'High-altitude treks and bike expeditions.', 'match': '95%'},
        ];
      case 'Party':
        return [
          {'name': 'Anjuna, Goa', 'reason': 'Vibrant nightlife and beach clubs.', 'match': '97%'},
          {'name': 'Bangalore, Karnataka', 'reason': 'The pub capital of India.', 'match': '88%'},
        ];
      case 'Luxury':
        return [
          {'name': 'Jaipur, Rajasthan', 'reason': 'Royal heritage stays and gourmet dining.', 'match': '96%'},
          {'name': 'Gulmarg, J&K', 'reason': 'World-class ski resorts and private villas.', 'match': '91%'},
        ];
      default:
        return [];
    }
  }

  Future<List<Map<String, dynamic>>> predictTrendingDestinations() async {
    await Future.delayed(const Duration(seconds: 1));
    return [
      {'name': 'Spiti Valley', 'increase': '+320%', 'topic': 'Remote Exploration', 'desc': 'Rising interest in off-beat Himalayan trails.'},
      {'name': 'Puducherry', 'increase': '+150%', 'topic': 'Cultural Slow Living', 'desc': 'Vibrant heritage and French architecture appeal.'},
      {'name': 'Gokarna', 'increase': '+120%', 'topic': 'Alternative Beach Life', 'desc': 'Growing as a quieter alternative to Goa.'},
    ];
  }

  
  Future<List<Map<String, dynamic>>> getRecommendations([String? userId]) async {
    try {
      final prefs = UserPreferencesService();
      await prefs.load();

      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: ApiKeys.geminiApiKey,
      );

      final prompt = '''
You are a travel recommendation API for Indian travelers.

User Profile:
- Interests: ${prefs.interests.join(', ')}
- Budget Range: ₹${prefs.minBudget.toInt()} - ₹${prefs.maxBudget.toInt()}
- Travel Style: ${prefs.travelStyle}
- Past Trips: ${prefs.pastTrips.map((t) => t['destination']).join(', ')}
- Recent Searches: ${prefs.recentSearches.take(5).join(', ')}

Generate 6 personalized destination recommendations. Return ONLY valid JSON array:
[
  {
    "destination": "City Name",
    "country": "Country",
    "image": "https://images.unsplash.com/photo-XXXXX?w=400",
    "match_percent": 95,
    "estimated_budget": "₹15,000",
    "reason": "Based on your love for beaches and nightlife",
    "category": "For You",
    "highlights": ["Beach Parties", "Water Sports", "Seafood"],
    "best_season": "Oct - Mar"
  }
]

Use categories: "For You", "Based on Past Trips", "Budget Picks", "Trending", "Seasonal", "Hidden Gems".
Use real Unsplash image URLs for travel destinations.
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      final cleanText = text.replaceAll('```json', '').replaceAll('```', '').trim();
      final decoded = jsonDecode(cleanText) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('AI Recommendation error: $e');
      return _fallbackRecommendations;
    }
  }

  
  Future<List<Map<String, dynamic>>> getFeedSuggestions() async {
    try {
      final prefs = UserPreferencesService();
      await prefs.load();

      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: ApiKeys.geminiApiKey,
      );

      final prompt = '''
You are a travel social feed curation AI.

User interests: ${prefs.interests.join(', ')}
Past trips: ${prefs.pastTrips.map((t) => t['destination']).join(', ')}

Generate 4 suggested travel posts for the user's social feed. Return ONLY valid JSON array:
[
  {
    "user": "Traveler Name",
    "avatar": "🌊",
    "location": "Bali, Indonesia",
    "caption": "Sunset vibes at Uluwatu Temple 🌅",
    "image": "https://images.unsplash.com/photo-XXXXX?w=600",
    "likes": "2.4k",
    "comments": "89",
    "reason": "Based on your interest in Beaches"
  }
]

Use real Unsplash travel image URLs.
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      final cleanText = text.replaceAll('```json', '').replaceAll('```', '').trim();
      final decoded = jsonDecode(cleanText) as List<dynamic>;
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('AI Feed error: $e');
      return [];
    }
  }

  /// Chat with AI travel assistant.
  Future<String> chat(String message, List<Map<String, String>> history) async {
    try {
      final prefs = UserPreferencesService();
      await prefs.load();

      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: ApiKeys.geminiApiKey,
      );

      final systemContext = '''
You are RoamviA's AI Travel Assistant — friendly, knowledgeable, and helpful.

User Profile:
- Interests: ${prefs.interests.join(', ')}
- Budget: ₹${prefs.minBudget.toInt()} - ₹${prefs.maxBudget.toInt()}
- Past Trips: ${prefs.pastTrips.map((t) => '${t['destination']} (${t['rating']}★)').join(', ')}
- Travel Style: ${prefs.travelStyle}

Guidelines:
- Give personalized recommendations based on the user's profile
- Include budget estimates in INR
- Suggest specific places, activities, and restaurants
- Be concise but informative (2-3 paragraphs max)
- Use emojis sparingly for a friendly tone
''';

      final chatHistory = history.map((m) {
        if (m['role'] == 'user') return Content.text(m['text']!);
        return Content.model([TextPart(m['text']!)]);
      }).toList();

      final chat = model.startChat(history: chatHistory);
      final fullMessage = history.isEmpty
          ? '$systemContext\n\nUser: $message'
          : message;

      final response = await chat.sendMessage(Content.text(fullMessage));
      return response.text ?? 'I\'m having trouble responding right now. Please try again!';
    } catch (e) {
      debugPrint('AI Chat error: $e');
      return 'Sorry, I\'m unable to connect right now. Please check your internet connection and try again. 🌐';
    }
  }

  
  Future<Map<String, dynamic>?> generateTripItinerary(String destination, int days, String budget, String style) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: ApiKeys.geminiApiKey,
      );

      final prompt = '''
You are an expert AI Trip Planner. Generate a detailed, realistic travel itinerary.

Parameters:
- Destination: $destination
- Duration: $days days
- Budget constraint: $budget
- Travel Style: $style

Return ONLY a valid, minified JSON object matching this exact structure:
{
  "summary": "A short engaging summary of what this trip entails.",
  "days": [
    {
      "dayNumber": 1,
      "theme": "Arrival & City Highlights",
      "activities": [
        {
          "time": "09:00 AM",
          "name": "Visit Example Tower",
          "description": "Start the day with panoramic views.",
          "location": "City Center"
        }
      ],
      "restaurants": [
        {
          "meal": "Lunch",
          "name": "Cafe Example",
          "budget": "\$\$",
          "cuisine": "Local"
        }
      ]
    }
  ],
  "estimatedCost": "Approx \$XXXX"
}

Provide unique, realistic recommendations for the given destination.
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      
      
      final cleanText = text.replaceAll('```json', '').replaceAll('```', '').trim();
      
      return jsonDecode(cleanText) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('AI Itinerary Generation error: $e');
      return null;
    }
  }

  
  Future<Map<String, dynamic>?> optimizeItinerary(Map<String, dynamic> currentItinerary) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: ApiKeys.geminiApiKey,
      );

      final prompt = '''
You are an AI Travel Optimizer. Your task is to adjust an existing itinerary to be more efficient.
Adjust for:
- Travel Distance (Group nearby places together)
- Weather (Moving outdoor activities to better weather slots)
- Crowd Levels (Suggest visiting popular spots during off-peak times)

Current Itinerary: ${jsonEncode(currentItinerary)}

Simulate realistic weather (e.g., occasional rain) and crowd data for the destination. 
Return ONLY valid, minified JSON object with the same structure as input, but with "optimized": true and an "optimizer_notes" field explaining the changes.
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      final cleanText = text.replaceAll('```json', '').replaceAll('```', '').trim();
      
      return jsonDecode(cleanText) as Map<String, dynamic>;
    } catch (e) {
      debugPrint('AI Optimization error: $e');
      return null;
    }
  }

  
  static const List<Map<String, dynamic>> _fallbackRecommendations = [
    {
      'destination': 'Bali',
      'country': 'Indonesia',
      'image': 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=400',
      'match_percent': 95,
      'estimated_budget': '₹35,000',
      'reason': 'Perfect for beach lovers and nightlife enthusiasts',
      'category': 'For You',
      'highlights': ['Beach Clubs', 'Temple Tours', 'Rice Terraces'],
      'best_season': 'Apr - Oct',
    },
    {
      'destination': 'Udaipur',
      'country': 'India',
      'image': 'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?w=400',
      'match_percent': 90,
      'estimated_budget': '₹12,000',
      'reason': 'Since you loved Jaipur, try the City of Lakes',
      'category': 'Based on Past Trips',
      'highlights': ['Lake Pichola', 'City Palace', 'Boat Rides'],
      'best_season': 'Oct - Mar',
    },
    {
      'destination': 'Rishikesh',
      'country': 'India',
      'image': 'https://images.unsplash.com/photo-1583309219338-a582f1f9ca6b?w=400',
      'match_percent': 87,
      'estimated_budget': '₹8,000',
      'reason': 'Adventure + serenity within your budget',
      'category': 'Budget Picks',
      'highlights': ['River Rafting', 'Bungee Jumping', 'Yoga'],
      'best_season': 'Sep - Nov',
    },
    {
      'destination': 'Vietnam',
      'country': 'Vietnam',
      'image': 'https://images.unsplash.com/photo-1528127269322-539801943592?w=400',
      'match_percent': 85,
      'estimated_budget': '₹25,000',
      'reason': 'Trending destination for food & culture lovers',
      'category': 'Trending',
      'highlights': ['Ha Long Bay', 'Street Food', 'Temples'],
      'best_season': 'Feb - Apr',
    },
    {
      'destination': 'Kerala',
      'country': 'India',
      'image': 'https://images.unsplash.com/photo-1602216056096-3b40cc0c9944?w=400',
      'match_percent': 82,
      'estimated_budget': '₹15,000',
      'reason': 'Perfect monsoon getaway with houseboats',
      'category': 'Seasonal',
      'highlights': ['Backwaters', 'Ayurveda', 'Spice Gardens'],
      'best_season': 'Jun - Sep',
    },
    {
      'destination': 'Hampi',
      'country': 'India',
      'image': 'https://images.unsplash.com/photo-1590050751560-51c06tried?w=400',
      'match_percent': 80,
      'estimated_budget': '₹6,000',
      'reason': 'Ancient ruins & bouldering paradise',
      'category': 'Hidden Gems',
      'highlights': ['Ancient Temples', 'Bouldering', 'Sunsets'],
      'best_season': 'Oct - Feb',
    },
  ];
}
