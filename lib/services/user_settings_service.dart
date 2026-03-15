import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';


class UserSettingsService extends ChangeNotifier {
  static final UserSettingsService _instance = UserSettingsService._internal();
  factory UserSettingsService() => _instance;
  UserSettingsService._internal();

  static const String _currencyKey = 'roamvia_setting_currency';
  static const String _languageKey = 'roamvia_setting_language';
  static const String _notifyEmailKey = 'roamvia_notify_email';
  static const String _notifyPushKey = 'roamvia_notify_push';
  static const String _privacyPublicKey = 'roamvia_privacy_public';
  static const String _privacyLocationKey = 'roamvia_privacy_location';

  String _currency = 'USD';
  String _language = 'English';
  bool _notifyEmail = true;
  bool _notifyPush = true;
  bool _privacyPublic = true;
  bool _privacyLocation = true;

  String get currency => _currency;
  String get language => _language;
  bool get notifyEmail => _notifyEmail;
  bool get notifyPush => _notifyPush;
  bool get privacyPublic => _privacyPublic;
  bool get privacyLocation => _privacyLocation;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _currency = prefs.getString(_currencyKey) ?? 'USD';
    _language = prefs.getString(_languageKey) ?? 'English';
    _notifyEmail = prefs.getBool(_notifyEmailKey) ?? true;
    _notifyPush = prefs.getBool(_notifyPushKey) ?? true;
    _privacyPublic = prefs.getBool(_privacyPublicKey) ?? true;
    _privacyLocation = prefs.getBool(_privacyLocationKey) ?? true;
    notifyListeners();
  }

  Future<void> setCurrency(String value) async {
    _currency = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currencyKey, value);
    notifyListeners();
  }

  Future<void> setLanguage(String value) async {
    _language = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, value);
    notifyListeners();
  }

  Future<void> setNotifyEmail(bool value) async {
    _notifyEmail = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifyEmailKey, value);
    notifyListeners();
  }

  Future<void> setNotifyPush(bool value) async {
    _notifyPush = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notifyPushKey, value);
    notifyListeners();
  }

  Future<void> setPrivacyPublic(bool value) async {
    _privacyPublic = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_privacyPublicKey, value);
    notifyListeners();
  }

  Future<void> setPrivacyLocation(bool value) async {
    _privacyLocation = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_privacyLocationKey, value);
    notifyListeners();
  }
}
