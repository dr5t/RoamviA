import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class TranslatorPage extends StatefulWidget {
  const TranslatorPage({super.key});

  @override
  State<TranslatorPage> createState() => _TranslatorPageState();
}

class _TranslatorPageState extends State<TranslatorPage> {
  String _selectedLanguage = 'Hindi';
  final TextEditingController _inputController = TextEditingController();
  String? _translatedText;

  List<String> get _languages => SiteContent.translatorPhrases.keys.toList();

  void _translate() {
    final input = _inputController.text.toLowerCase().trim();
    if (input.isEmpty) return;

    final phrases = SiteContent.translatorPhrases[_selectedLanguage] ?? [];
    final match = phrases.firstWhere(
      (p) => p['phrase']!.toLowerCase().contains(input) || input.contains(p['phrase']!.toLowerCase()),
      orElse: () => {},
    );

    setState(() {
      if (match.isNotEmpty) {
        _translatedText =
            '${match['translation']}\n\n🔊 Pronunciation: ${match['pronunciation']}';
      } else {
        _translatedText =
            '🤔 Exact translation not found.\nTry common phrases like: Hello, Thank you, How much?, Help!';
      }
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);
    final phrases = SiteContent.translatorPhrases[_selectedLanguage] ?? [];

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SingleChildScrollView(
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
                '🌐 Local Language Translator',
                style: TextStyle(
                  fontSize: isMobile ? 28 : 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Communicate anywhere — instant translations & pronunciation guide',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
            ),
            const SizedBox(height: 32),

            
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _languages.map((lang) {
                  final selected = lang == _selectedLanguage;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedLanguage = lang),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 18, vertical: 10),
                        decoration: BoxDecoration(
                          gradient:
                              selected ? AppTheme.accentGradient : null,
                          color: selected ? null : AppTheme.surfaceWhite,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? Colors.transparent
                                : AppTheme.borderWhite,
                          ),
                        ),
                        child: Text(
                          lang,
                          style: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppTheme.textSecondary,
                            fontWeight:
                                selected ? FontWeight.w600 : FontWeight.w400,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),

            
            Glassmorphism.blurCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.translate,
                          color: AppTheme.accentPurple, size: 20),
                      const SizedBox(width: 8),
                      const Text('Type in English',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                      const Spacer(),
                      Text('→ $_selectedLanguage',
                          style: const TextStyle(
                              color: AppTheme.accentAmber,
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.borderWhite),
                          ),
                          child: TextField(
                            controller: _inputController,
                            style: const TextStyle(
                                color: AppTheme.textPrimary, fontSize: 16),
                            decoration: const InputDecoration(
                              hintText: 'e.g. Hello, Thank you, Help...',
                              hintStyle: TextStyle(color: AppTheme.textMuted),
                              border: InputBorder.none,
                              contentPadding:
                                  EdgeInsets.symmetric(vertical: 14),
                            ),
                            onSubmitted: (_) => _translate(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: _translate,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            gradient: AppTheme.accentGradient,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.translate,
                              color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                  if (_translatedText != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.accentPurple.withValues(alpha: 0.1),
                            AppTheme.accentPink.withValues(alpha: 0.05),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: AppTheme.accentPurple
                                .withValues(alpha: 0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _translatedText!,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 18,
                              height: 1.6,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceWhite,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.volume_up,
                                        size: 16,
                                        color: AppTheme.accentLavender),
                                    const SizedBox(width: 6),
                                    const Text('Listen',
                                        style: TextStyle(
                                            color: AppTheme.accentLavender,
                                            fontSize: 13)),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceWhite,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.copy,
                                        size: 16,
                                        color: AppTheme.accentLavender),
                                    const SizedBox(width: 6),
                                    const Text('Copy',
                                        style: TextStyle(
                                            color: AppTheme.accentLavender,
                                            fontSize: 13)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 32),

            
            Row(
              children: [
                ShaderMask(
                  shaderCallback: (bounds) =>
                      AppTheme.warmGradient.createShader(bounds),
                  child: const Icon(Icons.auto_awesome,
                      size: 20, color: Colors.white),
                ),
                const SizedBox(width: 10),
                Text('Essential $_selectedLanguage Phrases',
                    style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 18)),
              ],
            ),
            const SizedBox(height: 16),

            ...phrases.map((p) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.accentPurple.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: AppTheme.accentLavender.withValues(alpha: 0.1)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p['phrase']!,
                                style: const TextStyle(
                                    color: AppTheme.textMuted,
                                    fontSize: 13)),
                            const SizedBox(height: 4),
                            Text(p['translation']!,
                                style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.mic,
                                    size: 14, color: AppTheme.accentAmber),
                                const SizedBox(width: 4),
                                Text(p['pronunciation']!,
                                    style: const TextStyle(
                                        color: AppTheme.accentAmber,
                                        fontStyle: FontStyle.italic,
                                        fontSize: 14)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceWhite,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.volume_up,
                            color: AppTheme.accentLavender, size: 20),
                      ),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
