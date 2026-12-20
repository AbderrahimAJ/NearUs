import 'package:flutter/material.dart';

import 'brand.dart';

/// Light and dark themes. Both share shapes, spacing and type scale.
abstract final class AppTheme {
  static const double _radius = 14;

  static const ColorScheme _darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Brand.coral,
    onPrimary: Brand.ink,
    secondary: Brand.teal,
    onSecondary: Brand.ink,
    error: Color(0xFFFF8A80),
    onError: Brand.ink,
    surface: Brand.ink,
    onSurface: Brand.snow,
    onSurfaceVariant: Brand.mist,
    surfaceContainerLow: Brand.inkRaised,
    surfaceContainer: Brand.inkRaised,
    surfaceContainerHighest: Brand.inkHigh,
    outline: Brand.inkLine,
    outlineVariant: Brand.inkLine,
  );

  static const ColorScheme _lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Brand.coralDeep,
    onPrimary: Colors.white,
    secondary: Brand.tealDeep,
    onSecondary: Colors.white,
    error: Color(0xFFB3261E),
    onError: Colors.white,
    surface: Brand.paper,
    onSurface: Brand.night,
    onSurfaceVariant: Brand.slate,
    surfaceContainerLow: Brand.paperRaised,
    surfaceContainer: Brand.paperRaised,
    surfaceContainerHighest: Brand.paperHigh,
    outline: Brand.paperLine,
    outlineVariant: Brand.paperLine,
  );

  static ThemeData get dark => _build(_darkScheme);
  static ThemeData get light => _build(_lightScheme);

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(
      useMaterial3: true,
      brightness: scheme.brightness,
      colorScheme: scheme,
    );
    final text = _textTheme(base.textTheme, scheme);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
    );

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: shape,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: shape,
          side: BorderSide(color: scheme.outline),
          foregroundColor: scheme.onSurface,
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: shape,
          foregroundColor: scheme.onSurfaceVariant,
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(_radius),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outline, space: 1),
    );
  }

  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    final themed = base.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    );
    return themed.copyWith(
      displaySmall: themed.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.8,
        height: 1.1,
      ),
      headlineMedium: themed.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        height: 1.15,
      ),
      headlineSmall: themed.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        height: 1.2,
      ),
      titleLarge: themed.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
      ),
      titleMedium: themed.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
      ),
      bodyLarge: themed.bodyLarge?.copyWith(height: 1.5),
      bodyMedium: themed.bodyMedium?.copyWith(height: 1.45),
      labelLarge: themed.labelLarge?.copyWith(letterSpacing: 0.1),
    );
  }
}
