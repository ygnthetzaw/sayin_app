import 'package:flutter/material.dart';

const Color sayinSeed = Color(0xFF0E7C66);
const Color sayinExpense = Color(0xFFC2413B);
const Color sayinCredit = Color(0xFFB86E00);
const Color sayinWallet = Color(0xFF1D4E89);

/// Pyidaungsu draws stacked Myanmar consonants. Even leading plus a tall
/// line height keeps vowel signs inside the text box.
const String sayinFontFamily = 'Pyidaungsu';

const List<String> sayinFontFallback = [
  'Noto Sans Myanmar',
  'NotoSansMyanmar',
  'Padauk',
  'Roboto',
  'sans-serif',
];

ThemeData buildSayinTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(
    seedColor: sayinSeed,
    brightness: brightness,
  );
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    brightness: brightness,
    fontFamily: sayinFontFamily,
    fontFamilyFallback: sayinFontFallback,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
  final text = _textTheme(base.textTheme, scheme.onSurface);
  return base.copyWith(
    textTheme: text,
    primaryTextTheme: _textTheme(base.primaryTextTheme, scheme.onPrimary),
    scaffoldBackgroundColor: brightness == Brightness.light
        ? const Color(0xFFF3F6F4)
        : scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      centerTitle: false,
      toolbarHeight: 80,
      titleTextStyle: text.titleLarge,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surface,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 72,
      labelTextStyle: WidgetStatePropertyAll(
        text.labelMedium?.copyWith(height: 1.45),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        textStyle: text.titleMedium,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onInverseSurface),
    ),
  );
}

TextTheme _textTheme(TextTheme theme, Color color) {
  TextStyle paint(TextStyle? style, double size, FontWeight weight) {
    return (style ?? const TextStyle()).copyWith(
      fontFamily: sayinFontFamily,
      fontFamilyFallback: sayinFontFallback,
      height: 1.6,
      leadingDistribution: TextLeadingDistribution.even,
      fontSize: size,
      fontWeight: weight,
      color: color,
    );
  }

  return theme.copyWith(
    displaySmall: paint(theme.displaySmall, 36, FontWeight.w700),
    headlineMedium: paint(theme.headlineMedium, 28, FontWeight.w700),
    headlineSmall: paint(theme.headlineSmall, 22, FontWeight.w700),
    titleLarge: paint(theme.titleLarge, 20, FontWeight.w700),
    titleMedium: paint(theme.titleMedium, 16, FontWeight.w700),
    titleSmall: paint(theme.titleSmall, 14, FontWeight.w700),
    bodyLarge: paint(theme.bodyLarge, 16, FontWeight.w400),
    bodyMedium: paint(theme.bodyMedium, 14, FontWeight.w400),
    bodySmall: paint(theme.bodySmall, 12, FontWeight.w400),
    labelLarge: paint(theme.labelLarge, 15, FontWeight.w700),
    labelMedium: paint(theme.labelMedium, 12, FontWeight.w700),
    labelSmall: paint(theme.labelSmall, 11, FontWeight.w700),
  );
}
