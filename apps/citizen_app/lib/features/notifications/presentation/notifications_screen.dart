import 'dart:async';

import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/firebase/firebase_bootstrap.dart';
import '../../../core/firebase/web_browser_notifier.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 30: `/notifications` — Citizen notification inbox (empty by default).
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  bool _unreadOnly = false;
  static final DateFormat _dateFormat = DateFormat('MMM d, h:mm a');

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationsProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);
    final visible = _unreadOnly
        ? notifications.where((n) => !n.isRead).toList()
        : notifications;

    return CitizenPageScaffold(
      title: 'Notifications',
      showBackButton: false,
      actions: <Widget>[
        if (isCitizenFirebaseReady)
          IconButton(
            tooltip: 'Enable push alerts',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () async {
              final granted = await ref
                  .read(settingsProvider.notifier)
                  .setNotificationsEnabled(enabled: true);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    granted
                        ? 'Push notifications enabled for CityFix.'
                        : 'Allow notifications in your browser or phone settings.',
                  ),
                ),
              );
            },
          ),
        if (unreadCount > 0)
          TextButton(
            onPressed: () =>
                ref.read(notificationsProvider.notifier).markAllAsRead(),
            child: const Text('Mark all read'),
          ),
      ],
      body: Column(
        children: <Widget>[
          if (isCitizenFirebaseReady && kIsWeb && !isWebNotificationGranted)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                CityFixSpacing.md,
                CityFixSpacing.xs,
                CityFixSpacing.md,
                0,
              ),
              child: CityFixCard(
                variant: CityFixCardVariant.standard,
                borderColor: CityFixColors.borderTint(
                  CityFixColors.primaryAccent,
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.notifications_active_outlined,
                      color: CityFixColors.primaryAccent,
                      size: 20,
                    ),
                    const SizedBox(width: CityFixSpacing.xs),
                    const Expanded(
                      child: Text(
                        'Allow phone/browser alerts for live issue updates.',
                        style: CityFixTypography.bodySmall,
                      ),
                    ),
                    const SizedBox(width: CityFixSpacing.xs),
                    CityFixButton(
                      label: 'Enable',
                      size: CityFixButtonSize.small,
                      onPressed: () async {
                        final granted = await ref
                            .read(settingsProvider.notifier)
                            .setNotificationsEnabled(enabled: true);
                        if (!context.mounted) return;
                        setState(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              granted
                                  ? 'Phone push alerts enabled.'
                                  : 'Please allow notifications in browser site settings.',
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              CityFixSpacing.md,
              CityFixSpacing.xs,
              CityFixSpacing.md,
              CityFixSpacing.xs,
            ),
            child: Row(
              children: <Widget>[
                CityFixFilterChip(
                  label: 'All',
                  count: notifications.length,
                  isSelected: !_unreadOnly,
                  onTap: () => setState(() => _unreadOnly = false),
                ),
                const SizedBox(width: CityFixSpacing.xs),
                CityFixFilterChip(
                  label: 'Unread',
                  count: unreadCount,
                  isSelected: _unreadOnly,
                  onTap: () => setState(() => _unreadOnly = true),
                ),
              ],
            ),
          ),
          Expanded(
            child: visible.isEmpty
                ? SingleChildScrollView(
                    padding: const EdgeInsets.all(CityFixSpacing.lg),
                    child: CityFixEmptyState(
                      title: _unreadOnly
                          ? 'No unread notifications'
                          : 'No notifications yet',
                      message: _unreadOnly
                          ? 'All current alerts have been reviewed.'
                          : 'Status updates and resolution alerts for your reported issues will appear here.',
                      icon: CityFixIcons.alerts,
                      actionLabel: _unreadOnly ? 'Show All' : 'Report an Issue',
                      onActionTap: _unreadOnly
                          ? () => setState(() => _unreadOnly = false)
                          : () => context.push('/report'),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    itemCount: visible.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: CityFixSpacing.xs),
                    itemBuilder: (context, index) {
                      final item = visible[index];
                      return CityFixCard(
                        variant: item.isRead
                            ? CityFixCardVariant.subtle
                            : CityFixCardVariant.standard,
                        borderColor: item.isRead
                            ? CityFixColors.border
                            : CityFixColors.borderTint(
                                CityFixColors.primaryAccent,
                              ),
                        onTap: () async {
                          await ref
                              .read(notificationsProvider.notifier)
                              .markAsRead(item.id);
                          if (context.mounted && item.issueId != null) {
                            unawaited(context.push('/issues/${item.issueId}'));
                          }
                        },
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: CityFixColors.tint(
                                  item.isRead
                                      ? CityFixColors.textSecondary
                                      : CityFixColors.primaryAccent,
                                ),
                                borderRadius: CityFixRadii.badgeRadius,
                              ),
                              child: Icon(
                                CityFixIcons.alerts,
                                size: 19,
                                color: item.isRead
                                    ? CityFixColors.textSecondary
                                    : CityFixColors.primaryAccent,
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
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: CityFixTypography.titleSmall,
                                        ),
                                      ),
                                      if (!item.isRead) ...<Widget>[
                                        const SizedBox(width: 6),
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            color: CityFixColors.primaryAccent,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.body,
                                    style: CityFixTypography.bodySmall,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _dateFormat.format(item.createdAt),
                                    style: CityFixTypography.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
