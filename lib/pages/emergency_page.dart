import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:async';
import 'dart:math';
import 'package:url_launcher/url_launcher.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/safety_service.dart';
import '../services/emergency_contact_service.dart';
import '../services/siren_service.dart';

class EmergencyPage extends StatefulWidget {
  final bool autoStart;
  const EmergencyPage({super.key, this.autoStart = false});

  @override
  State<EmergencyPage> createState() => _EmergencyPageState();
}

class _EmergencyPageState extends State<EmergencyPage>
    with SingleTickerProviderStateMixin {
  bool _sosActive = false;
  bool _sosCountingDown = false;
  int _countdown = 3;
  Timer? _countdownTimer;

  bool _locationSharing = false;
  late AnimationController _pulseController;
  
  EmergencyData? _payload;
  
  
  Timer? _liveTrackingTimer;
  double _mockLat = 27.1751;
  double _mockLng = 78.0421;

  
  List<EmergencyContact> _personalContacts = [];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _loadPersonalContacts();

    if (widget.autoStart) {
      _startSOSCountdown();
    }
  }

  Future<void> _loadPersonalContacts() async {
    final contacts = await EmergencyContactService().loadContacts();
    if (mounted) {
      setState(() => _personalContacts = contacts);
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _liveTrackingTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  void _startSOSCountdown() {
    if (_sosActive || _sosCountingDown) return;
    setState(() {
      _sosCountingDown = true;
      _countdown = 3;
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        if (_countdown > 1) {
          _countdown--;
        } else {
          timer.cancel();
          _triggerActiveSOS();
        }
      });
    });
  }

  void _cancelSOS() {
    _countdownTimer?.cancel();
    setState(() {
      _sosCountingDown = false;
      _countdown = 3;
    });
  }

  Future<void> _triggerActiveSOS() async {
    setState(() {
      _sosCountingDown = false;
      _sosActive = true;
      _locationSharing = true;
    });
    _pulseController.repeat(reverse: true);

    
    await SafetyService().startSiren();

    
    final data = await SafetyService().gatherEmergencyData();
    if (mounted) {
      setState(() => _payload = data);
    }
    await SafetyService().dispatchSOSPayload(data);

    
    _liveTrackingTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (mounted && _sosActive) {
        setState(() {
          final random = Random();
          _mockLat += (random.nextDouble() - 0.5) * 0.001;
          _mockLng += (random.nextDouble() - 0.5) * 0.001;
        });
      }
    });
  }

  void _manualSOSButtonPress() {
    if (_sosCountingDown) {
      _cancelSOS();
    } else if (!_sosActive) {
      _startSOSCountdown();
    } else {
      
      setState(() {
        _sosActive = false;
        _locationSharing = false;
      });
      _pulseController.stop();
      _pulseController.reset();
      _liveTrackingTimer?.cancel();
      SafetyService().cancelSOS();
    }
  }

  
  Future<void> _showContactDialog({EmergencyContact? existing, int? index}) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final phoneController = TextEditingController(text: existing?.phone ?? '');
    final isEdit = existing != null;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isEdit ? 'Edit Emergency Contact' : 'Add Emergency Contact',
          style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Contact Name',
                labelStyle: const TextStyle(color: AppTheme.textMuted),
                prefixIcon: const Icon(Icons.person, color: AppTheme.accentLavender),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderWhite),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.redAccent),
                ),
                filled: true,
                fillColor: AppTheme.bgPrimary,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Phone Number',
                labelStyle: const TextStyle(color: AppTheme.textMuted),
                prefixIcon: const Icon(Icons.phone, color: AppTheme.accentLavender),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderWhite),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: Colors.redAccent),
                ),
                filled: true,
                fillColor: AppTheme.bgPrimary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final phone = phoneController.text.trim();
              if (name.isEmpty || phone.isEmpty) return;

              final contact = EmergencyContact(name: name, phone: phone);
              if (isEdit && index != null) {
                await EmergencyContactService().updateContact(index, contact);
              } else {
                await EmergencyContactService().addContact(contact);
              }
              await _loadPersonalContacts();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: Text(isEdit ? 'Update' : 'Add'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteContact(int index) async {
    await EmergencyContactService().removeContact(index);
    await _loadPersonalContacts();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);
    final contacts = SiteContent.emergencyContacts['India'] ?? [];

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          Positioned(
            right: -80,
            top: 100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  Colors.redAccent.withValues(alpha: 0.05),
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
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Colors.redAccent, Colors.orangeAccent],
                  ).createShader(bounds),
                  child: Text(
                    '🆘 Emergency Safety System',
                    style: TextStyle(
                      fontSize: isMobile ? 28 : 40,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Stay safe — instant access to SOS, contacts, and nearby help',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                const SizedBox(height: 40),

                
                if (_sosCountingDown)
                  _buildCountdownUI()
                else if (_sosActive)
                  _buildActiveDispatchUI()
                else
                  _buildStandbyUI(),
                
                const SizedBox(height: 40),

                
                if (_sosActive)
                  Glassmorphism.blurCard(
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.volume_up,
                              color: Colors.redAccent, size: 24),
                        ),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('🔊 Emergency Siren Active',
                                  style: TextStyle(
                                      color: Colors.redAccent,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16)),
                              Text(
                                'Loud siren is playing to attract attention',
                                style: TextStyle(
                                    color: AppTheme.textMuted, fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            if (SirenService().isPlaying) {
                              await SirenService().stopSiren();
                            } else {
                              await SirenService().startSiren();
                            }
                            setState(() {});
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: SirenService().isPlaying
                                  ? Colors.redAccent.withValues(alpha: 0.2)
                                  : Colors.greenAccent.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: SirenService().isPlaying
                                    ? Colors.redAccent
                                    : Colors.greenAccent,
                              ),
                            ),
                            child: Text(
                              SirenService().isPlaying ? 'Mute' : 'Unmute',
                              style: TextStyle(
                                color: SirenService().isPlaying
                                    ? Colors.redAccent
                                    : Colors.greenAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                if (_sosActive) const SizedBox(height: 16),

                
                Glassmorphism.blurCard(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.greenAccent.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(Icons.location_on,
                            color: Colors.greenAccent, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Live Location Sharing',
                                style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16)),
                            Text(
                              _locationSharing
                                  ? 'Sharing with emergency contacts'
                                  : 'Share your real-time location',
                              style: const TextStyle(
                                  color: AppTheme.textMuted, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _locationSharing,
                        onChanged: (v) =>
                            setState(() => _locationSharing = v),
                        activeColor: Colors.greenAccent,
                        activeTrackColor:
                            Colors.greenAccent.withValues(alpha: 0.3),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                
                Row(
                  children: [
                    const Expanded(
                      child: Text('My Emergency Contacts',
                          style: TextStyle(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 20)),
                    ),
                    if (_personalContacts.length < EmergencyContactService.maxContacts)
                      GestureDetector(
                        onTap: () => _showContactDialog(),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Colors.redAccent, Colors.orangeAccent],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add, color: Colors.white, size: 18),
                              SizedBox(width: 4),
                              Text('Add',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Add up to 3 contacts who will be alerted with your location during SOS',
                  style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                ),
                const SizedBox(height: 16),

                if (_personalContacts.isEmpty)
                  GestureDetector(
                    onTap: () => _showContactDialog(),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.redAccent.withValues(alpha: 0.2),
                          width: 2,
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.person_add,
                                color: Colors.redAccent, size: 32),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'No Emergency Contacts Added',
                            style: TextStyle(
                                color: AppTheme.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Tap here to add your first emergency contact.\nThey will receive your location when SOS is triggered.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: AppTheme.textMuted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...List.generate(_personalContacts.length, (i) {
                    final contact = _personalContacts[i];
                    return _PersonalContactCard(
                      contact: contact,
                      index: i,
                      onEdit: () => _showContactDialog(existing: contact, index: i),
                      onDelete: () => _deleteContact(i),
                      onCall: () => _makeCall(contact.phone),
                      isAlerted: _sosActive,
                    );
                  }),

                const SizedBox(height: 32),

                
                const Text('Emergency Helplines',
                    style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 20)),
                const SizedBox(height: 16),
                ...contacts.map((c) => _EmergencyContactCard(
                      contact: c,
                      onCall: () => _makeCall(c['number'] ?? ''),
                    )),

                const SizedBox(height: 32),

                
                const Text('Nearby Services',
                    style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 20)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _NearbyCard(
                        icon: Icons.local_hospital,
                        label: 'Hospitals',
                        count: '${(Random().nextInt(3) + 1)} nearby', 
                        color: Colors.redAccent,
                        onTap: () => _makeCall('112'), 
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _NearbyCard(
                        icon: Icons.local_police,
                        label: 'Police',
                        count: '${(Random().nextInt(2) + 1)} nearby',
                        color: Colors.blueAccent,
                        onTap: () => _makeCall('100'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _NearbyCard(
                        icon: Icons.local_pharmacy,
                        label: 'Pharmacy',
                        count: '${(Random().nextInt(4) + 2)} nearby',
                        color: Colors.greenAccent,
                        onTap: () => _makeCall('112'), 
                      ),
                    ),
                  ],
                ),

                
                const SizedBox(height: 120),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
  Widget _buildStandbyUI() {
    return Center(
      child: GestureDetector(
        onTap: _manualSOSButtonPress,
        child: Container(
          width: 160,
          height: 160,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.red.shade800, Colors.red.shade900],
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.redAccent.withValues(alpha: 0.3),
                blurRadius: 20,
                spreadRadius: 2,
              ),
            ],
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.sos, color: Colors.white, size: 48),
              SizedBox(height: 4),
              Text(
                'SOS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  
  Widget _buildCountdownUI() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.redAccent.withValues(alpha: 0.1),
              border: Border.all(color: Colors.redAccent.shade400, width: 4),
            ),
            child: Center(
              child: Text(
                '$_countdown',
                style: const TextStyle(
                  fontSize: 80,
                  fontWeight: FontWeight.w900,
                  color: Colors.redAccent,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Activating Emergency Response...',
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            '${_personalContacts.length} contact${_personalContacts.length == 1 ? '' : 's'} will be alerted',
            style: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
          ),
          const SizedBox(height: 32),
          
          Container(
            width: 280,
            height: 60,
            decoration: BoxDecoration(
              color: AppTheme.surfaceWhite,
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: AppTheme.borderWhite),
            ),
            child: Stack(
              children: [
                const Center(
                  child: Text(
                    'SWIPE TO CANCEL',
                    style: TextStyle(
                      color: AppTheme.textMuted,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  child: Draggable(
                    axis: Axis.horizontal,
                    feedback: _buildSliderThumb(isDragging: true),
                    childWhenDragging: const SizedBox(width: 60, height: 60),
                    onDragEnd: (details) {
                      if (details.offset.dx > 150) {
                        _cancelSOS();
                      }
                    },
                    child: _buildSliderThumb(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliderThumb({bool isDragging = false}) {
    return Container(
      width: 60,
      height: 60,
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        boxShadow: [
          if (isDragging) BoxShadow(color: Colors.white.withValues(alpha: 0.2), blurRadius: 10)
        ],
      ),
      child: const Icon(Icons.close, color: AppTheme.textPrimary),
    );
  }

  
  Future<void> _makeCall(String number) async {
    final Uri url = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      debugPrint('Could not launch $url');
    }
  }

  
  Widget _buildActiveDispatchUI() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Column(
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: 1.0 + _pulseController.value * 0.05,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.redAccent),
                        boxShadow: [
                          BoxShadow(color: Colors.redAccent.withValues(alpha: 0.4), blurRadius: 20),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.warning_amber_rounded, color: Colors.white),
                          SizedBox(width: 8),
                          Text(
                            'SOS DISPATCHED',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 1),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              Text(
                _personalContacts.isNotEmpty
                    ? '${_personalContacts.length} emergency contact${_personalContacts.length == 1 ? '' : 's'} alerted with your location.'
                    : 'Emergency authorities have been alerted.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.redAccent, fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        
        
        const Text('Live Tracking Map',
            style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 18)),
        const SizedBox(height: 16),
        Container(
          height: 180,
          width: double.infinity,
          decoration: BoxDecoration(
            color: AppTheme.bgSecondary,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.accentLavender.withValues(alpha: 0.3)),
            image: const DecorationImage(
              image: NetworkImage('https://images.unsplash.com/photo-1524661135-423995f22d0b?auto=format&fit=crop&q=80'),
              fit: BoxFit.cover,
              opacity: 0.3,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, child) {
                  return Container(
                    width: 40 + (_pulseController.value * 40),
                    height: 40 + (_pulseController.value * 40),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blueAccent.withValues(alpha: 0.3),
                    ),
                  );
                },
              ),
              const Icon(Icons.my_location, color: Colors.blueAccent, size: 28),
              Positioned(
                bottom: 12,
                left: 12,
                child: Glassmorphism.blurCard(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Text(
                    '📍 ${_mockLat.toStringAsFixed(4)}° N, ${_mockLng.toStringAsFixed(4)}° E',
                    style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),

        
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: Icons.local_police,
                label: 'Call Police',
                color: Colors.blueAccent,
                onTap: () => _makeCall('100'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionButton(
                icon: Icons.local_hospital,
                label: 'Ambulance',
                color: Colors.redAccent,
                onTap: () => _makeCall('108'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _ActionButton(
                icon: Icons.support_agent,
                label: 'Travel Support',
                color: Colors.orangeAccent,
                onTap: () => _makeCall('1800111363'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ActionButton(
                icon: Icons.share_location,
                label: 'Share Live',
                color: Colors.greenAccent,
                onTap: () {},
              ),
            ),
          ],
        ),

        const SizedBox(height: 32),
        
        
        if (_payload != null) ...[
          const Text('Data Shared',
              style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 18)),
          const SizedBox(height: 16),
          Glassmorphism.blurCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SharedDataRow(icon: Icons.person, label: 'User', value: _payload!.user),
                _SharedDataRow(icon: Icons.location_on, label: 'Location', value: _payload!.location),
                _SharedDataRow(icon: Icons.location_city, label: 'City', value: _payload!.city),
                _SharedDataRow(icon: Icons.access_time, label: 'Time', value: _payload!.time),
                _SharedDataRow(icon: Icons.card_travel, label: 'Trip', value: _payload!.trip),
                _SharedDataRow(icon: Icons.battery_charging_full, label: 'Battery', value: _payload!.battery),
              ],
            ),
          ),
        ],
        
        const SizedBox(height: 32),
        Center(
          child: Column(
            children: [
              SizedBox(
                width: 250,
                child: ElevatedButton.icon(
                  onPressed: _manualSOSButtonPress,
                  icon: const Icon(Icons.cancel, color: Colors.white),
                  label: const Text('CANCEL SOS REQUEST', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.redAccent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    elevation: 8,
                    shadowColor: Colors.redAccent.withValues(alpha: 0.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text('This will stop the siren, tracking, and close the dispatch.', 
                 style: TextStyle(color: AppTheme.textMuted, fontSize: 12), textAlign: TextAlign.center),
            ],
          ),
        ),
      ],
    );
  }
}


class _PersonalContactCard extends StatelessWidget {
  final EmergencyContact contact;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onCall;
  final bool isAlerted;

  const _PersonalContactCard({
    required this.contact,
    required this.index,
    required this.onEdit,
    required this.onDelete,
    required this.onCall,
    required this.isAlerted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isAlerted
            ? Colors.redAccent.withValues(alpha: 0.08)
            : AppTheme.accentPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isAlerted
              ? Colors.redAccent.withValues(alpha: 0.3)
              : AppTheme.accentLavender.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.redAccent, Colors.orangeAccent],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                contact.name.isNotEmpty ? contact.name[0].toUpperCase() : '?',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 18),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(contact.name,
                        style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 16)),
                    if (isAlerted) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.redAccent.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text('Alerted ✓',
                            style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
                Text(contact.phone,
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 13)),
              ],
            ),
          ),
          if (!isAlerted) ...[
            GestureDetector(
              onTap: onEdit,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.accentLavender.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.edit, color: AppTheme.accentLavender, size: 18),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: onDelete,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.redAccent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
              ),
            ),
            const SizedBox(width: 8),
          ],
          GestureDetector(
            onTap: onCall,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.redAccent, Colors.orangeAccent],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.phone, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

class _SharedDataRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _SharedDataRow({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppTheme.accentLavender),
          const SizedBox(width: 12),
          Text('$label:', style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13, fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}

class _EmergencyContactCard extends StatelessWidget {
  final Map<String, String> contact;
  final VoidCallback? onCall;

  const _EmergencyContactCard({required this.contact, this.onCall});

  IconData get _icon {
    switch (contact['icon']) {
      case 'shield': return Icons.local_police;
      case 'medical': return Icons.local_hospital;
      case 'fire': return Icons.local_fire_department;
      case 'safety': return Icons.safety_check;
      case 'tourist': return Icons.info;
      case 'sos': return Icons.sos;
      default: return Icons.phone;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.accentLavender.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(_icon, color: Colors.redAccent, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(contact['name'] ?? '',
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600,
                        fontSize: 16)),
                Text('Dial ${contact['number']}',
                    style: const TextStyle(
                        color: AppTheme.textMuted, fontSize: 13)),
              ],
            ),
          ),
          GestureDetector(
            onTap: onCall,
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Colors.redAccent, Colors.orangeAccent],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.phone, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _NearbyCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String count;
  final Color color;
  final VoidCallback? onTap;

  const _NearbyCard({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 10),
            Text(label,
                style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
            const SizedBox(height: 4),
            Text(count,
                style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

