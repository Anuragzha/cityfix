import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers/admin_providers.dart';
import 'admin_sidebar.dart';
import 'admin_top_bar.dart';

/// Responsive desktop-first Command Center shell adapting gracefully below 1100px.
class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final currentPath = GoRouterState.of(context).uri.path;
    final collapsed = ref.watch(sidebarCollapsedProvider);
    final admin = ref.watch(adminAuthProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompactViewport = constraints.maxWidth < 1100;

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: CityFixColors.primaryBg,
          drawer: isCompactViewport
              ? Drawer(
                  backgroundColor: CityFixColors.sidebarBg,
                  width: 256,
                  child: AdminSidebar(
                    currentPath: currentPath,
                    collapsed: false,
                    isDrawerMode: true,
                    admin: admin,
                    unreadNotifications: unreadCount,
                    onToggleCollapse: () {},
                    onNavigate: (route) {
                      Navigator.of(context).pop();
                      context.go(route);
                    },
                  ),
                )
              : null,
          body: Column(
            children: <Widget>[
              const CityFixTricolourStrip(height: 3.5),
              Expanded(
                child: Row(
                  children: <Widget>[
                    if (!isCompactViewport)
                      AdminSidebar(
                        currentPath: currentPath,
                        collapsed: collapsed,
                        admin: admin,
                        unreadNotifications: unreadCount,
                        onToggleCollapse: () {
                          ref.read(sidebarCollapsedProvider.notifier).toggle();
                        },
                        onNavigate: (route) => context.go(route),
                      ),
                    Expanded(
                      child: Column(
                        children: <Widget>[
                          AdminTopBar(
                            showMenuButton: isCompactViewport,
                            onOpenDrawer: () =>
                                _scaffoldKey.currentState?.openDrawer(),
                          ),
                          Expanded(
                            child: Container(
                              color: CityFixColors.primaryBg,
                              child: widget.child,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
