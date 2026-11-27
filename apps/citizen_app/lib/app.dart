import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/providers/app_providers.dart';
import 'routing/app_router.dart';
import 'shared/widgets/web_mobile_preview_frame.dart';

/// Root Citizen Mobile Application widget configured with `CityFixTheme.lightTheme`.
class CitizenApp extends ConsumerWidget {
  const CitizenApp({super.key, this.router, this.forceWebDeviceFrame});

  /// Optional router override for tests and deep-link verification.
  final GoRouter? router;

  /// Optional test override controlling the web-only iPhone device bezel.
  @visibleForTesting
  final bool? forceWebDeviceFrame;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeRouter = router ?? ref.watch(appRouterProvider);
    final showWebPhoneFrame = forceWebDeviceFrame ?? kIsWeb;

    // Keep real-time notification listener alive across all routes/tabs.
    ref.watch(notificationsProvider);
    citizenNotificationNavigator = (route) => activeRouter?.push(route);

    final app = MaterialApp.router(
      title: 'CityFix',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: citizenScaffoldMessengerKey,
      theme: CityFixTheme.lightTheme,
      routerConfig: activeRouter,
    );

    if (!showWebPhoneFrame) {
      return app;
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: WebMobilePreviewFrame(child: app),
    );
  }
}
