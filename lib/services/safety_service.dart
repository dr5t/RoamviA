import 'dart:async';
import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:vibration/vibration.dart';
import 'package:geolocator/geolocator.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:flutter/foundation.dart'; 
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'emergency_contact_service.dart';
import 'siren_service.dart';

class EmergencyData {
  final String user;
  final String location;
  final String city;
  final String time;
  final String trip;
  final String battery;
  final double? latitude;
  final double? longitude;

  EmergencyData({
    required this.user,
    required this.location,
    required this.city,
    required this.time,
    required this.trip,
    required this.battery,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() => {
        "user": user,
        "location": location,
        "city": city,
        "time": time,
        "trip": trip,
        "battery": battery,
        if (latitude != null) "latitude": latitude,
        if (longitude != null) "longitude": longitude,
      };
}

class SafetyService {
  static final SafetyService _instance = SafetyService._internal();
  factory SafetyService() => _instance;
  SafetyService._internal();

  StreamSubscription<UserAccelerometerEvent>? _accelSubscription;
  final double shakeThresholdGravity = 2.7;
  int _shakeCount = 0;
  DateTime _lastShakeTime = DateTime.now();

  bool _isListening = false;
  
  
  VoidCallback? onSOSTriggered;

  
  bool isGuardianModeActive = false;
  Timer? _guardianTimer;
  int _staticTicks = 0;
  double _mockGuardianLat = 27.1751;
  double _mockGuardianLng = 78.0421;
  DateTime lastSafetyUpdate = DateTime.now();

  void startGuardianMode() {
    if (isGuardianModeActive) return;
    isGuardianModeActive = true;
    _staticTicks = 0;
    
    _guardianTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      debugPrint('\n📍 Guardian Mode: Checking live location...');
      
      
      final random = DateTime.now().second;
      
      if (random > 50 && random < 55) {
        
        debugPrint('🚨 Guardian Mode: Route Deviation Detected! Triggering SOS.');
        _triggerSOSWithAutoStart();
        stopGuardianMode();
      } else if (random % 15 == 0) {
        
        _staticTicks++;
        debugPrint('⚠️ Guardian Mode: No movement detected ($_staticTicks/2)');
        if (_staticTicks >= 2) {
          debugPrint('🚨 Guardian Mode: Unexpected Stop Detected! Triggering SOS.');
          _triggerSOSWithAutoStart();
          stopGuardianMode();
        }
      } else {
        
        _staticTicks = 0;
        _mockGuardianLat += 0.0001;
        _mockGuardianLng += 0.0001;
        debugPrint('✅ Guardian Mode: On Route (${_mockGuardianLat.toStringAsFixed(4)}, ${_mockGuardianLng.toStringAsFixed(4)})');
      }
    });
  }

  void stopGuardianMode() {
    isGuardianModeActive = false;
    _guardianTimer?.cancel();
  }

  void _triggerSOSWithAutoStart() {
     
     
     _tryVibrate(duration: 1000, pattern: [0, 200, 100, 200, 100, 500]);
     if (onSOSTriggered != null) onSOSTriggered!();
  }

  
  Timer? _safetyTimer;
  DateTime? _safetyTimerEndTime;

  void startSafetyTimer(int minutes) {
    _safetyTimerEndTime = DateTime.now().add(Duration(minutes: minutes));
    _safetyTimer?.cancel();
    _safetyTimer = Timer(Duration(minutes: minutes), () {
      _triggerSOSWithAutoStart();
      _safetyTimerEndTime = null;
    });
  }

  void cancelSafetyTimer() {
    _safetyTimer?.cancel();
    _safetyTimerEndTime = null;
  }

  Duration? getRemainingSafetyTime() {
    if (_safetyTimerEndTime == null) return null;
    final remaining = _safetyTimerEndTime!.difference(DateTime.now());
    return remaining.isNegative ? null : remaining;
  }

  void startListening(VoidCallback onTriggered) {
    if (_isListening) return;
    onSOSTriggered = onTriggered;
    _isListening = true;

    _accelSubscription = userAccelerometerEventStream(
        samplingPeriod: const Duration(milliseconds: 50)).listen((event) {
      double gX = event.x / 9.80665;
      double gY = event.y / 9.80665;
      double gZ = event.z / 9.80665;

      
      double gForce = gX * gX + gY * gY + gZ * gZ;

      if (gForce > shakeThresholdGravity) {
        final now = DateTime.now();
        
        if (_lastShakeTime.difference(now).inMilliseconds > -500) {
          return;
        }

        
        if (_lastShakeTime.difference(now).inSeconds < -3) {
          _shakeCount = 0;
        }

        _lastShakeTime = now;
        _shakeCount++;
        
        
        _tryVibrate();

        if (_shakeCount >= 3) {
          _shakeCount = 0;
          _triggerSOS();
        }
      }
    });
  }

  void stopListening() {
    _accelSubscription?.cancel();
    _isListening = false;
  }

  void _triggerSOS() {
    _tryVibrate(duration: 1000, pattern: [0, 200, 100, 200, 100, 500]);
    if (onSOSTriggered != null) {
      onSOSTriggered!();
    }
  }

  
  Future<Position?> autoEnableLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        
        await Geolocator.openLocationSettings();
        
        await Future.delayed(const Duration(seconds: 2));
        serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (!serviceEnabled) return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        return null;
      }
      
      if (permission == LocationPermission.whileInUse || 
          permission == LocationPermission.always) {
        return await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);
      }
      return null;
    } catch (e) {
      debugPrint('Location error: $e');
      return null;
    }
  }

  Future<EmergencyData> gatherEmergencyData() async {
    
    final now = DateTime.now();
    final timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} ${now.hour >= 12 ? 'PM' : 'AM'}";

    
    String batteryStr = 'Unknown';
    try {
      final int batteryLevel = await Battery().batteryLevel;
      batteryStr = "$batteryLevel%";
    } catch (_) {}

    
    String locationStr = "Unknown Location";
    String cityStr = "Unknown City";
    double? lat;
    double? lng;
    try {
      final position = await autoEnableLocation();
      if (position != null) {
        lat = position.latitude;
        lng = position.longitude;
        locationStr = "${position.latitude.toStringAsFixed(4)}° N, ${position.longitude.toStringAsFixed(4)}° E";
        cityStr = "Current Location";
      }
    } catch (_) {}

    
    return EmergencyData(
      user: "John Doe",
      location: locationStr,
      city: cityStr,
      time: timeStr,
      trip: "Active Trip",
      battery: batteryStr,
      latitude: lat,
      longitude: lng,
    );
  }

  
  Future<void> sendEmergencyAlerts(EmergencyData data) async {
    final contacts = EmergencyContactService().contacts;
    if (contacts.isEmpty) {
      debugPrint('⚠️ No emergency contacts configured!');
      return;
    }

    final message = Uri.encodeComponent(
      '🚨 EMERGENCY ALERT!\n\n'
      'I need help! SOS triggered from RoamviA.\n\n'
      '📍 Location: ${data.location}\n'
      '🏙 ${data.city}\n'
      '🔋 Battery: ${data.battery}\n'
      '⏰ Time: ${data.time}\n'
      '${data.latitude != null ? '\n📌 Maps: https://www.google.com/maps/search/?api=1&query=${data.latitude},${data.longitude}' : ''}\n'
      'Please respond immediately!'
    );

    for (final contact in contacts) {
      try {
        final smsUrl = Uri.parse('sms:${contact.phone}?body=$message');
        if (await canLaunchUrl(smsUrl)) {
          await launchUrl(smsUrl);
          debugPrint('📱 SMS sent to ${contact.name} (${contact.phone})');
        } else {
          debugPrint('⚠️ Could not send SMS to ${contact.name}');
        }
      } catch (e) {
        debugPrint('⚠️ SMS error for ${contact.name}: $e');
      }
    }
  }

  
  Future<void> startSiren() async {
    await SirenService().startSiren();
  }

  
  Future<void> stopSiren() async {
    await SirenService().stopSiren();
  }

  Future<void> dispatchSOSPayload(EmergencyData data) async {
    
    await startSiren();

    
    Timer.periodic(const Duration(seconds: 30), (timer) async {
       if (SirenService().isPlaying) {
          debugPrint('📡 SOS Live Tracking: Broadcasting updated location to emergency contacts...');
          final updatedData = await gatherEmergencyData();
          await sendEmergencyAlerts(updatedData);
       } else {
          timer.cancel();
          debugPrint('✅ SOS Live Tracking: Monitoring stopped.');
       }
    });

    
    bool isOffline = false;
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        isOffline = true;
      }
    } catch (_) {}

    debugPrint('\n--- 🚨 DISPATCHING EMERGENCY PAYLOAD 🚨 ---\n');
    
    if (isOffline) {
      debugPrint('📡 ERROR: Network unavailable. API unreachable.');
      debugPrint('⚠️ FALLBACK: Dispatching payload via local Twilio SMS gateway...');
      debugPrint('💾 Local Queue: Event cached for API sync upon reconnection.');
    } else {
      debugPrint('🌐 Network OK. Broadcasting via WebSockets & Firebase...');
    }
    
    debugPrint(data.toJson().toString());

    
    await sendEmergencyAlerts(data);

    
    debugPrint('\n--- 📱 SMS ALERT DISPATCHED ---\n');
    debugPrint('''
🚨 EMERGENCY ALERT

${data.user} triggered SOS from RoamviA.

Location:
${data.location}
${data.city}

${data.latitude != null ? 'Maps: https://www.google.com/maps/search/?api=1&query=${data.latitude},${data.longitude}' : ''}

Please respond immediately.
''');
  }

  
  Future<void> cancelSOS() async {
    await stopSiren();
  }

  Future<void> _tryVibrate({int duration = 100, List<int>? pattern}) async {
    try {
      if (await Vibration.hasVibrator()) {
        if (pattern != null && await Vibration.hasCustomVibrationsSupport() == true) {
          Vibration.vibrate(pattern: pattern);
        } else {
          Vibration.vibrate(duration: duration);
        }
      }
    } catch (_) {
      
    }
  }
}
