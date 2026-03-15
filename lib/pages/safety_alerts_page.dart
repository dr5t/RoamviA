import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../services/safety_alert_service.dart';
import 'package:intl/intl.dart';

class SafetyAlertsPage extends StatefulWidget {
  const SafetyAlertsPage({super.key});

  @override
  State<SafetyAlertsPage> createState() => _SafetyAlertsPageState();
}

class _SafetyAlertsPageState extends State<SafetyAlertsPage> {
  final SafetyAlertService _alertService = SafetyAlertService();
  List<SafetyAlert> _alerts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAlerts();
  }

  Future<void> _loadAlerts() async {
    final alerts = await _alertService.getAlerts(null);
    if (mounted) {
      setState(() {
        _alerts = alerts;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Travel Safety Alerts', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.bgSecondary,
        elevation: 0,
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.redAccent))
        : RefreshIndicator(
            onRefresh: _loadAlerts,
            color: Colors.white,
            backgroundColor: Colors.redAccent,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _alerts.length,
              itemBuilder: (context, i) => _buildAlertCard(_alerts[i]),
            ),
          ),
    );
  }

  Widget _buildAlertCard(SafetyAlert alert) {
    Color severityColor;
    IconData severityIcon;

    switch (alert.severity) {
      case AlertSeverity.critical:
        severityColor = Colors.red;
        severityIcon = Icons.gpp_maybe_rounded;
        break;
      case AlertSeverity.high:
        severityColor = Colors.orange;
        severityIcon = Icons.warning_amber_rounded;
        break;
      case AlertSeverity.medium:
        severityColor = Colors.amber;
        severityIcon = Icons.info_outline_rounded;
        break;
      default:
        severityColor = Colors.blue;
        severityIcon = Icons.notification_important_outlined;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: severityColor.withOpacity(0.3)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(width: 6, color: severityColor),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(severityIcon, color: severityColor, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            alert.title.toUpperCase(),
                            style: TextStyle(color: severityColor, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1),
                          ),
                          const Spacer(),
                          Text(
                            DateFormat('jm').format(alert.timestamp),
                            style: const TextStyle(color: AppTheme.textMuted, fontSize: 11),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(alert.description, style: const TextStyle(color: Colors.white, fontSize: 14)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: AppTheme.textMuted, size: 14),
                          const SizedBox(width: 4),
                          Text(alert.location, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
