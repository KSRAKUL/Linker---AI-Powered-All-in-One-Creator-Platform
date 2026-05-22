import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../features/auth/providers/auth_provider.dart';
import '../features/auth/views/splash_view.dart';
import '../features/auth/views/onboarding_view.dart';
import '../features/auth/views/login_view.dart';
import '../features/auth/views/signup_view.dart';
import '../features/auth/views/forgot_password_view.dart';
import '../features/home/views/home_shell.dart';
import '../features/home/views/home_dashboard_view.dart';
import '../features/profile/views/edit_profile_view.dart';
import '../features/profile/views/theme_customization_view.dart';
import '../features/profile/views/public_profile_view.dart';
import '../features/links/views/add_edit_link_view.dart';
import '../features/analytics/views/analytics_dashboard_view.dart';
import '../features/portfolio/views/portfolio_view.dart';
import '../features/products/views/product_upload_view.dart';
import '../features/ai/views/ai_assistant_view.dart';
import '../features/settings/views/settings_view.dart';

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

class RouterRefreshNotifier extends ChangeNotifier {
  void refresh() {
    notifyListeners();
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = RouterRefreshNotifier();
  
  ref.listen<AsyncValue<dynamic>>(
    authStateProvider,
    (previous, next) {
      refreshNotifier.refresh();
    },
  );
  
  ref.onDispose(() => refreshNotifier.dispose());

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final isLoggedIn = ref.read(authStateProvider).valueOrNull != null;
      final currentPath = state.uri.path;

      // Allow public profile and splash/onboarding/auth routes
      if (currentPath.startsWith('/p/')) return null;
      if (currentPath == '/splash') return null;
      if (currentPath == '/onboarding') return null;

      final isAuthRoute = currentPath == '/login' ||
          currentPath == '/signup' ||
          currentPath == '/forgot-password';

      if (!isLoggedIn && !isAuthRoute) return '/login';
      if (isLoggedIn && isAuthRoute) return '/home';

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashView(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingView(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginView(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupView(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordView(),
      ),

      // ── Main app shell with bottom nav ──
      ShellRoute(
        builder: (context, state, child) => HomeShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: HomeDashboardView(),
            ),
          ),
          GoRoute(
            path: '/analytics',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: AnalyticsDashboardView(),
            ),
          ),
          GoRoute(
            path: '/settings',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: SettingsView(),
            ),
          ),
        ],
      ),

      // ── Full-screen routes ──
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfileView(),
      ),
      GoRoute(
        path: '/theme-customization',
        builder: (context, state) => const ThemeCustomizationView(),
      ),
      GoRoute(
        path: '/add-link',
        builder: (context, state) => const AddEditLinkView(),
      ),
      GoRoute(
        path: '/edit-link',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>?;
          return AddEditLinkView(linkData: extra);
        },
      ),
      GoRoute(
        path: '/portfolio',
        builder: (context, state) => const PortfolioView(),
      ),
      GoRoute(
        path: '/products',
        builder: (context, state) => const ProductUploadView(),
      ),
      GoRoute(
        path: '/ai-assistant',
        builder: (context, state) => const AIAssistantView(),
      ),

      // ── Public profile (web-safe) ──
      GoRoute(
        path: '/p/:username',
        builder: (context, state) {
          final username = state.pathParameters['username'] ?? '';
          return PublicProfileView(username: username);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('😕', style: TextStyle(fontSize: 56)),
            const SizedBox(height: 16),
            Text('Page not found', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go('/home'),
              child: const Text('Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});
