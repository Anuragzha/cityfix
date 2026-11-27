import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Route 3: `/onboarding` — 3-step introduction to CityFix India civic workflows.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<_OnboardingStep> _steps = <_OnboardingStep>[
    _OnboardingStep(
      icon: CityFixIcons.camera,
      accent: CityFixColors.primaryAccent,
      title: 'Report Issues in Seconds',
      description:
          'Capture photo evidence, choose the civic category, and pin the exact neighborhood location on the India map.',
      highlights: <String>[
        'Roads, Sanitation, Drainage, Electricity, Safety & Others',
        'Attach real photos from camera or photo gallery',
      ],
    ),
    _OnboardingStep(
      icon: CityFixIcons.issues,
      accent: CityFixColors.secondaryAccent,
      title: 'Track Every Status Update',
      description:
          'Follow transparent resolution milestones from initial report intake through municipal crew progress to final completion.',
      highlights: <String>[
        'Live vertical status timeline on every report',
        'Direct alerts when report status changes',
      ],
    ),
    _OnboardingStep(
      icon: CityFixIcons.pinCode,
      accent: CityFixColors.success,
      title: 'Built for Indian PIN Codes',
      description:
          'Verify your 6-digit Indian PIN code once to center local maps and prioritize neighborhood civic repairs.',
      highlights: <String>[
        'Covers all 28 States and 8 Union Territories',
        'Community upvotes highlight urgent public hazards',
      ],
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextOrFinish() {
    if (_currentPage < _steps.length - 1) {
      unawaited(
        _pageController.nextPage(
          duration: CityFixDurations.normal,
          curve: Curves.easeOutCubic,
        ),
      );
    } else {
      context.go('/auth/sign-up');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _currentPage == _steps.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: CityFixSpacing.md,
                vertical: CityFixSpacing.xs,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Flexible(
                    child: CityFixBrandHeader(logoSize: 28, showTagline: false),
                  ),
                  CityFixButton(
                    label: 'Skip',
                    variant: CityFixButtonVariant.ghost,
                    size: CityFixButtonSize.small,
                    onPressed: () => context.go('/auth/sign-up'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final step = _steps[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(CityFixSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const SizedBox(height: CityFixSpacing.md),
                        Center(
                          child: Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              color: CityFixColors.tint(step.accent, 0.14),
                              borderRadius: CityFixRadii.modalRadius,
                              border: Border.all(
                                color: CityFixColors.borderTint(
                                  step.accent,
                                  0.36,
                                ),
                              ),
                            ),
                            child: Icon(
                              step.icon,
                              size: 40,
                              color: step.accent,
                            ),
                          ),
                        ),
                        const SizedBox(height: CityFixSpacing.xl),
                        Text(
                          step.title,
                          textAlign: TextAlign.center,
                          style: CityFixTypography.headlineLarge,
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        Text(
                          step.description,
                          textAlign: TextAlign.center,
                          style: CityFixTypography.bodyMedium,
                        ),
                        const SizedBox(height: CityFixSpacing.xl),
                        CityFixCard(
                          variant: CityFixCardVariant.subtle,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: step.highlights.map((line) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: CityFixSpacing.xs - 2,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Icon(
                                      CityFixIcons.check,
                                      size: 16,
                                      color: step.accent,
                                    ),
                                    const SizedBox(width: CityFixSpacing.xs),
                                    Expanded(
                                      child: Text(
                                        line,
                                        style: CityFixTypography.bodySmall
                                            .copyWith(
                                              color: CityFixColors.textPrimary,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CityFixSpacing.xl,
                CityFixSpacing.sm,
                CityFixSpacing.xl,
                CityFixSpacing.lg,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(_steps.length, (index) {
                      final active = index == _currentPage;
                      return AnimatedContainer(
                        duration: CityFixDurations.fast,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: active
                              ? CityFixColors.primaryAccent
                              : CityFixColors.border,
                          borderRadius: BorderRadius.circular(
                            CityFixRadii.pill,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: CityFixSpacing.lg),
                  CityFixButton(
                    label: isLast ? 'Continue to Sign Up' : 'Next',
                    isExpanded: true,
                    size: CityFixButtonSize.large,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: _nextOrFinish,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingStep {
  const _OnboardingStep({
    required this.icon,
    required this.accent,
    required this.title,
    required this.description,
    required this.highlights,
  });

  final IconData icon;
  final Color accent;
  final String title;
  final String description;
  final List<String> highlights;
}
