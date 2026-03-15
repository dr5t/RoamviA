import 'dart:async';

enum SpotType { instagram, sunset, hiddenGem }

class PhotoSpot {
  final String id;
  final String name;
  final String location;
  final String imageUrl;
  final SpotType type;
  final String description;

  PhotoSpot({
    required this.id,
    required this.name,
    required this.location,
    required this.imageUrl,
    required this.type,
    required this.description,
  });
}

class LandmarkProfile {
  final String id;
  final String name;
  final String history;
  final List<String> facts;
  final String guideRecommendation;

  LandmarkProfile({
    required this.id,
    required this.name,
    required this.history,
    required this.facts,
    required this.guideRecommendation,
  });
}

class ExperienceService {
  static final ExperienceService _instance = ExperienceService._internal();
  factory ExperienceService() => _instance;
  ExperienceService._internal();

  final List<PhotoSpot> _mockSpots = [
    PhotoSpot(
      id: 's1',
      name: 'Marine Drive Sunset',
      location: 'Mumbai, India',
      imageUrl: 'https://images.unsplash.com/photo-1570160897042-bc483984d288?w=600',
      type: SpotType.sunset,
      description: 'The iconic Queens Necklace comes alive during golden hour.',
    ),
    PhotoSpot(
      id: 's2',
      name: 'Colaba Art District',
      location: 'Mumbai, India',
      imageUrl: 'https://images.unsplash.com/photo-1590766940554-634a7ed41450?w=600',
      type: SpotType.instagram,
      description: 'Vibrant murals and colonial architecture perfect for street photography.',
    ),
    PhotoSpot(
      id: 's3',
      name: 'Banganga Tank',
      location: 'Malabar Hill, Mumbai',
      imageUrl: 'https://images.unsplash.com/photo-1596403423781-a957a098869c?w=600',
      type: SpotType.hiddenGem,
      description: 'An ancient water tank surrounded by temples. A peaceful slice of history.',
    ),
  ];

  final Map<String, LandmarkProfile> _landmarkData = {
    'Gateway of India': LandmarkProfile(
      id: 'l1',
      name: 'Gateway of India',
      history: 'Built in 1924 to commemorate the visit of King George V and Queen Mary to Mumbai.',
      facts: [
        'Designed by George Wittet in Indo-Saracenic style.',
        'The last British troops left India through this arch.',
        'Constructed from yellow basalt and reinforced concrete.'
      ],
      guideRecommendation: 'Visit early morning to avoid crowds and get the best light for photos.',
    ),
    'Taj Mahal Palace': LandmarkProfile(
      id: 'l2',
      name: 'Taj Mahal Palace',
      history: 'Opened in 1903, this iconic luxury hotel was commissioned by Jamsetji Tata.',
      facts: [
        'India\'s first hotel to have electricity.',
        'Served as a military hospital during WWI.',
        'Distinctive red dome is a landmark for ships in Mumbai harbor.'
      ],
      guideRecommendation: 'Try the high tea at the Sea Lounge for a regal experience.',
    ),
  };

  Future<List<PhotoSpot>> getPhotoSpots(SpotType? filter) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (filter == null) return _mockSpots;
    return _mockSpots.where((s) => s.type == filter).toList();
  }

  Future<LandmarkProfile?> recognizeLandmark(String mockId) async {
    await Future.delayed(const Duration(seconds: 2)); 
    return _landmarkData[mockId];
  }
}
