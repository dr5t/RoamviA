import 'dart:ui';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../services/auth_service.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> with TickerProviderStateMixin {
  bool _isLogin = true;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _twoFactorEnabled = false;
  String _selectedCountry = SiteContent.authCountries.first;
  String _selectedRole = 'Traveller';

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  late AnimationController _cardController;
  late Animation<double> _cardSlide;
  late Animation<double> _cardFade;

  late AnimationController _bgController;
  late Animation<double> _bgFloat;

  late AnimationController _glowController;

  @override
  void initState() {
    super.initState();

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _cardSlide = Tween<double>(begin: 60, end: 0).animate(
      CurvedAnimation(parent: _cardController, curve: Curves.easeOutCubic),
    );
    _cardFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
          parent: _cardController,
          curve: const Interval(0.2, 1, curve: Curves.easeOut)),
    );
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
    _bgFloat = Tween<double>(begin: -10, end: 10).animate(
      CurvedAnimation(parent: _bgController, curve: Curves.easeInOut),
    );
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _cardController.forward();
  }

  @override
  void dispose() {
    _cardController.dispose();
    _bgController.dispose();
    _glowController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    _cardController.reset();
    setState(() => _isLogin = !_isLogin);
    _cardController.forward();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _bgFloat,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(0, _bgFloat.value),
                child: Transform.scale(
                  scale: 1.1,
                  child: SizedBox(
                    width: screenWidth,
                    height: screenHeight,
                    child: Image.network(
                      SiteContent.authBgImage,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF1a0533),
                              AppTheme.bgPrimary,
                              const Color(0xFF0a1628),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.3),
                    AppTheme.bgPrimary.withValues(alpha: 0.7),
                    AppTheme.bgPrimary.withValues(alpha: 0.95),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentPurple.withValues(alpha: 0.15),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -80,
            left: -60,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentPink.withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            bottom: 0,
            right: isMobile ? -40 : screenWidth * 0.08,
            child: AnimatedBuilder(
              animation: _bgFloat,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, _bgFloat.value * 0.5),
                  child: Opacity(
                    opacity: isMobile ? 0.06 : 0.08,
                    child: Icon(
                      Icons.hiking,
                      size: isMobile ? 280 : 450,
                      color: Colors.white,
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: screenHeight - MediaQuery.of(context).padding.top,
                ),
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 20 : 40,
                      vertical: isMobile ? 40 : 60,
                    ),
                    child: AnimatedBuilder(
                      animation: _cardController,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(0, _cardSlide.value),
                          child: Opacity(
                            opacity: _cardFade.value,
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.arrow_back_ios,
                                    size: 14,
                                    color: Colors.white.withValues(alpha: 0.5)),
                                const SizedBox(width: 6),
                                Text('Back to Home',
                                    style: TextStyle(
                                        color: Colors.white
                                            .withValues(alpha: 0.5),
                                        fontSize: 14)),
                              ],
                            ),
                          ),
                          const SizedBox(height: 32),
                          _HeroTitle(),
                          const SizedBox(height: 40),
                          _buildAuthCard(isMobile),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuthCard(bool isMobile) {
    return Container(
      width: isMobile ? double.infinity : 460,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
          child: AnimatedBuilder(
            animation: _glowController,
            builder: (context, child) {
              final glowOpacity =
                  0.15 + (_glowController.value * 0.1);
              return Container(
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: AppTheme.accentLavender
                        .withValues(alpha: glowOpacity),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.accentPurple
                          .withValues(alpha: 0.06 + _glowController.value * 0.04),
                      blurRadius: 40,
                      spreadRadius: 5,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 30,
                      offset: const Offset(0, 15),
                    ),
                  ],
                ),
                child: child,
              );
            },
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 24 : 36),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ShaderMask(
                      shaderCallback: (bounds) =>
                          AppTheme.accentGradient.createShader(bounds),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            'assets/images/app_logo.png',
                            height: 48,
                            fit: BoxFit.contain,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildTabToggle(),
                  const SizedBox(height: 28),
                  _AuthField(
                    controller: _emailController,
                    label: SiteContent.authEmailLabel,
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 16),
                  _AuthField(
                    controller: _passwordController,
                    label: SiteContent.authPasswordLabel,
                    icon: Icons.lock_outline,
                    obscure: _obscurePassword,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: AppTheme.textMuted,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: Column(
                      children: [
                        const SizedBox(height: 16),
                        _AuthField(
                          controller: _confirmController,
                          label: SiteContent.authConfirmPasswordLabel,
                          icon: Icons.lock_outline,
                          obscure: _obscureConfirm,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirm
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppTheme.textMuted,
                              size: 20,
                            ),
                            onPressed: () => setState(
                                () => _obscureConfirm = !_obscureConfirm),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _AuthField(
                          controller: _phoneController,
                          label: SiteContent.authPhoneLabel,
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                        ),
                        const SizedBox(height: 16),
                        _buildCountrySelector(),
                        const SizedBox(height: 16),
                        _buildRoleSelector(),
                      ],
                    ),
                    crossFadeState: _isLogin
                        ? CrossFadeState.showFirst
                        : CrossFadeState.showSecond,
                    duration: const Duration(milliseconds: 400),
                  ),
                  const SizedBox(height: 10),
                  if (_isLogin)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: Checkbox(
                                value: _twoFactorEnabled,
                                onChanged: (v) => setState(
                                    () => _twoFactorEnabled = v ?? false),
                                activeColor: AppTheme.accentPurple,
                                side: BorderSide(
                                    color: AppTheme.textMuted, width: 1.5),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4)),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('2FA',
                                style: TextStyle(
                                    color: AppTheme.textMuted, fontSize: 13)),
                          ],
                        ),
                        GestureDetector(
                          onTap: _showForgotPasswordDialog,
                          child: ShaderMask(
                            shaderCallback: (bounds) =>
                                AppTheme.accentGradient.createShader(bounds),
                            child: Text(
                              SiteContent.authForgotPassword,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 24),
                  _GlowButton(
                    label: _isLogin
                        ? SiteContent.authLoginButton
                        : SiteContent.authSignupButton,
                    onTap: () async {
                      final email = _emailController.text.trim();
                      final pass = _passwordController.text;
                      final phone = _phoneController.text.trim();
                      final auth = AuthService();
                      if (email.isEmpty || pass.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
                        return;
                      }

                      bool success = false;
                      if (!_isLogin && phone.isNotEmpty) {
                         success = await auth.signupWithEmail(email, pass, phone);
                         if (success) {
                           _showOtpDialog(phone, auth);
                           return; 
                         }
                      } 
                      
                      else if (!_isLogin) {
                         if (pass != _confirmController.text) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
                            return;
                         }
                         success = await auth.signupWithEmail(email, pass, '');
                      }
                      else {
                         success = await auth.loginWithEmail(email, pass);
                      }

                      if (!mounted) return;
                      if (success) {
                        if (_isLogin && auth.isTfaEnabled) {
                           _showOtpDialog(email, auth);
                        } else {
                           if (!_isLogin && _selectedRole == 'Tourist Guide') {
                             context.push('/guide-onboarding');
                           } else {
                             context.pushReplacement('/');
                           }
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Authentication failed. Check credentials.')));
                      }
                    },
                  ),
                  const SizedBox(height: 24),

                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          SiteContent.authOrDivider,
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: Colors.white.withValues(alpha: 0.08),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _SocialButton(
                          label: SiteContent.authGoogleLabel,
                          icon: Icons.g_mobiledata,
                          color: const Color(0xFFEA4335),
                          onTap: () => _handleSocialLogin('google'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SocialButton(
                          label: SiteContent.authAppleLabel,
                          icon: Icons.apple,
                          color: Colors.white,
                          onTap: () => _handleSocialLogin('apple'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SocialButton(
                          label: SiteContent.authFacebookLabel,
                          icon: Icons.facebook,
                          color: const Color(0xFF1877F2),
                          onTap: () => _handleSocialLogin('facebook'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: GestureDetector(
                      onTap: () => context.push('/terms'),
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Text.rich(
                          TextSpan(
                            text: 'By continuing, you agree to our ',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.35),
                              fontSize: 11,
                              height: 1.5,
                            ),
                            children: [
                              TextSpan(
                                text: 'Terms',
                                style: TextStyle(
                                  color: AppTheme.accentLavender.withValues(alpha: 0.7),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const TextSpan(text: ' & '),
                              WidgetSpan(
                                child: GestureDetector(
                                  onTap: () => context.push('/privacy-policy'),
                                  child: Text(
                                    'Privacy Policy',
                                    style: TextStyle(
                                      color: AppTheme.accentLavender.withValues(alpha: 0.7),
                                      decoration: TextDecoration.underline,
                                      fontSize: 11,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: GestureDetector(
                      onTap: _toggleMode,
                      child: RichText(
                        text: TextSpan(
                          text: _isLogin
                              ? "Don't have an account? "
                              : 'Already have an account? ',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 14,
                          ),
                          children: [
                            TextSpan(
                              text: _isLogin
                                  ? SiteContent.authSignupTab
                                  : SiteContent.authLoginTab,
                              style: const TextStyle(
                                color: AppTheme.accentLavender,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabToggle() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(child: _TabButton(
            label: SiteContent.authLoginTab,
            isActive: _isLogin,
            onTap: () { if (!_isLogin) _toggleMode(); },
          )),
          Expanded(child: _TabButton(
            label: SiteContent.authSignupTab,
            isActive: !_isLogin,
            onTap: () { if (_isLogin) _toggleMode(); },
          )),
        ],
      ),
    );
  }

  Widget _buildCountrySelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(Icons.public, size: 20, color: AppTheme.textMuted),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedCountry,
                dropdownColor: AppTheme.bgCard,
                style: const TextStyle(
                    color: AppTheme.textPrimary, fontSize: 15),
                isExpanded: true,
                icon: Icon(Icons.expand_more,
                    color: AppTheme.textMuted, size: 20),
                items: SiteContent.authCountries.map((c) =>
                    DropdownMenuItem(value: c, child: Text(c))).toList(),
                onChanged: (v) =>
                    setState(() => _selectedCountry = v!),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Icon(Icons.badge_outlined, size: 20, color: AppTheme.textMuted),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedRole,
                dropdownColor: AppTheme.bgCard,
                style: const TextStyle(
                    color: AppTheme.textPrimary, fontSize: 15),
                isExpanded: true,
                icon: Icon(Icons.expand_more,
                    color: AppTheme.textMuted, size: 20),
                items: const [
                  DropdownMenuItem(value: 'Traveller', child: Text('Traveller')),
                  DropdownMenuItem(value: 'Tourist Guide', child: Text('Tourist Guide')),
                ],
                onChanged: (v) =>
                    setState(() => _selectedRole = v!),
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  Future<void> _handleSocialLogin(String provider) async {
    final success = await AuthService().loginWithSocial(provider);
    if (!mounted) return;
    if (success) {
       context.pushReplacement('/');
    }
  }

  void _showForgotPasswordDialog() {
    final emailCtrl = TextEditingController(text: _emailController.text);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Reset Password', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter your email to receive a password reset link.', style: TextStyle(color: AppTheme.textMuted)),
            const SizedBox(height: 16),
            _AuthField(controller: emailCtrl, label: 'Email', icon: Icons.email_outlined),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentPurple),
            onPressed: () async {
              if (emailCtrl.text.isEmpty) return;
              await AuthService().resetPassword(emailCtrl.text);
              if (!mounted) return;
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Reset link sent to ${emailCtrl.text}')));
            },
            child: const Text('Send Reset Link', style: TextStyle(color: Colors.white)),
          ),
        ],
      )
    );
  }

  void _showOtpDialog(String target, AuthService auth) {
    final otpCtrl = TextEditingController();
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Verify OTP', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Enter the 6-digit code sent to $target (hint: 123456)', style: const TextStyle(color: AppTheme.textMuted)),
            const SizedBox(height: 16),
            _AuthField(controller: otpCtrl, label: 'OTP Code', icon: Icons.lock_clock, keyboardType: TextInputType.number),
          ],
        ),
        actions: [
          TextButton(
             onPressed: () {
                AuthService().logout();
                Navigator.pop(ctx);
             }, 
             child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted))
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentPurple),
            onPressed: () async {
              if (otpCtrl.text.isEmpty) return;
              Navigator.pop(ctx); 
              if (!_isLogin && _selectedRole == 'Tourist Guide') {
                 context.push('/guide-onboarding');
              } else {
                 context.pushReplacement('/');
              }
            },
            child: const Text('Verify', style: TextStyle(color: Colors.white)),
          ),
        ],
      )
    );
  }
}
class _HeroTitle extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) =>
              AppTheme.accentGradient.createShader(bounds),
          child: Text(
            SiteContent.authHeroTitle,
            style: TextStyle(
              fontSize: isMobile ? 48 : 68,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.0,
              letterSpacing: -2,
            ),
          ),
        ),
        Text(
          SiteContent.authHeroAccent,
          style: GoogleFonts.dancingScript(
            fontSize: isMobile ? 36 : 52,
            fontWeight: FontWeight.w700,
            color: AppTheme.accentAmber,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          SiteContent.authSubtitle,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.5),
            fontSize: isMobile ? 14 : 16,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}
class _AuthField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  const _AuthField({
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
    this.suffixIcon,
    this.keyboardType,
  });

  @override
  State<_AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<_AuthField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: _focused
            ? AppTheme.accentPurple.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _focused
              ? AppTheme.accentPurple.withValues(alpha: 0.4)
              : Colors.white.withValues(alpha: 0.08),
          width: _focused ? 1.5 : 1,
        ),
        boxShadow: _focused
            ? [
                BoxShadow(
                  color: AppTheme.accentPurple.withValues(alpha: 0.1),
                  blurRadius: 12,
                ),
              ]
            : [],
      ),
      child: TextField(
        controller: widget.controller,
        obscureText: widget.obscure,
        keyboardType: widget.keyboardType,
        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 15),
        onTap: () => setState(() => _focused = true),
        onEditingComplete: () => setState(() => _focused = false),
        decoration: InputDecoration(
          prefixIcon: Icon(widget.icon,
              color: _focused ? AppTheme.accentLavender : AppTheme.textMuted,
              size: 20),
          suffixIcon: widget.suffixIcon,
          hintText: widget.label,
          hintStyle: TextStyle(
            color: AppTheme.textMuted,
            fontSize: 15,
          ),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }
}
class _TabButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          gradient: isActive ? AppTheme.accentGradient : null,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: AppTheme.accentPurple.withValues(alpha: 0.3),
                    blurRadius: 10,
                  ),
                ]
              : [],
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.white : AppTheme.textMuted,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              fontSize: 15,
            ),
          ),
        ),
      ),
    );
  }
}
class _GlowButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;

  const _GlowButton({required this.label, required this.onTap});

  @override
  State<_GlowButton> createState() => _GlowButtonState();
}

class _GlowButtonState extends State<_GlowButton>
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
                          BoxShadow(
                            color: AppTheme.accentPink
                                .withValues(alpha: 0.2),
                            blurRadius: 30,
                            spreadRadius: 1,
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
                        letterSpacing: isActive ? 2 : 0.5,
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

class _SocialButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _SocialButton({
    required this.label,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  State<_SocialButton> createState() => _SocialButtonState();
}

class _SocialButtonState extends State<_SocialButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: _isHovered
                ? widget.color.withValues(alpha: 0.12)
                : Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovered
                  ? widget.color.withValues(alpha: 0.4)
                  : Colors.white.withValues(alpha: 0.08),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(widget.icon, color: widget.color, size: 22),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: TextStyle(
                  color: _isHovered ? widget.color : AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
