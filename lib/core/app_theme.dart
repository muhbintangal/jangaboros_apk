import 'package:flutter/material.dart';

import 'app_spacing.dart';

abstract final class AppTheme {
  static final ThemeData light = _buildTheme(Brightness.light);
  static final ThemeData dark = _buildTheme(Brightness.dark);

  static LinearGradient pageGradient(Brightness brightness) =>
      brightness == Brightness.light
      ? const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE2F3EE), Color(0xFFF7FBF9), Color(0xFFD8EEE7)],
          stops: [0, 0.52, 1],
        )
      : const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF12221F), Color(0xFF0D1917), Color(0xFF18312C)],
          stops: [0, 0.52, 1],
        );

  static LinearGradient cardGradient(Brightness brightness) =>
      brightness == Brightness.light
      ? const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFFFFFF), Color(0xFFF5FBF9), Color(0xFFE1F4EE)],
          stops: [0, 0.58, 1],
        )
      : const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B302B), Color(0xFF152722), Color(0xFF203D36)],
          stops: [0, 0.58, 1],
        );

  static Widget withPageBackground(BuildContext context, Widget child) =>
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: pageGradient(Theme.of(context).brightness),
        ),
        child: child,
      );

  static ThemeData _buildTheme(Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final generatedScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF176B62),
      brightness: brightness,
    );
    final scheme = generatedScheme.copyWith(
      primary: isLight ? const Color(0xFF176B62) : const Color(0xFF87D5C7),
      onPrimary: isLight ? Colors.white : const Color(0xFF073A36),
      primaryContainer: isLight
          ? const Color(0xFFC8EDE5)
          : const Color(0xFF145E56),
      onPrimaryContainer: isLight
          ? const Color(0xFF0C3F3A)
          : const Color(0xFFCDF4EC),
      secondary: isLight ? const Color(0xFF3F8579) : const Color(0xFF9BCFC4),
      onSecondary: isLight ? Colors.white : const Color(0xFF143C37),
      secondaryContainer: isLight
          ? const Color(0xFFDCEFEA)
          : const Color(0xFF284D47),
      onSecondaryContainer: isLight
          ? const Color(0xFF163F39)
          : const Color(0xFFD4EEE8),
      tertiary: isLight ? const Color(0xFF5D998D) : const Color(0xFFB2D8CE),
      surface: isLight ? const Color(0xFFFCFEFD) : const Color(0xFF101B19),
      onSurface: isLight ? const Color(0xFF173B37) : const Color(0xFFE2F2EE),
      surfaceContainerLowest: isLight ? Colors.white : const Color(0xFF0A1312),
      surfaceContainerLow: isLight
          ? const Color(0xFFF6FBF9)
          : const Color(0xFF15221F),
      surfaceContainer: isLight
          ? const Color(0xFFEDF6F3)
          : const Color(0xFF192925),
      surfaceContainerHigh: isLight
          ? const Color(0xFFE6F1EE)
          : const Color(0xFF20332E),
      surfaceContainerHighest: isLight
          ? const Color(0xFFDFECE8)
          : const Color(0xFF2A3F3A),
      onSurfaceVariant: isLight
          ? const Color(0xFF4B6661)
          : const Color(0xFFB5C9C4),
      outline: isLight ? const Color(0xFF6E8883) : const Color(0xFF809A94),
      outlineVariant: isLight
          ? const Color(0xFFC8D9D5)
          : const Color(0xFF455C56),
    );
    final baseTextTheme = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
    ).textTheme;
    final textTheme = baseTextTheme.copyWith(
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
      ),
      titleMedium: baseTextTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainerLowest,
        margin: const EdgeInsets.only(bottom: AppSpacing.cardGap),
        elevation: 2,
        shadowColor: scheme.primary.withValues(alpha: 0.12),
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface.withValues(alpha: 0.92),
        indicatorColor: scheme.primaryContainer,
        elevation: 0,
        labelTextStyle: WidgetStatePropertyAll(
          textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: TextStyle(color: scheme.onInverseSurface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.secondaryContainer,
      ),
    );
  }
}
