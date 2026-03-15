import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';

class TripShareDialog extends StatefulWidget {
  final String tripName;
  const TripShareDialog({super.key, required this.tripName});

  @override
  State<TripShareDialog> createState() => _TripShareDialogState();
}

class _TripShareDialogState extends State<TripShareDialog> {
  bool _shareLiveLocation = false;
  bool _shareItinerary = true;
  bool _sharePhotos = true;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.bgSecondary,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Column(
        children: [
          const Icon(Icons.share_location_rounded, color: AppTheme.accentLavender, size: 48),
          const SizedBox(height: 16),
          Text('Share "${widget.tripName}"', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildShareToggle(
            'Live Location', 
            'Share your real-time GPS with trusted friends', 
            Icons.location_on_outlined, 
            _shareLiveLocation,
            (v) => setState(() => _shareLiveLocation = v),
            isPremium: true,
          ),
          const Divider(color: AppTheme.borderWhite),
          _buildShareToggle(
            'Full Itinerary', 
            'Include day-by-day activity list', 
            Icons.calendar_month_outlined, 
            _shareItinerary,
            (v) => setState(() => _shareItinerary = v),
          ),
          const Divider(color: AppTheme.borderWhite),
          _buildShareToggle(
            'Trip Photos', 
            'Share your uploaded journey memories', 
            Icons.photo_library_outlined, 
            _sharePhotos,
            (v) => setState(() => _sharePhotos = v),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted))),
        ElevatedButton(
          onPressed: () {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Trip share link generated & copied to clipboard! 🔗')),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentLavender,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Share Link'),
        ),
      ],
    );
  }

  Widget _buildShareToggle(String title, String subtitle, IconData icon, bool value, Function(bool) onChanged, {bool isPremium = false}) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      activeColor: AppTheme.accentLavender,
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, color: isPremium ? AppTheme.accentAmber : AppTheme.textSecondary),
      title: Row(
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
          if (isPremium)
            Container(
              margin: const EdgeInsets.only(left: 8),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              decoration: BoxDecoration(color: AppTheme.accentAmber, borderRadius: BorderRadius.circular(4)),
              child: const Text('ELITE', style: TextStyle(color: Colors.black, fontSize: 8, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      subtitle: Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
    );
  }
}
