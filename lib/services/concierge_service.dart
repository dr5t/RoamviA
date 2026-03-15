import 'dart:async';

enum ConciergeRequestStatus { pending, inProgress, confirmed, cancelled }

class VIPRequest {
  final String id;
  final String type; 
  final String details;
  final DateTime requestedAt;
  final ConciergeRequestStatus status;

  VIPRequest({
    required this.id,
    required this.type,
    required this.details,
    required this.requestedAt,
    this.status = ConciergeRequestStatus.pending,
  });
}

class ConciergeService {
  static final ConciergeService _instance = ConciergeService._internal();
  factory ConciergeService() => _instance;
  ConciergeService._internal();

  final List<VIPRequest> _requests = [];
  final _controller = StreamController<List<VIPRequest>>.broadcast();

  Stream<List<VIPRequest>> get requestsStream => _controller.stream;
  List<VIPRequest> get currentRequests => List.unmodifiable(_requests);

  Future<void> submitRequest(String type, String details) async {
    
    await Future.delayed(const Duration(seconds: 1));
    
    final newRequest = VIPRequest(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: type,
      details: details,
      requestedAt: DateTime.now(),
    );
    
    _requests.insert(0, newRequest);
    _controller.add(List.unmodifiable(_requests));
  }

  
  void loadInitialData() {
    if (_requests.isEmpty) {
      _requests.add(VIPRequest(
        id: '1',
        type: 'Airport Pickup',
        details: 'Rolls Royce Phantom at Heathrow T5',
        requestedAt: DateTime.now().subtract(const Duration(hours: 5)),
        status: ConciergeRequestStatus.confirmed,
      ));
      _controller.add(List.unmodifiable(_requests));
    }
  }
}
