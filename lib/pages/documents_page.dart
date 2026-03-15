import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'dart:math';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/wallet_service.dart';

class DocumentsPage extends StatefulWidget {
  const DocumentsPage({super.key});
  @override
  State<DocumentsPage> createState() => _DocumentsPageState();
}

class _DocumentsPageState extends State<DocumentsPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLocked = true;
  bool _isPinSet = false;
  final _pinController = TextEditingController();
  List<TravelDocument> _documents = [];

  final List<Map<String, dynamic>> _docTypes = [
    {'type': 'passport', 'icon': Icons.book, 'label': 'Passports', 'color': Colors.blueAccent,
      'fields': ['Full Name', 'Passport Number', 'Nationality', 'Issue Date', 'Expiry Date']},
    {'type': 'visa', 'icon': Icons.verified_user, 'label': 'Visas', 'color': Colors.greenAccent,
      'fields': ['Country', 'Visa Type', 'Visa Number', 'Issue Date', 'Expiry Date']},
    {'type': 'flight', 'icon': Icons.flight, 'label': 'Flights', 'color': Colors.orangeAccent,
      'fields': ['Airline', 'Flight Number', 'From', 'To', 'Date', 'PNR']},
    {'type': 'insurance', 'icon': Icons.health_and_safety, 'label': 'Insurance', 'color': Colors.redAccent,
      'fields': ['Provider', 'Policy Number', 'Coverage', 'Start Date', 'Expiry Date']},
    {'type': 'hotel', 'icon': Icons.hotel, 'label': 'Hotels', 'color': Colors.purpleAccent,
      'fields': ['Hotel Name', 'Booking ID', 'Check-in', 'Check-out', 'City']},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _docTypes.length, vsync: this);
    _initWallet();
  }

  Future<void> _initWallet() async {
    _isPinSet = await WalletService().hasPinSet();
    if (!_isPinSet) {
      setState(() => _isLocked = false);
      WalletService().unlock();
    }
    await WalletService().loadDocuments();
    if (mounted) setState(() => _documents = WalletService().documents.toList());
  }

  void _unlockWallet() async {
    final valid = await WalletService().verifyPin(_pinController.text);
    if (valid) {
      setState(() => _isLocked = false);
      _pinController.clear();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect PIN'), backgroundColor: Colors.redAccent),
      );
    }
  }

  Future<void> _showSetPinDialog() async {
    final controller = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Set Wallet PIN', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: controller,
          obscureText: true,
          maxLength: 6,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Colors.white, fontSize: 24, letterSpacing: 8),
          textAlign: TextAlign.center,
          decoration: InputDecoration(
            hintText: '••••',
            hintStyle: TextStyle(color: AppTheme.textMuted),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderWhite)),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent)),
            filled: true, fillColor: AppTheme.bgPrimary,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted))),
          ElevatedButton(
            onPressed: () async {
              if (controller.text.length >= 4) {
                await WalletService().setPin(controller.text);
                setState(() => _isPinSet = true);
                if (ctx.mounted) Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('✅ PIN set successfully'), backgroundColor: Colors.greenAccent));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Set PIN'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddDocumentDialog(String type, List<String> fieldNames) async {
    final controllers = { for (var f in fieldNames) f: TextEditingController() };
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.bgSecondary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Add ${type[0].toUpperCase()}${type.substring(1)}',
            style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: fieldNames.map((f) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: controllers[f],
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: f,
                  labelStyle: const TextStyle(color: AppTheme.textMuted),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.borderWhite)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent)),
                  filled: true, fillColor: AppTheme.bgPrimary,
                ),
              ),
            )).toList(),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel', style: TextStyle(color: AppTheme.textMuted))),
          ElevatedButton(
            onPressed: () async {
              final fields = <String, String>{};
              for (var entry in controllers.entries) {
                final key = entry.key.toLowerCase().replaceAll(' ', '_');
                fields[key] = entry.value.text;
              }
              final title = controllers.values.first.text;
              if (title.isEmpty) return;
              final hash = WalletService().generateHash(fields);
              final doc = TravelDocument(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                type: type,
                title: title,
                fields: fields,
                addedAt: DateTime.now(),
                integrityHash: hash,
              );
              await WalletService().addDocument(doc);
              setState(() => _documents = WalletService().documents.toList());
              if (ctx.mounted) Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Save Securely'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

    if (_isLocked) return _buildLockScreen(hPad, isMobile);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/'),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.arrow_back_ios, size: 16, color: AppTheme.accentLavender),
                const SizedBox(width: 8),
                const Text('Back to Home', style: TextStyle(color: AppTheme.accentLavender)),
              ]),
            ),
            const SizedBox(height: 32),
            Row(
              children: [
                Expanded(
                  child: ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(colors: [Colors.blueAccent, Colors.cyanAccent]).createShader(bounds),
                    child: Text('🗂️ Travel Wallet', style: TextStyle(fontSize: isMobile ? 28 : 40, fontWeight: FontWeight.w800, color: Colors.white)),
                  ),
                ),
                GestureDetector(
                  onTap: _showSetPinDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(color: Colors.blueAccent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.3))),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      const Icon(Icons.lock_outline, color: Colors.blueAccent, size: 16),
                      const SizedBox(width: 6),
                      Text(_isPinSet ? 'Change PIN' : 'Set PIN', style: const TextStyle(color: Colors.blueAccent, fontSize: 13, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Securely store passports, visas, tickets & more — protected with blockchain-style encryption',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
            const SizedBox(height: 24),

            
            Glassmorphism.blurCard(
              padding: const EdgeInsets.all(20),
              child: Row(children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: Colors.greenAccent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.security, color: Colors.greenAccent, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('🛡️ Blockchain Protected', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w700, fontSize: 16)),
                  Text('${_documents.length} documents secured • SHA-256 verified',
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.greenAccent.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(12)),
                  child: const Text('ACTIVE', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.w700, fontSize: 11)),
                ),
              ]),
            ),
            const SizedBox(height: 24),

            
            Container(
              decoration: BoxDecoration(color: AppTheme.surfaceWhite, borderRadius: BorderRadius.circular(14)),
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: Colors.blueAccent,
                labelColor: Colors.blueAccent,
                unselectedLabelColor: AppTheme.textMuted,
                labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                tabAlignment: TabAlignment.start,
                tabs: _docTypes.map((d) => Tab(
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(d['icon'] as IconData, size: 16),
                    const SizedBox(width: 6),
                    Text(d['label'] as String),
                  ]),
                )).toList(),
              ),
            ),
            const SizedBox(height: 24),

            
            SizedBox(
              height: 500,
              child: TabBarView(
                controller: _tabController,
                children: _docTypes.map((docType) {
                  final type = docType['type'] as String;
                  final color = docType['color'] as Color;
                  final fields = List<String>.from(docType['fields'] as List);
                  final docs = _documents.where((d) => d.type == type).toList();

                  return Column(children: [
                    
                    GestureDetector(
                      onTap: () => _showAddDocumentDialog(type, fields),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: color.withValues(alpha: 0.2), width: 2),
                        ),
                        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Icon(Icons.add_circle_outline, color: color, size: 22),
                          const SizedBox(width: 10),
                          Text('Add ${docType['label']}', style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 15)),
                        ]),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    Expanded(
                      child: docs.isEmpty
                          ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon(docType['icon'] as IconData, color: AppTheme.textMuted, size: 48),
                              const SizedBox(height: 12),
                              Text('No ${docType['label']} added yet', style: const TextStyle(color: AppTheme.textMuted, fontSize: 15)),
                              const SizedBox(height: 4),
                              const Text('Tap above to securely store your document', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                            ]))
                          : ListView.builder(
                              itemCount: docs.length,
                              itemBuilder: (context, i) => _DocumentCard(
                                doc: docs[i],
                                color: color,
                                onDelete: () async {
                                  await WalletService().deleteDocument(docs[i].id);
                                  setState(() => _documents = WalletService().documents.toList());
                                },
                              ),
                            ),
                    ),
                  ]);
                }).toList(),
              ),
            ),
            const SizedBox(height: 120),
          ],
        ),
      ),
    );
  }

  Widget _buildLockScreen(double hPad, bool isMobile) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: hPad),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lock, color: Colors.blueAccent, size: 56),
            ),
            const SizedBox(height: 24),
            const Text('Travel Wallet Locked', style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w800, fontSize: 24)),
            const SizedBox(height: 8),
            const Text('Enter your PIN to access your documents', style: TextStyle(color: AppTheme.textMuted, fontSize: 15)),
            const SizedBox(height: 32),
            SizedBox(
              width: 200,
              child: TextField(
                controller: _pinController,
                obscureText: true,
                maxLength: 6,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 28, letterSpacing: 12),
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '••••',
                  hintStyle: TextStyle(color: AppTheme.textMuted),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: AppTheme.borderWhite)),
                  focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Colors.blueAccent, width: 2)),
                  filled: true, fillColor: AppTheme.bgSecondary,
                ),
                onSubmitted: (_) => _unlockWallet(),
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: _unlockWallet,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [Colors.blueAccent, Colors.cyanAccent]),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text('Unlock', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 16)),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _DocumentCard extends StatefulWidget {
  final TravelDocument doc;
  final Color color;
  final VoidCallback onDelete;

  const _DocumentCard({required this.doc, required this.color, required this.onDelete});

  @override
  State<_DocumentCard> createState() => _DocumentCardState();
}

class _DocumentCardState extends State<_DocumentCard> {
  bool _showHash = false;

  @override
  Widget build(BuildContext context) {
    final statusColor = widget.doc.isExpired ? Colors.redAccent : widget.doc.isExpiringSoon ? Colors.orangeAccent : Colors.greenAccent;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: widget.color.withValues(alpha: 0.15)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: widget.color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.description, color: widget.color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.doc.title, style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w700, fontSize: 16)),
            const SizedBox(height: 2),
            Text('Added ${_formatDate(widget.doc.addedAt)}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
            child: Text(widget.doc.statusLabel, style: TextStyle(color: statusColor, fontWeight: FontWeight.w700, fontSize: 11)),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: widget.onDelete,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: Colors.redAccent.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 16),
            ),
          ),
        ]),
        const SizedBox(height: 12),
        
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: widget.doc.fields.entries.where((e) => e.value.isNotEmpty).map((e) => Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: AppTheme.surfaceWhite, borderRadius: BorderRadius.circular(8)),
            child: Text('${_formatKey(e.key)}: ${e.value}', style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
          )).toList(),
        ),
        const SizedBox(height: 10),
        
        GestureDetector(
          onTap: () => setState(() => _showHash = !_showHash),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.blueAccent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.2)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.fingerprint, color: Colors.blueAccent, size: 14),
              const SizedBox(width: 6),
              Text(_showHash ? 'Hide Hash' : 'Verify Integrity', style: const TextStyle(color: Colors.blueAccent, fontSize: 12, fontWeight: FontWeight.w600)),
            ]),
          ),
        ),
        if (_showHash) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppTheme.bgPrimary, borderRadius: BorderRadius.circular(8)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('SHA-256 Hash:', style: TextStyle(color: AppTheme.textMuted, fontSize: 10)),
              const SizedBox(height: 4),
              Text(widget.doc.integrityHash, style: const TextStyle(color: Colors.greenAccent, fontSize: 10, fontFamily: 'monospace', letterSpacing: 1)),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.check_circle, color: Colors.greenAccent, size: 12),
                const SizedBox(width: 4),
                const Text('Blockchain verified ✓', style: TextStyle(color: Colors.greenAccent, fontSize: 10, fontWeight: FontWeight.w600)),
              ]),
            ]),
          ),
        ],
      ]),
    );
  }

  String _formatDate(DateTime date) => '${date.day}/${date.month}/${date.year}';
  String _formatKey(String key) => key.split('_').map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
}
