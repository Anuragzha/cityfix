import 'package:flutter/material.dart';

/// Color tokens for the official CityFix Institutional Civic Portal theme.
///
/// Designed around Indian e-Governance clarity: crisp off-white canvas,
/// high-contrast ink typography, structured slate hairlines, Sovereign Navy
/// institutional authority, and restrained tricolour civic accents.
abstract final class CityFixColors {
  // Primary backgrounds and surfaces
  static const Color primaryBg = Color(0xFFF4F6F9);
  static const Color secondaryBg = Color(0xFFEDF1F7);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color sidebarBg = Color(0xFFFFFFFF);
  static const Color elevatedSurface = Color(0xFFE2E8F0);

  // Official institutional & governance accents
  static const Color govNavyHeader = Color(0xFF0B2545);
  static const Color saffronAccent = Color(0xFFD97706);
  static const Color indiaGreen = Color(0xFF15803D);

  // Brand and semantic accents
  static const Color primaryAccent = Color(0xFF0B3B75);
  static const Color primaryAccentHover = Color(0xFF082A54);
  static const Color secondaryAccent = Color(0xFF1D4ED8);
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFB45309);
  static const Color critical = Color(0xFFB91C1C);
  static const Color purpleAccent = Color(0xFF4338CA);
  static const Color orangeHeat = Color(0xFFEA580C);

  // Typography colors
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF64748B);
  static const Color textOnAccent = Color(0xFFFFFFFF);

  // Borders and dividers
  static const Color border = Color(0xFFCBD5E1);
  static const Color divider = Color(0xFFE2E8F0);
  static const Color focusRing = primaryAccent;

  // Map surface palette (Survey-style crisp cartography in Vector mode)
  static const Color mapOceanDark = Color(0xFFDDE8F3);
  static const Color mapLandDark = Color(0xFFFCFDFE);
  static const Color mapLandHighlight = Color(0xFFEEF3FA);
  static const Color mapStateBorder = Color(0xFF64748B);
  static const Color mapGridLine = Color(0xFFC8D6E6);
  static const Color mapSatelliteOcean = Color(0xFF071318);
  static const Color mapSatelliteLand = Color(0xFF10252C);
  static const Color mapSatelliteElevationLow = Color(0xFF152E36);
  static const Color mapSatelliteElevationHigh = Color(0xFF1D3E47);
  static const Color mapSatelliteBorder = Color(0xFF284D59);

  /// Subtle translucent background tint derived from a semantic accent.
  static Color tint(Color accent, [double alpha = 0.10]) =>
      accent.withValues(alpha: alpha);

  /// Subtle border tint derived from a semantic accent.
  static Color borderTint(Color accent, [double alpha = 0.30]) =>
      accent.withValues(alpha: alpha);
}
