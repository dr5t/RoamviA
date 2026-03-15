import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../theme/glassmorphism.dart';
import '../utils/responsive.dart';

class GroupPlannerPage extends StatefulWidget {
  const GroupPlannerPage({super.key});

  @override
  State<GroupPlannerPage> createState() => _GroupPlannerPageState();
}

class _GroupPlannerPageState extends State<GroupPlannerPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> _members = [
    {'name': 'You', 'avatar': 'Y', 'color': AppTheme.accentPurple, 'spent': 3200},
    {'name': 'Rahul', 'avatar': 'R', 'color': AppTheme.accentPink, 'spent': 2800},
    {'name': 'Sneha', 'avatar': 'S', 'color': AppTheme.accentAmber, 'spent': 1500},
    {'name': 'Amit', 'avatar': 'A', 'color': AppTheme.accentLavender, 'spent': 2100},
  ];

  final List<Map<String, String>> _itinerary = [
    {'day': 'Day 1', 'plan': 'Arrive in Goa → Check-in → Baga Beach'},
    {'day': 'Day 2', 'plan': 'Dudhsagar Falls → Spice Plantation → Night Market'},
    {'day': 'Day 3', 'plan': 'Old Goa Churches → Fontainhas → Sunset Cruise'},
  ];

  final List<Map<String, dynamic>> _polls = [
    {'question': 'Where to eat tonight?', 'options': ['Beach Shack', 'Britto\'s', 'Fisherman\'s Wharf'], 'votes': [3, 1, 0]},
    {'question': 'Activity for tomorrow?', 'options': ['Scuba Diving', 'Kayaking', 'Jet Ski'], 'votes': [2, 2, 0]},
  ];

  final List<Map<String, String>> _messages = [
    {'user': 'Rahul', 'text': 'Reached the airport! 🛬', 'time': '10:30 AM'},
    {'user': 'Sneha', 'text': 'Booking the scooters now!', 'time': '11:00 AM'},
    {'user': 'You', 'text': 'Let\'s meet at the hotel lobby at 12', 'time': '11:15 AM'},
    {'user': 'Amit', 'text': 'Sounds good! 👍', 'time': '11:20 AM'},
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatCurrency(int amount) {
    return '₹${amount.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},')}';
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);
    final totalSpent =
        _members.fold(0, (sum, m) => sum + (m['spent'] as int));

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Column(
        children: [
          
          Padding(
            padding: EdgeInsets.fromLTRB(hPad, 100, hPad, 0),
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
                const SizedBox(height: 24),
                ShaderMask(
                  shaderCallback: (bounds) =>
                      AppTheme.accentGradient.createShader(bounds),
                  child: Text(
                    '👥 Group Trip Planner',
                    style: TextStyle(
                      fontSize: isMobile ? 28 : 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Text('Goa Trip — 4 members',
                    style: TextStyle(color: AppTheme.textSecondary, fontSize: 15)),
                const SizedBox(height: 16),

                
                SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      ..._members.map((m) => Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  m['color'] as Color,
                                  (m['color'] as Color).withValues(alpha: 0.6),
                                ],
                              ),
                              border: Border.all(
                                  color: AppTheme.bgPrimary, width: 2),
                            ),
                            child: Center(
                              child: Text(m['avatar'] as String,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16)),
                            ),
                          )),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.surfaceWhite,
                          border: Border.all(color: AppTheme.borderWhite),
                        ),
                        child: const Icon(Icons.add,
                            color: AppTheme.accentLavender, size: 20),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          
          Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppTheme.accentPurple.withValues(alpha: 0.15),
                ),
              ),
            ),
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.accentLavender,
              unselectedLabelColor: AppTheme.textMuted,
              indicatorColor: AppTheme.accentPurple,
              indicatorWeight: 2.5,
              tabs: const [
                Tab(text: 'Itinerary'),
                Tab(text: 'Expenses'),
                Tab(text: 'Polls'),
                Tab(text: 'Chat'),
              ],
            ),
          ),

          
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                
                ListView(
                  padding: EdgeInsets.all(hPad),
                  children: _itinerary
                      .map((item) => Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppTheme.accentPurple
                                  .withValues(alpha: 0.04),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                  color: AppTheme.accentLavender
                                      .withValues(alpha: 0.1)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 8),
                                  decoration: BoxDecoration(
                                    gradient: AppTheme.accentGradient,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(item['day']!,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13)),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(item['plan']!,
                                      style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontSize: 15)),
                                ),
                              ],
                            ),
                          ))
                      .toList(),
                ),

                
                ListView(
                  padding: EdgeInsets.all(hPad),
                  children: [
                    Glassmorphism.blurCard(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        children: [
                          Text('Total Group Spend',
                              style: const TextStyle(
                                  color: AppTheme.textMuted, fontSize: 13)),
                          const SizedBox(height: 4),
                          ShaderMask(
                            shaderCallback: (bounds) =>
                                AppTheme.warmGradient.createShader(bounds),
                            child: Text(
                              _formatCurrency(totalSpent),
                              style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white),
                            ),
                          ),
                          Text(
                              '${_formatCurrency((totalSpent / _members.length).round())} per person',
                              style: const TextStyle(
                                  color: AppTheme.textMuted, fontSize: 13)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._members.map((m) {
                      final perPerson =
                          (totalSpent / _members.length).round();
                      final diff = (m['spent'] as int) - perPerson;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.accentPurple
                              .withValues(alpha: 0.04),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                              color: AppTheme.accentLavender
                                  .withValues(alpha: 0.1)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    m['color'] as Color,
                                    (m['color'] as Color)
                                        .withValues(alpha: 0.6),
                                  ],
                                ),
                              ),
                              child: Center(
                                child: Text(m['avatar'] as String,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(m['name'] as String,
                                      style: const TextStyle(
                                          color: AppTheme.textPrimary,
                                          fontWeight: FontWeight.w600)),
                                  Text(
                                      'Spent: ${_formatCurrency(m['spent'] as int)}',
                                      style: const TextStyle(
                                          color: AppTheme.textMuted,
                                          fontSize: 13)),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: (diff > 0
                                        ? Colors.greenAccent
                                        : Colors.redAccent)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                diff > 0
                                    ? 'Gets back ₹$diff'
                                    : 'Owes ₹${diff.abs()}',
                                style: TextStyle(
                                  color: diff > 0
                                      ? Colors.greenAccent
                                      : Colors.redAccent,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),

                
                ListView(
                  padding: EdgeInsets.all(hPad),
                  children: _polls.asMap().entries.map((entry) {
                    final poll = entry.value;
                    final options = poll['options'] as List<String>;
                    final votes = poll['votes'] as List<int>;
                    final totalVotes =
                        votes.fold(0, (sum, v) => sum + v);

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppTheme.accentPurple
                            .withValues(alpha: 0.04),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: AppTheme.accentLavender
                                .withValues(alpha: 0.1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(poll['question'] as String,
                              style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16)),
                          const SizedBox(height: 14),
                          ...options.asMap().entries.map((opt) {
                            final pct = totalVotes > 0
                                ? votes[opt.key] / totalVotes
                                : 0.0;
                            final isWinning = votes[opt.key] ==
                                votes.reduce((a, b) => a > b ? a : b);
                            return GestureDetector(
                              onTap: () {
                                setState(() {
                                  _polls[entry.key]['votes']
                                          [opt.key] =
                                      votes[opt.key] + 1;
                                });
                              },
                              child: Container(
                                margin:
                                    const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 12),
                                decoration: BoxDecoration(
                                  color: isWinning
                                      ? AppTheme.accentPurple
                                          .withValues(alpha: 0.08)
                                      : AppTheme.surfaceWhite,
                                  borderRadius:
                                      BorderRadius.circular(10),
                                  border: Border.all(
                                    color: isWinning
                                        ? AppTheme.accentPurple
                                            .withValues(alpha: 0.3)
                                        : AppTheme.borderWhite,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(opt.value,
                                          style: const TextStyle(
                                              color:
                                                  AppTheme.textPrimary,
                                              fontSize: 14)),
                                    ),
                                    Text(
                                        '${(pct * 100).round()}%',
                                        style: const TextStyle(
                                            color:
                                                AppTheme.accentLavender,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13)),
                                  ],
                                ),
                              ),
                            );
                          }),
                          Text('$totalVotes votes',
                              style: const TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 12)),
                        ],
                      ),
                    );
                  }).toList(),
                ),

                
                Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.all(hPad),
                        children: _messages.map((msg) {
                          final isMe = msg['user'] == 'You';
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              mainAxisAlignment: isMe
                                  ? MainAxisAlignment.end
                                  : MainAxisAlignment.start,
                              children: [
                                if (!isMe) ...[
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: AppTheme.accentGradient,
                                    ),
                                    child: Center(
                                      child: Text(
                                          msg['user']![0],
                                          style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight:
                                                  FontWeight.w700,
                                              fontSize: 13)),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                ],
                                Flexible(
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: isMe
                                          ? AppTheme.accentPurple
                                              .withValues(alpha: 0.2)
                                          : AppTheme.surfaceWhite,
                                      borderRadius:
                                          BorderRadius.circular(14),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (!isMe)
                                          Padding(
                                            padding:
                                                const EdgeInsets.only(
                                                    bottom: 4),
                                            child: Text(msg['user']!,
                                                style: const TextStyle(
                                                    color: AppTheme
                                                        .accentLavender,
                                                    fontWeight:
                                                        FontWeight.w600,
                                                    fontSize: 12)),
                                          ),
                                        Text(msg['text']!,
                                            style: TextStyle(
                                                color: Colors.white
                                                    .withValues(
                                                        alpha: 0.8),
                                                fontSize: 14)),
                                        const SizedBox(height: 4),
                                        Text(msg['time']!,
                                            style: const TextStyle(
                                                color:
                                                    AppTheme.textMuted,
                                                fontSize: 11)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 20),
                      decoration: BoxDecoration(
                        color: AppTheme.bgSecondary,
                        border: Border(
                          top: BorderSide(
                              color: AppTheme.accentPurple
                                  .withValues(alpha: 0.1)),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 18),
                              decoration: BoxDecoration(
                                color:
                                    Colors.white.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(25),
                                border: Border.all(
                                    color: AppTheme.borderWhite),
                              ),
                              child: const TextField(
                                style: TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 14),
                                decoration: InputDecoration(
                                  hintText: 'Type a message...',
                                  hintStyle: TextStyle(
                                      color: AppTheme.textMuted),
                                  border: InputBorder.none,
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 12),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: AppTheme.accentGradient,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Icon(Icons.send_rounded,
                                color: Colors.white, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
