import 'dart:async';

enum TripStatus { upcoming, current, past }

class TripSummary {
  final String id;
  final String destination;
  final String dates;
  final TripStatus status;
  final String image;
  final double progress; 

  TripSummary({
    required this.id,
    required this.destination,
    required this.dates,
    required this.status,
    required this.image,
    this.progress = 0.0,
  });
}

class TripManagementService {
  static final TripManagementService _instance = TripManagementService._internal();
  factory TripManagementService() => _instance;
  TripManagementService._internal();

  Future<List<TripSummary>> getTrips() async {
    
    await Future.delayed(const Duration(milliseconds: 500));
    
    return [
      TripSummary(
        id: 't1',
        destination: 'Paris, France',
        dates: 'Mar 15 - Mar 22, 2026',
        status: TripStatus.upcoming,
        image: 'https://images.unsplash.com/photo-1502602898657-3e91760cbb34?w=800&q=80',
      ),
      TripSummary(
        id: 't2',
        destination: 'Bali, Indonesia',
        dates: 'Jun 10 - Jun 20, 2026',
        status: TripStatus.upcoming,
        image: 'https://images.unsplash.com/photo-1537996194471-e657df975ab4?w=800&q=80',
      ),
      TripSummary(
        id: 't3',
        destination: 'Tokyo, Japan',
        dates: 'Mar 05 - Mar 12, 2026',
        status: TripStatus.current,
        image: 'https://images.unsplash.com/photo-1540959733332-e94e270b4d42?w=800&q=80',
        progress: 0.4,
      ),
      TripSummary(
        id: 't4',
        destination: 'Rome, Italy',
        dates: 'Nov 12 - Nov 18, 2025',
        status: TripStatus.past,
        image: 'https://images.unsplash.com/photo-1552832230-c0197dd311b5?w=800&q=80',
      ),
      TripSummary(
        id: 't5',
        destination: 'New York, USA',
        dates: 'Aug 20 - Aug 27, 2025',
        status: TripStatus.past,
        image: 'https://images.unsplash.com/photo-1496442226666-8d4d0e62e6e9?w=800&q=80',
      ),
    ];
  }
}
