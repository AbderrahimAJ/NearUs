import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_pending_screen.dart';
import '../../features/onboarding/onboarding_controller.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/welcome_screen.dart';

abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String signUp = '/auth/signup';
  static const String login = '/auth/login';
}

final routerProvider = Provider<GoRouter>((ref) {
  // Re-evaluate redirects whenever onboarding completion changes, without
  // rebuilding the router (which would reset navigation).
  final refresh = ValueNotifier<int>(0);
  ref.listen<bool>(onboardingCompleteProvider, (_, __) => refresh.value++);

  final router = GoRouter(
    initialLocation: AppRoutes.welcome,
    refreshListenable: refresh,
    redirect: (context, state) {
      final done = ref.read(onboardingCompleteProvider);
      final location = state.matchedLocation;
      if (!done && location != AppRoutes.onboarding) {
        return AppRoutes.onboarding;
      }
      if (done && location == AppRoutes.onboarding) {
        return AppRoutes.welcome;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.signUp,
        builder: (context, state) =>
            const AuthPendingScreen(mode: AuthMode.signUp),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) =>
            const AuthPendingScreen(mode: AuthMode.login),
      ),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
