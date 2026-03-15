import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/neon_container.dart';
import '../services/roadmap_service.dart';

class VRDestinationPreviewPage extends StatefulWidget {
  final String destinationId;
  const VRDestinationPreviewPage({super.key, required this.destinationId});

  @override
  State<VRDestinationPreviewPage> createState() => _VRDestinationPreviewPageState();
}

class _VRDestinationPreviewPageState extends State<VRDestinationPreviewPage> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  final RoadmapService _roadmap = RoadmapService();
  Offset _viewOffset = Offset.zero;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dest = _roadmap.vrDestinations.firstWhere((d) => d['id'] == widget.destinationId);

    return Scaffold(
      body: Stack(
        children: [
          
          GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _viewOffset += details.delta;
              });
            },
            child: Stack(
              children: [
                Positioned.fill(
                  left: _viewOffset.dx - 500,
                  top: _viewOffset.dy - 300,
                  child: Image.network(
                    dest['image'],
                    fit: BoxFit.cover,
                    width: 3000,
                    height: 2000,
                  ),
                ),
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        colors: [
                          Colors.transparent,
                          AppTheme.bgPrimary.withOpacity(0.5),
                        ],
                        radius: 1.2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          
          Positioned(
            top: 50,
            left: 20,
            child: IconButton(
              icon: const Icon(Icons.close_fullscreen, color: Colors.white, size: 30),
              onPressed: () => context.pop(),
            ),
          ),

          
          Center(
            child: AnimatedBuilder(
              animation: _pulseController,
              builder: (context, child) {
                return Container(
                  width: 40 + (_pulseController.value * 20),
                  height: 40 + (_pulseController.value * 20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white.withOpacity(0.5), width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.accentPurple.withOpacity(0.5),
                        blurRadius: 10 + (_pulseController.value * 10),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Icon(Icons.info_outline, color: Colors.white, size: 20),
                  ),
                );
              },
            ),
          ),

          
          Positioned(
            bottom: 40,
            left: 20,
            right: 20,
            child: NeonContainer(
              padding: const EdgeInsets.all(24),
              glowColor: AppTheme.accentPurple.withOpacity(0.2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('IMMERSIVE PREVIEW', style: TextStyle(color: AppTheme.accentPurple, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 2)),
                          Text(dest['name'], style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.vrpano, color: Colors.white, size: 16),
                            SizedBox(width: 8),
                            Text('VR MODE', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(dest['description'], style: const TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {},
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.white24),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('CALIBRATE SENSORS', style: TextStyle(color: Colors.white, fontSize: 12)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.accentPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          child: const Text('BOOK NOW', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
