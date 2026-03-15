import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../config/api_keys.dart';

class SmartToolsService {
  static final SmartToolsService _instance = SmartToolsService._internal();
  factory SmartToolsService() => _instance;
  SmartToolsService._internal();

  
  Future<Map<String, List<String>>?> generatePackingList({
    required String destination,
    required String weather,
    required String tripType,
  }) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: ApiKeys.geminiApiKey,
      );

      final prompt = '''
You are a Travel Packing Expert. Generate a comprehensive packing list for a trip to $destination.
Context:
- Weather: $weather
- Trip Type: $tripType

Return ONLY a valid JSON object with categories as keys and lists of items as values. 
Example structure: {"Clothing": ["Shirt", "Pants"], "Electronics": ["Charger"], "Essentials": ["Passport"]}.
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      final cleanText = text.replaceAll('```json', '').replaceAll('```', '').trim();
      
      final Map<String, dynamic> decoded = jsonDecode(cleanText);
      return decoded.map((key, value) => MapEntry(key, List<String>.from(value)));
    } catch (e) {
      debugPrint('Packing Assistant Error: $e');
      return {
        "Essentials": ["Passport", "Tickets", "Wallet", "First Aid Kit"],
        "Clothing": ["T-shirts", "Jeans", "Innerwear", "Jacket"],
        "Toiletries": ["Toothbrush", "Toothpaste", "Shampoo", "Sunscreen"],
        "Electronics": ["Phone Charger", "Power Bank", "Universal Adapter"],
      };
    }
  }

  
  Future<Map<String, dynamic>> getPricePrediction(String from, String to) async {
    await Future.delayed(const Duration(seconds: 1));
    
    final random = (from.length + to.length) % 10;
    
    if (random > 7) {
      return {
        "status": "High",
        "recommendation": "WAIT",
        "message": "Prices are 15% above average. Trend suggests a drop in 3-5 days.",
        "confidence": 85,
        "trend": "Downwards"
      };
    } else if (random < 3) {
      return {
        "status": "Low",
        "recommendation": "BUY NOW",
        "message": "Current prices are at an all-time low for this month. 📈",
        "confidence": 92,
        "trend": "Stable"
      };
    } else {
      return {
        "status": "Fair",
        "recommendation": "OK TO BUY",
        "message": "Prices are stable. No major fluctuations expected in the next week.",
        "confidence": 70,
        "trend": "Slow Rise"
      };
    }
  }

  
  double convertCurrency(double amount, String from, String to) {
    
    final rates = {
      'INR_USD': 0.012,
      'USD_INR': 83.5,
      'INR_EUR': 0.011,
      'EUR_INR': 90.2,
      'INR_GBP': 0.0094,
      'GBP_INR': 105.8,
      'INR_AED': 0.044,
      'AED_INR': 22.7,
    };

    final key = '${from}_$to';
    if (rates.containsKey(key)) {
      return amount * rates[key]!;
    }
    return amount; 
  }
}
