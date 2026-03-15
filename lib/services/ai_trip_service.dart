import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../config/api_keys.dart';

class AITripService {
  static Future<Map<String, dynamic>> generateTripPlan({
    required String source,
    required String destination,
    required double budget,
    required int days,
    required Set<String> interests,
  }) async {
    try {
      final model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: ApiKeys.geminiApiKey,
      );

      final prompt = '''
You are an expert travel planner API.
Create a real-time, logical, day-by-day travel itinerary for a tourist.
Source: $source
Destination: $destination
Budget: ₹${budget.toInt()}
Days: $days
Interests: ${interests.join(', ')}

Provide realistic cost estimates and logical routes (e.g., recommend flights if the distance is huge, else train/road).
Only return a valid JSON object matching the exact structure below, without Markdown block quotes or trailing text.

{
  "summary": "Short 1-sentence overview.",
  "transportRecommendation": "Flight from $source to $destination takes ~2h for ~₹5000 one-way. Train takes 24h for ~₹1500.",
  "totalEstimatedCost": "₹${budget.toInt() * 0.8}", 
  "itinerary": [
    {
      "day": 1,
      "places": [
        {
          "place": "Name of Place",
          "time": "09:00 AM",
          "type": "Beaches"
        }
      ]
    }
  ]
}
''';

      final response = await model.generateContent([Content.text(prompt)]);
      final text = response.text ?? '';
      final cleanText = text.replaceAll('```json', '').replaceAll('```', '').trim();
      
      return jsonDecode(cleanText) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Failed to generate trip plan: $e');
    }
  }
}
