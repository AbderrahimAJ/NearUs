import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Must be overridden in `main()` with the real instance (and in tests).
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

/// Whether the person has already seen the onboarding introduction.
class OnboardingNotifier extends Notifier<bool> {
  static const String storageKey = 'onboarding_complete_v1';

  @override
  bool build() {
    return ref.watch(sharedPreferencesProvider).getBool(storageKey) ?? false;
  }

  Future<void> complete() async {
    await ref.read(sharedPreferencesProvider).setBool(storageKey, true);
    state = true;
  }
}

final onboardingCompleteProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);
