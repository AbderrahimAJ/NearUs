import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final supabaseClientProvider = Provider<SupabaseClient?>((ref) => null);

final anonymousAuthRepositoryProvider = Provider<AnonymousAuthRepository>(
  (ref) => AnonymousAuthRepository(ref.watch(supabaseClientProvider)),
);

class AnonymousAuthRepository {
  const AnonymousAuthRepository(this._client);

  final SupabaseClient? _client;

  bool get isConfigured => _client != null;

  Future<String> createOrRestoreProfile(String displayName) async {
    final client = _client;
    if (client == null) {
      throw const BackendUnavailableException(
        'NearUs is not connected to its backend yet. Please try again after setup.',
      );
    }

    final name = displayName.trim();
    if (name.isEmpty || name.length > 32) {
      throw const ProfileValidationException(
        'Choose a name between 1 and 32 characters.',
      );
    }

    // Supabase persists the anonymous session on-device. Reuse it rather
    // than silently creating a new identity on every launch.
    var user = client.auth.currentUser;
    if (user == null) {
      final response = await client.auth.signInAnonymously();
      user = response.user;
    }
    if (user == null) {
      throw const BackendUnavailableException(
        'The server did not return an account. Please try again.',
      );
    }

    await client.from('profiles').upsert({
      'id': user.id,
      'display_name': name,
    });
    return user.id;
  }
}

class BackendUnavailableException implements Exception {
  const BackendUnavailableException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ProfileValidationException implements Exception {
  const ProfileValidationException(this.message);

  final String message;

  @override
  String toString() => message;
}
