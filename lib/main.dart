import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'theme/app_theme.dart';
import 'pages/home_page.dart';
import 'pages/destination_detail.dart';
import 'pages/dashboard_page.dart';
import 'pages/trip_planner_page.dart';
import 'pages/budget_calculator_page.dart';
import 'pages/hidden_gems_page.dart';
import 'pages/chatbot_page.dart';
import 'pages/packing_assistant_page.dart';
import 'pages/offline_mode_page.dart';
import 'pages/emergency_page.dart';
import 'pages/social_page.dart';
import 'pages/price_tracker_page.dart';
import 'pages/crowd_weather_page.dart';
import 'pages/documents_page.dart';
import 'pages/photo_spots_page.dart';
import 'pages/transport_guide_page.dart';
import 'pages/expense_tracker_page.dart';
import 'pages/group_planner_page.dart';
import 'pages/translator_page.dart';
import 'pages/visa_checker_page.dart';
import 'pages/eco_travel_page.dart';
import 'pages/ar_guide_page.dart';
import 'pages/trip_memories_page.dart';
import 'pages/auth_page.dart';
import 'pages/privacy_policy_page.dart';
import 'pages/terms_page.dart';
import 'pages/about_page.dart';
import 'pages/contact_page.dart';
import 'pages/cookie_policy_page.dart';
import 'pages/cancellation_terms_page.dart';
import 'pages/guide_onboarding_page.dart';
import 'pages/guide_dashboard_page.dart';
import 'pages/smart_recommendations_page.dart';
import 'pages/affiliate_page.dart';
import 'pages/custom_trip_builder_page.dart';
import 'pages/luxury_hub_page.dart';
import 'pages/trip_management_page.dart';
import 'pages/ai_assistant_page.dart';
import 'pages/travel_feed_page.dart';
import 'pages/community_hub_page.dart';
import 'pages/safety_alerts_page.dart';
import 'pages/trusted_contacts_page.dart';
import 'pages/smart_tools_hub_page.dart';
import 'pages/price_predictor_page.dart';
import 'pages/currency_converter_page.dart';
import 'pages/photo_spot_finder_page.dart';
import 'pages/affiliate_dashboard_page.dart';
import 'pages/elite_subscription_page.dart';
import 'pages/admin_dashboard_page.dart';
import 'pages/ai_discovery_hub_page.dart';
import 'pages/vr_destination_preview_page.dart';
import 'pages/blockchain_identity_page.dart';
import 'widgets/sos_button.dart';
import 'services/emergency_contact_service.dart';
import 'services/user_preferences_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EmergencyContactService().loadContacts();
  await UserPreferencesService().load();
  runApp(const RoamviAApp());
}

class RoamviAApp extends StatelessWidget {
  const RoamviAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'RoamviA — Discover The World',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      routerConfig: _router,
      builder: (context, child) {
        return Stack(
          children: [
            child ?? const SizedBox.shrink(),
            Positioned(
              bottom: MediaQuery.of(context).size.width < 600 ? 24 : 32,
              right: MediaQuery.of(context).size.width < 600 ? 16 : 24,
              child: SOSButton(
                size: 64,
                onTap: () => _router.push('/emergency?autoStart=true'),
              ),
            ),
          ],
        );
      },
    );
  }
}

final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
    GoRoute(path: '/login', builder: (context, state) => const AuthPage()),
    GoRoute(path: '/luxury', builder: (context, state) => const LuxuryHubPage()),
    GoRoute(path: '/trip-dashboard', builder: (context, state) => const TripManagementPage()),
    GoRoute(path: '/ai-assistant', builder: (context, state) => const AIAssistantPage()),
    GoRoute(path: '/feed', builder: (context, state) => const TravelFeedPage()),
    GoRoute(path: '/community', builder: (context, state) => const CommunityHubPage()),
    GoRoute(path: '/safety-alerts', builder: (context, state) => const SafetyAlertsPage()),
    GoRoute(path: '/trusted-contacts', builder: (context, state) => const TrustedContactsPage()),
    GoRoute(path: '/smart-tools', builder: (context, state) => const SmartToolsHubPage()),
    GoRoute(path: '/packing-assistant', builder: (context, state) => const PackingAssistantPage()),
    GoRoute(path: '/price-predictor', builder: (context, state) => const PricePredictorPage()),
    GoRoute(path: '/currency-converter', builder: (context, state) => const CurrencyConverterPage()),
    GoRoute(path: '/photo-spots', builder: (context, state) => const PhotoSpotFinderPage()),
    GoRoute(path: '/ar-guide', builder: (context, state) => const ARGuidePage()),
    GoRoute(path: '/affiliate-dashboard', builder: (context, state) => const AffiliateDashboardPage()),
    GoRoute(path: '/elite-subscription', builder: (context, state) => const EliteSubscriptionPage()),
    GoRoute(path: '/admin-dashboard', builder: (context, state) => const AdminDashboardPage()),
    GoRoute(
      path: '/ai-discovery',
      builder: (context, state) => const AIDiscoveryHubPage(),
    ),
    GoRoute(
      path: '/vr-preview/:id',
      builder: (context, state) => VRDestinationPreviewPage(
        destinationId: state.pathParameters['id'] ?? 'vr1',
      ),
    ),
    GoRoute(
      path: '/blockchain-identity',
      builder: (context, state) => const BlockchainIdentityPage(),
    ),
    GoRoute(
      path: '/destination/:id',
      builder: (context, state) => DestinationDetailPage(
        destinationId: state.pathParameters['id'] ?? '0',
      ),
    ),
    GoRoute(path: '/dashboard', builder: (context, state) => const DashboardPage()),
    GoRoute(
      path: '/trip-planner',
      builder: (context, state) => TripPlannerPage(
        initialDestination: state.uri.queryParameters['dest'],
      ),
    ),
    GoRoute(path: '/budget-calculator', builder: (context, state) => const BudgetCalculatorPage()),
    GoRoute(path: '/hidden-gems', builder: (context, state) => const HiddenGemsPage()),
    GoRoute(path: '/chatbot', builder: (context, state) => const ChatbotPage()),
    GoRoute(path: '/packing-assistant', builder: (context, state) => const PackingAssistantPage()),
    GoRoute(path: '/offline-mode', builder: (context, state) => const OfflineModePage()),
    GoRoute(
      path: '/emergency',
      builder: (context, state) => EmergencyPage(
        autoStart: state.uri.queryParameters['autoStart'] == 'true',
      ),
    ),
    GoRoute(path: '/social', builder: (context, state) => const SocialPage()),
    GoRoute(path: '/price-tracker', builder: (context, state) => const PriceTrackerPage()),
    GoRoute(path: '/crowd-weather', builder: (context, state) => const CrowdWeatherPage()),
    GoRoute(path: '/documents', builder: (context, state) => const DocumentsPage()),
    GoRoute(path: '/photo-spots', builder: (context, state) => const PhotoSpotsPage()),
    GoRoute(path: '/transport', builder: (context, state) => const TransportGuidePage()),
    GoRoute(path: '/expense-tracker', builder: (context, state) => const ExpenseTrackerPage()),
    GoRoute(path: '/group-planner', builder: (context, state) => const GroupPlannerPage()),
    GoRoute(path: '/translator', builder: (context, state) => const TranslatorPage()),
    GoRoute(path: '/visa-checker', builder: (context, state) => const VisaCheckerPage()),
    GoRoute(path: '/eco-travel', builder: (context, state) => const EcoTravelPage()),
    GoRoute(path: '/ar-guide', builder: (context, state) => const ARGuidePage()),
    GoRoute(path: '/trip-memories', builder: (context, state) => const TripMemoriesPage()),
    GoRoute(path: '/privacy-policy', builder: (context, state) => const PrivacyPolicyPage()),
    GoRoute(path: '/terms', builder: (context, state) => const TermsPage()),
    GoRoute(path: '/about', builder: (context, state) => const AboutPage()),
    GoRoute(path: '/contact', builder: (context, state) => const ContactPage()),
    GoRoute(path: '/cookie-policy', builder: (context, state) => const CookiePolicyPage()),
    GoRoute(path: '/cancellation-terms', builder: (context, state) => const CancellationTermsPage()),
    GoRoute(path: '/guide-onboarding', builder: (context, state) => const GuideOnboardingPage()),
    GoRoute(path: '/guide-dashboard', builder: (context, state) => const GuideDashboardPage()),
    GoRoute(path: '/smart-recommendations', builder: (context, state) => const SmartRecommendationsPage()),
    GoRoute(path: '/affiliate', builder: (context, state) => const AffiliatePage()),
    GoRoute(path: '/travel-wallet', builder: (context, state) => const DocumentsPage()),
    GoRoute(
      path: '/custom-trip-builder',
      builder: (context, state) {
        final itinerary = state.extra as Map<String, dynamic>?;
        return CustomTripBuilderPage(initialItinerary: itinerary);
      },
    ),
  ],
);
