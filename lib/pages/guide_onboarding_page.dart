import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class GuideOnboardingPage extends StatefulWidget {
  const GuideOnboardingPage({super.key});

  @override
  State<GuideOnboardingPage> createState() => _GuideOnboardingPageState();
}

class _GuideOnboardingPageState extends State<GuideOnboardingPage>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  final _nameController = TextEditingController();
  final _bioController = TextEditingController();
  final _ageController = TextEditingController();
  String _gender = 'Male';
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _countryController = TextEditingController(text: 'India');
  final _phoneController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _emailController = TextEditingController();
  String _experienceYears = '1-3 years';
  final Set<String> _languages = {'English', 'Hindi'};
  final Set<String> _specializations = {};
  final _halfDayPriceController = TextEditingController();
  final _fullDayPriceController = TextEditingController();
  final _overnightPriceController = TextEditingController();
  final _groupSizeController = TextEditingController(text: '10');
  final Set<String> _packageTypes = {};
  final Set<String> _availability = {};

  late AnimationController _shimmerController;
  late AnimationController _borderController;

  static const List<String> _allLanguages = [
    'English', 'Hindi', 'Tamil', 'Telugu', 'Malayalam', 'Kannada',
    'Bengali', 'Marathi', 'Gujarati', 'Punjabi', 'Urdu',
    'French', 'Spanish', 'German', 'Japanese', 'Chinese', 'Arabic', 'Russian',
  ];

  static const List<String> _allSpecializations = [
    'Historical Tours', 'Adventure & Trekking', 'Cultural Experiences',
    'Food & Culinary Tours', 'Wildlife Safari', 'Temple & Pilgrimage',
    'Beach & Watersports', 'Photography Tours', 'Night Tours',
    'Mountain Expeditions', 'City Walking Tours', 'Heritage Walks',
    'Eco & Nature Tours', 'Luxury Travel', 'Budget Backpacking',
  ];

  static const List<String> _allPackageTypes = [
    'Half-Day Tour', 'Full-Day Tour', 'Multi-Day Package',
    'Overnight Stay Included', 'Airport Pickup & Drop',
    'Customized Private Tour', 'Group Tour', 'Couple Special',
    'Family Package', 'Solo Traveler Special',
  ];

  static const List<String> _allDays = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday',
    'Friday', 'Saturday', 'Sunday',
  ];

  @override
  void initState() {
    super.initState();
    _shimmerController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _borderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _shimmerController.dispose();
    _borderController.dispose();
    _nameController.dispose();
    _bioController.dispose();
    _ageController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _countryController.dispose();
    _phoneController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    _halfDayPriceController.dispose();
    _fullDayPriceController.dispose();
    _overnightPriceController.dispose();
    _groupSizeController.dispose();
    super.dispose();
  }

  void _nextStep() {
    final error = _validateCurrentStep();
    if (error != null) {
      _showValidationError(error);
      return;
    }
    if (_currentStep < 3) {
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  String? _validateCurrentStep() {
    switch (_currentStep) {
      case 0:
        if (_nameController.text.trim().isEmpty) return 'Please enter your full name.';
        if (_ageController.text.trim().isEmpty) return 'Please enter your age.';
        break;
      case 1:
        if (_cityController.text.trim().isEmpty) return 'Please enter your operating city.';
        if (_phoneController.text.trim().isEmpty) return 'Please enter your phone number.';
        if (_emailController.text.trim().isEmpty) return 'Please enter your email address.';
        break;
      case 2:
        if (_languages.isEmpty) return 'Please select at least one language.';
        if (_specializations.isEmpty) return 'Please select at least one specialization.';
        break;
      case 3:
        if (_packageTypes.isEmpty) return 'Please select at least one package type.';
        if (_availability.isEmpty) return 'Please select your available days.';
        break;
    }
    return null;
  }

  void _showValidationError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _submitProfile() {
    final error = _validateCurrentStep();
    if (error != null) {
      _showValidationError(error);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
            '✅ Guide profile created successfully! Welcome to your dashboard.'),
        backgroundColor: AppTheme.accentPurple,
        behavior: SnackBarBehavior.floating,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) context.go('/guide-dashboard');
    });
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
            top: 60,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppTheme.accentPurple.withValues(alpha: 0.1),
                  Colors.transparent,
                ]),
              ),
            ),
          ),
          Positioned(
            left: -60,
            bottom: 100,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [
                  AppTheme.accentPink.withValues(alpha: 0.08),
                  Colors.transparent,
                ]),
              ),
            ),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                  horizontal: hPad, vertical: isMobile ? 24 : 40),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.of(context).canPop()
                            ? Navigator.of(context).pop()
                            : context.go('/'),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.arrow_back_ios,
                                size: 16, color: AppTheme.accentLavender),
                            const SizedBox(width: 8),
                            const Text('Back',
                                style: TextStyle(
                                    color: AppTheme.accentLavender)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppTheme.accentGradient.createShader(bounds),
                        child: Text(
                          '🧭 Tourist Guide Profile',
                          style: TextStyle(
                            fontSize: isMobile ? 26 : 36,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Set up your guide profile to connect with travelers worldwide',
                        style: TextStyle(
                            color: AppTheme.textSecondary, fontSize: 15),
                      ),
                      const SizedBox(height: 32),
                      _buildStepIndicator(),
                      const SizedBox(height: 32),

                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 400),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0.05, 0),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: _buildCurrentStep(),
                      ),
                      const SizedBox(height: 32),
                      _buildNavButtons(isMobile),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepIndicator() {
    const labels = [
      'Personal',
      'Location',
      'Experience',
      'Packages',
    ];
    return Row(
      children: List.generate(4, (i) {
        final isActive = i == _currentStep;
        final isDone = i < _currentStep;
        return Expanded(
          child: GestureDetector(
            onTap: () {
              if (i <= _currentStep) setState(() => _currentStep = i);
            },
            child: Column(
              children: [
                Row(
                  children: [
                    if (i > 0)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: isDone
                              ? AppTheme.accentPurple
                              : AppTheme.accentPurple
                                  .withValues(alpha: 0.15),
                        ),
                      ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: (isActive || isDone)
                            ? AppTheme.accentGradient
                            : null,
                        color: (isActive || isDone)
                            ? null
                            : AppTheme.accentPurple
                                .withValues(alpha: 0.1),
                        boxShadow: isActive
                            ? [
                                BoxShadow(
                                  color: AppTheme.accentPurple
                                      .withValues(alpha: 0.4),
                                  blurRadius: 12,
                                ),
                              ]
                            : [],
                      ),
                      child: Center(
                        child: isDone
                            ? const Icon(Icons.check,
                                size: 16, color: Colors.white)
                            : Text(
                                '${i + 1}',
                                style: TextStyle(
                                  color: isActive
                                      ? Colors.white
                                      : AppTheme.textMuted,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                      ),
                    ),
                    if (i < 3)
                      Expanded(
                        child: Container(
                          height: 2,
                          color: isDone
                              ? AppTheme.accentPurple
                              : AppTheme.accentPurple
                                  .withValues(alpha: 0.15),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  labels[i],
                  style: TextStyle(
                    fontSize: 11,
                    color: isActive
                        ? AppTheme.accentLavender
                        : AppTheme.textMuted,
                    fontWeight:
                        isActive ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case 0:
        return _buildStep1Personal();
      case 1:
        return _buildStep2Location();
      case 2:
        return _buildStep3Experience();
      case 3:
        return _buildStep4Packages();
      default:
        return const SizedBox.shrink();
    }
  }
  Widget _buildStep1Personal() {
    return Glassmorphism.blurCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Personal Details', Icons.person_outline),
          const SizedBox(height: 20),
          Center(
            child: Stack(
              children: [
                Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(colors: [
                      AppTheme.accentPurple.withValues(alpha: 0.2),
                      AppTheme.accentPink.withValues(alpha: 0.1),
                    ]),
                    border: Border.all(
                        color:
                            AppTheme.accentLavender.withValues(alpha: 0.3),
                        width: 2),
                  ),
                  child: const Icon(Icons.camera_alt_outlined,
                      color: AppTheme.accentLavender, size: 36),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      gradient: AppTheme.accentGradient,
                      shape: BoxShape.circle,
                      border: Border.all(
                          color: AppTheme.bgPrimary, width: 2),
                    ),
                    child: const Icon(Icons.add,
                        color: Colors.white, size: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text('Upload Profile Photo',
                style: TextStyle(
                    color: AppTheme.textMuted, fontSize: 12)),
          ),
          const SizedBox(height: 24),

          _buildInputField(
            controller: _nameController,
            label: 'Full Name',
            icon: Icons.badge_outlined,
            hint: 'e.g. Rajesh Kumar',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: _ageController,
                  label: 'Age',
                  icon: Icons.cake_outlined,
                  hint: 'e.g. 28',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildDropdownField(
                  label: 'Gender',
                  icon: Icons.wc_outlined,
                  value: _gender,
                  items: ['Male', 'Female', 'Other'],
                  onChanged: (v) => setState(() => _gender = v!),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInputField(
            controller: _bioController,
            label: 'About You',
            icon: Icons.description_outlined,
            hint:
                'Tell travelers about yourself, your passion for guiding, and what makes your tours special...',
            maxLines: 4,
          ),
        ],
      ),
    );
  }
  Widget _buildStep2Location() {
    return Glassmorphism.blurCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Location & Contact', Icons.location_on_outlined),
          const SizedBox(height: 20),

          _buildInputField(
            controller: _cityController,
            label: 'Operating City / Region',
            icon: Icons.location_city,
            hint: 'e.g. Jaipur, Goa, Kerala...',
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: _stateController,
                  label: 'State / Province',
                  icon: Icons.map_outlined,
                  hint: 'e.g. Rajasthan',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  controller: _countryController,
                  label: 'Country',
                  icon: Icons.public,
                  hint: 'India',
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _sectionHeader('Contact Details', Icons.contact_phone_outlined),
          const SizedBox(height: 16),
          _buildInputField(
            controller: _phoneController,
            label: 'Phone Number',
            icon: Icons.phone_outlined,
            hint: '+91 98765 43210',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          _buildInputField(
            controller: _whatsappController,
            label: 'WhatsApp Number',
            icon: Icons.chat_outlined,
            hint: '+91 98765 43210',
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 16),
          _buildInputField(
            controller: _emailController,
            label: 'Email Address',
            icon: Icons.email_outlined,
            hint: 'guide@example.com',
            keyboardType: TextInputType.emailAddress,
          ),
        ],
      ),
    );
  }
  Widget _buildStep3Experience() {
    return Glassmorphism.blurCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Experience & Skills', Icons.workspace_premium),
          const SizedBox(height: 20),

          _buildDropdownField(
            label: 'Years of Experience',
            icon: Icons.timeline,
            value: _experienceYears,
            items: [
              'Less than 1 year',
              '1-3 years',
              '3-5 years',
              '5-10 years',
              '10+ years'
            ],
            onChanged: (v) =>
                setState(() => _experienceYears = v!),
          ),
          const SizedBox(height: 24),

          _chipSectionLabel('Languages Spoken'),
          const SizedBox(height: 10),
          _buildChipSelector(
            items: _allLanguages,
            selected: _languages,
            onToggle: (item) {
              setState(() {
                if (_languages.contains(item)) {
                  _languages.remove(item);
                } else {
                  _languages.add(item);
                }
              });
            },
          ),
          const SizedBox(height: 24),

          _chipSectionLabel('Tour Specializations'),
          const SizedBox(height: 10),
          _buildChipSelector(
            items: _allSpecializations,
            selected: _specializations,
            onToggle: (item) {
              setState(() {
                if (_specializations.contains(item)) {
                  _specializations.remove(item);
                } else {
                  _specializations.add(item);
                }
              });
            },
          ),
        ],
      ),
    );
  }
  Widget _buildStep4Packages() {
    return Glassmorphism.blurCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeader('Packages & Pricing', Icons.sell_outlined),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: _halfDayPriceController,
                  label: 'Half-Day (₹)',
                  icon: Icons.wb_sunny_outlined,
                  hint: '1500',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  controller: _fullDayPriceController,
                  label: 'Full-Day (₹)',
                  icon: Icons.light_mode_outlined,
                  hint: '3000',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildInputField(
                  controller: _overnightPriceController,
                  label: 'With Overnight (₹)',
                  icon: Icons.nightlight_outlined,
                  hint: '5000',
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInputField(
                  controller: _groupSizeController,
                  label: 'Max Group Size',
                  icon: Icons.groups_outlined,
                  hint: '10',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          _chipSectionLabel('Package Types Offered'),
          const SizedBox(height: 10),
          _buildChipSelector(
            items: _allPackageTypes,
            selected: _packageTypes,
            onToggle: (item) {
              setState(() {
                if (_packageTypes.contains(item)) {
                  _packageTypes.remove(item);
                } else {
                  _packageTypes.add(item);
                }
              });
            },
          ),
          const SizedBox(height: 24),

          _chipSectionLabel('Availability'),
          const SizedBox(height: 10),
          _buildChipSelector(
            items: _allDays,
            selected: _availability,
            onToggle: (item) {
              setState(() {
                if (_availability.contains(item)) {
                  _availability.remove(item);
                } else {
                  _availability.add(item);
                }
              });
            },
          ),
        ],
      ),
    );
  }
  Widget _buildNavButtons(bool isMobile) {
    final isLast = _currentStep == 3;
    return Row(
      children: [
        if (_currentStep > 0)
          Expanded(
            child: GestureDetector(
              onTap: _prevStep,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceWhite,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.borderWhite),
                ),
                child: const Center(
                  child: Text('← Previous',
                      style: TextStyle(
                          color: AppTheme.textSecondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 15)),
                ),
              ),
            ),
          ),
        if (_currentStep > 0) const SizedBox(width: 16),
        Expanded(
          flex: 2,
          child: _NeonActionButton(
            label: isLast ? '🎉 Complete Profile' : 'Next Step →',
            onTap: isLast ? _submitProfile : _nextStep,
          ),
        ),
      ],
    );
  }


  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        ShaderMask(
          shaderCallback: (bounds) =>
              AppTheme.accentGradient.createShader(bounds),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700)),
      ],
    );
  }

  Widget _chipSectionLabel(String label) {
    return Text(label,
        style: const TextStyle(
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w600,
            fontSize: 13));
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: TextField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(
            color: AppTheme.textPrimary, fontSize: 15),
        decoration: InputDecoration(
          icon: Icon(icon, color: AppTheme.textMuted, size: 20),
          hintText: hint,
          labelText: label,
          labelStyle: const TextStyle(
              color: AppTheme.textMuted, fontSize: 13),
          hintStyle: TextStyle(
              color: AppTheme.textMuted.withValues(alpha: 0.5),
              fontSize: 14),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppTheme.textMuted),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                dropdownColor: AppTheme.bgCard,
                style: const TextStyle(
                    color: AppTheme.textPrimary, fontSize: 15),
                isExpanded: true,
                icon: Icon(Icons.expand_more,
                    color: AppTheme.textMuted, size: 20),
                items: items
                    .map((e) =>
                        DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChipSelector({
    required List<String> items,
    required Set<String> selected,
    required void Function(String) onToggle,
  }) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.map((item) {
        final isSelected = selected.contains(item);
        return GestureDetector(
          onTap: () => onToggle(item),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: isSelected ? AppTheme.accentGradient : null,
              color: isSelected
                  ? null
                  : AppTheme.surfaceWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? Colors.transparent
                    : AppTheme.borderWhite,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: AppTheme.accentPurple
                            .withValues(alpha: 0.3),
                        blurRadius: 8,
                      ),
                    ]
                  : [],
            ),
            child: Text(
              item,
              style: TextStyle(
                color: isSelected
                    ? Colors.white
                    : AppTheme.textSecondary,
                fontWeight: isSelected
                    ? FontWeight.w600
                    : FontWeight.w400,
                fontSize: 13,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
class _NeonActionButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _NeonActionButton({required this.label, required this.onTap});

  @override
  State<_NeonActionButton> createState() => _NeonActionButtonState();
}

class _NeonActionButtonState extends State<_NeonActionButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late AnimationController _borderController;

  @override
  void initState() {
    super.initState();
    _borderController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
  }

  @override
  void dispose() {
    _borderController.dispose();
    super.dispose();
  }

  void _onHoverEnter() {
    setState(() => _isHovered = true);
    _borderController.repeat();
  }

  void _onHoverExit() {
    setState(() => _isHovered = false);
    _borderController.stop();
    _borderController.reset();
  }

  void _handleTap() async {
    if (_isPressed) return;
    setState(() => _isPressed = true);
    _borderController.repeat();
    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted) {
      setState(() => _isPressed = false);
      widget.onTap();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _onHoverEnter(),
      onExit: (_) => _onHoverExit(),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: _handleTap,
        child: AnimatedBuilder(
          animation: _borderController,
          builder: (context, child) {
            final isActive = _isHovered || _isPressed;
            return AnimatedScale(
              scale: _isPressed ? 0.97 : 1.0,
              duration: const Duration(milliseconds: 100),
              child: Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: isActive
                      ? SweepGradient(
                          colors: const [
                            AppTheme.bgPrimary,
                            AppTheme.bgPrimary,
                            AppTheme.accentPurple,
                            AppTheme.accentPink,
                            Colors.white,
                            AppTheme.bgPrimary,
                          ],
                          stops: const [0.0, 0.2, 0.4, 0.7, 0.85, 1.0],
                          transform: GradientRotation(
                              _borderController.value * 2 * pi),
                        )
                      : null,
                  color: isActive
                      ? null
                      : AppTheme.accentPurple.withValues(alpha: 0.5),
                  boxShadow: isActive
                      ? [
                          BoxShadow(
                            color: AppTheme.accentPurple
                                .withValues(alpha: 0.45),
                            blurRadius: 22,
                            spreadRadius: 2,
                          ),
                        ]
                      : [
                          BoxShadow(
                            color: AppTheme.accentPurple
                                .withValues(alpha: 0.25),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    gradient: AppTheme.accentGradient,
                    borderRadius: BorderRadius.circular(13.5),
                  ),
                  child: Center(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: isActive ? 1.5 : 0.5,
                      ),
                      child: Text(widget.label),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
