import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';



class SOSButton extends StatefulWidget {
  final double size;
  final VoidCallback? onTap;

  const SOSButton({super.key, this.size = 64, this.onTap});

  @override
  State<SOSButton> createState() => _SOSButtonState();
}

class _SOSButtonState extends State<SOSButton>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
                                                                                                                                                                                                                                                                                                                                                                                                                                                                              vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _glowController = AnimationController(
                                                                                                                                                                                                                                                                                                                                                                                                                                                                              vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _triggerSOS() {
    if (widget.onTap != null) {
      widget.onTap!();
    } else if (mounted) {
      context.push('/emergency?autoStart=true');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _triggerSOS,
      behavior: HitTestBehavior.opaque,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedBuilder(
          animation: Listenable.merge([_pulseController, _glowController]),
          builder: (context, child) {
            final pulseValue = _pulseController.value;
            final glowValue = _glowController.value;

            return Stack(
              alignment: Alignment.center,
              children: [
                
                Container(
                  width: widget.size + 20 + (pulseValue * 8),
                  height: widget.size + 20 + (pulseValue * 8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.redAccent
                            .withValues(alpha: 0.15 + glowValue * 0.15),
                        blurRadius: 20 + (glowValue * 15),
                        spreadRadius: 2 + (glowValue * 4),
                      ),
                    ],
                  ),
                ),
                
                Container(
                  width: widget.size + 10 + (pulseValue * 4),
                  height: widget.size + 10 + (pulseValue * 4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.redAccent
                          .withValues(alpha: 0.2 + pulseValue * 0.2),
                      width: 2,
                    ),
                  ),
                ),
                
                Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.red.shade600,
                        Colors.red.shade800,
                        Colors.red.shade900,
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.redAccent
                            .withValues(alpha: 0.4 + glowValue * 0.3),
                        blurRadius: 12 + (glowValue * 8),
                        spreadRadius: 1 + (glowValue * 2),
                      ),
                      BoxShadow(
                        color: Colors.red.shade900
                            .withValues(alpha: 0.3),
                        blurRadius: 6,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.sos,
                        color: Colors.white,
                        size: widget.size * 0.35,
                      ),
                      const SizedBox(height: 1),
                      Text(
                        'SOS',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: widget.size * 0.16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
