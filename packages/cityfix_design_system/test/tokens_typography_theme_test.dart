import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Design tokens and typography', () {
    test('exposes exact Official GovTech Portal color palette', () {
      expect(CityFixColors.primaryBg, const Color(0xFFF4F6F9));
      expect(CityFixColors.secondaryBg, const Color(0xFFEDF1F7));
      expect(CityFixColors.cardBg, const Color(0xFFFFFFFF));
      expect(CityFixColors.sidebarBg, const Color(0xFFFFFFFF));
      expect(CityFixColors.elevatedSurface, const Color(0xFFE2E8F0));
      expect(CityFixColors.govNavyHeader, const Color(0xFF0B2545));
      expect(CityFixColors.saffronAccent, const Color(0xFFD97706));
      expect(CityFixColors.indiaGreen, const Color(0xFF15803D));
      expect(CityFixColors.primaryAccent, const Color(0xFF0B3B75));
      expect(CityFixColors.secondaryAccent, const Color(0xFF1D4ED8));
      expect(CityFixColors.success, const Color(0xFF15803D));
      expect(CityFixColors.warning, const Color(0xFFB45309));
      expect(CityFixColors.critical, const Color(0xFFB91C1C));
      expect(CityFixColors.purpleAccent, const Color(0xFF4338CA));
      expect(CityFixColors.textPrimary, const Color(0xFF0F172A));
      expect(CityFixColors.textSecondary, const Color(0xFF475569));
      expect(CityFixColors.textMuted, const Color(0xFF64748B));
      expect(CityFixColors.textOnAccent, const Color(0xFFFFFFFF));
      expect(CityFixColors.border, const Color(0xFFCBD5E1));
      expect(CityFixColors.divider, const Color(0xFFE2E8F0));
    });

    test('spacing, radii, and breakpoints match specification', () {
      expect(CityFixRadii.sm, 6.0);
      expect(CityFixRadii.md, 8.0);
      expect(CityFixRadii.lg, 12.0);
      expect(CityFixBreakpoints.isCompact(320), isTrue);
      expect(CityFixBreakpoints.isMobile(420), isTrue);
      expect(CityFixBreakpoints.isTablet(900), isTrue);
      expect(CityFixBreakpoints.isDesktop(1280), isTrue);
    });

    test(
      'all typography styles bind Inter to package:cityfix_design_system',
      () {
        const expectedFamily = 'packages/cityfix_design_system/Inter';
        expect(CityFixTypography.fontFamily, 'Inter');
        expect(CityFixTypography.fontPackage, 'cityfix_design_system');
        expect(CityFixTypography.resolvedFontFamily, expectedFamily);

        expect(CityFixTypography.displayLarge.fontFamily, expectedFamily);
        expect(CityFixTypography.headlineMedium.fontFamily, expectedFamily);
        expect(CityFixTypography.titleMedium.fontFamily, expectedFamily);
        expect(CityFixTypography.bodyLarge.fontFamily, expectedFamily);
        expect(CityFixTypography.bodyMedium.fontFamily, expectedFamily);
        expect(CityFixTypography.labelSmall.fontFamily, expectedFamily);
        expect(CityFixTypography.kpiValue.fontFamily, expectedFamily);
        expect(
          CityFixTypography.kpiValue.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );
      },
    );

    testWidgets(
      'external MaterialApp resolves bundled Inter assets and theme',
      (tester) async {
        // Verify bundled TTF assets exist for consumer apps
        for (final asset in const <String>[
          'assets/fonts/Inter-Regular.ttf',
          'assets/fonts/Inter-Medium.ttf',
          'assets/fonts/Inter-SemiBold.ttf',
          'assets/fonts/Inter-Bold.ttf',
        ]) {
          final data = await rootBundle.load(asset);
          expect(data.lengthInBytes, greaterThan(100000));
        }

        late BuildContext capturedContext;
        await tester.pumpWidget(
          MaterialApp(
            theme: CityFixTheme.lightTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  capturedContext = context;
                  return const Text('CityFix Inter Check');
                },
              ),
            ),
          ),
        );

        final theme = Theme.of(capturedContext);
        expect(theme.brightness, Brightness.light);
        expect(theme.scaffoldBackgroundColor, CityFixColors.primaryBg);
        expect(
          theme.textTheme.bodyMedium?.fontFamily,
          'packages/cityfix_design_system/Inter',
        );
        expect(
          DefaultTextStyle.of(capturedContext).style.fontFamily,
          'packages/cityfix_design_system/Inter',
        );
      },
    );
  });
}
