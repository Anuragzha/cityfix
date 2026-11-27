import 'package:flutter/material.dart';

import '../../cityfix_design_system.dart';

/// Bundled `Inter` typography scale bound to `package:cityfix_design_system`.
abstract final class CityFixTypography {
  /// Raw family identifier declared in `packages/cityfix_design_system/pubspec.yaml`.
  static const String fontFamily = CityFixDesignSystemPackage.fontFamily;

  /// Package identifier required by external apps loading bundled Inter fonts.
  static const String fontPackage = CityFixDesignSystemPackage.packageName;

  /// Fully qualified font family key registered in Flutter's FontManifest.
  static const String resolvedFontFamily = 'packages/$fontPackage/$fontFamily';

  static const List<FontFeature> _tabular = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static const TextStyle displayLarge = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.6,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle displayMedium = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.22,
    letterSpacing: -0.5,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle displaySmall = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.25,
    letterSpacing: -0.4,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle headlineLarge = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.27,
    letterSpacing: -0.3,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle headlineMedium = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 1.3,
    letterSpacing: -0.25,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle headlineSmall = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 18,
    fontWeight: FontWeight.w600,
    height: 1.32,
    letterSpacing: -0.2,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    height: 1.35,
    letterSpacing: -0.15,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 15,
    fontWeight: FontWeight.w600,
    height: 1.38,
    letterSpacing: -0.1,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle titleSmall = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.4,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: CityFixColors.textSecondary,
  );

  static const TextStyle bodySmall = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 1.4,
    color: CityFixColors.textSecondary,
  );

  static const TextStyle labelLarge = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle labelMedium = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.3,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle labelSmall = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 11,
    fontWeight: FontWeight.w500,
    height: 1.25,
    color: CityFixColors.textMuted,
  );

  // Tabular numeric styles for KPI cards, charts, and counters
  static const TextStyle kpiValue = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.5,
    fontFeatures: _tabular,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle kpiValueCompact = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 1.15,
    letterSpacing: -0.3,
    fontFeatures: _tabular,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle numericLabel = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 1.25,
    fontFeatures: _tabular,
    color: CityFixColors.textPrimary,
  );

  static const TextStyle numericBody = TextStyle(
    fontFamily: fontFamily,
    package: fontPackage,
    fontSize: 13,
    fontWeight: FontWeight.w500,
    height: 1.35,
    fontFeatures: _tabular,
    color: CityFixColors.textSecondary,
  );

  /// Complete Material 3 [TextTheme] using the bundled Inter font family.
  static const TextTheme textTheme = TextTheme(
    displayLarge: displayLarge,
    displayMedium: displayMedium,
    displaySmall: displaySmall,
    headlineLarge: headlineLarge,
    headlineMedium: headlineMedium,
    headlineSmall: headlineSmall,
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
