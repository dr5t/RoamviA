import 'dart:async';

enum AlertSeverity { low, medium, high, critical }
enum AlertType { weather, crime, restriction, disaster }

class SafetyAlert {
  final String id;
  final String title;
  final String description;
  final String location;
  final DateTime timestamp;
  final AlertSeverity severity;
  final AlertType type;

  SafetyAlert({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.timestamp,
    required this.severity,
    required this.type,
  });
}

class SafetyAlertService {
  static final SafetyAlertService _instance = SafetyAlertService._internal();
  factory SafetyAlertService() => _instance;
  SafetyAlertService._internal();

  final List<SafetyAlert> _mockAlerts = [
    SafetyAlert(
      id: 'a1',
      title: 'Heavy Rain Warning',
      description: 'Intense precipitation expected in North Mumbai. Avoid low-lying areas.',
      location: 'Mumbai, India',
      timestamp: DateTime.now().subtract(const Duration(hours: 2)),
      severity: AlertSeverity.medium,
      type: AlertType.weather,
    ),
    SafetyAlert(
      id: 'a2',
      title: 'Pickpocketing Advisory',
      description: 'High frequency of reported thefts near Colaba Causeway. Keep belongings secure.',
      location: 'Colaba, Mumbai',
      timestamp: DateTime.now().subtract(const Duration(hours: 5)),
      severity: AlertSeverity.high,
      type: AlertType.crime,
    ),
    SafetyAlert(
      id: 'a3',
      title: 'Earthquake Alert',
      description: 'Magnitude 5.2 detected 50km off the coast. Tsunami not expected, but stay alert for aftershocks.',
      location: 'Tokyo, Japan',
      timestamp: DateTime.now().subtract(const Duration(minutes: 45)),
      severity: AlertSeverity.critical,
      type: AlertType.disaster,
    ),
  ];

  Future<List<SafetyAlert>> getAlerts(String? city) async {
    await Future.delayed(const Duration(milliseconds: 600));
    if (city == null) return _mockAlerts;
    return _mockAlerts.where((a) => a.location.toLowerCase().contains(city.toLowerCase())).toList();
  }
}
