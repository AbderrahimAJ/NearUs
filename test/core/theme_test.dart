import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nearus/core/theme/app_theme.dart';
import 'package:nearus/core/theme/brand.dart';

void main() {
  test('dark theme uses the brand coral on ink', () {
    final theme = AppTheme.dark;
    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.primary, Brand.coral);
    expect(theme.colorScheme.surface, Brand.ink);
  });

  test('light theme uses accessible deep coral on paper', () {
    final theme = AppTheme.light;
    expect(theme.brightness, Brightness.light);
    expect(theme.colorScheme.primary, Brand.coralDeep);
    expect(theme.colorScheme.surface, Brand.paper);
  });

  test('primary buttons keep a 52dp minimum height in both themes', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final size = theme.filledButtonTheme.style?.minimumSize?.resolve({});
      expect(size?.height, 52);
    }
  });
}
