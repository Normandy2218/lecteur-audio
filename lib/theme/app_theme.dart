import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Centralised Material 3 theme definitions for Melodia.
///
/// Both light and dark themes use a purple-violet seed colour
/// (0xFF7B61FF) and Poppins as the primary typeface.
class AppTheme {
  AppTheme._();

  // ─── Brand colours ───────────────────────────────────────────────
  static const Color primaryColor = Color(0xFF7B61FF);
  static const Color secondaryColor = Color(0xFF9C8FFF);
  static const Color tertiaryColor = Color(0xFF5E4AE3);

  // ─── Light palette ───────────────────────────────────────────────
  static const Color lightBackground = Color(0xFFF5F0FF);
  static const Color lightSurface = Color(0xFFFAF7FF);
  static const Color lightSurfaceVariant = Color(0xFFEDE5FF);

  // ─── Dark palette ────────────────────────────────────────────────
  static const Color darkBackground = Color(0xFF110D1F);
  static const Color darkSurface = Color(0xFF1A1530);
  static const Color darkSurfaceVariant = Color(0xFF241E3D);

  // ─── Shared text theme ───────────────────────────────────────────
  static TextTheme _buildTextTheme(Color bodyColor) {
    return GoogleFonts.poppinsTextTheme().apply(
      bodyColor: bodyColor,
      displayColor: bodyColor,
    );
  }

  // ─── Light theme ─────────────────────────────────────────────────
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.light,
      primary: primaryColor,
      secondary: secondaryColor,
      tertiary: tertiaryColor,
      surface: lightSurface,
      surfaceContainerHighest: lightSurfaceVariant,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: lightBackground,
      textTheme: _buildTextTheme(const Color(0xFF1C1B1F)),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1C1B1F),
        ),
        iconTheme: const IconThemeData(color: Color(0xFF1C1B1F)),
      ),
      cardTheme: CardThemeData(
        color: lightSurface.withValues(alpha: 0.7),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: primaryColor,
        unselectedItemColor: Color(0xFF9E9E9E),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: primaryColor.withValues(alpha: 0.2),
        thumbColor: primaryColor,
        overlayColor: primaryColor.withValues(alpha: 0.12),
        trackHeight: 3,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      iconTheme: const IconThemeData(color: Color(0xFF49454F)),
    );
  }

  // ─── Dark theme ──────────────────────────────────────────────────
  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: primaryColor,
      brightness: Brightness.dark,
      primary: primaryColor,
      secondary: secondaryColor,
      tertiary: tertiaryColor,
      surface: darkSurface,
      surfaceContainerHighest: darkSurfaceVariant,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: darkBackground,
      textTheme: _buildTextTheme(const Color(0xFFE6E1E5)),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: const Color(0xFFE6E1E5),
        ),
        iconTheme: const IconThemeData(color: Color(0xFFE6E1E5)),
      ),
      cardTheme: CardThemeData(
        color: darkSurface.withValues(alpha: 0.7),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        selectedItemColor: primaryColor,
        unselectedItemColor: Color(0xFF9E9E9E),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: primaryColor,
        inactiveTrackColor: primaryColor.withValues(alpha: 0.3),
        thumbColor: primaryColor,
        overlayColor: primaryColor.withValues(alpha: 0.12),
        trackHeight: 3,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
      ),
      iconTheme: const IconThemeData(color: Color(0xFFCAC4D0)),
    );
  }
}
