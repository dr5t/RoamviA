import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';


class EmergencyContact {
  final String name;
  final String phone;

  EmergencyContact({required this.name, required this.phone});

  Map<String, dynamic> toJson() => {'name': name, 'phone': phone};

  factory EmergencyContact.fromJson(Map<String, dynamic> json) =>
      EmergencyContact(name: json['name'] ?? '', phone: json['phone'] ?? '');
}


class EmergencyContactService {
  static final EmergencyContactService _instance =
      EmergencyContactService._internal();
  factory EmergencyContactService() => _instance;
  EmergencyContactService._internal();

  static const String _storageKey = 'roamvia_emergency_contacts';
  static const int maxContacts = 3;

  List<EmergencyContact> _cachedContacts = [];
  bool _loaded = false;

  
  Future<List<EmergencyContact>> loadContacts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_storageKey);
      if (jsonStr != null) {
        final List<dynamic> decoded = jsonDecode(jsonStr);
        _cachedContacts =
            decoded.map((e) => EmergencyContact.fromJson(e)).toList();
      } else {
        _cachedContacts = [];
      }
    } catch (_) {
      _cachedContacts = [];
    }
    _loaded = true;
    return _cachedContacts;
  }

  
  List<EmergencyContact> get contacts {
    if (!_loaded) return [];
    return List.unmodifiable(_cachedContacts);
  }

  
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr =
        jsonEncode(_cachedContacts.map((c) => c.toJson()).toList());
    await prefs.setString(_storageKey, jsonStr);
  }

  
  Future<bool> addContact(EmergencyContact contact) async {
    if (!_loaded) await loadContacts();
    if (_cachedContacts.length >= maxContacts) return false;
    _cachedContacts.add(contact);
    await _save();
    return true;
  }

  
  Future<void> updateContact(int index, EmergencyContact contact) async {
    if (!_loaded) await loadContacts();
    if (index >= 0 && index < _cachedContacts.length) {
      _cachedContacts[index] = contact;
      await _save();
    }
  }

  
  Future<void> removeContact(int index) async {
    if (!_loaded) await loadContacts();
    if (index >= 0 && index < _cachedContacts.length) {
      _cachedContacts.removeAt(index);
      await _save();
    }
  }
}
