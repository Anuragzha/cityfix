import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tokens/cityfix_colors.dart';
import '../tokens/cityfix_spacing.dart';
import '../typography/cityfix_typography.dart';

/// Material 3 theme builder for CityFix official Citizen & Admin portals.
abstract final class CityFixTheme {
  /// Primary Official Government / Civic Portal light theme.
  static ThemeData get lightTheme {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: CityFixColors.primaryAccent,
      onPrimary: CityFixColors.textOnAccent,
      primaryContainer: CityFixColors.elevatedSurface,
      onPrimaryContainer: CityFixColors.textPrimary,
      secondary: CityFixColors.secondaryAccent,
      onSecondary: CityFixColors.textOnAccent,
      secondaryContainer: CityFixColors.secondaryBg,
      onSecondaryContainer: CityFixColors.textPrimary,
      tertiary: CityFixColors.purpleAccent,
      onTertiary: CityFixColors.textOnAccent,
      error: CityFixColors.critical,
      onError: CityFixColors.textOnAccent,
      surface: CityFixColors.cardBg,
      onSurface: CityFixColors.textPrimary,
      surfaceContainerLowest: CityFixColors.cardBg,
      surfaceContainerLow: CityFixColors.primaryBg,
      surfaceContainer: CityFixColors.secondaryBg,
      surfaceContainerHigh: CityFixColors.elevatedSurface,
      surfaceContainerHighest: CityFixColors.elevatedSurface,
      onSurfaceVariant: CityFixColors.textSecondary,
      outline: CityFixColors.border,
      outlineVariant: CityFixColors.divider,
      shadow: Color(0x1A0F172A),
      scrim: Colors.black54,
      inverseSurface: CityFixColors.govNavyHeader,
      onInverseSurface: Color(0xFFFFFFFF),
      inversePrimary: Color(0xFF93C5FD),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: colorScheme,
      fontFamily: CityFixTypography.resolvedFontFamily,
      scaffoldBackgroundColor: CityFixColors.primaryBg,
      canvasColor: CityFixColors.sidebarBg,
      textTheme: CityFixTypography.textTheme,
      primaryTextTheme: CityFixTypography.textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: CityFixColors.cardBg,
        foregroundColor: CityFixColors.textPrimary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: CityFixTypography.titleLarge,
        iconTheme: IconThemeData(color: CityFixColors.textPrimary, size: 22),
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        shape: Border(bottom: BorderSide(color: CityFixColors.border)),
      ),
      cardTheme: const CardThemeData(
        color: CityFixColors.cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: CityFixRadii.cardRadius,
          side: BorderSide(color: CityFixColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: CityFixColors.cardBg,
        contentPadding: CityFixSpacing.inputPadding,
        hintStyle: CityFixTypography.bodyMedium.copyWith(
          color: CityFixColors.textMuted,
        ),
        labelStyle: CityFixTypography.bodyMedium.copyWith(
          color: CityFixColors.textSecondary,
        ),
        helperStyle: CityFixTypography.bodySmall.copyWith(
          color: CityFixColors.textMuted,
        ),
        errorStyle: CityFixTypography.bodySmall.copyWith(
          color: CityFixColors.critical,
        ),
        prefixIconColor: CityFixColors.textSecondary,
        suffixIconColor: CityFixColors.textSecondary,
        border: const OutlineInputBorder(
          borderRadius: CityFixRadii.inputRadius,
          borderSide: BorderSide(color: CityFixColors.border),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: CityFixRadii.inputRadius,
          borderSide: BorderSide(color: CityFixColors.border),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: CityFixRadii.inputRadius,
          borderSide: BorderSide(
            color: CityFixColors.primaryAccent,
            width: 1.5,
          ),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: CityFixRadii.inputRadius,
          borderSide: BorderSide(color: CityFixColors.critical),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: CityFixRadii.inputRadius,
          borderSide: BorderSide(color: CityFixColors.critical, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: CityFixRadii.inputRadius,
          borderSide: BorderSide(
            color: CityFixColors.border.withValues(alpha: 0.65),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: CityFixColors.primaryAccent,
          foregroundColor: CityFixColors.textOnAccent,
          disabledBackgroundColor: CityFixColors.elevatedSurface,
          disabledForegroundColor: CityFixColors.textMuted,
          elevation: 0,
          textStyle: CityFixTypography.labelLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: CityFixSpacing.md,
            vertical: CityFixSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: CityFixRadii.buttonRadius,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CityFixColors.primaryAccent,
          foregroundColor: CityFixColors.textOnAccent,
          disabledBackgroundColor: CityFixColors.elevatedSurface,
          disabledForegroundColor: CityFixColors.textMuted,
          elevation: 0,
          textStyle: CityFixTypography.labelLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: CityFixSpacing.md,
            vertical: CityFixSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: CityFixRadii.buttonRadius,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: CityFixColors.primaryAccent,
          backgroundColor: CityFixColors.cardBg,
          side: const BorderSide(color: CityFixColors.border),
          textStyle: CityFixTypography.labelLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: CityFixSpacing.md,
            vertical: CityFixSpacing.sm,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: CityFixRadii.buttonRadius,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: CityFixColors.primaryAccent,
          textStyle: CityFixTypography.labelLarge,
          padding: const EdgeInsets.symmetric(
            horizontal: CityFixSpacing.sm,
            vertical: CityFixSpacing.xs,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: CityFixRadii.buttonRadius,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: CityFixColors.secondaryBg,
        selectedColor: CityFixColors.primaryAccent,
        disabledColor: CityFixColors.divider,
        secondarySelectedColor: CityFixColors.primaryAccent,
        labelStyle: CityFixTypography.labelMedium.copyWith(
          color: CityFixColors.textSecondary,
        ),
        secondaryLabelStyle: CityFixTypography.labelMedium.copyWith(
          color: CityFixColors.textOnAccent,
        ),
        side: const BorderSide(color: CityFixColors.border),
        shape: const RoundedRectangleBorder(
          borderRadius: CityFixRadii.chipRadius,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: CityFixSpacing.sm,
          vertical: CityFixSpacing.xs,
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: CityFixColors.cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        titleTextStyle: CityFixTypography.titleLarge,
        contentTextStyle: CityFixTypography.bodyMedium,
        shape: RoundedRectangleBorder(
          borderRadius: CityFixRadii.modalRadius,
          side: BorderSide(color: CityFixColors.border),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: CityFixColors.cardBg,
        surfaceTintColor: Colors.transparent,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(CityFixRadii.lg),
          ),
          side: BorderSide(color: CityFixColors.border),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: CityFixColors.divider,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: CityFixColors.govNavyHeader,
        contentTextStyle: CityFixTypography.bodyMedium.copyWith(
          color: const Color(0xFFFFFFFF),
        ),
        actionTextColor: const Color(0xFFFBBF24),
        behavior: SnackBarBehavior.floating,
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: CityFixRadii.inputRadius,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        indicatorColor: CityFixColors.primaryAccent,
        labelColor: CityFixColors.primaryAccent,
        unselectedLabelColor: CityFixColors.textSecondary,
        dividerColor: CityFixColors.divider,
        labelStyle: CityFixTypography.labelLarge,
        unselectedLabelStyle: CityFixTypography.labelLarge.copyWith(
          color: CityFixColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: CityFixColors.sidebarBg,
        surfaceTintColor: Colors.transparent,
        indicatorColor: CityFixColors.tint(CityFixColors.primaryAccent, 0.12),
        elevation: 0,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return CityFixTypography.labelSmall.copyWith(
            color: isSelected
                ? CityFixColors.primaryAccent
                : CityFixColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? CityFixColors.primaryAccent
                : CityFixColors.textSecondary,
            size: 22,
          );
        }),
      ),
      iconTheme: const IconThemeData(
        color: CityFixColors.textPrimary,
        size: 22,
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: CityFixColors.primaryAccent,
        linearTrackColor: CityFixColors.divider,
        circularTrackColor: CityFixColors.divider,
      ),
    );
  }

  /// Alias kept for backward compatibility; resolves to the official portal theme.
  static ThemeData get darkTheme => lightTheme;
}
