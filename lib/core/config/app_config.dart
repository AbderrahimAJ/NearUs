/// Build-time configuration, supplied with `--dart-define`.
///
/// Only public client values belong in the mobile app. Never add a Supabase
/// service-role or secret key here.
abstract final class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  static bool get isBackendConfigured =>
      supabaseUrl.startsWith('https://') &&
      supabaseUrl.endsWith('.supabase.co') &&
      supabaseAnonKey.isNotEmpty;
}
