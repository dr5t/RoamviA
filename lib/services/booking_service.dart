import 'package:flutter/foundation.dart';

class BookingService {
  
  static Future<List<Map<String, dynamic>>> searchFlights({
    required String source,
    required String destination,
    required DateTime date,
    bool isMultiCity = false,
    List<String>? preferredAirlines,
    double? maxPrice,
  }) async {
    
    await Future.delayed(const Duration(seconds: 1));

    final results = [
      {
        'id': 'f1',
        'airline': 'IndiGo',
        'flightNumber': '6E-123',
        'departureTime': '06:00 AM',
        'arrivalTime': '08:30 AM',
        'duration': '2h 30m',
        'stops': 0,
        'price': 4500.0,
        'rating': 4.2,
      },
      {
        'id': 'f2',
        'airline': 'Vistara',
        'flightNumber': 'UK-456',
        'departureTime': '09:15 AM',
        'arrivalTime': '12:00 PM',
        'duration': '2h 45m',
        'stops': 0,
        'price': 6200.0,
        'rating': 4.7,
      },
      {
        'id': 'f3',
        'airline': 'Air India',
        'flightNumber': 'AI-789',
        'departureTime': '02:00 PM',
        'arrivalTime': '06:30 PM',
        'duration': '4h 30m',
        'stops': 1,
        'price': 4100.0,
        'rating': 3.9,
      },
      {
        'id': 'f4',
        'airline': 'Emirates',
        'flightNumber': 'EK-101',
        'departureTime': '11:00 PM',
        'arrivalTime': '08:00 AM',
        'duration': '9h 00m',
        'stops': 1,
        'price': 25000.0,
        'rating': 4.9,
      },
    ];

    return results.where((f) {
      if (preferredAirlines != null && preferredAirlines.isNotEmpty) {
        if (!preferredAirlines.contains(f['airline'])) return false;
      }
      if (maxPrice != null && (f['price'] as double) > maxPrice) return false;
      return true;
    }).toList();
  }

  
  static Future<List<Map<String, dynamic>>> searchHotels({
    required String location,
    required DateTime checkIn,
    required DateTime checkOut,
    double? maxPrice,
    int? minStars,
    List<String>? requiredAmenities,
    double? maxDistanceKm,
    double? minGuestRating,
  }) async {
    await Future.delayed(const Duration(seconds: 1));

    final results = [
      {
        'id': 'h1',
        'name': 'The Grand Plaza',
        'stars': 5,
        'pricePerNight': 12000.0,
        'distanceKm': 1.2,
        'guestRating': 4.8,
        'reviews': 1240,
        'amenities': ['WiFi', 'Pool', 'Spa', 'Gym', 'Restaurant'],
        'image': 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=800&q=80',
      },
      {
        'id': 'h2',
        'name': 'City Central Inn',
        'stars': 3,
        'pricePerNight': 3500.0,
        'distanceKm': 0.5,
        'guestRating': 4.1,
        'reviews': 850,
        'amenities': ['WiFi', 'Restaurant'],
        'image': 'https://images.unsplash.com/photo-1551882547-ff40c0d129df?w=800&q=80',
      },
      {
        'id': 'h3',
        'name': 'Seaside Resort',
        'stars': 4,
        'pricePerNight': 8500.0,
        'distanceKm': 5.0,
        'guestRating': 4.5,
        'reviews': 2100,
        'amenities': ['WiFi', 'Pool', 'Beachfront', 'Bar'],
        'image': 'https://images.unsplash.com/photo-1499793983690-e29da59ef1c2?w=800&q=80',
      },
      {
        'id': 'h4',
        'name': 'Cozy Boutique Hotel',
        'stars': 4,
        'pricePerNight': 6000.0,
        'distanceKm': 2.5,
        'guestRating': 4.9,
        'reviews': 420,
        'amenities': ['WiFi', 'Breakfast Included', 'Spa'],
        'image': 'https://images.unsplash.com/photo-1520250497591-112f2f40a3f4?w=800&q=80',
      },
    ];

    return results.where((h) {
      if (maxPrice != null && (h['pricePerNight'] as double) > maxPrice) return false;
      if (minStars != null && (h['stars'] as int) < minStars) return false;
      if (maxDistanceKm != null && (h['distanceKm'] as double) > maxDistanceKm) return false;
      if (minGuestRating != null && (h['guestRating'] as double) < minGuestRating) return false;
      
      if (requiredAmenities != null && requiredAmenities.isNotEmpty) {
        final hotelAmenities = h['amenities'] as List<String>;
        for (final req in requiredAmenities) {
          if (!hotelAmenities.contains(req)) return false;
        }
      }
      return true;
    }).toList();
  }

  
  static Future<List<Map<String, dynamic>>> searchActivities({
    required String location,
    String? category, 
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));

    final results = [
      {
        'id': 'a1',
        'title': 'Historic City Walking Tour',
        'category': 'City Tours',
        'duration': '3 hours',
        'price': 1500.0,
        'rating': 4.6,
        'reviews': 320,
        'image': 'https://images.unsplash.com/photo-1495344517868-8ebaf0a2044e?w=800&q=80',
      },
      {
        'id': 'a2',
        'title': 'White Water Rafting',
        'category': 'Adventure',
        'duration': 'Half Day',
        'price': 4500.0,
        'rating': 4.9,
        'reviews': 150,
        'image': 'https://images.unsplash.com/photo-1544498522-68c37efb3195?w=800&q=80',
      },
      {
        'id': 'a3',
        'title': 'National Arts Museum Entry',
        'category': 'Museums',
        'duration': 'Flexible',
        'price': 500.0,
        'rating': 4.4,
        'reviews': 890,
        'image': 'https://images.unsplash.com/photo-1518998053901-5348d3961a04?w=800&q=80',
      },
      {
        'id': 'a4',
        'title': 'Traditional Cooking Class',
        'category': 'Local Experiences',
        'duration': '4 hours',
        'price': 2500.0,
        'rating': 4.8,
        'reviews': 210,
        'image': 'https://images.unsplash.com/photo-1556910103-1c02745aae4d?w=800&q=80',
      },
      {
        'id': 'a5',
        'title': 'Sunset Cruise with Dinner',
        'category': 'City Tours',
        'duration': '3 hours',
        'price': 3500.0,
        'rating': 4.7,
        'reviews': 450,
        'image': 'https://images.unsplash.com/photo-1512805151322-921eb798dc65?w=800&q=80',
      },
    ];

    if (category == null || category == 'All') {
      return results;
    }
    
    return results.where((a) => a['category'] == category).toList();
  }

  
  static Future<List<Map<String, dynamic>>> searchLuxuryStays() async {
    await Future.delayed(const Duration(seconds: 1));
    return [
      {
        'id': 'ls1',
        'name': 'Amanpuri Villa',
        'category': 'Villas',
        'location': 'Phuket, Thailand',
        'price': '₹2,50,000',
        'rating': 4.9,
        'image': 'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?w=800&q=80',
        'amenities': ['Private Chef', 'Infinity Pool', 'Private Beach Access'],
      },
      {
        'id': 'ls2',
        'name': 'Château de Bagni',
        'category': 'Castles',
        'location': 'Tuscany, Italy',
        'price': '₹4,80,000',
        'rating': 5.0,
        'image': 'https://images.unsplash.com/photo-1505912469419-8d6b9eb43171?w=800&q=80',
        'amenities': ['Wine Cellar', 'Maid Service', 'Historical Tours'],
      },
      {
        'id': 'ls3',
        'name': 'Aman Tokyo',
        'category': 'Boutique Hotels',
        'location': 'Tokyo, Japan',
        'price': '₹1,20,000',
        'rating': 4.8,
        'image': 'https://images.unsplash.com/photo-1571896349842-33c89424de2d?w=800&q=80',
        'amenities': ['Floor-to-ceiling Views', 'Spa', 'Michelin Dining'],
      },
      {
        'id': 'ls4',
        'name': 'Four Seasons Resort',
        'category': 'Resorts',
        'location': 'Bora Bora',
        'price': '₹3,50,000',
        'rating': 4.9,
        'image': 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80',
        'amenities': ['Overwater Bungalow', 'Private Butler', 'Lagoon Tours'],
      },
    ];
  }

  
  static Future<List<Map<String, dynamic>>> searchPremiumExperiences() async {
    await Future.delayed(const Duration(milliseconds: 800));
    return [
      {
        'id': 'pe1',
        'title': 'Grand Canyon Helicopter Tour',
        'category': 'Helicoptor Tours',
        'price': '₹45,000',
        'duration': '2 Hours',
        'image': 'https://images.unsplash.com/photo-1534015093116-291771141703?w=800&q=80',
      },
      {
        'id': 'pe2',
        'title': 'Private Mediterranean Yacht',
        'category': 'Yacht Rentals',
        'price': '₹8,50,000',
        'duration': 'Full Day',
        'image': 'https://images.unsplash.com/photo-1567899378494-47b22a2bb9ba?w=800&q=80',
      },
      {
        'id': 'pe3',
        'title': 'Vatican Private Viewing',
        'category': 'Private Guides',
        'price': '₹65,000',
        'duration': '4 Hours',
        'image': 'https://images.unsplash.com/photo-1525874684015-58379d421a52?w=800&q=80',
      },
      {
        'id': 'pe4',
        'title': 'Luxury Wine Tasting',
        'category': 'Wine Tasting',
        'price': '₹25,000',
        'duration': '3 Hours',
        'image': 'https://images.unsplash.com/photo-1510812431401-41d2bd2722f3?w=800&q=80',
      },
    ];
  }
}
