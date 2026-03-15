import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/experience_service.dart';

class ARGuidePage extends StatefulWidget {
  const ARGuidePage({super.key});

  @override
  State<ARGuidePage> createState() => _ARGuidePageState();
}

class _ARGuidePageState extends State<ARGuidePage> with TickerProviderStateMixin {
  final ExperienceService _expService = ExperienceService();
  bool _isScanning = false;
  LandmarkProfile? _recognizedLandmark;
  
  late AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  void _startScan() async {
    setState(() {
      _isScanning = true;
      _recognizedLandmark = null;
    });

    
    final landmark = await _expService.recognizeLandmark('Gateway of India');
    
    if (mounted) {
      setState(() {
        _isScanning = false;
        _recognizedLandmark = landmark;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          
          _buildCameraSimulation(),

          
          if (_isScanning) _buildScanningOverlay(),
          if (_recognizedLandmark != null) _buildResultCard(),

          
          _buildBackBtn(),
          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildCameraSimulation() {
    return Image.network(
      'https://images.unsplash.com/photo-1590712711303-38827018d96b?w=1080',
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      color: Colors.black45,
      colorBlendMode: BlendMode.darken,
    );
  }

  Widget _buildBackBtn() {
    return Positioned(
      top: 50,
      left: 20,
      child: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () => Navigator.pop(context),
      ),
    );
  }

  Widget _buildScanningOverlay() {
    return Center(
      child: AnimatedBuilder(
        animation: _scanController,
        builder: (context, child) {
          return Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.accentLavender.withOpacity(0.5 + (_scanController.value * 0.5)), width: 2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: _scanController.value * 300,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 2,
                    decoration: BoxDecoration(
                      color: AppTheme.accentLavender,
                      boxShadow: [BoxShadow(color: AppTheme.accentLavender, blurRadius: 10, spreadRadius: 2)],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildResultCard() {
    return Positioned(
      bottom: 120,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.bgSecondary.withOpacity(0.95),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.accentLavender.withOpacity(0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppTheme.accentLavender),
                const SizedBox(width: 10),
                Text(_recognizedLandmark!.name, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            Text(_recognizedLandmark!.history, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
            const SizedBox(height: 16),
            const Text('QUICK FACTS:', style: TextStyle(color: AppTheme.accentLavender, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ..._recognizedLandmark!.facts.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(children: [
                const Icon(Icons.check_circle_outline, size: 12, color: Colors.greenAccent),
                const SizedBox(width: 8),
                Expanded(child: Text(f, style: const TextStyle(color: Colors.white70, fontSize: 12))),
              ]),
            )),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.05), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  const Icon(Icons.person_pin, color: AppTheme.accentAmber, size: 20),
                  const SizedBox(width: 12),
                  Expanded(child: Text('GUIDE TIP: ${_recognizedLandmark!.guideRecommendation}', style: const TextStyle(color: AppTheme.accentAmber, fontSize: 11))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControls() {
    return Positioned(
      bottom: 40,
      left: 0,
      right: 0,
      child: Center(
        child: GestureDetector(
          onTap: _isScanning ? null : _startScan,
          child: Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
              color: _isScanning ? AppTheme.accentLavender : Colors.transparent,
            ),
            child: _isScanning 
              ? const Center(child: CircularProgressIndicator(color: Colors.white))
              : const Icon(Icons.camera_rounded, color: Colors.white, size: 32),
          ),
        ),
      ),
    );
  }
}
