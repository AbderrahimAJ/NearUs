/// Build-time configuration, supplied with `--dart-define`.
///
/// Only public client values live here. The Supabase service-role key must
/// never be added to the app.
abstract final class AppConfig {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// True only when both Supabase values were provided at build time.
  static bool get isBackendConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
