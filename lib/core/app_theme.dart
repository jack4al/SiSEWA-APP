import 'package:flutter/material.dart';

// ============================================================
// 1. PALET WARNA APLIKASI (APP COLORS)
// ============================================================
class AppColors {
  AppColors._();

  // ===== DONEZO FOREST GREEN PALETTE =====
  static const Color primary = Color(0xFF164E3D);       // Donezo Deep Forest Green
  static const Color primaryDark = Color(0xFF0F382C);   // Darker Forest Pine
  static const Color primaryLight = Color(0xFF246B55);  // Medium Forest Green
  static const Color primaryAccent = Color(0xFF34D399); // Luminous Mint Green
  static const Color primarySurface = Color(0xFFEAF5F0);// Soft Pale Mint
  static const Color primaryBorder = Color(0xFFC6E6D8); // Subtle Mint Stroke

  // ===== SECONDARY (Warm Amber Accent) =====
  static const Color secondary = Color(0xFFF59E0B);
  static const Color secondaryLight = Color(0xFFFDE68A);
  static const Color secondarySurface = Color(0xFFFFFBEB);

  // ===== CANVAS & SURFACES =====
  static const Color background = Color(0xFFF4F5F7);    // Donezo Soft Gray Canvas
  static const Color surface = Color(0xFFFFFFFF);       // Pure White Cards & Panels
  static const Color surfaceMuted = Color(0xFFF9FAFB);  // Subdued Gray Surface
  static const Color border = Color(0xFFE5E7EB);        // Crisp 1px Border
  static const Color divider = Color(0xFFF3F4F6);

  // ===== TEXT =====
  static const Color textPrimary = Color(0xFF111827);   // Bold Dark Neutral
  static const Color textSecondary = Color(0xFF6B7280); // Medium Neutral
  static const Color textHint = Color(0xFF9CA3AF);      // Subdued Hint Neutral
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ===== STATUS PILLS =====
  static const Color success = Color(0xFF10B981);
  static const Color successBg = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFEF4444);
  static const Color errorBg = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoBg = Color(0xFFEFF6FF);

  // ===== DONEZO SPECIFIC STYLES =====
  static const Color greenCardBg = Color(0xFF164E3D);   // Card 1 Solid Green
  static const Color barDarkGreen = Color(0xFF1B4332);  // Analytics Chart Dark
  static const Color barMintGreen = Color(0xFF52B788);  // Analytics Chart Mint
  static const Color barLightMint = Color(0xFF8CD4B0);  // Analytics Chart Light
  static const Color barHatched = Color(0xFF9CA3AF);    // Analytics Striped Gray
  static const Color darkPromoCard = Color(0xFF0F261E); // Bottom Sidebar Card

  // Sidebar (Clean White in Donezo Reference)
  static const Color sidebarBg = Color(0xFFFFFFFF);
  static const Color sidebarBorder = Color(0xFFE5E7EB);
  static const Color sidebarActivePill = Color(0xFF164E3D);
  static const Color sidebarText = Color(0xFF111827);
  static const Color sidebarTextMuted = Color(0xFF6B7280);

  // ===== SUPER ADMIN ACCENTS (Royal Indigo) =====
  static const Color superAdminPrimary = Color(0xFF4F46E5); // Indigo-600
  static const Color superAdminDark = Color(0xFF3730A3);    // Indigo-800
  static const Color superAdminLight = Color(0xFF818CF8);   // Indigo-400
  static const Color superAdminSurface = Color(0xFFEEF2FF); // Indigo-50
  static const Color superAdminBorder = Color(0xFFC7D2FE);  // Indigo-200
}

// ============================================================
// 2. TEMA & TIPOGRAFI APLIKASI (APP THEME)
// ============================================================
class AppTheme {
  AppTheme._();

  // ===== TIPOGRAFI / TEKS =====
  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
      letterSpacing: -0.5,
    ),
    headlineLarge: TextStyle(
      fontSize: 26,
      fontWeight: FontWeight.w800,
      color: AppColors.textPrimary,
      letterSpacing: -0.4,
    ),
    headlineMedium: TextStyle(
      fontSize: 20,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
      letterSpacing: -0.2,
    ),
    titleLarge: TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w700,
      color: AppColors.textPrimary,
    ),
    titleMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
    ),
    bodyLarge: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w400,
      color: AppColors.textPrimary,
      height: 1.5,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
      height: 1.45,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.textHint,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: AppColors.textOnPrimary,
      letterSpacing: 0.1,
    ),
  );

  // ===== KONFIGURASI TEMA TERANG (LIGHT THEME) =====
  static ThemeData light = ThemeData(
    useMaterial3: true,
    fontFamily: 'Segoe UI',
    fontFamilyFallback: const ['Plus Jakarta Sans', 'Inter', 'Roboto', 'sans-serif'],
    brightness: Brightness.light,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: _textTheme,
    colorScheme: const ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.surface,
      error: AppColors.error,
      onPrimary: AppColors.textOnPrimary,
      onSurface: AppColors.textPrimary,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(24),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      hintStyle: const TextStyle(color: AppColors.textHint, fontSize: 14),
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border, width: 1),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.divider,
      thickness: 1,
      space: 1,
    ),
  );
}
