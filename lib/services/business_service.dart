import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum SubscriptionTier { free, elite }

class BusinessService extends ChangeNotifier {
  static final BusinessService _instance = BusinessService._internal();
  factory BusinessService() => _instance;
  BusinessService._internal();

  SubscriptionTier _tier = SubscriptionTier.free;
  SubscriptionTier get tier => _tier;
  bool get isElite => _tier == SubscriptionTier.elite;

  
  double _totalEarnings = 4410.0;
  double _pendingEarnings = 1050.0;
  int _clicks = 1542;
  int _conversions = 23;

  double get totalEarnings => _totalEarnings;
  double get pendingEarnings => _pendingEarnings;
  int get clicks => _clicks;
  int get conversions => _conversions;
  double get conversionRate => _clicks > 0 ? (_conversions / _clicks) * 100 : 0.0;

  final List<Map<String, dynamic>> _transactions = [
    {'partner': 'Taj Hotels', 'amount': 2400.0, 'date': '2026-03-05', 'status': 'Confirmed', 'type': 'Hotel Booking'},
    {'partner': 'Thrillophilia', 'amount': 1050.0, 'date': '2026-03-03', 'status': 'Pending', 'type': 'Tour Referral'},
    {'partner': 'Heritage Walk', 'amount': 600.0, 'date': '2026-02-28', 'status': 'Paid', 'type': 'Guide Booking'},
    {'partner': 'EatWith Locals', 'amount': 360.0, 'date': '2026-02-25', 'status': 'Paid', 'type': 'Dining Booking'},
  ];

  List<Map<String, dynamic>> get transactions => List.unmodifiable(_transactions);

  
  final List<Map<String, dynamic>> _insurancePlans = [
    {'name': 'Basic Cover', 'price': 499.0, 'desc': 'Accident & Medical only'},
    {'name': 'Elite Guard', 'price': 999.0, 'desc': 'Theft, Flight Delay & Medical'},
    {'name': 'Global Shield', 'price': 1499.0, 'desc': 'Everything + Adventure support'},
  ];

  List<Map<String, dynamic>> get insurancePlans => _insurancePlans;

  
  final List<Map<String, dynamic>> _sponsoredAds = [
    {'brand': 'HDFC ERGO', 'title': 'Travel Safely Everywhere', 'cta': 'Get Insured'},
    {'brand': 'American Express', 'title': 'Exclusive Lounge Access', 'cta': 'Apply Now'},
  ];

  List<Map<String, dynamic>> get sponsoredAds => _sponsoredAds;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final tierIndex = prefs.getInt('subscription_tier') ?? 0;
    _tier = SubscriptionTier.values[tierIndex];
    notifyListeners();
  }

  Future<void> upgradeToElite() async {
    
    await Future.delayed(const Duration(seconds: 2));
    _tier = SubscriptionTier.elite;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('subscription_tier', _tier.index);
    notifyListeners();
  }

  Future<void> cancelElite() async {
    _tier = SubscriptionTier.free;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('subscription_tier', _tier.index);
    notifyListeners();
  }

  String generateReferralLink(String partnerName, String category) {
    
    final slug = partnerName.toLowerCase().replaceAll(' ', '-');
    return 'https://roamvia.com/go/$category/$slug?ref=user_unique_id';
  }

  void addSimulatedSale(String partner, double amount) {
    _totalEarnings += amount;
    _conversions++;
    _transactions.insert(0, {
      'partner': partner,
      'amount': amount,
      'date': DateTime.now().toString().split(' ')[0],
      'status': 'Pending',
      'type': 'New Referral',
    });
    notifyListeners();
  }
}
