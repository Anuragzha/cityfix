import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/firebase/firebase_bootstrap.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';

/// Screen 17: Notifications (`/notifications`) — alert center with unread
/// filter, mark-all-read action, and clean empty state.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _unreadOnly = false;
  AppNotificationType? _typeFilter;

  static final DateFormat _dateFmt = DateFormat('MMM d, yyyy • h:mm a');

  @override
  Widget build(BuildContext context) {
    final allNotifications = ref.watch(adminNotificationsProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);

    final visible = allNotifications.where((item) {
      if (_unreadOnly && item.isRead) return false;
      if (_typeFilter != null && item.type != _typeFilter) return false;
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'Notifications',
            subtitle: unreadCount == 0
                ? 'All operational alerts reviewed'
                : '$unreadCount unread operational alert(s)',
            actions: <Widget>[
              if (isAdminFirebaseReady)
                CityFixButton(
                  label: 'Enable Push Alerts',
                  size: CityFixButtonSize.small,
                  variant: CityFixButtonVariant.secondary,
                  icon: Icons.notifications_active_outlined,
                  onPressed: () async {
                    final granted = await ref
                        .read(adminPushServiceProvider)
                        .enableAndSync();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          granted
                              ? 'Browser push notifications enabled for Admin Alerts.'
                              : 'Allow notifications in browser site settings to receive live alerts.',
                        ),
                      ),
                    );
                  },
                ),
              CityFixButton(
                label: 'Mark All Read',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.outlined,
                icon: Icons.done_all_rounded,
                onPressed: unreadCount > 0
                    ? () => ref
                          .read(adminNotificationsProvider.notifier)
                          .markAllAsRead()
                    : null,
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.md),

          CityFixCard(
            variant: CityFixCardVariant.subtle,
            padding: const EdgeInsets.all(CityFixSpacing.sm),
            child: Wrap(
              spacing: CityFixSpacing.xs,
              runSpacing: CityFixSpacing.xs,
              children: <Widget>[
                CityFixFilterChip(
                  label: 'All',
                  isSelected: !_unreadOnly && _typeFilter == null,
                  onTap: () => setState(() {
                    _unreadOnly = false;
                    _typeFilter = null;
                  }),
                ),
                CityFixFilterChip(
                  label: 'Unread',
                  count: unreadCount,
                  isSelected: _unreadOnly,
                  onTap: () => setState(() => _unreadOnly = !_unreadOnly),
                ),
                ...AppNotificationType.values.map((type) {
                  return CityFixFilterChip(
                    label: switch (type) {
                      AppNotificationType.statusChanged => 'Status Changes',
                      AppNotificationType.assigned => 'Assignments',
                      AppNotificationType.commentAdded => 'Notes',
                      AppNotificationType.system => 'System',
                    },
                    isSelected: _typeFilter == type,
                    onTap: () => setState(
                      () => _typeFilter = _typeFilter == type ? null : type,
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: CityFixSpacing.lg),

          if (visible.isEmpty)
            CityFixEmptyState(
              icon: CityFixIcons.alerts,
              title: allNotifications.isEmpty
                  ? 'No notifications yet'
                  : 'No matching alerts',
              message: allNotifications.isEmpty
                  ? 'Assignment dispatches, issue lifecycle transitions, and Cloud Function alerts appear here.'
                  : 'Clear your unread or event-type filters to see all alerts.',
              actionLabel: (_unreadOnly || _typeFilter != null)
                  ? 'Show All Alerts'
                  : null,
              onActionTap: (_unreadOnly || _typeFilter != null)
                  ? () => setState(() {
                      _unreadOnly = false;
                      _typeFilter = null;
                    })
                  : null,
            )
          else
            Column(
              children: visible.map((item) {
                final accent = switch (item.type) {
                  AppNotificationType.assigned => CityFixColors.secondaryAccent,
                  AppNotificationType.statusChanged => CityFixColors.success,
                  AppNotificationType.commentAdded =>
                    CityFixColors.purpleAccent,
                  AppNotificationType.system => CityFixColors.primaryAccent,
                };
                return Padding(
                  padding: const EdgeInsets.only(bottom: CityFixSpacing.sm),
                  child: CityFixCard(
                    borderColor: item.isRead
                        ? CityFixColors.border
                        : CityFixColors.borderTint(accent, 0.5),
                    onTap: () async {
                      await ref
                          .read(adminNotificationsProvider.notifier)
                          .markAsRead(item.id);
                      if (!context.mounted) return;
                      if (item.issueId != null && item.issueId!.isNotEmpty) {
                        context.go('/issues/${item.issueId}');
                      }
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: CityFixColors.tint(accent, 0.16),
                            borderRadius: CityFixRadii.badgeRadius,
                          ),
                          child: Icon(
                            CityFixIcons.alerts,
                            size: 18,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: CityFixSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: CityFixTypography.titleSmall,
                                    ),
                                  ),
                                  if (!item.isRead)
                                    Container(
                                      width: 8,
                                      height: 8,
                                      decoration: const BoxDecoration(
                                        color: CityFixColors.primaryAccent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.body,
                                style: CityFixTypography.bodySmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _dateFmt.format(item.createdAt),
                                style: CityFixTypography.labelSmall,
                              ),
                            ],
                          ),
                        ),
                        if (!item.isRead)
                          TextButton(
                            onPressed: () => ref
                                .read(adminNotificationsProvider.notifier)
                                .markAsRead(item.id),
                            child: const Text('Mark read'),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
