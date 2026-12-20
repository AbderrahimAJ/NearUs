import 'package:flutter_test/flutter_test.dart';
import 'package:nearus/core/config/app_config.dart';

void main() {
  test('backend is reported as not configured without dart-defines', () {
    // Tests run without --dart-define, so both values must be empty.
    expect(AppConfig.supabaseUrl, isEmpty);
    expect(AppConfig.supabaseAnonKey, isEmpty);
    expect(AppConfig.isBackendConfigured, isFalse);
  });
}
