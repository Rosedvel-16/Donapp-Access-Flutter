import 'package:go_router/go_router.dart';import '../screens/auth/auth_screens.dart';
import '../screens/auth/register_screens.dart';
import '../screens/client/client_profile_screens.dart';
import '../screens/client/client_screens.dart';
import '../screens/client/map_screen.dart';
import '../screens/merchant/merchant_screens.dart';
import '../services/auth_service.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  redirect: (context, state) {
    final loggedIn = AuthService.instance.isLoggedIn;
    final loc = state.matchedLocation;
    if (!loggedIn && loc.startsWith('/client')) return '/login';
    if (!loggedIn && loc.startsWith('/merchant')) return '/login';
    if (loggedIn && (loc == '/login' || loc == '/')) return null;
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, __) => const WelcomeScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/role-selection', builder: (_, __) => const RoleSelectionScreen()),
    GoRoute(path: '/register-user', builder: (_, __) => const RegisterUserScreen()),
    GoRoute(path: '/register-seller', builder: (_, __) => const RegisterSellerScreen()),

    ShellRoute(
      builder: (_, __, child) => ClientShell(child: child),
      routes: [
        GoRoute(path: '/client', builder: (_, __) => const ClientHomeScreen()),
        GoRoute(path: '/client/search', builder: (_, __) => const ClientSearchScreen()),
        GoRoute(path: '/client/offers', builder: (_, __) => const ClientOffersScreen()),
        GoRoute(path: '/client/profile', builder: (_, __) => const ClientProfileScreen()),
      ],
    ),

    GoRoute(path: '/client/map', builder: (_, __) => const MapScreen()),
    GoRoute(path: '/client/accessibility', builder: (_, __) => const AccessibilityScreen()),
    GoRoute(path: '/client/notifications', builder: (_, __) => const NotificationsScreen()),
    GoRoute(path: '/client/help', builder: (_, __) => const HelpScreen()),
    GoRoute(path: '/client/terms', builder: (_, __) => const TermsScreen()),
    GoRoute(
      path: '/client/store/:id',
      builder: (_, state) => StoreDetailScreen(storeId: state.pathParameters['id']!),
      routes: [
        GoRoute(
          path: 'reviews',
          builder: (_, __) => const ValoracionesScreen(),
        ),
      ],
    ),

    ShellRoute(
      builder: (_, __, child) => MerchantShell(child: child),
      routes: [
        GoRoute(path: '/merchant', builder: (_, __) => const DashboardScreen()),
        GoRoute(path: '/merchant/profile', builder: (_, __) => const MerchantProfileScreen()),
      ],
    ),

    GoRoute(path: '/merchant/inventory', builder: (_, __) => const InventoryScreen()),
    GoRoute(path: '/merchant/publish', builder: (_, __) => const PublishLoteScreen()),
    GoRoute(
      path: '/merchant/lote/:id',
      builder: (_, state) => LoteDetailScreen(loteId: state.pathParameters['id']!),
    ),
    GoRoute(path: '/merchant/reviews', builder: (_, __) => const MerchantReviewsScreen()),
  ],
);
