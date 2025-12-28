import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Custom typography system inspired by Wonderous app
/// Provides multiple font families for different purposes
class AppTypography {
  AppTypography._();

  // ==========================================================================
  // FONT FAMILIES
  // ==========================================================================

  /// Display/Heading font - Used for large titles and hero text
  /// Outfit is modern, geometric, and impactful
  static TextStyle get displayFont => GoogleFonts.outfit();

  /// Body font - Used for regular content
  /// Inter is clean and highly readable
  static TextStyle get bodyFont => GoogleFonts.inter();

  /// Accent font - Used for decorative elements, quotes, special text
  /// Playfair Display is elegant and distinctive
  static TextStyle get accentFont => GoogleFonts.playfairDisplay();

  /// Mono font - Used for numbers, dates, and code
  static TextStyle get monoFont => GoogleFonts.jetBrainsMono();

  // ==========================================================================
  // DISPLAY STYLES (Hero text, large titles)
  // ==========================================================================

  static TextStyle displayLarge(Color color) => displayFont.copyWith(
    fontSize: 48,
    fontWeight: FontWeight.bold,
    color: color,
    height: 1.1,
    letterSpacing: -1,
  );

  static TextStyle displayMedium(Color color) => displayFont.copyWith(
    fontSize: 36,
    fontWeight: FontWeight.bold,
    color: color,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static TextStyle displaySmall(Color color) => displayFont.copyWith(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.2,
  );

  // ==========================================================================
  // HEADLINE STYLES
  // ==========================================================================

  static TextStyle headlineLarge(Color color) => displayFont.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.3,
  );

  static TextStyle headlineMedium(Color color) => displayFont.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.3,
  );

  static TextStyle headlineSmall(Color color) => displayFont.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.3,
  );

  // ==========================================================================
  // TITLE STYLES
  // ==========================================================================

  static TextStyle titleLarge(Color color) => bodyFont.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.4,
  );

  static TextStyle titleMedium(Color color) => bodyFont.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.4,
  );

  static TextStyle titleSmall(Color color) => bodyFont.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.4,
  );

  // ==========================================================================
  // BODY STYLES
  // ==========================================================================

  static TextStyle bodyLarge(Color color) => bodyFont.copyWith(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: color,
    height: 1.5,
  );

  static TextStyle bodyMedium(Color color) => bodyFont.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: color,
    height: 1.5,
  );

  static TextStyle bodySmall(Color color) => bodyFont.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: color,
    height: 1.5,
  );

  // ==========================================================================
  // LABEL STYLES
  // ==========================================================================

  static TextStyle labelLarge(Color color) => bodyFont.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: color,
    height: 1.4,
    letterSpacing: 0.1,
  );

  static TextStyle labelMedium(Color color) => bodyFont.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: color,
    height: 1.4,
    letterSpacing: 0.5,
  );

  static TextStyle labelSmall(Color color) => bodyFont.copyWith(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: color,
    height: 1.4,
    letterSpacing: 0.5,
  );

  // ==========================================================================
  // SPECIAL STYLES
  // ==========================================================================

  /// Quote style using accent font
  static TextStyle quote(Color color) => accentFont.copyWith(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    fontStyle: FontStyle.italic,
    color: color,
    height: 1.5,
  );

  /// Caption style for small helper text
  static TextStyle caption(Color color) => bodyFont.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    fontStyle: FontStyle.italic,
    color: color,
    height: 1.4,
  );

  /// Button text style
  static TextStyle button(Color color) => bodyFont.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.2,
    letterSpacing: 0.5,
  );

  /// Number style using mono font (for counters, stats)
  static TextStyle number(Color color, {double size = 24}) => monoFont.copyWith(
    fontSize: size,
    fontWeight: FontWeight.w600,
    color: color,
    height: 1.2,
  );

  /// Large stat number
  static TextStyle statLarge(Color color) => displayFont.copyWith(
    fontSize: 48,
    fontWeight: FontWeight.bold,
    color: color,
    height: 1.0,
  );

  /// Medium stat number
  static TextStyle statMedium(Color color) => displayFont.copyWith(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: color,
    height: 1.0,
  );

  // ==========================================================================
  // UTILITY METHODS
  // ==========================================================================

  /// Get complete TextTheme for ThemeData
  static TextTheme getTextTheme(Brightness brightness) {
    final bool isDark = brightness == Brightness.dark;
    final Color primaryColor = isDark
        ? const Color(0xFFF1F5F9)
        : const Color(0xFF0F172A);
    final Color secondaryColor = isDark
        ? const Color(0xFF94A3B8)
        : const Color(0xFF64748B);

    return TextTheme(
      displayLarge: displayLarge(primaryColor),
      displayMedium: displayMedium(primaryColor),
      displaySmall: displaySmall(primaryColor),
      headlineLarge: headlineLarge(primaryColor),
      headlineMedium: headlineMedium(primaryColor),
      headlineSmall: headlineSmall(primaryColor),
      titleLarge: titleLarge(primaryColor),
      titleMedium: titleMedium(primaryColor),
      titleSmall: titleSmall(primaryColor),
      bodyLarge: bodyLarge(primaryColor),
      bodyMedium: bodyMedium(secondaryColor),
      bodySmall: bodySmall(secondaryColor),
      labelLarge: labelLarge(primaryColor),
      labelMedium: labelMedium(secondaryColor),
      labelSmall: labelSmall(secondaryColor),
    );
  }
}

/// Extension for adding text decorations easily
extension TextStyleExtension on TextStyle {
  TextStyle get bold => copyWith(fontWeight: FontWeight.bold);
  TextStyle get semiBold => copyWith(fontWeight: FontWeight.w600);
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);
  TextStyle get italic => copyWith(fontStyle: FontStyle.italic);
  TextStyle get underline => copyWith(decoration: TextDecoration.underline);
  TextStyle get lineThrough => copyWith(decoration: TextDecoration.lineThrough);

  TextStyle withSize(double size) => copyWith(fontSize: size);
  TextStyle withColor(Color color) => copyWith(color: color);
  TextStyle withHeight(double height) => copyWith(height: height);
}
