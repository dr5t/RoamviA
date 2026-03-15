import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';
import '../services/admin_service.dart';
import '../widgets/neon_container.dart';

class AdminDashboardPage extends StatefulWidget {
  const AdminDashboardPage({super.key});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final AdminService _admin = AdminService();
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      setState(() {
        _searchQuery = "";
        _searchCtrl.clear();
      });
    });
    _admin.addListener(_onServiceUpdate);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    _admin.removeListener(_onServiceUpdate);
    super.dispose();
  }

  void _onServiceUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: ShaderMask(
          shaderCallback: (bounds) => AppTheme.accentGradient.createShader(bounds),
          child: const Text('ADMIN CONSOLE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2)),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppTheme.textPrimary),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.accentPurple,
          unselectedLabelColor: AppTheme.textMuted,
          indicatorColor: AppTheme.accentPurple,
          tabs: const [
            Tab(text: 'Analytics'),
            Tab(text: 'Users'),
            Tab(text: 'Bookings'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAnalyticsTab(hPad),
          _buildUsersTab(hPad),
          _buildBookingsTab(hPad),
        ],
      ),
    );
  }

  Widget _buildAnalyticsTab(double hPad) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildStatsRow(),
          const SizedBox(height: 32),
          _buildRevenueChart(),
          const SizedBox(height: 32),
          _buildTopDestinations(),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(child: _buildSimpleStat('Revenue', '₹${_admin.totalRevenue.toStringAsFixed(0)}', Icons.payments, Colors.greenAccent)),
        const SizedBox(width: 16),
        Expanded(child: _buildSimpleStat('Active Users', _admin.activeUsersCount.toString(), Icons.people, Colors.blueAccent)),
      ],
    );
  }

  Widget _buildSimpleStat(String label, String value, IconData icon, Color color) {
    return NeonContainer(
      padding: const EdgeInsets.all(20),
      glowColor: color.withOpacity(0.15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 16),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildRevenueChart() {
    return NeonContainer(
      padding: const EdgeInsets.all(24),
      glowColor: AppTheme.accentPurple.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Revenue Trend', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                child: const Text('+12.5% ↗', style: TextStyle(color: Colors.greenAccent, fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 150,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(15, (i) {
                final height = (40 + (i * 7)).toDouble();
                final isToday = i == 14;
                return Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    height: height,
                    decoration: BoxDecoration(
                      gradient: isToday ? AppTheme.accentGradient : LinearGradient(colors: [Colors.white.withOpacity(0.05), Colors.white.withOpacity(0.1)]),
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: isToday ? [BoxShadow(color: AppTheme.accentPurple.withOpacity(0.5), blurRadius: 10)] : null,
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 16),
          const Center(child: Text('Last 30 Days Activity', style: TextStyle(color: AppTheme.textMuted, fontSize: 12))),
        ],
      ),
    );
  }

  Widget _buildTopDestinations() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Top Visited Destinations', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        ..._admin.topDestinations.entries.map((entry) => Padding(
          padding: const EdgeInsets.only(bottom: 12.0),
          child: Row(
            children: [
              Expanded(child: Text(entry.key, style: const TextStyle(color: AppTheme.textMuted))),
              Text(entry.value.toString(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              const SizedBox(width: 12),
              SizedBox(
                width: 100,
                child: LinearProgressIndicator(
                  value: entry.value / 150,
                  backgroundColor: Colors.white.withOpacity(0.05),
                  color: AppTheme.accentPurple,
                ),
              ),
            ],
          ),
        )),
      ],
    );
  }

  Widget _buildUsersTab(double hPad) {
    final filteredUsers = _admin.users.where((u) => 
      u['name'].toLowerCase().contains(_searchQuery.toLowerCase()) || 
      u['email'].toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();

    return Column(
      children: [
        _buildSearchBar('Search users by name or email...'),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 12),
            itemCount: filteredUsers.length,
            itemBuilder: (context, i) {
              final user = filteredUsers[i];
              final isBlocked = user['status'] == 'Blocked';
              final isGuide = user['role'] == 'Guide';
              final isVerified = user['status'] == 'Verified';

              return NeonContainer(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                glowColor: isBlocked ? Colors.redAccent.withOpacity(0.1) : isVerified ? Colors.blueAccent.withOpacity(0.1) : null,
                child: Row(
                  children: [
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: isBlocked ? Colors.redAccent.withOpacity(0.2) : AppTheme.accentPurple.withOpacity(0.2),
                          child: Text(user['name'][0], style: TextStyle(color: isBlocked ? Colors.redAccent : Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        if (isVerified)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(color: Colors.blueAccent, shape: BoxShape.circle),
                              child: const Icon(Icons.check, color: Colors.white, size: 10),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(user['name'], style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text('${user['email']} • ${user['role']}', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                          const SizedBox(height: 4),
                          Text('Total Bookings: ${user['totalBookings']}', style: const TextStyle(color: AppTheme.accentPurple, fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: (isBlocked ? Colors.redAccent : isVerified ? Colors.blueAccent : Colors.greenAccent).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(user['status'].toUpperCase(), 
                            style: TextStyle(color: isBlocked ? Colors.redAccent : isVerified ? Colors.blueAccent : Colors.greenAccent, fontSize: 9, fontWeight: FontWeight.w900)),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            if (isGuide && !isVerified)
                              _buildActionButton(Icons.verified_user_outlined, Colors.blueAccent, () => _admin.verifyGuide(user['id'])),
                            const SizedBox(width: 8),
                            _buildActionButton(isBlocked ? Icons.lock_open_rounded : Icons.block_rounded, isBlocked ? Colors.greenAccent : Colors.redAccent, () => _admin.toggleUserBlock(user['id'])),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(String hint) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: NeonContainer(
        padding: EdgeInsets.zero,
        borderRadius: 15,
        glowColor: AppTheme.accentPurple.withOpacity(0.05),
        child: TextField(
          controller: _searchCtrl,
          onChanged: (v) => setState(() => _searchQuery = v),
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppTheme.textMuted, fontSize: 14),
            prefixIcon: const Icon(Icons.search, color: AppTheme.accentPurple),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, Color color, VoidCallback onPressed) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
      ),
    );
  }

  Widget _buildBookingsTab(double hPad) {
    final filteredBookings = _admin.bookings.where((b) => 
      b['item'].toLowerCase().contains(_searchQuery.toLowerCase()) || 
      b['user'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
      b['id'].toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();

    return Column(
      children: [
        _buildSearchBar('Search bookings by ID, item or user...'),
        Expanded(
          child: ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 12),
            itemCount: filteredBookings.length,
            itemBuilder: (context, i) {
              final b = filteredBookings[i];
              final isRefunded = b['status'] == 'Refunded';
              final isPaid = b['status'] == 'Paid' || b['status'] == 'Confirmed';
              final statusColor = isPaid ? Colors.greenAccent : isRefunded ? Colors.orangeAccent : Colors.redAccent;

              return NeonContainer(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(20),
                glowColor: statusColor.withOpacity(0.05),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: AppTheme.accentPurple.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                          child: Text(b['id'], style: const TextStyle(color: AppTheme.accentPurple, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                        ),
                        Row(
                          children: [
                            if (isRefunded)
                              const Padding(
                                padding: EdgeInsets.only(right: 8.0),
                                child: Icon(Icons.history_rounded, color: Colors.orangeAccent, size: 14),
                              ),
                            Text(b['date'], style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
                          ],
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Divider(color: AppTheme.borderWhite, height: 1),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b['item'], style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.person_outline, color: AppTheme.textMuted, size: 14),
                                  const SizedBox(width: 4),
                                  Text(b['user'], style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('₹${b['amount'].toStringAsFixed(0)}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                              child: Text(b['status'].toUpperCase(), style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.w900)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (!isRefunded) ...[
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            _admin.cancelBooking(b['id']);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(Icons.check_circle_outline, color: Colors.white),
                                    const SizedBox(width: 12),
                                    Text('Refund processed for ${b['id']} successfully'),
                                  ],
                                ),
                                backgroundColor: Colors.greenAccent.withOpacity(0.8),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            );
                          },
                          icon: const Icon(Icons.undo_rounded, size: 16),
                          label: const Text('CANCEL & REFUND', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.redAccent,
                            side: BorderSide(color: Colors.redAccent.withOpacity(0.3)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
