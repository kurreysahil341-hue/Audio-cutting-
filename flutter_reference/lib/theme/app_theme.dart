import 'package:flutter/material.dart';

class AppPalette {
  final Color canvas;
  final Color surface;
  final Color surfaceTint;
  final Color cardPurple;
  final Color cardPink;
  final Color iconBgPurple;
  final Color iconBgPink;
  final Color primary;
  final Color primaryInk;
  final Color secondary;
  final Color secondaryInk;
  final Color ink;
  final Color muted;
  final Color divider;
  final Color waveInactive;
  final Color waveExcludedOverlay;
  final Color navActiveBg;
  final Color navInactiveIcon;
  final Color successBg;
  final Color errorBg;

  const AppPalette({
    required this.canvas,
    required this.surface,
    required this.surfaceTint,
    required this.cardPurple,
    required this.cardPink,
    required this.iconBgPurple,
    required this.iconBgPink,
    required this.primary,
    required this.primaryInk,
    required this.secondary,
    required this.secondaryInk,
    required this.ink,
    required this.muted,
    required this.divider,
    required this.waveInactive,
    required this.waveExcludedOverlay,
    required this.navActiveBg,
    required this.navInactiveIcon,
    required this.successBg,
    required this.errorBg,
  });

  static const AppPalette light = AppPalette(
    canvas: Color(0xFFF8F5FC),
    surface: Color(0xFFFFFFFF),
    surfaceTint: Color(0xFFF2ECFA),
    cardPurple: Color(0xFFF1EAFC),
    cardPink: Color(0xFFFCEBF3),
    iconBgPurple: Color(0xFFE5D7FA),
    iconBgPink: Color(0xFFFAD9E9),
    primary: Color(0xFF8B5FD6),
    primaryInk: Color(0xFF6E42BA),
    secondary: Color(0xFFE05697),
    secondaryInk: Color(0xFFBE3373),
    ink: Color(0xFF221833),
    muted: Color(0xFF6D5F82),
    divider: Color(0xFFEAE1F5),
    waveInactive: Color(0xFFCFC2E3),
    waveExcludedOverlay: Color(0xA6E6DDF5),
    navActiveBg: Color(0xFFEFE8FA),
    navInactiveIcon: Color(0xFF7C6D92),
    successBg: Color(0xFFEFE8FA),
    errorBg: Color(0xFFFCE7F1),
  );

  static const AppPalette dark = AppPalette(
    canvas: Color(0xFF13101A),
    surface: Color(0xFF1C1627),
    surfaceTint: Color(0xFF241D32),
    cardPurple: Color(0xFF241C36),
    cardPink: Color(0xFF2C1B2B),
    iconBgPurple: Color(0xFF35294F),
    iconBgPink: Color(0xFF44253B),
    primary: Color(0xFFB798EE),
    primaryInk: Color(0xFFD5C1F4),
    secondary: Color(0xFFF18CBC),
    secondaryInk: Color(0xFFF4A9CC),
    ink: Color(0xFFF4EFFB),
    muted: Color(0xFFA89BBD),
    divider: Color(0xFF2A223A),
    waveInactive: Color(0xFF3A304E),
    waveExcludedOverlay: Color(0xB30D0A14),
    navActiveBg: Color(0xFF2D2242),
    navInactiveIcon: Color(0xFF988AB0),
    successBg: Color(0xFF28203B),
    errorBg: Color(0xFF3A1F31),
  );

  static AppPalette of(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark ? dark : light;
  }
}

ThemeData buildAppTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final palette = isDark ? AppPalette.dark : AppPalette.light;

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    scaffoldBackgroundColor: palette.canvas,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF8B5FD6),
      secondary: palette.secondary,
      brightness: brightness,
      surface: palette.surface,
    ),
    cardTheme: CardThemeData(
      color: palette.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: palette.canvas,
      foregroundColor: palette.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    dividerColor: palette.divider,
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: isDark ? const Color(0xFF160F24) : Colors.white,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: palette.primaryInk,
        minimumSize: const Size(48, 48),
        side: BorderSide(color: palette.divider, width: 1.5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(28),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
    ),
  );
}
