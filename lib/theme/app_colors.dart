import 'package:flutter/material.dart';

/// Centralized color system inspired by Wonderous app
/// Provides consistent colors, gradients, and helper methods throughout the app
class AppColors {
  AppColors._();

  // ==========================================================================
  // PRIMARY COLORS
  // ==========================================================================

  /// Primary brand color (Indigo)
  static const Color primaryLight = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF818CF8);

  /// Secondary accent color (Pink)
  static const Color secondaryLight = Color(0xFFEC4899);
  static const Color secondaryDark = Color(0xFFF472B6);

  // ==========================================================================
  // SURFACE COLORS
  // ==========================================================================

  static const Color surfaceLight = Color(0xFFF8FAFC);
  static const Color surfaceDark = Color(0xFF0F172A);

  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color cardDark = Color(0xFF1E293B);

  /// Warmer dark background inspired by Wonderous (#1E1B18)
  static const Color warmDark = Color(0xFF1E1B18);
  static const Color warmDarkCard = Color(0xFF2A2622);

  // ==========================================================================
  // TEXT COLORS
  // ==========================================================================

  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF64748B);
  static const Color textTertiaryLight = Color(0xFF94A3B8);

  static const Color textPrimaryDark = Color(0xFFF1F5F9);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color textTertiaryDark = Color(0xFF64748B);

  // ==========================================================================
  // SEMANTIC COLORS
  // ==========================================================================

  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFF34D399);
  static const Color successDark = Color(0xFF059669);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFBBF24);
  static const Color warningDark = Color(0xFFD97706);

  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFF87171);
  static const Color errorDark = Color(0xFFDC2626);

  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFF60A5FA);
  static const Color infoDark = Color(0xFF2563EB);

  // ==========================================================================
  // CATEGORY GRADIENTS
  // ==========================================================================

  static const List<Color> personalGradient = [
    Color(0xFF6366F1),
    Color(0xFF8B5CF6),
  ];

  static const List<Color> workGradient = [
    Color(0xFFEC4899),
    Color(0xFFF472B6),
  ];

  static const List<Color> shoppingGradient = [
    Color(0xFF10B981),
    Color(0xFF34D399),
  ];

  static const List<Color> healthGradient = [
    Color(0xFFF59E0B),
    Color(0xFFFBBF24),
  ];

  static const List<Color> educationGradient = [
    Color(0xFF3B82F6),
    Color(0xFF60A5FA),
  ];

  static const List<Color> financeGradient = [
    Color(0xFF8B5CF6),
    Color(0xFFA78BFA),
  ];

  static const List<Color> otherGradient = [
    Color(0xFF6B7280),
    Color(0xFF9CA3AF),
  ];

  // ==========================================================================
  // TIME OF DAY GRADIENTS
  // ==========================================================================

  /// Morning gradient (6 AM - 12 PM) - Warm sunrise
  static const List<Color> morningGradient = [
    Color(0xFFFED7AA), // Soft orange
    Color(0xFFFBCFE8), // Soft pink
  ];

  static const List<Color> morningGradientVibrant = [
    Color(0xFFFB923C), // Orange
    Color(0xFFF472B6), // Pink
  ];

  /// Afternoon gradient (12 PM - 6 PM) - Bright sky
  static const List<Color> afternoonGradient = [
    Color(0xFFBAE6FD), // Light blue
    Color(0xFFC4B5FD), // Light purple
  ];

  static const List<Color> afternoonGradientVibrant = [
    Color(0xFF38BDF8), // Sky blue
    Color(0xFF8B5CF6), // Purple
  ];

  /// Evening gradient (6 PM - 9 PM) - Sunset
  static const List<Color> eveningGradient = [
    Color(0xFFC4B5FD), // Light purple
    Color(0xFFFED7AA), // Soft orange
  ];

  static const List<Color> eveningGradientVibrant = [
    Color(0xFF8B5CF6), // Purple
    Color(0xFFFB923C), // Orange
  ];

  /// Night gradient (9 PM - 6 AM) - Deep night
  static const List<Color> nightGradient = [
    Color(0xFF1E293B), // Slate dark
    Color(0xFF312E81), // Indigo dark
  ];

  static const List<Color> nightGradientVibrant = [
    Color(0xFF0F172A), // Slate darker
    Color(0xFF4338CA), // Indigo
  ];

  // ==========================================================================
  // GLASSMORPHISM
  // ==========================================================================

  static Color get glassLight => Colors.white.withOpacity(0.7);
  static Color get glassDark => const Color(0xFF1E293B).withOpacity(0.8);

  static Color get glassBorderLight => Colors.white.withOpacity(0.3);
  static Color get glassBorderDark => Colors.white.withOpacity(0.1);

  // ==========================================================================
  // HELPER METHODS
  // ==========================================================================

  /// Get time-of-day gradient based on current hour
  static List<Color> getTimeOfDayGradient({bool vibrant = false}) {
    final hour = DateTime.now().hour;

    if (hour >= 6 && hour < 12) {
      // Morning
      return vibrant ? morningGradientVibrant : morningGradient;
    } else if (hour >= 12 && hour < 18) {
      // Afternoon
      return vibrant ? afternoonGradientVibrant : afternoonGradient;
    } else if (hour >= 18 && hour < 21) {
      // Evening
      return vibrant ? eveningGradientVibrant : eveningGradient;
    } else {
      // Night
      return vibrant ? nightGradientVibrant : nightGradient;
    }
  }

  /// Get greeting based on time of day
  static String getTimeOfDayGreeting() {
    final hour = DateTime.now().hour;

    if (hour >= 5 && hour < 12) {
      return 'Good morning';
    } else if (hour >= 12 && hour < 17) {
      return 'Good afternoon';
    } else if (hour >= 17 && hour < 21) {
      return 'Good evening';
    } else {
      return 'Good night';
    }
  }

  /// Get appropriate text color for time-of-day gradient
  static Color getTimeOfDayTextColor() {
    final hour = DateTime.now().hour;
    // Night time uses light text, day uses dark
    return (hour >= 21 || hour < 6) ? textPrimaryDark : textPrimaryLight;
  }

  /// Shift a color's lightness
  static Color shiftLightness(Color color, double amount) {
    final hsl = HSLColor.fromColor(color);
    final newLightness = (hsl.lightness + amount).clamp(0.0, 1.0);
    return hsl.withLightness(newLightness).toColor();
  }

  /// Create a gradient from a single color
  static List<Color> createGradient(Color color, {double shift = 0.1}) {
    return [color, shiftLightness(color, shift)];
  }

  /// Get category gradient by name
  static List<Color> getCategoryGradient(String categoryName) {
    switch (categoryName.toLowerCase()) {
      case 'personal':
        return personalGradient;
      case 'work':
        return workGradient;
      case 'shopping':
        return shoppingGradient;
      case 'health':
        return healthGradient;
      case 'education':
        return educationGradient;
      case 'finance':
        return financeGradient;
      default:
        return otherGradient;
    }
  }
}

/// Shadow definitions for consistent elevation
class AppShadows {
  AppShadows._();

  static List<BoxShadow> get small => [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get medium => [
    BoxShadow(
      color: Colors.black.withOpacity(0.06),
      blurRadius: 8,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get large => [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> glow(Color color) => [
    BoxShadow(color: color.withOpacity(0.3), blurRadius: 12, spreadRadius: 2),
  ];

  /// Soft text shadow
  static List<Shadow> get textSoft => [
    Shadow(
      color: Colors.black.withOpacity(0.25),
      offset: const Offset(0, 2),
      blurRadius: 4,
    ),
  ];

  /// Strong text shadow for readability on images
  static List<Shadow> get textStrong => [
    Shadow(
      color: Colors.black.withOpacity(0.6),
      offset: const Offset(0, 2),
      blurRadius: 4,
    ),
  ];
}

/// Corner radii definitions
class AppCorners {
  AppCorners._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double round = 100;
}

/// Spacing/Inset definitions
class AppInsets {
  AppInsets._();

  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}
