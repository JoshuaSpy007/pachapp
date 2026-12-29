import 'package:flutter/material.dart';

class PachColors {
  static const Color primary = Color(0xFF1F6E2E);       // Deep vibrant PachApp green
  static const Color primaryDark = Color(0xFF165222);   // Dark forest green (headings/brand)
  static const Color primarySoft = Color(0xFFE7F3E9);   // Soft green badge/nav highlight
  static const Color accentGold = Color(0xFFB7791F);    // Reschedule button outline/text
  static const Color accentGoldBg = Color(0xFFFEF3C7);  // Pending Review pill bg
  static const Color background = Color(0xFFF3F7F3);    // Very soft mint canvas
  static const Color outerCanvas = Color(0xFFE8EFE8);   // Subtle backdrop on wide web/desktop
  static const Color surface = Color(0xFFFFFFFF);       // Clean white cards
  static const Color border = Color(0xFFDDE7DD);        // Subtle card/divider border
  static const Color textPrimary = Color(0xFF1C2920);   // Deep charcoal-green
  static const Color textSecondary = Color(0xFF5A6B5F); // Muted slate-green
  static const Color textMuted = Color(0xFF849488);

  // Soft elevation shadow shared across cards
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF165222).withValues(alpha: 0.055),
          blurRadius: 14,
          offset: const Offset(0, 4),
        ),
      ];

  // Semantic Alert & Chart colors
  static const Color alertBg = Color(0xFFFDECEC);
  static const Color alertBorder = Color(0xFFF3C6C6);
  static const Color alertText = Color(0xFF8B1E1E);
  static const Color chartGreen = Color(0xFF2E8540);
  static const Color chartOrange = Color(0xFFE58C52);
  static const Color chartRed = Color(0xFFD65A5A);

  // Partner icon backgrounds
  static const Color ksebBg = Color(0xFFFFF6D6);
  static const Color ksebIcon = Color(0xFFD99B16);
  static const Color supplycoBg = Color(0xFFE5F4E8);
  static const Color supplycoIcon = Color(0xFF2E8540);
  static const Color rationBg = Color(0xFFE6F1FA);
  static const Color rationIcon = Color(0xFF2E6F9E);

  static const Color logoutRed = Color(0xFFB83A3A);
}

ThemeData buildPachTheme() {
  return ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: PachColors.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: PachColors.primary,
      primary: PachColors.primary,
      surface: PachColors.surface,
      error: PachColors.alertText,
    ),
    fontFamily: 'Roboto',
    appBarTheme: const AppBarTheme(
      backgroundColor: PachColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      foregroundColor: PachColors.primaryDark,
    ),
    cardTheme: CardThemeData(
      color: PachColors.surface,
      elevation: 1.5,
      shadowColor: const Color(0xFF165222).withValues(alpha: 0.08),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: PachColors.border, width: 1),
      ),
      margin: EdgeInsets.zero,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: PachColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: PachColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: PachColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: PachColors.primary, width: 1.5),
      ),
      hintStyle: const TextStyle(color: PachColors.textMuted, fontSize: 14),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: PachColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
  );
}
