import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_theme.dart';
import '../utils/responsive.dart';
import '../widgets/navbar.dart';
import '../widgets/footer.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isMobile = Responsive.isMobile(context);
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: AppTheme.bgPrimary,
      body: Stack(
        children: [
          SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 100), 

                
                Container(
                  padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 60),
                  child: Column(
                    children: [
                      Text(
                        'About RoamviA',
                        style: TextStyle(
                          fontSize: isMobile ? 36 : 56,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'We are redefining travel by bringing you the most extraordinary journeys, seamless planning, and unforgettable experiences. RoamviA is your trusted companion for exploring the world like never before.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: isMobile ? 16 : 20,
                          color: AppTheme.textSecondary,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),

                
                Container(
                  padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 60),
                  color: AppTheme.bgSecondary.withOpacity(0.5),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Our Mission',
                              style: TextStyle(
                                fontSize: isMobile ? 28 : 36,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'To empower travelers to discover hidden gems, connect with new cultures, and plan seamless itineraries using the best of human curation and AI technology. Travel should be about the destination and the experience, not the stress of planning.',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppTheme.textSecondary,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

               
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 60),
                  child: GridView.count(
                    crossAxisCount: isMobile ? 1 : 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 30,
                    crossAxisSpacing: 30,
                    childAspectRatio: isMobile ? 2 : 1.5,
                    children: [
                      _buildValueCard(Icons.explore, 'Discovery', 'Find places off the beaten path.'),
                      _buildValueCard(Icons.security, 'Trust', 'Verified reviews and secure bookings.'),
                      _buildValueCard(Icons.flight_takeoff, 'Freedom', 'Travel without boundaries or stress.'),
                    ],
                  ),
                ),

                const FooterWidget(),
              ],
            ),
          ),
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: NavBar(),
          ),
        ],
      ),
    );
  }

  Widget _buildValueCard(IconData icon, String title, String description) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.bgCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderWhite),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppTheme.accentLavender, size: 40),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
