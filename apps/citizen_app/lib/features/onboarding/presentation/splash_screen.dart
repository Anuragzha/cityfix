import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/firebase/firestore_user_repository.dart';
import '../../../core/providers/app_providers.dart';

/// Route 1: `/splash` — Brand launch screen transitioning smoothly to Welcome or Home.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late final AnimationController _animController;
  late final Animation<double> _stripReveal;
  late final Animation<double> _ringScale;
  late final Animation<double> _ringFade;
  late final Animation<double> _emblemScale;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _progressAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _stripReveal = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.0, 0.35, curve: Curves.easeOutCubic),
    );
    _ringScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.05, 0.58, curve: Curves.easeOutCubic),
      ),
    );
    _ringFade = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.05, 0.45, curve: Curves.easeOut),
    );
    _emblemScale = Tween<double>(begin: 0.80, end: 1.0).animate(
      CurvedAnimation(
        parent: _animController,
        curve: const Interval(0.14, 0.65, curve: Curves.easeOutBack),
      ),
    );
    _textFade = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.32, 0.78, curve: Curves.easeOut),
    );
    _textSlide = Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _animController,
            curve: const Interval(0.32, 0.78, curve: Curves.easeOutCubic),
          ),
        );
    _progressAnim = CurvedAnimation(
      parent: _animController,
      curve: const Interval(0.45, 1.0, curve: Curves.easeInOutCubic),
    );
    _animController.forward();

    final delay = ref.read(splashAutoAdvanceDelayProvider);
    if (delay != null) {
      _timer = Timer(delay, _handleAutoAdvance);
    }
  }

  Future<void> _handleAutoAdvance() async {
    if (!mounted) return;
    final auth = ref.read(authControllerProvider);
    var profile = ref.read(userProfileProvider);
    if (auth.isAuthenticated && auth.uid != null && profile == null) {
      final userRepo = ref.read(userRepositoryProvider);
      if (userRepo is FirestoreUserRepository) {
        try {
          profile = await userRepo.fetchProfile(auth.uid!);
          if (profile != null) {
            ref.read(userProfileProvider.notifier).syncLoadedProfile(profile);
          }
        } catch (_) {}
      }
    }
    if (!mounted) return;
    if (auth.isAuthenticated &&
        profile?.pinCode != null &&
        profile!.pinCode!.isNotEmpty) {
      context.go('/home');
    } else if (auth.isAuthenticated) {
      context.go('/setup/profile');
    } else {
      context.go('/welcome');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CityFixColors.cardBg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    FadeTransition(
                      opacity: _stripReveal,
                      child: SizeTransition(
                        sizeFactor: _stripReveal,
                        axis: Axis.horizontal,
                        child: const CityFixTricolourStrip(height: 4),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CityFixSpacing.xl,
                        vertical: CityFixSpacing.lg,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Stack(
                            alignment: Alignment.center,
                            children: <Widget>[
                              FadeTransition(
                                opacity: _ringFade,
                                child: ScaleTransition(
                                  scale: _ringScale,
                                  child: Container(
                                    width: 112,
                                    height: 112,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: CityFixColors.secondaryBg,
                                      border: Border.all(
                                        color: CityFixColors.border,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              ScaleTransition(
                                scale: _emblemScale,
                                child: const CityFixLogoMark(size: 76),
                              ),
                            ],
                          ),
                          const SizedBox(height: CityFixSpacing.lg),
                          FadeTransition(
                            opacity: _textFade,
                            child: SlideTransition(
                              position: _textSlide,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text(
                                    'CityFix',
                                    textAlign: TextAlign.center,
                                    style: CityFixTypography.displayLarge
                                        .copyWith(
                                          fontSize: 34,
                                          color: CityFixColors.govNavyHeader,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: -0.6,
                                        ),
                                  ),
                                  const SizedBox(height: CityFixSpacing.xs),
                                  Text(
                                    'National Civic Grievance & Urban Portal • India',
                                    textAlign: TextAlign.center,
                                    style: CityFixTypography.labelMedium
                                        .copyWith(
                                          color: CityFixColors.primaryAccent,
                                          fontWeight: FontWeight.w600,
                                        ),
                                  ),
                                  const SizedBox(height: CityFixSpacing.xxs),
                                  Text(
                                    'Report • Track • Improve',
                                    textAlign: TextAlign.center,
                                    style: CityFixTypography.bodySmall.copyWith(
                                      color: CityFixColors.textSecondary,
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: CityFixSpacing.xl),
                          AnimatedBuilder(
                            animation: _progressAnim,
                            builder: (context, _) {
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  SizedBox(
                                    width: 168,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        CityFixRadii.pill,
                                      ),
                                      child: LinearProgressIndicator(
                                        value: _progressAnim.value.clamp(
                                          0.08,
                                          1.0,
                                        ),
                                        minHeight: 4,
                                        backgroundColor:
                                            CityFixColors.secondaryBg,
                                        color: CityFixColors.primaryAccent,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: CityFixSpacing.xs),
                                  Text(
                                    'Initializing Municipal Portal Services...',
                                    style: CityFixTypography.labelSmall
                                        .copyWith(
                                          color: CityFixColors.textMuted,
                                        ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const CityFixSkylineArt(
                          height: 86,
                          backgroundColor: CityFixColors.cardBg,
                          wireframeOpacity: 0.35,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(CityFixSpacing.md),
                          child: CityFixButton(
                            label: 'Continue',
                            variant: CityFixButtonVariant.ghost,
                            size: CityFixButtonSize.small,
                            onPressed: _handleAutoAdvance,
                          ),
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
    );
  }
}
