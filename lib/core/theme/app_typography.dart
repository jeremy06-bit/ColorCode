import 'package:material_ui/material_ui.dart';
import 'app_colors.dart';

/// ColorCode Design System — Typography & Tabular Monospace Styles
/// Uses offline-safe font stacks matching Plus Jakarta Sans / Inter / JetBrains Mono.
abstract final class AppTypography {
  static const String displayFamily = 'Plus Jakarta Sans';
  static const List<String> displayFallback = [
    'Space Grotesk',
    'Segoe UI',
    'Roboto',
    'Helvetica Neue',
    'sans-serif',
  ];

  static const String bodyFamily = 'Inter';
  static const List<String> bodyFallback = [
    'Segoe UI',
    'Roboto',
    'Helvetica Neue',
    'sans-serif',
  ];

  static const String monoFamily = 'JetBrains Mono';
  static const List<String> monoFallback = [
    'Roboto Mono',
    'Consolas',
    'SFMono-Regular',
    'Menlo',
    'Courier New',
    'monospace',
  ];

  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];

  // ---- Specialized Industrial Data Styles (Mobile Ergonomic Scale) ----
  static const TextStyle scaleReadout = TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: monoFallback,
    fontSize: 42,
    fontWeight: FontWeight.w700,
    height: 1.08,
    letterSpacing: -0.6,
    fontFeatures: tabular,
    color: AppColors.ochreAccent,
  );

  static const TextStyle scaleSubReadout = TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: monoFallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.2,
    fontFeatures: tabular,
    color: AppColors.pureWhite,
  );

  static const TextStyle monoLarge = TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: monoFallback,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.25,
    fontFeatures: tabular,
    color: AppColors.inkPrimary,
  );

  static const TextStyle monoValue = TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: monoFallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    fontFeatures: tabular,
    color: AppColors.inkPrimary,
  );

  static const TextStyle labelBadge = TextStyle(
    fontFamily: monoFamily,
    fontFamilyFallback: monoFallback,
    fontSize: 12,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: 0.4,
    fontFeatures: tabular,
  );

  static const TextStyle sectionOverline = TextStyle(
    fontFamily: displayFamily,
    fontFamilyFallback: displayFallback,
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.1,
    height: 1.3,
    color: AppColors.inkSecondary,
  );

  static TextTheme buildTextTheme({
    required Color primary,
    required Color secondary,
  }) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: displayFamily,
        fontFamilyFallback: displayFallback,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        height: 1.2,
        color: primary,
      ),
      headlineLarge: TextStyle(
        fontFamily: displayFamily,
        fontFamilyFallback: displayFallback,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        height: 1.25,
        color: primary,
      ),
      headlineMedium: TextStyle(
        fontFamily: displayFamily,
        fontFamilyFallback: displayFallback,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        height: 1.25,
        color: primary,
      ),
      titleLarge: TextStyle(
        fontFamily: displayFamily,
        fontFamilyFallback: displayFallback,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: primary,
      ),
      titleMedium: TextStyle(
        fontFamily: bodyFamily,
        fontFamilyFallback: bodyFallback,
        fontSize: 15.5,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: primary,
      ),
      titleSmall: TextStyle(
        fontFamily: bodyFamily,
        fontFamilyFallback: bodyFallback,
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.35,
        color: primary,
      ),
      bodyLarge: TextStyle(
        fontFamily: bodyFamily,
        fontFamilyFallback: bodyFallback,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: primary,
      ),
      bodyMedium: TextStyle(
        fontFamily: bodyFamily,
        fontFamilyFallback: bodyFallback,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: primary,
      ),
      bodySmall: TextStyle(
        fontFamily: bodyFamily,
        fontFamilyFallback: bodyFallback,
        fontSize: 12.5,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: secondary,
      ),
      labelLarge: TextStyle(
        fontFamily: displayFamily,
        fontFamilyFallback: displayFallback,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: primary,
      ),
      labelMedium: TextStyle(
        fontFamily: bodyFamily,
        fontFamilyFallback: bodyFallback,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: secondary,
      ),
      labelSmall: TextStyle(
        fontFamily: monoFamily,
        fontFamilyFallback: monoFallback,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.3,
        fontFeatures: tabular,
        color: secondary,
      ),
    );
  }
}
