import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';

/// Renders the Citizen mobile app inside an iPhone device chassis when running
/// in a desktop/tablet web browser, while preserving native mobile edge-to-edge
/// sizing on small screens or native Android/iOS installs.
class WebMobilePreviewFrame extends StatelessWidget {
  const WebMobilePreviewFrame({required this.child, super.key});

  final Widget child;

  static const double _deviceLogicalWidth = 390;
  static const double _deviceLogicalHeight = 844;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFF0B1F3A),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktopOrTablet = constraints.maxWidth >= 480;
          if (!isDesktopOrTablet) {
            return child;
          }

          return SafeArea(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: CityFixSpacing.md,
                  vertical: CityFixSpacing.md,
                ),
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: _IPhoneDeviceShell(
                    screenWidth: _deviceLogicalWidth,
                    screenHeight: _deviceLogicalHeight,
                    child: child,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _IPhoneDeviceShell extends StatelessWidget {
  const _IPhoneDeviceShell({
    required this.screenWidth,
    required this.screenHeight,
    required this.child,
  });

  final double screenWidth;
  final double screenHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final parentMedia = MediaQuery.maybeOf(context) ?? const MediaQueryData();
    final screenMedia = parentMedia.copyWith(
      size: Size(screenWidth, screenHeight),
      padding: const EdgeInsets.only(top: 42, bottom: 20),
      viewPadding: const EdgeInsets.only(top: 42, bottom: 20),
      devicePixelRatio: 2.0,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        // Left-side hardware mute + volume rocker buttons
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _HardwareSideButton(height: 28),
            SizedBox(height: 14),
            _HardwareSideButton(height: 50),
            SizedBox(height: 10),
            _HardwareSideButton(height: 50),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: const Color(0xFF04070D),
            borderRadius: BorderRadius.circular(52),
            border: Border.all(color: const Color(0xFF334155), width: 2.2),
            boxShadow: const <BoxShadow>[
              BoxShadow(
                color: Color(0xAA000000),
                blurRadius: 36,
                offset: Offset(0, 18),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(42),
            child: SizedBox(
              width: screenWidth,
              height: screenHeight,
              child: Stack(
                children: <Widget>[
                  MediaQuery(data: screenMedia, child: child),
                  // Top iPhone status bar + Dynamic Island notch
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    height: 42,
                    child: IgnorePointer(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              '9:41',
                              style: CityFixTypography.labelMedium.copyWith(
                                color: CityFixColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.none,
                              ),
                            ),
                            Container(
                              width: 112,
                              height: 28,
                              decoration: BoxDecoration(
                                color: const Color(0xFF020408),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFF1E293B),
                                  width: 1,
                                ),
                              ),
                              child: const Align(
                                alignment: Alignment(0.65, 0),
                                child: SizedBox(
                                  width: 9,
                                  height: 9,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Color(0xFF0F2744),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Icon(
                                  Icons.signal_cellular_alt_rounded,
                                  size: 14,
                                  color: CityFixColors.textPrimary,
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.wifi_rounded,
                                  size: 14,
                                  color: CityFixColors.textPrimary,
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.battery_full_rounded,
                                  size: 16,
                                  color: CityFixColors.textPrimary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  // Bottom iPhone Home Indicator pill
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 8,
                    child: IgnorePointer(
                      child: Center(
                        child: Container(
                          width: 128,
                          height: 4.5,
                          decoration: BoxDecoration(
                            color: CityFixColors.textPrimary.withValues(
                              alpha: 0.45,
                            ),
                            borderRadius: BorderRadius.circular(99),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Right-side hardware power button
        const _HardwareSideButton(height: 76),
      ],
    );
  }
}

class _HardwareSideButton extends StatelessWidget {
  const _HardwareSideButton({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 3,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF334155),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
