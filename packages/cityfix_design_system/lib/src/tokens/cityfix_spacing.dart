import 'package:flutter/material.dart';

/// Spacing scale and standard padding tokens for CityFix layouts.
abstract final class CityFixSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 16.0;
  static const double lg = 20.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double xxxl = 48.0;

  static const EdgeInsets cardPadding = EdgeInsets.all(md);
  static const EdgeInsets compactCardPadding = EdgeInsets.all(sm);
  static const EdgeInsets pagePaddingMobile = EdgeInsets.symmetric(
    horizontal: md,
    vertical: sm,
  );
  static const EdgeInsets pagePaddingDesktop = EdgeInsets.all(xl);
  static const EdgeInsets inputPadding = EdgeInsets.symmetric(
    horizontal: sm,
    vertical: sm,
  );
}

/// Crisp, restrained institutional corner radii.
///
/// Inputs/badges use `6px` ([sm]), cards/buttons use `8px` ([md]),
/// and modals/map panels use `12px` ([lg]).
abstract final class CityFixRadii {
  static const double xs = 4.0;
  static const double sm = 6.0;
  static const double md = 8.0;
  static const double lg = 12.0;
  static const double pill = 999.0;

  static const BorderRadius inputRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius badgeRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius chipRadius = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(md));
  static const BorderRadius buttonRadius = BorderRadius.all(
    Radius.circular(md),
  );
  static const BorderRadius modalRadius = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius mapPanelRadius = BorderRadius.all(
    Radius.circular(lg),
  );
}

/// Responsive layout breakpoints shared by mobile and web shells.
abstract final class CityFixBreakpoints {
  static const double compactMobile = 360.0;
  static const double mobile = 600.0;
  static const double tablet = 900.0;
  static const double desktop = 1200.0;
  static const double wideDesktop = 1440.0;

  static bool isCompact(double width) => width < compactMobile;
  static bool isMobile(double width) => width < mobile;
  static bool isTablet(double width) => width >= mobile && width < desktop;
  static bool isDesktop(double width) => width >= desktop;
}

/// Standard UI animation durations.
abstract final class CityFixDurations {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 340);
}
