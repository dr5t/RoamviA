import 'package:flutter/foundation.dart';

class AdminService extends ChangeNotifier {
  static final AdminService _instance = AdminService._internal();
  factory AdminService() => _instance;
  AdminService._internal();

  
  final List<Map<String, dynamic>> _users = [
    {'id': '1', 'name': 'Shaurya Tiwari', 'email': 'shaurya@example.com', 'role': 'Admin', 'status': 'Active', 'joined': '2026-01-10', 'totalBookings': 12},
    {'id': '2', 'name': 'Aditi Sharma', 'email': 'aditi@example.com', 'role': 'User', 'status': 'Active', 'joined': '2026-02-15', 'totalBookings': 5},
    {'id': '3', 'name': 'Rahul Verma', 'email': 'rahul@example.com', 'role': 'Guide', 'status': 'Verified', 'joined': '2026-02-20', 'totalBookings': 28},
    {'id': '4', 'name': 'Fake Traveler', 'email': 'bot@scam.com', 'role': 'User', 'status': 'Blocked', 'joined': '2026-03-01', 'totalBookings': 0},
  ];

  
  final List<Map<String, dynamic>> _bookings = [
    {'id': 'BK001', 'user': 'Aditi Sharma', 'item': 'Taj Mahal Sunrise Tour', 'amount': 2400.0, 'status': 'Confirmed', 'date': '2026-03-07', 'refunded': false},
    {'id': 'BK002', 'user': 'Shaurya Tiwari', 'item': 'Oberoi Amarvilas Stay', 'amount': 45000.0, 'status': 'Paid', 'date': '2026-03-06', 'refunded': false},
    {'id': 'BK003', 'user': 'Vikram Singh', 'item': 'Jaipur Fort Walk', 'amount': 1200.0, 'status': 'Refunded', 'date': '2026-03-05', 'refunded': true},
  ];

  List<Map<String, dynamic>> get users => List.unmodifiable(_users);
  List<Map<String, dynamic>> get bookings => List.unmodifiable(_bookings);

  
  double get totalRevenue => _bookings.where((b) => b['status'] == 'Paid' || b['status'] == 'Confirmed').fold(0.0, (sum, b) => sum + b['amount']);
  int get activeUsersCount => _users.where((u) => u['status'] == 'Active' || u['status'] == 'Verified').length;
  
  Map<String, int> get topDestinations => {
    'Agra': 142,
    'Jaipur': 98,
    'Manali': 76,
    'Goa': 65,
  };

  void toggleUserBlock(String userId) {
    final index = _users.indexWhere((u) => u['id'] == userId);
    if (index != -1) {
      final currentStatus = _users[index]['status'];
      _users[index]['status'] = currentStatus == 'Blocked' ? 'Active' : 'Blocked';
      notifyListeners();
    }
  }

  void verifyGuide(String userId) {
    final index = _users.indexWhere((u) => u['id'] == userId);
    if (index != -1 && _users[index]['role'] == 'Guide') {
      _users[index]['status'] = 'Verified';
      notifyListeners();
    }
  }

  void cancelBooking(String bookingId) {
    final index = _bookings.indexWhere((b) => b['id'] == bookingId);
    if (index != -1) {
      _bookings[index]['status'] = 'Refunded';
      _bookings[index]['refunded'] = true;
      notifyListeners();
    }
  }
}
