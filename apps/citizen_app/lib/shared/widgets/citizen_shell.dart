import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/app_providers.dart';
import 'citizen_bottom_nav.dart';

/// Shell scaffold wrapping top-level citizen tabs with the 5-slot bottom bar.
class CitizenMainShell extends ConsumerWidget {
  const CitizenMainShell({
    required this.locationPath,
    required this.child,
    super.key,
  });

  final String locationPath;
  final Widget child;

  CitizenNavTab? _resolveActiveTab(String path) {
    if (path.startsWith('/home')) return CitizenNavTab.home;
    if (path.startsWith('/map')) return CitizenNavTab.map;
    if (path.startsWith('/notifications')) return CitizenNavTab.alerts;
    if (path.startsWith('/profile')) return CitizenNavTab.profile;
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final activeTab = _resolveActiveTab(locationPath);

    return Scaffold(
      body: child,
      bottomNavigationBar: CityFixBottomNavBar(
        activeTab: activeTab,
        unreadAlertsCount: unreadCount,
      ),
    );
  }
}
