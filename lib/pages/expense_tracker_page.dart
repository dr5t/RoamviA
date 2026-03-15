import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class ExpenseTrackerPage extends StatefulWidget {
  const ExpenseTrackerPage({super.key});

  @override
  State<ExpenseTrackerPage> createState() => _ExpenseTrackerPageState();
}

class _ExpenseTrackerPageState extends State<ExpenseTrackerPage> {
  final List<Map<String, dynamic>> _expenses = [
    {'category': 'Food', 'icon': Icons.restaurant, 'color': AppTheme.accentAmber, 'amount': 1200, 'items': ['Breakfast - ₹200', 'Lunch - ₹450', 'Dinner - ₹350', 'Snacks - ₹200']},
    {'category': 'Transport', 'icon': Icons.directions_car, 'color': AppTheme.accentPurple, 'amount': 800, 'items': ['Auto to Fort - ₹150', 'Scooter rental - ₹400', 'Bus to beach - ₹50', 'Auto back - ₹200']},
    {'category': 'Taxi', 'icon': Icons.local_taxi, 'color': Colors.orange, 'amount': 650, 'items': ['Airport Taxi - ₹500', 'City Trip - ₹150']},
    {'category': 'Shopping', 'icon': Icons.shopping_bag, 'color': AppTheme.accentPink, 'amount': 1500, 'items': ['Souvenirs - ₹500', 'Clothes - ₹700', 'Handicrafts - ₹300']},
    {'category': 'Activities', 'icon': Icons.surfing, 'color': AppTheme.accentSky, 'amount': 2000, 'items': ['Water sports - ₹1200', 'Cruise - ₹800']},
    {'category': 'Stay', 'icon': Icons.hotel, 'color': AppTheme.accentLavender, 'amount': 1800, 'items': ['Hotel (2 nights) - ₹1800']},
  ];

  final TextEditingController _amountController = TextEditingController();
  String _newCategory = 'Food';
  final Set<int> _expanded = {};

  int get _total => _expenses.fold(0, (sum, e) => sum + (e['amount'] as int));

  String _formatCurrency(int amount) {
    return '₹${amount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}';
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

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
                  AppTheme.warmGradient.createShader(bounds),
              child: Text(
                '💳 Expense Tracker',
                style: TextStyle(
                  fontSize: isMobile ? 28 : 40,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Track every rupee spent during your trip',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                TextButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Daily Report Generated & Saved to Documents')),
                    );
                  },
                  icon: const Icon(Icons.picture_as_pdf, color: AppTheme.accentLavender),
                  label: const Text('Daily Report', style: TextStyle(color: AppTheme.accentLavender)),
                ),
              ],
            ),
            const SizedBox(height: 32),

            
            Glassmorphism.blurCard(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Spent',
                          style: TextStyle(
                              color: AppTheme.textSecondary, fontSize: 14)),
                      const SizedBox(height: 8),
                      ShaderMask(
                        shaderCallback: (bounds) =>
                            AppTheme.warmGradient.createShader(bounds),
                        child: Text(
                          _formatCurrency(_total),
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text('${_expenses.length} categories',
                          style: const TextStyle(
                              color: AppTheme.textMuted, fontSize: 13)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: AppTheme.warmGradient,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.receipt_long,
                        color: Colors.white, size: 28),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            
            ..._expenses.asMap().entries.map((entry) {
              final i = entry.key;
              final e = entry.value;
              final isOpen = _expanded.contains(i);
              final percentage = _total > 0 ? (e['amount'] as int) / _total : 0.0;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppTheme.accentPurple.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.accentLavender.withValues(alpha: 0.1),
                  ),
                ),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() {
                        if (isOpen)
                          _expanded.remove(i);
                        else
                          _expanded.add(i);
                      }),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: (e['color'] as Color)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(e['icon'] as IconData,
                                  color: e['color'] as Color, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e['category'] as String,
                                      style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16)),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(3),
                                    child: LinearProgressIndicator(
                                      value: percentage,
                                      backgroundColor:
                                          Colors.white.withValues(alpha: 0.06),
                                      valueColor:
                                          AlwaysStoppedAnimation<Color>(
                                              e['color'] as Color),
                                      minHeight: 4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 14),
                            Text(_formatCurrency(e['amount'] as int),
                                style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 18)),
                            const SizedBox(width: 8),
                            Icon(
                              isOpen
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              color: AppTheme.textMuted,
                              size: 22,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (isOpen)
                      Container(
                        padding: const EdgeInsets.fromLTRB(56, 0, 18, 14),
                        child: Column(
                          children: (e['items'] as List<String>).map((item) {
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: e['color'] as Color,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(item,
                                      style: const TextStyle(
                                          color: AppTheme.textMuted,
                                          fontSize: 14)),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              );
            }),

            
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.accentPurple.withValues(alpha: 0.08),
                    AppTheme.accentPink.withValues(alpha: 0.04),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.accentPurple.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Quick Add Expense',
                      style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600,
                          fontSize: 16)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.borderWhite),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: _newCategory,
                            dropdownColor: AppTheme.bgCard,
                            style: const TextStyle(
                                color: AppTheme.textPrimary, fontSize: 14),
                            items: ['Food', 'Transport', 'Shopping', 'Activities', 'Stay']
                                .map((c) =>
                                    DropdownMenuItem(value: c, child: Text(c)))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _newCategory = v!),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppTheme.borderWhite),
                          ),
                          child: TextField(
                            controller: _amountController,
                            style: const TextStyle(
                                color: AppTheme.textPrimary, fontSize: 14),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              hintText: '₹ Amount',
                              hintStyle: TextStyle(color: AppTheme.textMuted),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () {
                          final amt =
                              int.tryParse(_amountController.text) ?? 0;
                          if (amt > 0) {
                            final idx = _expenses.indexWhere(
                                (e) => e['category'] == _newCategory);
                            if (idx >= 0) {
                              setState(() {
                                _expenses[idx]['amount'] =
                                    (_expenses[idx]['amount'] as int) + amt;
                                (_expenses[idx]['items'] as List<String>)
                                    .add('New item - ₹$amt');
                              });
                            }
                            _amountController.clear();
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            gradient: AppTheme.accentGradient,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.add,
                              color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
