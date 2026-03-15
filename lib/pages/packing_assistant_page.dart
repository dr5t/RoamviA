import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../services/smart_tools_service.dart';

class PackingAssistantPage extends StatefulWidget {
  const PackingAssistantPage({super.key});

  @override
  State<PackingAssistantPage> createState() => _PackingAssistantPageState();
}

class _PackingAssistantPageState extends State<PackingAssistantPage> {
  final SmartToolsService _toolsService = SmartToolsService();
  final _destCtrl = TextEditingController();
  String _weather = 'Moderate';
  String _tripType = 'Leisure';
  
  Map<String, List<String>>? _packingList;
  bool _isGenerating = false;
  final Set<String> _checkedItems = {};

  void _generateList() async {
    if (_destCtrl.text.isEmpty) return;
    
    setState(() => _isGenerating = true);
    final list = await _toolsService.generatePackingList(
      destination: _destCtrl.text,
      weather: _weather,
      tripType: _tripType,
    );
    
    if (mounted) {
      setState(() {
        _packingList = list;
        _isGenerating = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('AI Packing Assistant', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.bgSecondary,
        elevation: 0,
      ),
      body: _packingList == null ? _buildInputForm() : _buildChecklist(),
    );
  }

  Widget _buildInputForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Where are you going?', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          TextField(
            controller: _destCtrl,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'e.g., Manali, Paris, Tokyo',
              hintStyle: const TextStyle(color: AppTheme.textMuted),
              filled: true,
              fillColor: AppTheme.bgSecondary,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 32),
          const Text('Weather Conditions', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildChoiceChip(['Cold', 'Moderate', 'Hot', 'Rainy'], _weather, (v) => setState(() => _weather = v)),
          const SizedBox(height: 32),
          const Text('Trip Type', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildChoiceChip(['Leisure', 'Business', 'Adventure', 'Luxury'], _tripType, (v) => setState(() => _tripType = v)),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isGenerating ? null : _generateList,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentLavender,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: _isGenerating 
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Generate Packing List', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklist() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: _packingList!.entries.map((category) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(category.key, style: const TextStyle(color: AppTheme.accentLavender, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                  ...category.value.map((item) {
                    final isChecked = _checkedItems.contains(item);
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: AppTheme.bgSecondary,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isChecked ? AppTheme.accentLavender.withOpacity(0.3) : AppTheme.borderWhite),
                      ),
                      child: CheckboxListTile(
                        value: isChecked,
                        onChanged: (v) {
                          setState(() {
                            if (v!) _checkedItems.add(item);
                            else _checkedItems.remove(item);
                          });
                        },
                        title: Text(item, style: TextStyle(color: isChecked ? AppTheme.textMuted : Colors.white, decoration: isChecked ? TextDecoration.lineThrough : null)),
                        activeColor: AppTheme.accentLavender,
                        checkColor: Colors.white,
                      ),
                    );
                  }),
                ],
              );
            }).toList(),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: const BoxDecoration(color: AppTheme.bgSecondary),
          child: Row(
            children: [
              Expanded(
                child: TextButton(onPressed: () => setState(() => _packingList = null), child: const Text('New Trip', style: TextStyle(color: AppTheme.textMuted))),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentLavender, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text('Save & Done', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChoiceChip(List<String> options, String current, Function(String) onSelected) {
    return Wrap(
      spacing: 12,
      children: options.map((opt) {
        final isSelected = current == opt;
        return ChoiceChip(
          label: Text(opt),
          selected: isSelected,
          onSelected: (v) => onSelected(opt),
          backgroundColor: AppTheme.bgSecondary,
          selectedColor: AppTheme.accentLavender.withOpacity(0.2),
          labelStyle: TextStyle(color: isSelected ? AppTheme.accentLavender : Colors.white, fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal),
          side: BorderSide(color: isSelected ? AppTheme.accentLavender : AppTheme.borderWhite),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        );
      }).toList(),
    );
  }
}
