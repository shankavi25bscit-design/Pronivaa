import 'package:flutter/material.dart';

/// Semantic accent colors paired with Material 3 light & dark themes.
class PronivaColors {
  const PronivaColors._();

  static const Color seedBlue = Color(0xFF2B6CB0);
  static const Color successLight = Color(0xFF1F7A4D);
  static const Color successContainerLight = Color(0xFFD8F3E5);
  static const Color successDark = Color(0xFF7AD6A3);
  static const Color successContainerDark = Color(0xFF14422B);

  static const Color hintLight = Color(0xFF9A6300);
  static const Color hintContainerLight = Color(0xFFFFF0CE);
  static const Color hintDark = Color(0xFFF5C86B);
  static const Color hintContainerDark = Color(0xFF47320A);
}

/// Builds accessible Material 3 Light and Dark themes for Proniva.
class AppTheme {
  const AppTheme._();

  static ThemeData light({bool highContrast = false}) =>
      _buildTheme(Brightness.light, highContrast: highContrast);

  static ThemeData dark({bool highContrast = false}) =>
      _buildTheme(Brightness.dark, highContrast: highContrast);

  static ThemeData _buildTheme(
    Brightness brightness, {
    bool highContrast = false,
  }) {
    final isDark = brightness == Brightness.dark;
    final baseScheme = ColorScheme.fromSeed(
      seedColor: PronivaColors.seedBlue,
      brightness: brightness,
    );
    final colorScheme = highContrast
        ? baseScheme.copyWith(
            surface: isDark ? Colors.black : Colors.white,
            onSurface: isDark ? Colors.white : Colors.black,
            outline: isDark ? Colors.white70 : Colors.black87,
            outlineVariant: isDark ? Colors.white54 : Colors.black54,
          )
        : baseScheme;

    final baseTextTheme = ThemeData(brightness: brightness).textTheme;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      focusColor: colorScheme.primary.withAlpha(isDark ? 72 : 48),
      scaffoldBackgroundColor: highContrast
          ? (isDark ? Colors.black : Colors.white)
          : (isDark ? const Color(0xFF0F141B) : const Color(0xFFF5F8FC)),
      textTheme: baseTextTheme.copyWith(
        headlineMedium: baseTextTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.5,
        ),
        headlineSmall: baseTextTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleLarge: baseTextTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: baseTextTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: baseTextTheme.bodyLarge?.copyWith(
          height: 1.5,
        ),
        bodyMedium: baseTextTheme.bodyMedium?.copyWith(
          height: 1.45,
        ),
        bodySmall: baseTextTheme.bodySmall?.copyWith(
          height: 1.4,
        ),
        labelLarge: baseTextTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: 0.15,
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor:
            isDark ? const Color(0xFF0F141B) : const Color(0xFFF5F8FC),
        foregroundColor: colorScheme.onSurface,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 70,
        elevation: 0,
        backgroundColor:
            isDark ? const Color(0xFF161D26) : Colors.white,
        indicatorColor: colorScheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1B2430) : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.8),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
