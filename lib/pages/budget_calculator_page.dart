import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../config/site_content.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class BudgetCalculatorPage extends StatefulWidget {
  const BudgetCalculatorPage({super.key});

  @override
  State<BudgetCalculatorPage> createState() => _BudgetCalculatorPageState();
}

class _BudgetCalculatorPageState extends State<BudgetCalculatorPage>
    with SingleTickerProviderStateMixin {
  String _destination = SiteContent.plannerDestinations.first;
  int _days = 3;
  int _styleIndex = 0; 
  final List<String> _styles = ['Budget', 'Mid-Range', 'Luxury'];
  bool _calculated = false;
  late AnimationController _animController;
  late Animation<double> _barAnimation;

  int _travelCost = 0;
  int _hotelCost = 0;
  int _foodCost = 0;
  int _transportCost = 0;
  int _emergencyBuffer = 0;
  int _totalCost = 0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _barAnimation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _calculate() {
    final data = SiteContent.budgetData[_destination];
    if (data == null) return;

    setState(() {
      _travelCost = data['travel']![_styleIndex] * _days;
      _hotelCost = data['hotel']![_styleIndex] * _days;
      _foodCost = data['food']![_styleIndex] * _days;
      _transportCost = data['transport']![_styleIndex] * _days;
      _emergencyBuffer = ((_travelCost + _hotelCost + _foodCost + _transportCost) * 0.1).round();
      _totalCost = _travelCost + _hotelCost + _foodCost + _transportCost + _emergencyBuffer;
      _calculated = true;
    });
    _animController.forward(from: 0);
  }

  String _formatCurrency(int amount) {
    return '₹${amount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}';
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
            left: -100,
            bottom: 200,
            child: Container(
              width: 350,
              height: 350,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.accentAmber.withValues(alpha: 0.06),
                    Colors.transparent,
                  ],
                ),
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
                      AppTheme.warmGradient.createShader(bounds),
                  child: Text(
                    '💰 Smart Budget Calculator',
                    style: TextStyle(
                      fontSize: isMobile ? 28 : 40,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Know exactly what your trip will cost before you go',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                const SizedBox(height: 40),

                
                Glassmorphism.blurCard(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      
                      const Text('Destination',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppTheme.borderWhite),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _destination,
                            isExpanded: true,
                            dropdownColor: AppTheme.bgCard,
                            style: const TextStyle(
                                color: AppTheme.textPrimary, fontSize: 16),
                            items: SiteContent.plannerDestinations
                                .map((d) => DropdownMenuItem(
                                    value: d, child: Text(d)))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _destination = v!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Number of Days',
                              style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13)),
                          Row(
                            children: [
                              _MiniButton(Icons.remove, () {
                                if (_days > 1) setState(() => _days--);
                              }),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 16),
                                child: Text('$_days',
                                    style: const TextStyle(
                                        color: AppTheme.textPrimary,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700)),
                              ),
                              _MiniButton(Icons.add, () {
                                if (_days < 15) setState(() => _days++);
                              }),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      
                      const Text('Travel Style',
                          style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w600,
                              fontSize: 13)),
                      const SizedBox(height: 12),
                      Row(
                        children: List.generate(3, (i) {
                          final selected = i == _styleIndex;
                          return Expanded(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _styleIndex = i),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: EdgeInsets.only(
                                    right: i < 2 ? 8 : 0),
                                padding: const EdgeInsets.symmetric(
                                    vertical: 14),
                                decoration: BoxDecoration(
                                  gradient: selected
                                      ? AppTheme.accentGradient
                                      : null,
                                  color: selected
                                      ? null
                                      : AppTheme.surfaceWhite,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? Colors.transparent
                                        : AppTheme.borderWhite,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    _styles[i],
                                    style: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : AppTheme.textSecondary,
                                      fontWeight: selected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 32),

                      Center(
                        child: GestureDetector(
                          onTap: _calculate,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 32, vertical: 16),
                            decoration: BoxDecoration(
                              gradient: AppTheme.warmGradient,
                              borderRadius: BorderRadius.circular(30),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.accentAmber
                                      .withValues(alpha: 0.3),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: const Text(
                              '🧮 Calculate Budget',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                if (_calculated) ...[
                  const SizedBox(height: 40),
                  _buildResults(isMobile),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResults(bool isMobile) {
    final categories = [
      {'label': 'Travel', 'cost': _travelCost, 'icon': Icons.flight, 'color': AppTheme.accentPurple},
      {'label': 'Hotel', 'cost': _hotelCost, 'icon': Icons.hotel, 'color': AppTheme.accentPink},
      {'label': 'Food', 'cost': _foodCost, 'icon': Icons.restaurant, 'color': AppTheme.accentAmber},
      {'label': 'Transport', 'cost': _transportCost, 'icon': Icons.directions_car, 'color': AppTheme.accentLavender},
      {'label': 'Emergency', 'cost': _emergencyBuffer, 'icon': Icons.shield, 'color': AppTheme.accentSky},
    ];

    return AnimatedBuilder(
      animation: _barAnimation,
      builder: (context, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            Glassmorphism.blurCard(
              padding: const EdgeInsets.all(28),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Estimated Budget',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 14)),
                      const SizedBox(height: 8),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppTheme.warmGradient.createShader(bounds),
                        child: Text(
                          _formatCurrency((_totalCost * _barAnimation.value).round()),
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: AppTheme.warmGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.accentAmber.withValues(alpha: 0.3),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.account_balance_wallet,
                        color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            
            ...categories.map((cat) {
              final percentage = _totalCost > 0
                  ? (cat['cost'] as int) / _totalCost
                  : 0.0;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.accentLavender.withValues(alpha: 0.1),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: (cat['color'] as Color)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(cat['icon'] as IconData,
                              color: cat['color'] as Color, size: 20),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(cat['label'] as String,
                              style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16)),
                        ),
                        Text(
                          _formatCurrency(((cat['cost'] as int) * _barAnimation.value).round()),
                          style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: SizedBox(
                        height: 6,
                        child: LinearProgressIndicator(
                          value: percentage * _barAnimation.value,
                          backgroundColor:
                              Colors.white.withValues(alpha: 0.05),
                          valueColor: AlwaysStoppedAnimation<Color>(
                              cat['color'] as Color),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 16),
            Center(
              child: Text(
                '$_destination • $_days days • ${_styles[_styleIndex]} style',
                style: const TextStyle(
                  color: AppTheme.textMuted,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MiniButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MiniButton(this.icon, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppTheme.surfaceWhite,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppTheme.borderWhite),
        ),
        child: Icon(icon, color: AppTheme.accentLavender, size: 18),
      ),
    );
  }
}
