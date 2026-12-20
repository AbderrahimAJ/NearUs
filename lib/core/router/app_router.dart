import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/account_ready_screen.dart';
import '../../features/auth/profile_setup_screen.dart';
import '../../features/home/home_screen.dart';
import '../../features/onboarding/onboarding_controller.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/onboarding/welcome_screen.dart';
import '../../features/auth/anonymous_auth_repository.dart';

abstract final class AppRoutes {
  static const String onboarding = '/onboarding';
  static const String welcome = '/welcome';
  static const String profileSetup = '/get-started';
  static const String accountReady = '/account-ready';
  static const String home = '/home';
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<bool>(onboardingCompleteProvider, (_, __) => refresh.value++);
  final client = ref.read(supabaseClientProvider);
  final hasSession = client?.auth.currentSession != null;

  final router = GoRouter(
    initialLocation: hasSession ? AppRoutes.home : AppRoutes.welcome,
    refreshListenable: refresh,
    redirect: (context, state) {
      final done = ref.read(onboardingCompleteProvider);
      final location = state.matchedLocation;
      if (!done && location != AppRoutes.onboarding) return AppRoutes.onboarding;
      if (done && location == AppRoutes.onboarding) return AppRoutes.welcome;
      return null;
    },
    routes: [
      GoRoute(path: AppRoutes.onboarding, builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.welcome, builder: (context, state) => const WelcomeScreen()),
      GoRoute(path: AppRoutes.profileSetup, builder: (context, state) => const ProfileSetupScreen()),
      GoRoute(path: AppRoutes.accountReady, builder: (context, state) => const AccountReadyScreen()),
      GoRoute(path: AppRoutes.home, builder: (context, state) => const NearUsHomeScreen()),
    ],
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
