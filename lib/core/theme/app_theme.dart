import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color saffron = Color(0xFFE65100);
  static const Color saffronLight = Color(0xFFFF8F00);
  static const Color saffronSoft = Color(0xFFFFF0DD);
  static const Color cream = Color(0xFFFFFBF4);
  static const Color creamCard = Color(0xFFFFF6E8);
  static const Color gold = Color(0xFFC8962E);
  static const Color goldLight = Color(0xFFE8C872);
  static const Color sandalwood = Color(0xFF3E2723);
  static const Color mutedText = Color(0xFF6D5C54);
  static const Color divider = Color(0xFFEBDCCB);
  static const Color success = Color(0xFF2E7D32);

  // Crisp Obsidian-Gold (Dark Mode) palette
  static const Color darkBackground = Color(0xFF0F0E12);
  static const Color darkSurface = Color(0xFF1A181F);
  static const Color darkCreamCard = Color(0xFF211E26);
  static const Color darkGoldCard = Color(0xFF201D22);
  static const Color darkText = Color(0xFFF5EFE6);
  static const Color darkMutedText = Color(0xFFA8A0B0);
  static const Color darkDivider = Color(0xFF2E2A36);
  static const Color darkSaffron = Color(0xFFFF9E2C);
  static const Color darkSaffronSoft = Color(0xFF332112);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color cardBg(BuildContext context) =>
      isDark(context) ? darkSurface : Colors.white;

  static Color softCardBg(BuildContext context) =>
      isDark(context) ? darkCreamCard : creamCard;

  static Color textPrimary(BuildContext context) =>
      isDark(context) ? darkText : sandalwood;

  static Color textMuted(BuildContext context) =>
      isDark(context) ? darkMutedText : mutedText;

  static Color dividerColor(BuildContext context) =>
      isDark(context) ? darkDivider : divider;

  static Color saffronColor(BuildContext context) =>
      isDark(context) ? darkSaffron : saffron;

  static Color saffronSoftBg(BuildContext context) =>
      isDark(context) ? darkSaffronSoft : saffronSoft;
}

class AppTheme {
  static ThemeData get lightTheme {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.saffron,
        primary: AppColors.saffron,
        secondary: AppColors.gold,
        surface: AppColors.cream,
        onPrimary: Colors.white,
        onSecondary: AppColors.sandalwood,
        onSurface: AppColors.sandalwood,
      ),
      scaffoldBackgroundColor: AppColors.cream,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.mukta().fontFamily,
        bodyColor: AppColors.sandalwood,
        displayColor: AppColors.sandalwood,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.sandalwood,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.tiroDevanagariHindi(
          fontSize: 23,
          fontWeight: FontWeight.w600,
          color: AppColors.sandalwood,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.divider, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: Colors.white,
        indicatorColor: AppColors.saffronSoft,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.saffron : AppColors.mutedText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.saffron : AppColors.mutedText,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.creamCard,
        selectedColor: AppColors.saffron,
        labelStyle: const TextStyle(color: AppColors.sandalwood),
        side: const BorderSide(color: AppColors.divider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.saffron, width: 1.5),
        ),
      ),
    );
  }

  static ThemeData get darkTheme {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.saffron,
        brightness: Brightness.dark,
        primary: AppColors.darkSaffron,
        secondary: AppColors.goldLight,
        surface: AppColors.darkSurface,
        onPrimary: const Color(0xFF1A1008),
        onSecondary: AppColors.darkText,
        onSurface: AppColors.darkText,
      ),
      scaffoldBackgroundColor: AppColors.darkBackground,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: GoogleFonts.mukta().fontFamily,
        bodyColor: AppColors.darkText,
        displayColor: AppColors.darkText,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.darkBackground,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.tiroDevanagariHindi(
          fontSize: 23,
          fontWeight: FontWeight.w600,
          color: AppColors.darkText,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.darkDivider, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF16141A),
        indicatorColor: AppColors.darkSaffron.withValues(alpha: 0.18),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return GoogleFonts.plusJakartaSans(
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? AppColors.darkSaffron : AppColors.darkMutedText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? AppColors.darkSaffron : AppColors.darkMutedText,
          );
        }),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.darkSaffron.withValues(alpha: 0.2);
            }
            return AppColors.darkSurface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return AppColors.darkSaffron;
            }
            return AppColors.darkMutedText;
          }),
          side: WidgetStateProperty.all(
            const BorderSide(color: AppColors.darkDivider),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.darkSaffron,
          side: const BorderSide(color: AppColors.darkDivider),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: AppColors.darkCreamCard,
        selectedColor: AppColors.darkSaffron,
        labelStyle: const TextStyle(color: AppColors.darkText),
        side: const BorderSide(color: AppColors.darkDivider),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkDivider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkDivider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.darkSaffron, width: 1.5),
        ),
      ),
    );
  }
}
