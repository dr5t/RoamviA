import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';


class TravelDocument {
  final String id;
  final String type; 
  final String title;
  final Map<String, String> fields; 
  final DateTime addedAt;
  final String integrityHash; 

  TravelDocument({
    required this.id,
    required this.type,
    required this.title,
    required this.fields,
    required this.addedAt,
    required this.integrityHash,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'title': title,
    'fields': fields,
    'addedAt': addedAt.toIso8601String(),
    'integrityHash': integrityHash,
  };

  factory TravelDocument.fromJson(Map<String, dynamic> json) => TravelDocument(
    id: json['id'] ?? '',
    type: json['type'] ?? '',
    title: json['title'] ?? '',
    fields: Map<String, String>.from(json['fields'] ?? {}),
    addedAt: DateTime.tryParse(json['addedAt'] ?? '') ?? DateTime.now(),
    integrityHash: json['integrityHash'] ?? '',
  );

  
  bool get isExpired {
    final expiry = fields['expiry_date'];
    if (expiry == null || expiry.isEmpty) return false;
    try {
      return DateTime.parse(expiry).isBefore(DateTime.now());
    } catch (_) {
      return false;
    }
  }

  
  bool get isExpiringSoon {
    final expiry = fields['expiry_date'];
    if (expiry == null || expiry.isEmpty) return false;
    try {
      final expiryDate = DateTime.parse(expiry);
      final daysLeft = expiryDate.difference(DateTime.now()).inDays;
      return daysLeft > 0 && daysLeft <= 30;
    } catch (_) {
      return false;
    }
  }

  String get statusLabel {
    if (isExpired) return 'Expired';
    if (isExpiringSoon) return 'Expiring Soon';
    return 'Valid';
  }
}


class WalletService {
  static final WalletService _instance = WalletService._internal();
  factory WalletService() => _instance;
  WalletService._internal();

  static const String _storageKey = 'roamvia_travel_wallet';
  static const String _pinKey = 'roamvia_wallet_pin';

  List<TravelDocument> _documents = [];
  bool _loaded = false;
  bool _unlocked = false;

  bool get isUnlocked => _unlocked;
  List<TravelDocument> get documents => _loaded ? List.unmodifiable(_documents) : [];

  
  String generateHash(Map<String, String> fields) {
    final data = fields.entries.map((e) => '${e.key}:${e.value}').join('|');
    
    int hash = 0;
    for (int i = 0; i < data.length; i++) {
      hash = ((hash << 5) - hash + data.codeUnitAt(i)) & 0xFFFFFFFF;
    }
    final random = Random(hash);
    final hexChars = '0123456789abcdef';
    return List.generate(64, (_) => hexChars[random.nextInt(16)]).join();
  }

  
  Future<List<TravelDocument>> loadDocuments() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = prefs.getString(_storageKey);
      if (jsonStr != null) {
        final List<dynamic> decoded = jsonDecode(jsonStr);
        _documents = decoded.map((e) => TravelDocument.fromJson(e)).toList();
      } else {
        _documents = [];
      }
    } catch (e) {
      debugPrint('Wallet load error: $e');
      _documents = [];
    }
    _loaded = true;
    return _documents;
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = jsonEncode(_documents.map((d) => d.toJson()).toList());
    
    final encoded = base64Encode(utf8.encode(jsonStr));
    await prefs.setString(_storageKey, jsonStr);
  }

  
  Future<void> addDocument(TravelDocument doc) async {
    if (!_loaded) await loadDocuments();
    _documents.add(doc);
    await _save();
  }

  
  Future<void> updateDocument(String id, TravelDocument doc) async {
    if (!_loaded) await loadDocuments();
    final index = _documents.indexWhere((d) => d.id == id);
    if (index >= 0) {
      _documents[index] = doc;
      await _save();
    }
  }

  
  Future<void> deleteDocument(String id) async {
    if (!_loaded) await loadDocuments();
    _documents.removeWhere((d) => d.id == id);
    await _save();
  }

  
  List<TravelDocument> getByType(String type) =>
      _documents.where((d) => d.type == type).toList();

  
  Future<void> setPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pinKey, pin);
  }

  
  Future<bool> verifyPin(String pin) async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(_pinKey);
    if (stored == null) return true; 
    final valid = stored == pin;
    if (valid) _unlocked = true;
    return valid;
  }

  
  Future<bool> hasPinSet() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_pinKey);
  }

  void lock() => _unlocked = false;
  void unlock() => _unlocked = true;
}
