import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_config.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';

/// Screen 18: Admin Profile (`/profile`) — current signed-in admin identity,
/// jurisdiction scope, role permissions matrix, and sign out action.
class AdminProfileScreen extends ConsumerWidget {
  const AdminProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(adminAuthProvider);
    if (admin == null) {
      return Padding(
        padding: CityFixSpacing.pagePaddingDesktop,
        child: CityFixEmptyState(
          icon: CityFixIcons.profile,
          title: 'No Active Admin Session',
          message: 'Sign in to view your operator profile and permissions.',
          actionLabel: 'Go to Login',
          onActionTap: () => context.go('/login'),
        ),
      );
    }

    final permissions = _permissionsForRole(admin.role);

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AdminPageHeader(
            title: 'Admin Profile',
            subtitle:
                'Authenticated operator identity, jurisdiction, and RBAC matrix',
            actions: <Widget>[
              CityFixButton(
                label: 'Sign Out',
                size: CityFixButtonSize.small,
                variant: CityFixButtonVariant.critical,
                icon: CityFixIcons.logout,
                onPressed: () async {
                  final confirmed = await CityFixConfirmDialog.show(
                    context,
                    title: 'Sign Out of Admin Session',
                    message:
                        'Confirm signing out from ${admin.displayName}\'s operator session.',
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
          const SizedBox(height: CityFixSpacing.lg),

          LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 960;

              final identityCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: CityFixColors.secondaryAccent,
                          child: Text(
                            admin.initials,
                            style: CityFixTypography.headlineMedium.copyWith(
                              color: CityFixColors.textOnAccent,
                            ),
                          ),
                        ),
                        const SizedBox(width: CityFixSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                admin.displayName,
                                style: CityFixTypography.headlineSmall,
                              ),
                              Text(
                                '${admin.role} • ${admin.email ?? 'Session Operator'}',
                                style: CityFixTypography.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    const Divider(height: 1),
                    const SizedBox(height: CityFixSpacing.md),
                    _ProfileRow(label: 'Operator UID', value: admin.uid),
                    _ProfileRow(label: 'Assigned Role', value: admin.role),
                    _ProfileRow(
                      label: 'Jurisdiction',
                      value: admin.municipalityName ?? 'All India Command',
                    ),
                    _ProfileRow(
                      label: 'Department',
                      value: admin.departmentName ?? 'Urban Operations Command',
                    ),
                    const _ProfileRow(
                      label: 'Auth Mode',
                      value: AppConfig.isFirebaseConfigured
                          ? 'Firebase Auth Claims'
                          : 'UI Phase Local Session',
                    ),
                  ],
                ),
              );

              final permissionsCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CityFixSectionHeader(
                      title: 'Role Permissions Matrix',
                      subtitle:
                          'UI permissions preview (enforced server-side via Firestore Rules)',
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    ...permissions.map((perm) {
                      final color = perm.allowed
                          ? CityFixColors.success
                          : CityFixColors.textMuted;
                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: CityFixSpacing.sm,
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              perm.allowed
                                  ? CityFixIcons.check
                                  : Icons.lock_outline_rounded,
                              size: 18,
                              color: color,
                            ),
                            const SizedBox(width: CityFixSpacing.sm),
                            Expanded(
                              child: Text(
                                perm.capability,
                                style: CityFixTypography.bodyMedium.copyWith(
                                  color: perm.allowed
                                      ? CityFixColors.textPrimary
                                      : CityFixColors.textMuted,
                                ),
                              ),
                            ),
                            Text(
                              perm.allowed ? 'Enabled' : 'Restricted',
                              style: CityFixTypography.labelSmall.copyWith(
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              );

              if (isSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 10, child: identityCard),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(flex: 12, child: permissionsCard),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  identityCard,
                  const SizedBox(height: CityFixSpacing.md),
                  permissionsCard,
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  List<({String capability, bool allowed})> _permissionsForRole(String role) {
    final lower = role.trim().toLowerCase();
    final isAdmin = lower == 'admin';
    final isDispatcher = lower == 'dispatcher';
    return <({String capability, bool allowed})>[
      (capability: 'View Pan-India Map & Priority Intelligence', allowed: true),
      (
        capability: 'Assign Issues to Departments & Field Teams',
        allowed: isAdmin || isDispatcher,
      ),
      (capability: 'Update Issue Lifecycle Status & Notes', allowed: true),
      (capability: 'Configure Categories & SLA Targets', allowed: isAdmin),
      (capability: 'Suspend or Activate User Accounts', allowed: isAdmin),
      (
        capability: 'Generate & Export CSV / JSON Operational Reports',
        allowed: isAdmin || isDispatcher,
      ),
    ];
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 130,
            child: Text(label, style: CityFixTypography.bodySmall),
          ),
          Expanded(
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CityFixTypography.labelMedium,
            ),
          ),
        ],
      ),
    );
  }
}
