import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import 'glow_button.dart';

class FooterWidget extends StatelessWidget {
  const FooterWidget({super.key});
  static const Map<String, String> _linkRoutes = {
    'About Us': '/about',
    'Careers': '/',
    'Press': '/',
    'Blog': '/social',
    'Help Center': '/chatbot',
    'Safety': '/emergency',
    'Cancellation Terms': '/cancellation-terms',
    'Crowd & Weather': '/crowd-weather',
    'Privacy Policy': '/privacy-policy',
    'Terms of Service': '/terms',
    'Cookie Policy': '/cookie-policy',
  };

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Responsive.horizontalPadding(context),
        vertical: 60,
      ),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        border: Border(
          top: BorderSide(
            color: AppTheme.accentPurple.withValues(alpha: 0.15),
          ),
        ),
      ),
      child: Column(
        children: [
          const QueryFormWidget(),
          const SizedBox(height: 60),
          isMobile ? _buildMobileFooter(context) : _buildDesktopFooter(context),
          const SizedBox(height: 40),
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  AppTheme.accentPurple.withValues(alpha: 0.2),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  SiteContent.footerCopyright,
                  style: const TextStyle(
                    color: AppTheme.textMuted,
                    fontSize: 13,
                  ),
                ),
              ),
              if (!isMobile)
                Row(
                  children: [
                    _SocialIcon(Icons.language, onTap: () => _launchExternalUrl('https://roamvia.app')),
                    _SocialIcon(Icons.share, onTap: () => _handleShare(context)),
                    _SocialIcon(Icons.chat_bubble_outline, onTap: () => context.push('/contact')),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopFooter(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () => context.go('/'),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/app_logo.png',
                        height: 28,
                        fit: BoxFit.contain,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                SiteContent.footerTagline,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 15,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 40),
        Expanded(
            child: _FooterColumn(
                title: 'Quick Links',
                items: SiteContent.footerQuickLinks,
                linkRoutes: _linkRoutes)),
        Expanded(
            child: _FooterColumn(
                title: 'Support',
                items: SiteContent.footerSupportLinks,
                linkRoutes: _linkRoutes)),
        Expanded(
            child: _FooterColumn(
                title: 'Legal',
                items: SiteContent.footerLegalLinks,
                linkRoutes: _linkRoutes)),
      ],
    );
  }

  Widget _buildMobileFooter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        GestureDetector(
          onTap: () => context.go('/'),
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Row(
              children: [
                Image.asset(
                  'assets/images/app_logo.png',
                  height: 32,
                  fit: BoxFit.contain,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          SiteContent.footerTagline,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 14,
            height: 1.6,
          ),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 24,
          runSpacing: 12,
          alignment: WrapAlignment.center,
          children: [
            ...SiteContent.footerQuickLinks,
            ...SiteContent.footerSupportLinks,
            ...SiteContent.footerLegalLinks,
          ]
              .map((item) => GestureDetector(
                    onTap: () {
                      final route = _linkRoutes[item] ?? '/';
                      context.push(route);
                    },
                    child: MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: Text(
                        item,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ))
              .toList(),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _SocialIcon(Icons.language, onTap: () => _launchExternalUrl('https://roamvia.app')),
            _SocialIcon(Icons.share, onTap: () => _handleShare(context)),
            _SocialIcon(Icons.chat_bubble_outline, onTap: () => context.push('/contact')),
          ],
        ),
      ],
    );
  }
}

class _FooterColumn extends StatelessWidget {
  final String title;
  final List<String> items;
  final Map<String, String> linkRoutes;

  const _FooterColumn({
    required this.title,
    required this.items,
    required this.linkRoutes,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 16),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _FooterLink(
              text: item,
              route: linkRoutes[item] ?? '/',
            ),
          ),
        ),
      ],
    );
  }
}

class _FooterLink extends StatefulWidget {
  final String text;
  final String route;

  const _FooterLink({required this.text, required this.route});

  @override
  State<_FooterLink> createState() => _FooterLinkState();
}

class _FooterLinkState extends State<_FooterLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push(widget.route),
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: SystemMouseCursors.click,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            color:
                _isHovered ? AppTheme.accentLavender : AppTheme.textMuted,
            fontSize: 14,
          ),
          child: Text(widget.text),
        ),
      ),
    );
  }
}

class _SocialIcon extends StatefulWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _SocialIcon(this.icon, {required this.onTap});

  @override
  State<_SocialIcon> createState() => _SocialIconState();
}

class _SocialIconState extends State<_SocialIcon> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _isHovered
                ? AppTheme.accentPurple.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isHovered
                  ? AppTheme.accentPurple.withValues(alpha: 0.4)
                  : AppTheme.accentLavender.withValues(alpha: 0.1),
            ),
          ),
          child: Icon(
            widget.icon,
            color: _isHovered ? AppTheme.accentLavender : AppTheme.textMuted,
            size: 20,
          ),
        ),
      ),
    );
  }
}

class QueryFormWidget extends StatefulWidget {
  const QueryFormWidget({super.key});

  @override
  State<QueryFormWidget> createState() => _QueryFormWidgetState();
}

class _QueryFormWidgetState extends State<QueryFormWidget> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _queryController = TextEditingController();

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text;
      final mobile = _mobileController.text;
      final email = _emailController.text;
      final query = _queryController.text;

      final subject = Uri.encodeComponent('New Query from RoamviA: $name');
      final body = Uri.encodeComponent(
          'Name: $name\nMobile: $mobile\nEmail: $email\n\nQuery:\n$query');

      final url = Uri.parse('mailto:tiwarishaurya395@gmail.com?subject=$subject&body=$body');

      try {
        if (await canLaunchUrl(url)) {
          await launchUrl(url);
          _nameController.clear();
          _mobileController.clear();
          _emailController.clear();
          _queryController.clear();

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Opening your email client...'),
                backgroundColor: AppTheme.accentPurple,
              ),
            );
          }
        } else {
          throw 'Could not launch email client.';
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Could not send email automatically. Please email tiwarishaurya395@gmail.com directly.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _queryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 800),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.accentPurple.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.accentPurple.withOpacity(0.05),
            blurRadius: 20,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            const Text(
              'Have a Query?',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Fill out the form below and we will get back to you.',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _nameController,
                    label: 'Name',
                    icon: Icons.person_outline,
                    validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  child: _buildTextField(
                    controller: _mobileController,
                    label: 'Mobile No.',
                    icon: Icons.phone_android,
                    keyboardType: TextInputType.phone,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Required';
                      final digits = val.replaceAll(RegExp(r'\D'), '');
                      if (digits.length != 10) return 'Must be 10 digits';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    validator: (val) {
                      if (val == null || val.isEmpty) return 'Required';
                      if (!val.contains('@')) return 'Invalid email';
                      return null;
                    },
                  ),
                ),
                Responsive.isMobile(context)
                    ? const SizedBox.shrink()
                    : const Expanded(child: SizedBox.shrink()),
              ],
            ),
            const SizedBox(height: 24),
            _buildTextField(
              controller: _queryController,
              label: 'Your Query',
              icon: Icons.message_outlined,
              maxLines: 4,
              validator: (val) => val == null || val.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 32),
            GlowButton(
              text: 'Submit Query',
              onPressed: _submitForm,
              width: 220,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: AppTheme.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppTheme.textMuted),
        prefixIcon: Padding(
          padding: EdgeInsets.only(bottom: maxLines > 1 ? 60 : 0),
          child: Icon(icon, color: AppTheme.accentLavender),
        ),
        filled: true,
        fillColor: AppTheme.bgPrimary,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.borderWhite),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.borderWhite),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.accentPurple.withOpacity(0.5), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
      ),
    );
  }
}

void _handleShare(BuildContext context) {
  final box = context.findRenderObject() as RenderBox?;
  Share.share(
    'Ready for an extraordinary journey? Check out RoamviA: https://roamvia.app',
    subject: 'Explore the World with RoamviA',
    sharePositionOrigin: box != null
        ? box.localToGlobal(Offset.zero) & box.size
        : null,
  );
}

Future<void> _launchExternalUrl(String urlString) async {
  final url = Uri.parse(urlString);
  if (await canLaunchUrl(url)) {
    await launchUrl(url, mode: LaunchMode.externalApplication);
  }
}
