import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/admin_user_record.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';

enum _UserRoleFilter {
  all('All Users'),
  citizens('Citizens'),
  staff('Municipal Staff');

  const _UserRoleFilter(this.label);
  final String label;
}

/// Screen 13: User Management (`/users`) — filterable citizen and municipal
/// staff directory with clean empty state.
class UserManagementScreen extends ConsumerStatefulWidget {
  const UserManagementScreen({super.key});

  @override
  ConsumerState<UserManagementScreen> createState() =>
      _UserManagementScreenState();
}

class _UserManagementScreenState extends ConsumerState<UserManagementScreen> {
  final TextEditingController _searchController = TextEditingController();
  _UserRoleFilter _roleFilter = _UserRoleFilter.all;
  AdminUserStatus? _statusFilter;
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(adminUsersProvider);
    final filter = ref.watch(adminFilterProvider);

    final filtered = users.where((user) {
      if (_roleFilter == _UserRoleFilter.citizens && user.role.isStaff) {
        return false;
      }
      if (_roleFilter == _UserRoleFilter.staff && !user.role.isStaff) {
        return false;
      }
      if (_statusFilter != null && user.accountStatus != _statusFilter) {
        return false;
      }
      if (filter.selectedStateCode != null &&
          filter.selectedStateCode!.isNotEmpty) {
        final state = OfflineIndiaPinLookupService.stateByCode(
          filter.selectedStateCode!,
        );
        final raw = user.state?.trim().toLowerCase() ?? '';
        final codeLower = filter.selectedStateCode!.toLowerCase();
        final nameLower = state?.name.toLowerCase();
        if (raw != codeLower && (nameLower == null || raw != nameLower)) {
          return false;
        }
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final haystack = <String>[
          user.displayName,
          user.uid,
          if (user.email != null) user.email!,
          if (user.phoneNumber != null) user.phoneNumber!,
          if (user.city != null) user.city!,
          if (user.state != null) user.state!,
          if (user.pinCode != null) user.pinCode!,
          if (user.departmentName != null) user.departmentName!,
        ].join(' ').toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'User Management',
            subtitle:
                'Manage registered citizen contributors and municipal field staff',
            scopeLabel: filter.selectedStateCode != null
                ? filter.scopeLabel
                : null,
          ),
          const SizedBox(height: CityFixSpacing.md),

          CityFixCard(
            variant: CityFixCardVariant.subtle,
            padding: const EdgeInsets.all(CityFixSpacing.sm),
            child: Wrap(
              spacing: CityFixSpacing.sm,
              runSpacing: CityFixSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 310,
                  child: CityFixSearchBar(
                    controller: _searchController,
                    hintText: 'Search name, email, phone, city, PIN...',
                    onChanged: (v) => setState(() => _query = v.trim()),
                  ),
                ),
                ..._UserRoleFilter.values.map((roleTab) {
                  return CityFixFilterChip(
                    label: roleTab.label,
                    isSelected: _roleFilter == roleTab,
                    onTap: () => setState(() => _roleFilter = roleTab),
                  );
                }),
                CityFixFilterChip(
                  label: 'Active Only',
                  isSelected: _statusFilter == AdminUserStatus.active,
                  onTap: () => setState(
                    () =>
                        _statusFilter = _statusFilter == AdminUserStatus.active
                        ? null
                        : AdminUserStatus.active,
                  ),
                ),
                CityFixFilterChip(
                  label: 'Suspended',
                  isSelected: _statusFilter == AdminUserStatus.suspended,
                  onTap: () => setState(
                    () => _statusFilter =
                        _statusFilter == AdminUserStatus.suspended
                        ? null
                        : AdminUserStatus.suspended,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: CityFixSpacing.lg),

          if (filtered.isEmpty)
            CityFixEmptyState(
              icon: CityFixIcons.users,
              title: users.isEmpty
                  ? 'No citizen or staff accounts yet'
                  : 'No users match active filters',
              message: users.isEmpty
                  ? 'Authenticated citizens and municipal officers will appear in this directory when connected to Firebase Auth & Firestore.'
                  : 'Adjust your role, account status, or search filter.',
              actionLabel:
                  (_query.isNotEmpty ||
                      _roleFilter != _UserRoleFilter.all ||
                      _statusFilter != null)
                  ? 'Reset User Filters'
                  : null,
              onActionTap: () {
                _searchController.clear();
                setState(() {
                  _query = '';
                  _roleFilter = _UserRoleFilter.all;
                  _statusFilter = null;
                });
              },
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 920) {
                  return _DesktopUsersTable(users: filtered);
                }
                return Column(
                  children: filtered.map((user) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: CityFixSpacing.sm),
                      child: CityFixCard(
                        onTap: () => context.go('/users/${user.uid}'),
                        child: Row(
                          children: <Widget>[
                            CircleAvatar(
                              radius: 20,
                              backgroundColor: CityFixColors.tint(
                                CityFixColors.primaryAccent,
                                0.16,
                              ),
                              child: Text(
                                user.initials,
                                style: CityFixTypography.labelMedium.copyWith(
                                  color: CityFixColors.primaryAccent,
                                ),
                              ),
                            ),
                            const SizedBox(width: CityFixSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    user.displayName,
                                    style: CityFixTypography.titleSmall,
                                  ),
                                  Text(
                                    '${user.role.label} • ${user.locationLabel}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: CityFixTypography.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: CityFixSpacing.xs),
                            _AccountStatusPill(status: user.accountStatus),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _DesktopUsersTable extends StatelessWidget {
  const _DesktopUsersTable({required this.users});

  final List<AdminUserRecord> users;

  @override
  Widget build(BuildContext context) {
    return CityFixCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: CityFixSpacing.md,
              vertical: CityFixSpacing.sm,
            ),
            decoration: const BoxDecoration(
              color: CityFixColors.secondaryBg,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(CityFixRadii.md),
              ),
              border: Border(bottom: BorderSide(color: CityFixColors.border)),
            ),
            child: const Row(
              children: <Widget>[
                Expanded(
                  flex: 4,
                  child: Text(
                    'User & Contact',
                    style: CityFixTypography.labelMedium,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Role', style: CityFixTypography.labelMedium),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Verified Region',
                    style: CityFixTypography.labelMedium,
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Reports', style: CityFixTypography.labelMedium),
                ),
                Expanded(
                  flex: 2,
                  child: Text('Status', style: CityFixTypography.labelMedium),
                ),
                SizedBox(
                  width: 110,
                  child: Text(
                    'Action',
                    textAlign: TextAlign.right,
                    style: CityFixTypography.labelMedium,
                  ),
                ),
              ],
            ),
          ),
          ...users.map((user) {
            return InkWell(
              onTap: () => context.go('/users/${user.uid}'),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: CityFixSpacing.md,
                  vertical: CityFixSpacing.sm,
                ),
                decoration: const BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: CityFixColors.divider),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      flex: 4,
                      child: Row(
                        children: <Widget>[
                          CircleAvatar(
                            radius: 17,
                            backgroundColor: CityFixColors.tint(
                              CityFixColors.primaryAccent,
                              0.16,
                            ),
                            child: Text(
                              user.initials,
                              style: CityFixTypography.labelSmall.copyWith(
                                color: CityFixColors.primaryAccent,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: CityFixSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  user.displayName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: CityFixTypography.titleSmall,
                                ),
                                Text(
                                  user.email ?? user.phoneNumber ?? user.uid,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: CityFixTypography.labelSmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        user.role.label,
                        style: CityFixTypography.bodySmall.copyWith(
                          color: CityFixColors.textPrimary,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Text(
                        user.locationLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CityFixTypography.bodySmall,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        '${user.reportsCount} (${user.resolutionPercent}%)',
                        style: CityFixTypography.numericLabel,
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: _AccountStatusPill(status: user.accountStatus),
                      ),
                    ),
                    SizedBox(
                      width: 110,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: CityFixButton(
                          label: 'Inspect',
                          size: CityFixButtonSize.small,
                          variant: CityFixButtonVariant.outlined,
                          onPressed: () => context.go('/users/${user.uid}'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _AccountStatusPill extends StatelessWidget {
  const _AccountStatusPill({required this.status});

  final AdminUserStatus status;

  @override
  Widget build(BuildContext context) {
    final color = status == AdminUserStatus.active
        ? CityFixColors.success
        : CityFixColors.critical;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CityFixSpacing.xs,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: CityFixColors.tint(color, 0.14),
        borderRadius: CityFixRadii.badgeRadius,
        border: Border.all(color: CityFixColors.borderTint(color, 0.35)),
      ),
      child: Text(
        status.label,
        style: CityFixTypography.labelSmall.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
