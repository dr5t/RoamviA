import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';



class AuthService extends ChangeNotifier {
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  static const String _userKey = 'roamvia_auth_user';
  static const String _2faKey = 'roamvia_2fa_enabled';
  
  Map<String, dynamic>? _currentUser;
  bool _isTfaEnabled = false;

  bool get isAuthenticated => _currentUser != null;
  Map<String, dynamic>? get currentUser => _currentUser;
  bool get isTfaEnabled => _isTfaEnabled;
  bool get isIdentityVerified => _currentUser?['verified'] == true;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    
    
    _isTfaEnabled = prefs.getBool(_2faKey) ?? false;
    
    
    final userStr = prefs.getString(_userKey);
    if (userStr != null) {
      _currentUser = jsonDecode(userStr);
    }
    notifyListeners();
  }

  Future<void> _saveUser(Map<String, dynamic>? user) async {
    final prefs = await SharedPreferences.getInstance();
    if (user == null) {
      await prefs.remove(_userKey);
    } else {
      await prefs.setString(_userKey, jsonEncode(user));
    }
    _currentUser = user;
    notifyListeners();
  }

  
  Future<bool> loginWithEmail(String email, String password) async {
    
    await Future.delayed(const Duration(seconds: 1));
    
    if (password.length < 6) return false;
    
    await _saveUser({
      'uid': 'user_${DateTime.now().millisecondsSinceEpoch}',
      'email': email,
      'fullName': email.split('@').first,
      'provider': 'email',
    });
    return true;
  }

  Future<bool> signupWithEmail(String email, String password, String phone) async {
    await Future.delayed(const Duration(seconds: 1));
    if (password.length < 6) return false;

    await _saveUser({
      'uid': 'user_${DateTime.now().millisecondsSinceEpoch}',
      'email': email,
      'fullName': email.split('@').first,
      'phone': phone,
      'provider': 'email',
    });
    return true;
  }

  
  Future<bool> sendOTP(String phone) async {
    await Future.delayed(const Duration(seconds: 1));
    
    return true;
  }

  Future<bool> verifyOTPAndLogin(String phone, String otp) async {
    await Future.delayed(const Duration(seconds: 1));
    
    if (otp == '123456') {
      await _saveUser({
        'uid': 'user_${DateTime.now().millisecondsSinceEpoch}',
        'phone': phone,
        'fullName': 'Mobile User',
        'provider': 'phone',
      });
      return true;
    }
    return false;
  }

  
  Future<bool> loginWithSocial(String provider) async {
    await Future.delayed(const Duration(seconds: 1));
    await _saveUser({
      'uid': 'social_${DateTime.now().millisecondsSinceEpoch}',
      'email': 'user@$provider.com',
      'fullName': '$provider User',
      'provider': provider,
    });
    return true;
  }

  
  Future<bool> resetPassword(String email) async {
    await Future.delayed(const Duration(seconds: 1));
    return true; 
  }

  
  Future<void> setTfaEnabled(bool isEnabled) async {
    _isTfaEnabled = isEnabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_2faKey, isEnabled);
    notifyListeners();
  }

  
  Future<void> updateProfile({String? fullName, String? phone}) async {
    if (_currentUser == null) return;
    
    final updatedUser = Map<String, dynamic>.from(_currentUser!);
    if (fullName != null) updatedUser['fullName'] = fullName;
    if (phone != null) updatedUser['phone'] = phone;
    
    await _saveUser(updatedUser);
  }

  
  Future<void> logout() async {
    await _saveUser(null);
  }
}
