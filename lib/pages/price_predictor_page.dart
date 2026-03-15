import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../services/smart_tools_service.dart';

class PricePredictorPage extends StatefulWidget {
  const PricePredictorPage({super.key});

  @override
  State<PricePredictorPage> createState() => _PricePredictorPageState();
}

class _PricePredictorPageState extends State<PricePredictorPage> {
  final SmartToolsService _toolsService = SmartToolsService();
  final _fromCtrl = TextEditingController(text: 'Delhi');
  final _toCtrl = TextEditingController(text: 'Dubai');
  
  Map<String, dynamic>? _prediction;
  bool _isLoading = false;

  void _getPrediction() async {
    setState(() => _isLoading = true);
    final result = await _toolsService.getPricePrediction(_fromCtrl.text, _toCtrl.text);
    if (mounted) {
      setState(() {
        _prediction = result;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('Price Predictor', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.bgSecondary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildSearchCard(),
            const SizedBox(height: 32),
            if (_isLoading)
              const Center(child: CircularProgressIndicator(color: AppTheme.accentAmber))
            else if (_prediction != null)
              _buildPredictionResult()
            else
              _buildIntroState(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.bgSecondary,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderWhite),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _fromCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(labelText: 'From', labelStyle: TextStyle(color: AppTheme.textMuted), prefixIcon: Icon(Icons.flight_takeoff, color: AppTheme.textMuted)),
                ),
              ),
              const Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Icon(Icons.swap_horiz, color: AppTheme.textMuted)),
              Expanded(
                child: TextField(
                  controller: _toCtrl,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  decoration: const InputDecoration(labelText: 'To', labelStyle: TextStyle(color: AppTheme.textMuted), prefixIcon: Icon(Icons.flight_land, color: AppTheme.textMuted)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _getPrediction,
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentAmber, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
              child: const Text('Check Price Trend', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPredictionResult() {
    final status = _prediction!['status'];
    final recommendation = _prediction!['recommendation'];
    final color = recommendation == 'BUY NOW' ? Colors.greenAccent : (recommendation == 'WAIT' ? Colors.redAccent : Colors.amberAccent);

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [color.withOpacity(0.1), Colors.transparent], begin: Alignment.topCenter, end: Alignment.bottomCenter),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Column(
            children: [
              Text(recommendation, style: TextStyle(color: color, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 2)),
              const SizedBox(height: 8),
              Text('Confidence Score: ${_prediction!['confidence']}%', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              const SizedBox(height: 24),
              const Icon(Icons.trending_down, color: Colors.greenAccent, size: 48), 
              const SizedBox(height: 24),
              Text(_prediction!['message'], textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 16)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _buildPriceInfo('Lowest this month', '₹12,400'),
        _buildPriceInfo('Highest this month', '₹18,900'),
        _buildPriceInfo('Typical price', '₹15,000'),
      ],
    );
  }

  Widget _buildPriceInfo(String label, String val) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textMuted)),
          Text(val, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildIntroState() {
    return Column(
      children: [
        const SizedBox(height: 60),
        Icon(Icons.insights_rounded, size: 80, color: AppTheme.textMuted.withOpacity(0.3)),
        const SizedBox(height: 24),
        const Text('Save Money with AI', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        const Text('Track flight and hotel prices to get the best deal.', textAlign: TextAlign.center, style: TextStyle(color: AppTheme.textMuted)),
      ],
    );
  }
}
