import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/admin_user_record.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';

/// Screen 14: User Details (`/users/:id`) — profile details, verified PIN/
/// City/State, account status toggle, and submitted issues list.
class UserDetailsScreen extends ConsumerStatefulWidget {
  const UserDetailsScreen({required this.userId, super.key});

  final String userId;

  @override
  ConsumerState<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends ConsumerState<UserDetailsScreen> {
  late final CityFixMapController _mapController;

  @override
  void initState() {
    super.initState();
    _mapController = CityFixMapController(
      initialLayers: const CityFixMapLayerConfig(
        showHeatmap: false,
        showMarkers: true,
        showClusters: false,
        showStateBoundaries: true,
        showCityLabels: true,
        showUserLocation: true,
      ),
    );
    _syncRegionCamera();
  }

  @override
  void didUpdateWidget(covariant UserDetailsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _syncRegionCamera();
    }
  }

  void _syncRegionCamera() {
    final user = ref.read(userByIdProvider(widget.userId));
    if (user == null) return;
    if (user.pinCode != null && user.pinCode!.trim().isNotEmpty) {
      final resolved = const OfflineIndiaPinLookupService().resolvePinSync(
        user.pinCode!,
      );
      if (resolved != null) {
        _mapController.setUserLocation(resolved.coordinates);
        _mapController.focusOn(resolved.coordinates, zoom: 8.0);
        return;
      }
    }
    if (user.city != null && user.city!.trim().isNotEmpty) {
      final cities = const OfflineIndiaPinLookupService().searchCitiesSync(
        user.city!,
      );
      if (cities.isNotEmpty) {
        _mapController.setUserLocation(cities.first.coordinates);
        _mapController.focusOn(cities.first.coordinates, zoom: 7.5);
      }
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _toggleAccountStatus(AdminUserRecord user) async {
    final nextStatus = user.accountStatus == AdminUserStatus.active
        ? AdminUserStatus.suspended
        : AdminUserStatus.active;
    final confirmed = await CityFixConfirmDialog.show(
      context,
      title: nextStatus == AdminUserStatus.suspended
          ? 'Suspend Account?'
          : 'Restore Active Account?',
      message: nextStatus == AdminUserStatus.suspended
          ? 'Suspend ${user.displayName} from submitting or triaging civic issues.'
          : 'Restore active CityFix access for ${user.displayName}.',
      confirmLabel: nextStatus == AdminUserStatus.suspended
          ? 'Suspend'
          : 'Activate',
      isDestructive: nextStatus == AdminUserStatus.suspended,
      icon: nextStatus == AdminUserStatus.suspended
          ? Icons.block_rounded
          : CityFixIcons.check,
    );
    if (!confirmed) return;
    await ref
        .read(adminUsersProvider.notifier)
        .updateUserStatus(user.uid, nextStatus);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userByIdProvider(widget.userId));
    if (user == null) {
      return Padding(
        padding: CityFixSpacing.pagePaddingDesktop,
        child: CityFixEmptyState(
          icon: CityFixIcons.users,
          title: 'User Not Found',
          message:
              'Account "${widget.userId}" is not present in the user directory.',
          actionLabel: 'Back to Users',
          onActionTap: () => context.go('/users'),
        ),
      );
    }

    final submittedIssues = ref.watch(issuesForUserProvider(user.uid));
    final isSuspended = user.accountStatus == AdminUserStatus.suspended;

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: user.displayName,
            subtitle: '${user.role.label} • UID ${user.uid}',
            leadingAction: IconButton(
              tooltip: 'Back to Users',
              onPressed: () => context.go('/users'),
              icon: const Icon(CityFixIcons.back),
            ),
            actions: <Widget>[
              CityFixButton(
                label: isSuspended ? 'Reactivate Account' : 'Suspend Account',
                size: CityFixButtonSize.small,
                variant: isSuspended
                    ? CityFixButtonVariant.primary
                    : CityFixButtonVariant.critical,
                icon: isSuspended ? CityFixIcons.check : Icons.block_rounded,
                onPressed: () => _toggleAccountStatus(user),
              ),
            ],
          ),
          const SizedBox(height: CityFixSpacing.lg),

          LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 960;

              final profileColumn = Column(
                children: <Widget>[
                  CityFixCard(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            CircleAvatar(
                              radius: 28,
                              backgroundColor: CityFixColors.tint(
                                CityFixColors.primaryAccent,
                                0.16,
                              ),
                              child: Text(
                                user.initials,
                                style: CityFixTypography.headlineSmall.copyWith(
                                  color: CityFixColors.primaryAccent,
                                ),
                              ),
                            ),
                            const SizedBox(width: CityFixSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    user.displayName,
                                    style: CityFixTypography.titleLarge,
                                  ),
                                  Text(
                                    '${user.role.label} • ${user.accountStatus.label}',
                                    style: CityFixTypography.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: CityFixSpacing.md),
                        const Divider(height: 1),
                        const SizedBox(height: CityFixSpacing.sm),
                        _DetailLine(
                          label: 'Email',
                          value: user.email ?? 'Not provided',
                        ),
                        _DetailLine(
                          label: 'Phone',
                          value: user.phoneNumber ?? 'Not provided',
                        ),
                        _DetailLine(
                          label: 'City / State',
                          value: [
                            if (user.city != null) user.city!,
                            if (user.state != null) user.state!,
                          ].join(', ').ifEmpty('Unverified'),
                        ),
                        _DetailLine(
                          label: 'Verified PIN',
                          value: user.pinCode ?? 'Not set',
                        ),
                        if (user.departmentName != null)
                          _DetailLine(
                            label: 'Department',
                            value: user.departmentName!,
                          ),
                        _DetailLine(
                          label: 'Civic Points',
                          value: '${user.points}',
                        ),
                        _DetailLine(
                          label: 'Resolution Rate',
                          value: '${user.resolutionPercent}%',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: CityFixSpacing.md),
                  CityFixCard(
                    padding: const EdgeInsets.all(CityFixSpacing.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        CityFixSectionHeader(
                          title: 'Verified Region Map',
                          subtitle: user.locationLabel,
                        ),
                        const SizedBox(height: CityFixSpacing.sm),
                        CityFixMapView(
                          issues: submittedIssues,
                          controller: _mapController,
                          height: 240,
                          emptyMessage:
                              'Zero submitted issues linked to this user',
                        ),
                      ],
                    ),
                  ),
                ],
              );

              final issuesColumn = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    CityFixSectionHeader(
                      title: 'Submitted Civic Issues',
                      subtitle: '${submittedIssues.length} issue(s) recorded',
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    if (submittedIssues.isEmpty)
                      const CityFixEmptyState(
                        compact: true,
                        wrapInCard: false,
                        icon: CityFixIcons.issues,
                        title: 'No submitted issues',
                        message:
                            'Civic reports filed by this user will appear here.',
                      )
                    else
                      Column(
                        children: submittedIssues.map((issue) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: CityFixSpacing.sm,
                            ),
                            child: CityFixIssueCard(
                              issue: issue,
                              onTap: () => context.go('/issues/${issue.id}'),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              );

              if (isSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 10, child: profileColumn),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(flex: 12, child: issuesColumn),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  profileColumn,
                  const SizedBox(height: CityFixSpacing.md),
                  issuesColumn,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 120,
            child: Text(label, style: CityFixTypography.bodySmall),
          ),
          Expanded(child: Text(value, style: CityFixTypography.labelMedium)),
        ],
      ),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => trim().isEmpty ? fallback : this;
}
