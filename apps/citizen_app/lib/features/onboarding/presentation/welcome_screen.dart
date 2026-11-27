import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Route 2: `/welcome` — Primary welcome landing screen matching CityFix references.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CityFixColors.primaryBg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            const CityFixTricolourStrip(height: 3.5),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                      horizontal: CityFixSpacing.lg,
                      vertical: CityFixSpacing.lg,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: (constraints.maxHeight - CityFixSpacing.xl)
                            .clamp(0.0, double.infinity),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Container(
                            padding: const EdgeInsets.all(CityFixSpacing.lg),
                            decoration: BoxDecoration(
                              color: CityFixColors.cardBg,
                              borderRadius: CityFixRadii.cardRadius,
                              border: Border.all(color: CityFixColors.border),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const CityFixBrandHeader(
                                  direction: Axis.vertical,
                                  logoSize: 64,
                                  wordmarkFontSize: 30,
                                  tagline: 'CITIZEN GRIEVANCE PORTAL • INDIA',
                                ),
                                const SizedBox(height: CityFixSpacing.md),
                                const Divider(height: 1),
                                const SizedBox(height: CityFixSpacing.md),
                                Text(
                                  'Report local civic issues across Indian municipalities and track audited resolution progress transparently.',
                                  textAlign: TextAlign.center,
                                  style: CityFixTypography.bodyMedium.copyWith(
                                    color: CityFixColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: CityFixSpacing.lg),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'Report • Track • Improve',
                                textAlign: TextAlign.center,
                                style: CityFixTypography.labelMedium.copyWith(
                                  color: CityFixColors.textSecondary,
                                  letterSpacing: 0.4,
                                ),
                              ),
                              const SizedBox(height: CityFixSpacing.sm),
                              const CityFixSkylineArt(height: 92),
                              const SizedBox(height: CityFixSpacing.md),
                              CityFixButton(
                                label: 'Get Started',
                                isExpanded: true,
                                size: CityFixButtonSize.large,
                                trailingIcon: Icons.arrow_forward_rounded,
                                onPressed: () => context.go('/onboarding'),
                              ),
                              const SizedBox(height: CityFixSpacing.sm),
                              CityFixButton(
                                label: 'Sign In',
                                variant: CityFixButtonVariant.outlined,
                                isExpanded: true,
                                size: CityFixButtonSize.medium,
                                onPressed: () => context.go('/auth/sign-in'),
                              ),
                              const SizedBox(height: CityFixSpacing.xs),
                              CityFixButton(
                                label: 'Browse Citizen Dashboard',
                                variant: CityFixButtonVariant.ghost,
                                size: CityFixButtonSize.small,
                                onPressed: () => context.go('/home'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
