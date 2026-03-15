import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../services/smart_tools_service.dart';

class CurrencyConverterPage extends StatefulWidget {
  const CurrencyConverterPage({super.key});

  @override
  State<CurrencyConverterPage> createState() => _CurrencyConverterPageState();
}

class _CurrencyConverterPageState extends State<CurrencyConverterPage> {
  final SmartToolsService _toolsService = SmartToolsService();
  final _amountCtrl = TextEditingController(text: '1000');
  String _from = 'INR';
  String _to = 'USD';
  double _result = 0;

  final List<String> _currencies = ['INR', 'USD', 'EUR', 'GBP', 'AED'];

  @override
  void initState() {
    super.initState();
    _convert();
  }

  void _convert() {
    final amount = double.tryParse(_amountCtrl.text) ?? 0;
    setState(() {
      _result = _toolsService.convertCurrency(amount, _from, _to);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Currency Converter', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.bgSecondary,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: AppTheme.bgSecondary,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppTheme.borderWhite),
              ),
              child: Column(
                children: [
                  const Text('Result', style: TextStyle(color: AppTheme.textMuted, fontSize: 14)),
                  const SizedBox(height: 8),
                  Text('${_result.toStringAsFixed(2)} $_to', style: const TextStyle(color: AppTheme.accentPurple, fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  const SizedBox(height: 32),
                  _buildConverterInput(),
                ],
              ),
            ),
            const SizedBox(height: 48),
            _buildPopularRates(),
          ],
        ),
      ),
    );
  }

  Widget _buildConverterInput() {
    return Column(
      children: [
        TextField(
          controller: _amountCtrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontSize: 18),
          onChanged: (_) => _convert(),
          decoration: InputDecoration(
            labelText: 'Amount',
            labelStyle: const TextStyle(color: AppTheme.textMuted),
            prefixIcon: const Icon(Icons.account_balance_wallet_outlined, color: AppTheme.textMuted),
            filled: true,
            fillColor: AppTheme.bgPrimary,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(child: _buildCurrencyDropdown(_from, (v) { setState(() => _from = v!); _convert(); })),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: Icon(Icons.sync_alt_rounded, color: AppTheme.accentPurple)),
            Expanded(child: _buildCurrencyDropdown(_to, (v) { setState(() => _to = v!); _convert(); })),
          ],
        ),
      ],
    );
  }

  Widget _buildCurrencyDropdown(String val, Function(String?) onChange) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(color: AppTheme.bgPrimary, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppTheme.borderWhite)),
      child: DropdownButton<String>(
        value: val,
        isExpanded: true,
        underline: const SizedBox(),
        dropdownColor: AppTheme.bgSecondary,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        items: _currencies.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: onChange,
      ),
    );
  }

  Widget _buildPopularRates() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Popular Exchanges (Mock)', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        _buildRateRow('1 USD', '₹83.50'),
        _buildRateRow('1 EUR', '₹90.20'),
        _buildRateRow('1 GBP', '₹105.80'),
      ],
    );
  }

  Widget _buildRateRow(String left, String right) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(left, style: const TextStyle(color: AppTheme.textMuted)),
          Text(right, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
