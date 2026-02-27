import 'package:flutter/material.dart';

/// Design system: Revenue Field Officer / Ghana Revenue Authority.
/// Dashboard uses purple gradient and light surfaces for a modern, vibrant UI.
class AppTheme {
  // Legacy / app-wide primary (used in login, other screens)
  static const Color primaryDarkBlue = Color(0xFF1A4B92);
  static const Color primaryDarkBlueAlt = Color(0xFF1A3D6D);

  // Dashboard / modern UI: purple gradient (magenta → indigo)
  static const Color primaryPurpleStart = Color(0xFFB365FF);
  static const Color primaryPurpleEnd = Color(0xFF7A3FFF);
  static const LinearGradient primaryPurpleGradient = LinearGradient(
    colors: [primaryPurpleStart, primaryPurpleEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Light surface for dashboard (reference: #F8F9FA)
  static const Color surfaceLight = Color(0xFFF8F9FA);
  static const Color cardWhite = Color(0xFFFFFFFF);

  // Accent colors (categories / actions)
  static const Color accentGreen = Color(0xFF2A9D8F);
  static const Color accentOrange = Color(0xFFE76F51);
  static const Color accentTeal = Color(0xFF4CAF9E);
  static const Color accentPink = Color(0xFFE91E8C);
  static const Color accentBlue = Color(0xFF2196F3);

  static const Color backgroundLightBlue = Color(0xFFE0F2F7);
  static const Color backgroundLightBlueGrey = Color(0xFFE8F2F7);
  static const Color primaryColor = primaryDarkBlue;
  static const Color accentColor = accentGreen;
  static const Color backgroundColor = backgroundLightBlueGrey;

  static ThemeData get theme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryDarkBlue,
        primary: primaryDarkBlue,
        secondary: accentGreen,
        tertiary: accentOrange,
        surface: cardWhite,
        error: Colors.red.shade700,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: Colors.black87,
        onError: Colors.white,
        brightness: Brightness.light,
      ),
    );

    return base.copyWith(
      scaffoldBackgroundColor: backgroundColor,
      appBarTheme: base.appBarTheme.copyWith(
        backgroundColor: primaryDarkBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: cardWhite,
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.06),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryDarkBlue,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          elevation: 3,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          textStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryDarkBlue,
          side: const BorderSide(color: primaryDarkBlue, width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
      ),
      inputDecorationTheme: base.inputDecorationTheme.copyWith(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primaryDarkBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      textTheme: base.textTheme.copyWith(
        headlineSmall: const TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 20,
        ),
        titleMedium: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
        ),
        bodyMedium: const TextStyle(
          fontSize: 14,
        ),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          fontSize: 12,
          color: Colors.grey.shade700,
        ),
      ),
      iconTheme: base.iconTheme.copyWith(color: primaryDarkBlueAlt),
      dividerTheme: base.dividerTheme.copyWith(
        color: Colors.grey.withOpacity(0.2),
        thickness: 1,
      ),
    );
  }
}
