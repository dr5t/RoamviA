import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../widgets/neon_container.dart';
import '../services/roadmap_service.dart';

class BlockchainIdentityPage extends StatefulWidget {
  const BlockchainIdentityPage({super.key});

  @override
  State<BlockchainIdentityPage> createState() => _BlockchainIdentityPageState();
}

class _BlockchainIdentityPageState extends State<BlockchainIdentityPage> {
  final RoadmapService _roadmap = RoadmapService();
  bool _isProcessing = false;

  void _verify() async {
    setState(() => _isProcessing = true);
    await _roadmap.verifyIdentity();
    setState(() => _isProcessing = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        title: const Text('BLOCKCHAIN VAULT', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w900, fontSize: 14)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Center(
              child: NeonContainer(
                glowColor: _roadmap.isIdentityVerified ? Colors.greenAccent.withOpacity(0.3) : AppTheme.accentPurple.withOpacity(0.3),
                padding: const EdgeInsets.all(40),
                borderRadius: 100,
                child: Icon(
                  _roadmap.isIdentityVerified ? Icons.fingerprint : Icons.admin_panel_settings_outlined,
                  size: 80,
                  color: _roadmap.isIdentityVerified ? Colors.greenAccent : AppTheme.accentPurple,
                ),
              ),
            ),
            const SizedBox(height: 32),
            Text(
              _roadmap.isIdentityVerified ? 'IDENTITY VERIFIED' : 'SECURE IDENTITY',
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _roadmap.isIdentityVerified 
                ? 'Your travel documents are secured on the blockchain.'
                : 'Encrypt your documents using decentralized identification.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textMuted),
            ),
            const SizedBox(height: 48),
            
            _buildVaultSection('Digital Passport', 'Status: Synchronized', Icons.assignment_ind),
            const SizedBox(height: 16),
            _buildVaultSection('Global Visa Hub', 'Status: 3 Active Visas', Icons.public),
            const SizedBox(height: 48),

            if (!_roadmap.isIdentityVerified)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _verify,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: _isProcessing 
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text('VERIFY ON BLOCKCHAIN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
              )
            else
              NeonContainer(
                glowColor: Colors.blueAccent.withOpacity(0.2),
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.link, color: Colors.blueAccent, size: 16),
                        SizedBox(width: 8),
                        Text('BLOCKCHAIN HASH', style: TextStyle(color: Colors.blueAccent, fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _roadmap.blockchainHash,
                      style: const TextStyle(color: AppTheme.textMuted, fontSize: 10, fontFamily: 'monospace'),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildVaultSection(String title, String subtitle, IconData icon) {
    return NeonContainer(
      padding: const EdgeInsets.all(20),
      glowColor: Colors.white.withOpacity(0.05),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppTheme.textMuted),
        ],
      ),
    );
  }
}
