import 'package:flutter/material.dart';

/// NearUs brand palette.
///
/// Coral and teal stand for the two people on the map. They appear together
/// in the logo and later as the two marker colours.
abstract final class Brand {
  static const Color coral = Color(0xFFFF6A4D);
  // Darker coral that keeps white text readable on light surfaces.
  static const Color coralDeep = Color(0xFFCF3D22);
  static const Color teal = Color(0xFF1FB5A3);
  static const Color tealDeep = Color(0xFF0B7F72);

  // Dark theme
  static const Color ink = Color(0xFF0B0F1A);
  static const Color inkRaised = Color(0xFF121828);
  static const Color inkHigh = Color(0xFF1A2236);
  static const Color inkLine = Color(0xFF263049);
  static const Color snow = Color(0xFFEEF1F8);
  static const Color mist = Color(0xFF9AA3B8);

  // Light theme
  static const Color paper = Color(0xFFF7F5F2);
  static const Color paperRaised = Color(0xFFFFFFFF);
  static const Color paperHigh = Color(0xFFEFEBE5);
  static const Color paperLine = Color(0xFFDDD8D0);
  static const Color night = Color(0xFF12172B);
  static const Color slate = Color(0xFF5B6379);
}
