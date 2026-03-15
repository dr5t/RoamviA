import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/ai_recommendation_service.dart';
import '../services/user_preferences_service.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});
  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<_ChatMessage> _messages = [];
  final List<Map<String, String>> _chatHistory = [];
  bool _isTyping = false;

  final List<Map<String, dynamic>> _quickActions = [
    {'icon': Icons.explore, 'label': 'Plan a Trip', 'prompt': 'Help me plan a 5-day trip to Bali within ₹40,000'},
    {'icon': Icons.hotel, 'label': 'Find Hotels', 'prompt': 'Suggest budget-friendly hotels in Goa for couples'},
    {'icon': Icons.restaurant, 'label': 'Food Guide', 'prompt': 'What are the must-try local foods in Rajasthan?'},
    {'icon': Icons.currency_exchange, 'label': 'Currency', 'prompt': 'What is the current INR to USD exchange rate for travel?'},
    {'icon': Icons.flight, 'label': 'Flight Deals', 'prompt': 'When is the cheapest time to fly from Delhi to Bangkok?'},
    {'icon': Icons.tips_and_updates, 'label': 'Travel Tips', 'prompt': 'Give me 5 essential travel safety tips for solo female travelers'},
  ];

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    _messages.add(_ChatMessage(
      text: 'Hey there! 👋 I\'m your AI Travel Assistant powered by Gemini. I know your travel preferences and can help with:\n\n'
          '🗺️ Trip planning & itineraries\n'
          '🏨 Hotel & restaurant recommendations\n'
          '💰 Budget estimates & deals\n'
          '🌍 Destination insights & tips\n'
          '📋 Visa & travel requirements\n\n'
          'What would you like to explore today?',
      isUser: false,
    ));
  }

  Future<void> _sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    setState(() {
      _messages.add(_ChatMessage(text: text.trim(), isUser: true));
      _isTyping = true;
    });
    _controller.clear();
    _scrollToBottom();

    
    _chatHistory.add({'role': 'user', 'text': text.trim()});

    
    await UserPreferencesService().load();
    await UserPreferencesService().addSearch(text.trim());

    try {
      final response = await AIRecommendationService().chat(text.trim(), _chatHistory);
      _chatHistory.add({'role': 'model', 'text': response});

      if (mounted) {
        setState(() {
          _messages.add(_ChatMessage(text: response, isUser: false));
          _isTyping = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add(_ChatMessage(text: 'Sorry, I encountered an error. Please try again! 🔄', isUser: false));
          _isTyping = false;
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Column(children: [
        
        Container(
          padding: EdgeInsets.only(left: hPad, right: hPad, top: 80, bottom: 16),
          decoration: BoxDecoration(
            color: AppTheme.bgSecondary,
            border: Border(bottom: BorderSide(color: AppTheme.borderWhite)),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            GestureDetector(
              onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.arrow_back_ios, size: 16, color: AppTheme.accentLavender),
                const SizedBox(width: 8),
                const Text('Back to Home', style: TextStyle(color: AppTheme.accentLavender)),
              ]),
            ),
            const SizedBox(height: 16),
            Row(children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: AppTheme.accentGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.auto_awesome, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                ShaderMask(
                  shaderCallback: (bounds) => AppTheme.accentGradient.createShader(bounds),
                  child: Text('AI Travel Assistant', style: TextStyle(fontSize: isMobile ? 22 : 28, fontWeight: FontWeight.w800, color: Colors.white)),
                ),
                Row(children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.greenAccent)),
                  const SizedBox(width: 6),
                  const Text('Powered by Gemini AI • Knows your preferences', style: TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                ]),
              ])),
            ]),
          ]),
        ),

        
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 16),
            itemCount: _messages.length + (_isTyping ? 1 : 0),
            itemBuilder: (context, i) {
              if (i == _messages.length && _isTyping) return _buildTypingIndicator();
              return _MessageBubble(message: _messages[i]);
            },
          ),
        ),

        
        if (_messages.length <= 1) Padding(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: SizedBox(
            height: 48,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _quickActions.length,
              itemBuilder: (context, i) {
                final action = _quickActions[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => _sendMessage(action['prompt'] as String),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentPurple.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppTheme.accentLavender.withValues(alpha: 0.2)),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(action['icon'] as IconData, color: AppTheme.accentLavender, size: 16),
                        const SizedBox(width: 6),
                        Text(action['label'] as String, style: const TextStyle(color: AppTheme.accentLavender, fontSize: 13, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                );
              },
            ),
          ),
        ),

        
        Container(
          padding: EdgeInsets.only(left: hPad, right: hPad, top: 12, bottom: MediaQuery.of(context).padding.bottom + 12),
          decoration: BoxDecoration(
            color: AppTheme.bgSecondary,
            border: Border(top: BorderSide(color: AppTheme.borderWhite)),
          ),
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _controller,
                style: const TextStyle(color: Colors.white, fontSize: 15),
                onSubmitted: _sendMessage,
                decoration: InputDecoration(
                  hintText: 'Ask me anything about travel...',
                  hintStyle: const TextStyle(color: AppTheme.textMuted),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: AppTheme.borderWhite)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: const BorderSide(color: AppTheme.accentLavender)),
                  filled: true,
                  fillColor: AppTheme.bgPrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTap: () => _sendMessage(_controller.text),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(gradient: AppTheme.accentGradient, shape: BoxShape.circle),
                child: const Icon(Icons.send, color: Colors.white, size: 20),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(gradient: AppTheme.accentGradient, shape: BoxShape.circle),
          child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: AppTheme.surfaceWhite,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(18), topRight: Radius.circular(18), bottomRight: Radius.circular(18)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            _DotAnimation(delay: 0),
            const SizedBox(width: 4),
            _DotAnimation(delay: 200),
            const SizedBox(width: 4),
            _DotAnimation(delay: 400),
          ]),
        ),
      ]),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;
  _ChatMessage({required this.text, required this.isUser});
}

class _MessageBubble extends StatelessWidget {
  final _ChatMessage message;
  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: message.isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!message.isUser) ...[
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(gradient: AppTheme.accentGradient, shape: BoxShape.circle),
              child: const Icon(Icons.auto_awesome, color: Colors.white, size: 16),
            ),
            const SizedBox(width: 10),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: message.isUser ? AppTheme.accentPurple.withValues(alpha: 0.15) : AppTheme.surfaceWhite,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(message.isUser ? 18 : 4),
                  bottomRight: Radius.circular(message.isUser ? 4 : 18),
                ),
                border: Border.all(color: message.isUser ? AppTheme.accentLavender.withValues(alpha: 0.2) : AppTheme.borderWhite),
              ),
              child: SelectableText(
                message.text,
                style: TextStyle(color: AppTheme.textPrimary, fontSize: 14, height: 1.5),
              ),
            ),
          ),
          if (message.isUser) const SizedBox(width: 10),
        ],
      ),
    );
  }
}

class _DotAnimation extends StatefulWidget {
  final int delay;
  const _DotAnimation({required this.delay});
  @override
  State<_DotAnimation> createState() => _DotAnimationState();
}

class _DotAnimationState extends State<_DotAnimation> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 600))
      ..repeat(reverse: true);
    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) => Container(
        width: 8, height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppTheme.textMuted.withValues(alpha: 0.4 + _controller.value * 0.6),
        ),
      ),
    );
  }
}
