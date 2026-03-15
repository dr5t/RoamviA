import 'package:flutter/foundation.dart';

class RoadmapService extends ChangeNotifier {
  static final RoadmapService _instance = RoadmapService._internal();
  factory RoadmapService() => _instance;
  RoadmapService._internal();

  
  bool _isIdentityVerified = false;
  bool get isIdentityVerified => _isIdentityVerified;

  String _blockchainHash = "0x742d35Cc6634C0532925a3b844Bc454e4438f44e";
  String get blockchainHash => _blockchainHash;

  Future<bool> verifyIdentity() async {
    
    await Future.delayed(const Duration(seconds: 2));
    _isIdentityVerified = true;
    _blockchainHash = "0x" + DateTime.now().millisecondsSinceEpoch.toRadixString(16).padLeft(40, '0').substring(0, 40);
    notifyListeners();
    return true;
  }

  
  final List<Map<String, dynamic>> vrDestinations = [
    {
      'id': 'vr1',
      'name': 'Bora Bora Overwater Bungalows',
      'image': 'https://images.unsplash.com/photo-1506929199175-609fa3fc9727?q=80&w=1000&auto=format&fit=crop',
      'description': 'Experience the crystal clear waters of French Polynesia in 360° virtual reality.',
      'spots': 5,
    },
    {
      'id': 'vr2',
      'name': 'Santorini Sunset View',
      'image': 'https://images.unsplash.com/photo-1433086177604-03a1c8cffa35?q=80&w=1000&auto=format&fit=crop',
      'description': 'Watch the sunset over the Oia caldera from a perspective few ever see.',
      'spots': 3,
    },
  ];

  
  Map<String, dynamic> suggestInsurance(String destination, double tripValue) {
    if (destination.contains('Swiss') || destination.contains('Alps')) {
      return {
        'plan': 'Extreme Sports & Medical+',
        'reason': 'AI detected high-altitude activity risks.',
        'premium': tripValue * 0.08,
      };
    } else if (destination.contains('Maldives') || destination.contains('Beach')) {
      return {
        'plan': 'Travel Protection Gold',
        'reason': 'AI suggests cancellation coverage due to monsoon season weather patterns.',
        'premium': tripValue * 0.05,
      };
    }
    return {
      'plan': 'Standard Essential',
      'reason': 'AI confirmed low risk profile for this itinerary.',
      'premium': tripValue * 0.03,
    };
  }
}
