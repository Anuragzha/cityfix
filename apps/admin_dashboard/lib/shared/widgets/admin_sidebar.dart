import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';

import '../../config/app_config.dart';

/// Descriptor for a single Admin Command Center sidebar navigation destination.
@immutable
class AdminNavItem {
  const AdminNavItem({
    required this.label,
    required this.route,
    required this.icon,
    this.badgeCount = 0,
  });

  final String label;
  final String route;
  final IconData icon;
  final int badgeCount;
}

/// Persistent `#0B1423` collapsible navigation rail matching the approved
/// CityFix Admin Command Center aesthetic.
class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    required this.currentPath,
    required this.collapsed,
    required this.onNavigate,
    required this.onToggleCollapse,
    super.key,
    this.admin,
    this.unreadNotifications = 0,
    this.isDrawerMode = false,
  });

  final String currentPath;
  final bool collapsed;
  final ValueChanged<String> onNavigate;
  final VoidCallback onToggleCollapse;
  final AdminProfile? admin;
  final int unreadNotifications;
  final bool isDrawerMode;

  @override
  Widget build(BuildContext context) {
    final effectiveCollapsed = isDrawerMode ? false : collapsed;
    final width = effectiveCollapsed ? 76.0 : 244.0;

    final primaryItems = <AdminNavItem>[
      const AdminNavItem(
        label: 'Dashboard',
        route: '/dashboard',
        icon: CityFixIcons.dashboard,
      ),
      const AdminNavItem(
        label: 'Priority Intel',
        route: '/intelligence',
        icon: CityFixIcons.intelligence,
      ),
      const AdminNavItem(
        label: 'India Map',
        route: '/map',
        icon: CityFixIcons.map,
      ),
      const AdminNavItem(
        label: 'Heatmap Studio',
        route: '/heatmap',
        icon: Icons.layers_rounded,
      ),
      const AdminNavItem(
        label: 'Issues',
        route: '/issues',
        icon: CityFixIcons.issues,
      ),
      const AdminNavItem(
        label: 'Categories',
        route: '/categories',
        icon: Icons.category_rounded,
      ),
    ];

    final directoryItems = <AdminNavItem>[
      const AdminNavItem(
        label: 'Region Filters',
        route: '/filters/region',
        icon: Icons.public_rounded,
      ),
      const AdminNavItem(
        label: 'PIN Filters',
        route: '/filters/pincode',
        icon: CityFixIcons.pinCode,
      ),
      const AdminNavItem(
        label: 'Users',
        route: '/users',
        icon: CityFixIcons.users,
      ),
    ];

    final insightsItems = <AdminNavItem>[
      const AdminNavItem(
        label: 'Analytics',
        route: '/analytics',
        icon: CityFixIcons.analytics,
      ),
      const AdminNavItem(
        label: 'Reports',
        route: '/reports',
        icon: Icons.description_rounded,
      ),
      AdminNavItem(
        label: 'Notifications',
        route: '/notifications',
        icon: CityFixIcons.alerts,
        badgeCount: unreadNotifications,
      ),
      const AdminNavItem(
        label: 'Settings',
        route: '/settings',
        icon: CityFixIcons.settings,
      ),
    ];

    return Container(
      width: width,
      decoration: const BoxDecoration(
        color: CityFixColors.sidebarBg,
        border: Border(right: BorderSide(color: CityFixColors.border)),
      ),
      child: Column(
        children: <Widget>[
          // Brand header + collapse toggle
          Padding(
            padding: EdgeInsets.fromLTRB(
              effectiveCollapsed ? CityFixSpacing.sm : CityFixSpacing.md,
              CityFixSpacing.md,
              effectiveCollapsed ? CityFixSpacing.sm : CityFixSpacing.sm,
              CityFixSpacing.sm,
            ),
            child: effectiveCollapsed
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      InkWell(
                        onTap: () => onNavigate('/dashboard'),
                        borderRadius: CityFixRadii.badgeRadius,
                        child: const CityFixLogoMark(size: 30),
                      ),
                      const SizedBox(height: CityFixSpacing.xs),
                      IconButton(
                        tooltip: 'Expand sidebar',
                        onPressed: onToggleCollapse,
                        icon: const Icon(
                          Icons.keyboard_double_arrow_right_rounded,
                          size: 18,
                          color: CityFixColors.textSecondary,
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: <Widget>[
                      Expanded(
                        child: InkWell(
                          onTap: () => onNavigate('/dashboard'),
                          borderRadius: CityFixRadii.badgeRadius,
                          child: const CityFixBrandHeader(
                            logoSize: 32,
                            wordmarkFontSize: 20,
                          ),
                        ),
                      ),
                      if (!isDrawerMode)
                        IconButton(
                          tooltip: 'Collapse sidebar',
                          onPressed: onToggleCollapse,
                          icon: const Icon(
                            Icons.keyboard_double_arrow_left_rounded,
                            size: 18,
                            color: CityFixColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
          ),
          const Divider(height: 1),
          // Scrollable navigation destinations
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: CityFixSpacing.sm,
                vertical: CityFixSpacing.xs,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _SidebarSection(
                    title: 'COMMAND',
                    collapsed: effectiveCollapsed,
                    items: primaryItems,
                    currentPath: currentPath,
                    onNavigate: onNavigate,
                  ),
                  const SizedBox(height: CityFixSpacing.xs),
                  _SidebarSection(
                    title: 'GEOGRAPHY & PEOPLE',
                    collapsed: effectiveCollapsed,
                    items: directoryItems,
                    currentPath: currentPath,
                    onNavigate: onNavigate,
                  ),
                  const SizedBox(height: CityFixSpacing.xs),
                  _SidebarSection(
                    title: 'INSIGHTS & SYSTEM',
                    collapsed: effectiveCollapsed,
                    items: insightsItems,
                    currentPath: currentPath,
                    onNavigate: onNavigate,
                  ),
                ],
              ),
            ),
          ),
          // Bottom jurisdiction + skyline card (matching Reference 1)
          if (!effectiveCollapsed)
            _JurisdictionFooterCard(
              admin: admin,
              onTap: () => onNavigate('/profile'),
            ),
        ],
      ),
    );
  }
}

class _SidebarSection extends StatelessWidget {
  const _SidebarSection({
    required this.title,
    required this.collapsed,
    required this.items,
    required this.currentPath,
    required this.onNavigate,
  });

  final String title;
  final bool collapsed;
  final List<AdminNavItem> items;
  final String currentPath;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (!collapsed)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CityFixSpacing.xs,
              CityFixSpacing.xxs,
              CityFixSpacing.xs,
              CityFixSpacing.xs,
            ),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CityFixTypography.labelSmall.copyWith(
                letterSpacing: 0.7,
                fontSize: 10,
              ),
            ),
          ),
        ...items.map((item) {
          final isSelected = _matchesRoute(currentPath, item.route);
          return Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: _SidebarNavTile(
              item: item,
              isSelected: isSelected,
              collapsed: collapsed,
              onTap: () => onNavigate(item.route),
            ),
          );
        }),
      ],
    );
  }

  bool _matchesRoute(String path, String route) {
    if (path == route) return true;
    if (route == '/issues' && path.startsWith('/issues/')) return true;
    if (route == '/users' && path.startsWith('/users/')) return true;
    return false;
  }
}

class _SidebarNavTile extends StatelessWidget {
  const _SidebarNavTile({
    required this.item,
    required this.isSelected,
    required this.collapsed,
    required this.onTap,
  });

  final AdminNavItem item;
  final bool isSelected;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = isSelected ? CityFixColors.primaryAccent : Colors.transparent;
    final fg = isSelected
        ? CityFixColors.textOnAccent
        : CityFixColors.textSecondary;

    final tile = Material(
      color: bg,
      borderRadius: CityFixRadii.buttonRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: CityFixRadii.buttonRadius,
        child: Container(
          height: 33,
          padding: EdgeInsets.symmetric(
            horizontal: collapsed ? 0 : CityFixSpacing.sm,
          ),
          alignment: collapsed ? Alignment.center : Alignment.centerLeft,
          child: collapsed
              ? Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    Icon(item.icon, size: 20, color: fg),
                    if (item.badgeCount > 0)
                      Positioned(
                        right: -4,
                        top: -3,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: CityFixColors.critical,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                )
              : Row(
                  children: <Widget>[
                    Icon(item.icon, size: 19, color: fg),
                    const SizedBox(width: CityFixSpacing.sm),
                    Expanded(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CityFixTypography.labelMedium.copyWith(
                          fontSize: 13,
                          color: fg,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (item.badgeCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.white.withValues(alpha: 0.22)
                              : CityFixColors.tint(CityFixColors.critical, 0.2),
                          borderRadius: CityFixRadii.badgeRadius,
                        ),
                        child: Text(
                          '${item.badgeCount}',
                          style: CityFixTypography.numericLabel.copyWith(
                            fontSize: 10,
                            color: isSelected
                                ? CityFixColors.textOnAccent
                                : CityFixColors.critical,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ),
    );

    if (collapsed) {
      return Tooltip(message: item.label, child: tile);
    }
    return tile;
  }
}

class _JurisdictionFooterCard extends StatelessWidget {
  const _JurisdictionFooterCard({required this.admin, required this.onTap});

  final AdminProfile? admin;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final jurisdiction = admin?.municipalityName?.trim().isNotEmpty == true
        ? admin!.municipalityName!
        : 'All India Command';
    final isConnected = AppConfig.isFirebaseRuntimeConnected;
    final statusText = isConnected ? 'Firebase Connected' : 'Local Session';
    final statusColor = isConnected
        ? CityFixColors.success
        : CityFixColors.primaryAccent;

    return Container(
      margin: const EdgeInsets.all(CityFixSpacing.sm),
      decoration: BoxDecoration(
        color: CityFixColors.secondaryBg,
        borderRadius: CityFixRadii.cardRadius,
        border: Border.all(color: CityFixColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(CityFixSpacing.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                jurisdiction,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CityFixTypography.titleSmall.copyWith(fontSize: 13),
              ),
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: statusColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      statusText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CityFixTypography.labelSmall.copyWith(
                        color: CityFixColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
