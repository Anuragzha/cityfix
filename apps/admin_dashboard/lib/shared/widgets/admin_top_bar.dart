import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/providers/admin_providers.dart';
import 'global_region_filter_drawer.dart';

/// Persistent top command bar with global search, region filter trigger,
/// notification popover, and admin profile menu.
class AdminTopBar extends ConsumerStatefulWidget {
  const AdminTopBar({
    required this.showMenuButton,
    required this.onOpenDrawer,
    super.key,
  });

  final bool showMenuButton;
  final VoidCallback onOpenDrawer;

  @override
  ConsumerState<AdminTopBar> createState() => _AdminTopBarState();
}

class _AdminTopBarState extends ConsumerState<AdminTopBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: ref.read(adminFilterProvider).searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(adminFilterProvider);
    final admin = ref.watch(adminAuthProvider);
    final notifications = ref.watch(adminNotificationsProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    if (_searchController.text != filter.searchQuery) {
      _searchController.value = TextEditingValue(
        text: filter.searchQuery,
        selection: TextSelection.collapsed(offset: filter.searchQuery.length),
      );
    }

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: CityFixSpacing.md),
      decoration: const BoxDecoration(
        color: CityFixColors.sidebarBg,
        border: Border(bottom: BorderSide(color: CityFixColors.border)),
      ),
      child: Row(
        children: <Widget>[
          if (widget.showMenuButton) ...<Widget>[
            IconButton(
              tooltip: 'Open navigation menu',
              onPressed: widget.onOpenDrawer,
              icon: const Icon(Icons.menu_rounded),
            ),
            const SizedBox(width: CityFixSpacing.xs),
          ],
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: CityFixSearchBar(
                  controller: _searchController,
                  hintText: 'Search issues, users, PIN codes...',
                  onChanged: (value) {
                    ref
                        .read(adminFilterProvider.notifier)
                        .setSearchQuery(value);
                  },
                  onSubmitted: (value) {
                    ref
                        .read(adminFilterProvider.notifier)
                        .setSearchQuery(value);
                    final path = GoRouterState.of(context).uri.path;
                    if (path != '/issues' && value.trim().isNotEmpty) {
                      context.go('/issues');
                    }
                  },
                  onFilterTap: () => GlobalRegionFilterDrawer.show(context),
                ),
              ),
            ),
          ),
          const SizedBox(width: CityFixSpacing.sm),
          // Active scope / Region Filter trigger
          _ScopeFilterTrigger(
            scopeLabel: filter.scopeLabel,
            activeCount: filter.activeFilterCount,
            compact: MediaQuery.sizeOf(context).width < 720,
            onTap: () => GlobalRegionFilterDrawer.show(context),
          ),
          const SizedBox(width: CityFixSpacing.xs),
          // Notification Bell Popover
          _NotificationBellPopover(
            notifications: notifications,
            unreadCount: unreadCount,
            onMarkAllRead: () {
              ref.read(adminNotificationsProvider.notifier).markAllAsRead();
            },
            onTapNotification: (notification) {
              ref
                  .read(adminNotificationsProvider.notifier)
                  .markAsRead(notification.id);
              if (notification.issueId != null &&
                  notification.issueId!.isNotEmpty) {
                context.go('/issues/${notification.issueId}');
              } else {
                context.go('/notifications');
              }
            },
            onOpenAll: () => context.go('/notifications'),
          ),
          const SizedBox(width: CityFixSpacing.xs),
          // Admin Profile Menu
          _AdminProfileMenu(
            admin: admin,
            compact: MediaQuery.sizeOf(context).width < 720,
            onOpenProfile: () => context.go('/profile'),
            onOpenSettings: () => context.go('/settings'),
            onSignOut: () async {
              final confirmed = await CityFixConfirmDialog.show(
                context,
                title: 'Sign Out of Admin Session',
                message:
                    'You will return to the CityFix Command Center login screen.',
                confirmLabel: 'Sign Out',
                isDestructive: true,
                icon: CityFixIcons.logout,
              );
              if (!confirmed || !context.mounted) return;
              await ref.read(adminAuthProvider.notifier).signOut();
              if (context.mounted) {
                context.go('/login');
              }
            },
          ),
        ],
      ),
    );
  }
}

class _ScopeFilterTrigger extends StatelessWidget {
  const _ScopeFilterTrigger({
    required this.scopeLabel,
    required this.activeCount,
    required this.compact,
    required this.onTap,
  });

  final String scopeLabel;
  final int activeCount;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasFilters = activeCount > 0;
    return Material(
      color: hasFilters
          ? CityFixColors.tint(CityFixColors.primaryAccent, 0.14)
          : CityFixColors.secondaryBg,
      borderRadius: CityFixRadii.inputRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: CityFixRadii.inputRadius,
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: CityFixSpacing.sm),
          decoration: BoxDecoration(
            borderRadius: CityFixRadii.inputRadius,
            border: Border.all(
              color: hasFilters
                  ? CityFixColors.borderTint(CityFixColors.primaryAccent, 0.45)
                  : CityFixColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                CityFixIcons.location,
                size: 16,
                color: hasFilters
                    ? CityFixColors.primaryAccent
                    : CityFixColors.textSecondary,
              ),
              if (!compact) ...<Widget>[
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(
                    scopeLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: CityFixTypography.labelMedium.copyWith(
                      color: hasFilters
                          ? CityFixColors.primaryAccent
                          : CityFixColors.textPrimary,
                    ),
                  ),
                ),
              ],
              if (hasFilters) ...<Widget>[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: const BoxDecoration(
                    color: CityFixColors.primaryAccent,
                    borderRadius: CityFixRadii.badgeRadius,
                  ),
                  child: Text(
                    '$activeCount',
                    style: CityFixTypography.numericLabel.copyWith(
                      fontSize: 10,
                      color: CityFixColors.textOnAccent,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationBellPopover extends StatelessWidget {
  const _NotificationBellPopover({
    required this.notifications,
    required this.unreadCount,
    required this.onMarkAllRead,
    required this.onTapNotification,
    required this.onOpenAll,
  });

  final List<AppNotification> notifications;
  final int unreadCount;
  final VoidCallback onMarkAllRead;
  final ValueChanged<AppNotification> onTapNotification;
  final VoidCallback onOpenAll;

  static final DateFormat _timeFmt = DateFormat('MMM d • h:mm a');

  @override
  Widget build(BuildContext context) {
    final preview = notifications.take(4).toList();

    return MenuAnchor(
      alignmentOffset: const Offset(-260, 8),
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll<Color>(CityFixColors.cardBg),
        surfaceTintColor: WidgetStatePropertyAll<Color>(Colors.transparent),
        padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(EdgeInsets.zero),
        side: WidgetStatePropertyAll<BorderSide>(
          BorderSide(color: CityFixColors.border),
        ),
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(borderRadius: CityFixRadii.cardRadius),
        ),
      ),
      menuChildren: <Widget>[
        SizedBox(
          width: 320,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  CityFixSpacing.md,
                  CityFixSpacing.sm,
                  CityFixSpacing.sm,
                  CityFixSpacing.xs,
                ),
                child: Row(
                  children: <Widget>[
                    const Expanded(
                      child: Text(
                        'Notifications',
                        style: CityFixTypography.titleSmall,
                      ),
                    ),
                    if (unreadCount > 0)
                      TextButton(
                        onPressed: onMarkAllRead,
                        child: const Text('Mark all read'),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              if (preview.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(CityFixSpacing.md),
                  child: CityFixEmptyState(
                    compact: true,
                    wrapInCard: false,
                    icon: CityFixIcons.alerts,
                    title: 'No alerts yet',
                    message:
                        'Operational alerts appear here when civic issues or assignments update.',
                  ),
                )
              else
                ...preview.map(
                  (item) => InkWell(
                    onTap: () => onTapNotification(item),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: CityFixSpacing.md,
                        vertical: CityFixSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: item.isRead
                            ? Colors.transparent
                            : CityFixColors.tint(
                                CityFixColors.primaryAccent,
                                0.06,
                              ),
                        border: const Border(
                          bottom: BorderSide(color: CityFixColors.divider),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Container(
                            width: 8,
                            height: 8,
                            margin: const EdgeInsets.only(top: 5),
                            decoration: BoxDecoration(
                              color: item.isRead
                                  ? CityFixColors.textMuted
                                  : CityFixColors.primaryAccent,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: CityFixSpacing.xs),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  item.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: CityFixTypography.labelMedium,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.body,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: CityFixTypography.bodySmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  _timeFmt.format(item.createdAt),
                                  style: CityFixTypography.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              InkWell(
                onTap: onOpenAll,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: CityFixSpacing.sm,
                  ),
                  child: Center(
                    child: Text(
                      'Open Alert Center',
                      style: CityFixTypography.labelMedium.copyWith(
                        color: CityFixColors.primaryAccent,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      builder: (context, controller, child) {
        return Tooltip(
          message: 'Notifications',
          child: InkWell(
            onTap: () {
              if (controller.isOpen) {
                controller.close();
              } else {
                controller.open();
              }
            },
            borderRadius: CityFixRadii.inputRadius,
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: CityFixColors.secondaryBg,
                borderRadius: CityFixRadii.inputRadius,
                border: Border.all(color: CityFixColors.border),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  const Icon(
                    CityFixIcons.alerts,
                    size: 19,
                    color: CityFixColors.textPrimary,
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 5,
                      right: 5,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 1,
                        ),
                        decoration: const BoxDecoration(
                          color: CityFixColors.critical,
                          borderRadius: CityFixRadii.badgeRadius,
                        ),
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          style: CityFixTypography.numericLabel.copyWith(
                            fontSize: 9,
                            color: CityFixColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AdminProfileMenu extends StatelessWidget {
  const _AdminProfileMenu({
    required this.admin,
    required this.compact,
    required this.onOpenProfile,
    required this.onOpenSettings,
    required this.onSignOut,
  });

  final AdminProfile? admin;
  final bool compact;
  final VoidCallback onOpenProfile;
  final VoidCallback onOpenSettings;
  final Future<void> Function() onSignOut;

  @override
  Widget build(BuildContext context) {
    final displayName = admin?.displayName ?? 'Admin';
    final initials = admin?.initials ?? 'A';

    return MenuAnchor(
      alignmentOffset: const Offset(-100, 8),
      style: const MenuStyle(
        backgroundColor: WidgetStatePropertyAll<Color>(CityFixColors.cardBg),
        surfaceTintColor: WidgetStatePropertyAll<Color>(Colors.transparent),
        side: WidgetStatePropertyAll<BorderSide>(
          BorderSide(color: CityFixColors.border),
        ),
        shape: WidgetStatePropertyAll<OutlinedBorder>(
          RoundedRectangleBorder(borderRadius: CityFixRadii.cardRadius),
        ),
      ),
      menuChildren: <Widget>[
        MenuItemButton(
          leadingIcon: const Icon(CityFixIcons.profile, size: 18),
          onPressed: onOpenProfile,
          child: const Text('Admin Profile'),
        ),
        MenuItemButton(
          leadingIcon: const Icon(CityFixIcons.settings, size: 18),
          onPressed: onOpenSettings,
          child: const Text('Settings'),
        ),
        const Divider(height: 1),
        MenuItemButton(
          leadingIcon: const Icon(
            CityFixIcons.logout,
            size: 18,
            color: CityFixColors.critical,
          ),
          onPressed: onSignOut,
          child: Text(
            'Sign Out',
            style: CityFixTypography.labelMedium.copyWith(
              color: CityFixColors.critical,
            ),
          ),
        ),
      ],
      builder: (context, controller, child) {
        return InkWell(
          onTap: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          borderRadius: CityFixRadii.inputRadius,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: CityFixSpacing.xs),
            decoration: BoxDecoration(
              color: CityFixColors.secondaryBg,
              borderRadius: CityFixRadii.inputRadius,
              border: Border.all(color: CityFixColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                CircleAvatar(
                  radius: 13,
                  backgroundColor: CityFixColors.secondaryAccent,
                  child: Text(
                    initials,
                    style: CityFixTypography.labelSmall.copyWith(
                      color: CityFixColors.textOnAccent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (!compact) ...<Widget>[
                  const SizedBox(width: CityFixSpacing.xs),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 120),
                    child: Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: CityFixTypography.labelMedium,
                    ),
                  ),
                ],
                const SizedBox(width: 2),
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: CityFixColors.textSecondary,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
