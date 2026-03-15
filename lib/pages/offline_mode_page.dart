import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class OfflineModePage extends StatefulWidget {
  const OfflineModePage({super.key});

  @override
  State<OfflineModePage> createState() => _OfflineModePageState();
}

class _OfflineModePageState extends State<OfflineModePage> {
  final Map<String, double> _downloadProgress = {};
  final Set<String> _downloaded = {};

  final List<Map<String, dynamic>> _downloadItems = [
    {
      'id': 'maps',
      'title': 'Offline Maps',
      'subtitle': 'Navigation without internet',
      'icon': Icons.map_outlined,
      'size': '45 MB',
      'color': AppTheme.accentPurple,
    },
    {
      'id': 'itinerary',
      'title': 'Trip Itinerary',
      'subtitle': 'Day-wise schedule & details',
      'icon': Icons.calendar_today,
      'size': '2 MB',
      'color': AppTheme.accentPink,
    },
    {
      'id': 'contacts',
      'title': 'Emergency Contacts',
      'subtitle': 'Police, ambulance, embassy',
      'icon': Icons.contact_phone,
      'size': '1 MB',
      'color': AppTheme.accentAmber,
    },
    {
      'id': 'hotels',
      'title': 'Hotel Bookings',
      'subtitle': 'Confirmation & addresses',
      'icon': Icons.hotel,
      'size': '3 MB',
      'color': AppTheme.accentLavender,
    },
    {
      'id': 'phrases',
      'title': 'Local Phrases',
      'subtitle': 'Common words & translations',
      'icon': Icons.translate,
      'size': '5 MB',
      'color': AppTheme.accentSky,
    },
    {
      'id': 'currency',
      'title': 'Currency Converter',
      'subtitle': 'Offline exchange rates',
      'icon': Icons.currency_exchange,
      'size': '1 MB',
      'color': AppTheme.accentPurple,
    },
  ];

  void _startDownload(String id) async {
    if (_downloaded.contains(id) || _downloadProgress.containsKey(id)) return;

    setState(() => _downloadProgress[id] = 0);

    for (int i = 0; i <= 20; i++) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (!mounted) return;
      setState(() => _downloadProgress[id] = i / 20.0);
    }

    setState(() {
      _downloadProgress.remove(id);
      _downloaded.add(id);
    });
  }

  void _downloadAll() {
    for (final item in _downloadItems) {
      if (!_downloaded.contains(item['id'])) {
        _startDownload(item['id'] as String);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          Positioned(
            right: -80,
            top: 150,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppTheme.accentPurple.withValues(alpha: 0.06),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 100),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back_ios,
                          size: 16, color: AppTheme.accentLavender),
                      const SizedBox(width: 8),
                      const Text('Back to Home',
                          style: TextStyle(color: AppTheme.accentLavender)),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                ShaderMask(
                  shaderCallback: (bounds) =>
                      AppTheme.accentGradient.createShader(bounds),
                  child: Text(
                    '📱 Offline Travel Mode',
                    style: TextStyle(
                      fontSize: isMobile ? 28 : 40,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Download everything you need — travel without internet',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                const SizedBox(height: 32),

                
                Glassmorphism.blurCard(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          gradient:
                              _downloaded.length == _downloadItems.length
                                  ? AppTheme.warmGradient
                                  : null,
                          color: _downloaded.isEmpty
                              ? AppTheme.surfaceWhite
                              : null,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          _downloaded.length == _downloadItems.length
                              ? Icons.cloud_done
                              : Icons.cloud_download,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _downloaded.length == _downloadItems.length
                                  ? 'All Ready for Offline!'
                                  : '${_downloaded.length}/${_downloadItems.length} Downloaded',
                              style: const TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _downloaded.length == _downloadItems.length
                                  ? 'Turn off WiFi — you\'re covered!'
                                  : 'Download resources for offline access',
                              style: const TextStyle(
                                  color: AppTheme.textMuted, fontSize: 14),
                            ),
                          ],
                        ),
                      ),
                      if (_downloaded.length < _downloadItems.length)
                        GestureDetector(
                          onTap: _downloadAll,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              gradient: AppTheme.accentGradient,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.accentPurple
                                      .withValues(alpha: 0.3),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            child: const Text('Download All',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14)),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                
                ..._downloadItems.map((item) => _DownloadCard(
                      item: item,
                      progress: _downloadProgress[item['id']],
                      isDownloaded: _downloaded.contains(item['id']),
                      onDownload: () =>
                          _startDownload(item['id'] as String),
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DownloadCard extends StatefulWidget {
  final Map<String, dynamic> item;
  final double? progress;
  final bool isDownloaded;
  final VoidCallback onDownload;

  const _DownloadCard({
    required this.item,
    this.progress,
    required this.isDownloaded,
    required this.onDownload,
  });

  @override
  State<_DownloadCard> createState() => _DownloadCardState();
}

class _DownloadCardState extends State<_DownloadCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDownloading = widget.progress != null;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: widget.isDownloaded
              ? AppTheme.accentPurple.withValues(alpha: 0.06)
              : AppTheme.accentPurple.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.isDownloaded
                ? Colors.greenAccent.withValues(alpha: 0.2)
                : _isHovered
                    ? AppTheme.accentPurple.withValues(alpha: 0.3)
                    : AppTheme.accentLavender.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (widget.item['color'] as Color)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(widget.item['icon'] as IconData,
                      color: widget.item['color'] as Color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            widget.item['title'] as String,
                            style: const TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                            ),
                          ),
                          if (widget.isDownloaded) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color:
                                    Colors.greenAccent.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check_circle,
                                      size: 12, color: Colors.greenAccent),
                                  SizedBox(width: 4),
                                  Text('Available Offline',
                                      style: TextStyle(
                                          color: Colors.greenAccent,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.item['subtitle']} • ${widget.item['size']}',
                        style: const TextStyle(
                            color: AppTheme.textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                if (!widget.isDownloaded && !isDownloading)
                  GestureDetector(
                    onTap: widget.onDownload,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceWhite,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppTheme.borderWhite),
                      ),
                      child: Icon(Icons.download,
                          color: AppTheme.accentLavender, size: 22),
                    ),
                  ),
                if (isDownloading)
                  SizedBox(
                    width: 42,
                    height: 42,
                    child: CircularProgressIndicator(
                      value: widget.progress,
                      strokeWidth: 3,
                      backgroundColor:
                          AppTheme.accentPurple.withValues(alpha: 0.15),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppTheme.accentPurple),
                    ),
                  ),
                if (widget.isDownloaded)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.greenAccent.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.check_circle,
                        color: Colors.greenAccent, size: 22),
                  ),
              ],
            ),
            if (isDownloading) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: widget.progress,
                  backgroundColor:
                      AppTheme.accentPurple.withValues(alpha: 0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                      widget.item['color'] as Color),
                  minHeight: 4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
