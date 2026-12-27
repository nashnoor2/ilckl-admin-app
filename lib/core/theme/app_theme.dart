import 'package:flutter/material.dart';

import 'app_tokens.dart';

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppTokens.navyPrimary,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFDCE6F7),
      onPrimaryContainer: AppTokens.navyDark,
      secondary: AppTokens.goldAccent,
      onSecondary: AppTokens.navyDark,
      secondaryContainer: Color(0xFFF8EFC8),
      onSecondaryContainer: Color(0xFF3E2E00),
      tertiary: AppTokens.emeraldSuccess,
      onTertiary: Colors.white,
      error: AppTokens.roseError,
      onError: Colors.white,
      errorContainer: AppTokens.roseBgLight,
      onErrorContainer: Color(0xFF881337),
      surface: AppTokens.surfaceLight,
      onSurface: AppTokens.navyDark,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Color(0xFFF1F4F9),
      surfaceContainer: Color(0xFFEAEEF5),
      surfaceContainerHigh: Color(0xFFE2E8F1),
      surfaceContainerHighest: Color(0xFFD8E0EC),
      onSurfaceVariant: Color(0xFF3D4F69),
      outline: Color(0xFF7B8BA3),
      outlineVariant: AppTokens.borderLight,
    );

    return _build(colorScheme, cardColor: AppTokens.cardLight);
  }

  static ThemeData dark() {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppTokens.goldLight,
      onPrimary: AppTokens.navyDark,
      primaryContainer: AppTokens.navyContainerDark,
      onPrimaryContainer: Color(0xFFE8EEF8),
      secondary: AppTokens.goldAccent,
      onSecondary: AppTokens.navyDark,
      secondaryContainer: Color(0xFF4A3B0E),
      onSecondaryContainer: Color(0xFFFBEBB3),
      tertiary: Color(0xFF34D399),
      onTertiary: Color(0xFF022C22),
      error: Color(0xFFFB7185),
      onError: Color(0xFF4C0519),
      errorContainer: AppTokens.roseBgDark,
      onErrorContainer: Color(0xFFFFE4E6),
      surface: AppTokens.surfaceDark,
      onSurface: Color(0xFFF0F4FA),
      surfaceContainerLowest: Color(0xFF060F1D),
      surfaceContainerLow: AppTokens.navyDark,
      surfaceContainer: AppTokens.navySurfaceDark,
      surfaceContainerHigh: Color(0xFF172C4D),
      surfaceContainerHighest: AppTokens.navyContainerDark,
      onSurfaceVariant: Color(0xFFB5C3D8),
      outline: Color(0xFF6B80A1),
      outlineVariant: AppTokens.borderDark,
    );

    return _build(colorScheme, cardColor: AppTokens.navySurfaceDark);
  }

  static ThemeData _build(ColorScheme colorScheme, {required Color cardColor}) {
    final isDark = colorScheme.brightness == Brightness.dark;
    final baseText = isDark
        ? Typography.material2021().white
        : Typography.material2021().black;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      textTheme: baseText.apply(
        bodyColor: colorScheme.onSurface,
        displayColor: colorScheme.onSurface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: isDark ? AppTokens.navyDark : AppTokens.navyPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
          letterSpacing: -0.2,
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? AppTokens.navyDark : Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: BorderSide(
            color: isDark ? AppTokens.goldLight : AppTokens.navyPrimary,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(AppTokens.minTouchTarget, AppTokens.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          ),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(AppTokens.minTouchTarget, AppTokens.minTouchTarget),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
          ),
          side: BorderSide(color: colorScheme.outline),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppTokens.minTouchTarget, AppTokens.minTouchTarget),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(AppTokens.minTouchTarget, AppTokens.minTouchTarget),
        ),
      ),
      chipTheme: ChipThemeData(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        backgroundColor: isDark ? AppTokens.navyDark : Colors.white,
        indicatorColor: isDark
            ? AppTokens.goldAccent.withValues(alpha: 0.24)
            : AppTokens.navyPrimary.withValues(alpha: 0.12),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? (isDark ? AppTokens.goldLight : AppTokens.navyPrimary)
                : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? (isDark ? AppTokens.goldLight : AppTokens.navyPrimary)
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: isDark ? AppTokens.navyDark : Colors.white,
        indicatorColor: isDark
            ? AppTokens.goldAccent.withValues(alpha: 0.24)
            : AppTokens.navyPrimary.withValues(alpha: 0.12),
        selectedIconTheme: IconThemeData(
          color: isDark ? AppTokens.goldLight : AppTokens.navyPrimary,
        ),
        selectedLabelTextStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: isDark ? AppTokens.goldLight : AppTokens.navyPrimary,
        ),
        unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
        unselectedLabelTextStyle: TextStyle(
          fontWeight: FontWeight.w500,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
        ),
      ),
    );
  }
}
