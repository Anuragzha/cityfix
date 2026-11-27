import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/citizen_avatar.dart';

/// Route 33: `/profile` — Citizen profile overview with zero fabricated stats.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _confirmSignOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await CityFixConfirmDialog.show(
      context,
      title: 'Log Out',
      message: 'Sign out of your active CityFix citizen session?',
      confirmLabel: 'Log Out',
      isDestructive: true,
      icon: CityFixIcons.logout,
    );
    if (!confirmed) return;
    await ref.read(authControllerProvider.notifier).signOut();
    if (context.mounted) {
      context.go('/welcome');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider);
    final auth = ref.watch(authControllerProvider);
    final myIssues = ref.watch(myIssuesProvider);
    final unreadCount = ref.watch(unreadNotificationsCountProvider);

    final resolvedCount = myIssues.where((i) => i.status.isCompleted).length;
    final responsePercent = myIssues.isEmpty
        ? 0
        : ((resolvedCount / myIssues.length) * 100).round().clamp(0, 100);
    final points = profile?.points ?? 0;

    final hasProfile = profile != null && profile.displayName.trim().isNotEmpty;
    final locationSummary = profile?.city != null && profile?.state != null
        ? '${profile!.city}, ${profile.state} • PIN ${profile.pinCode ?? ''}'
        : 'Indian PIN code not set';

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Profile'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(CityFixIcons.settings),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(CityFixSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Profile Identity Card
              Center(
                child: Column(
                  children: <Widget>[
                    CitizenAvatar(profile: profile, size: 78),
                    const SizedBox(height: CityFixSpacing.sm),
                    Text(
                      hasProfile ? profile.displayName : 'Unregistered Citizen',
                      textAlign: TextAlign.center,
                      style: CityFixTypography.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasProfile
                          ? locationSummary
                          : 'Complete profile setup to personalize your civic account.',
                      textAlign: TextAlign.center,
                      style: CityFixTypography.bodySmall.copyWith(
                        color: profile?.pinCode != null
                            ? CityFixColors.primaryAccent
                            : CityFixColors.textSecondary,
                      ),
                    ),
                    if (!hasProfile) ...<Widget>[
                      const SizedBox(height: CityFixSpacing.sm),
                      CityFixButton(
                        label: 'Set Up Profile',
                        size: CityFixButtonSize.small,
                        onPressed: () => context.push('/setup/profile'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: CityFixSpacing.lg),

              // 3 Honest Session Metric Tiles (0 initially)
              Row(
                children: <Widget>[
                  Expanded(
                    child: _ProfileStatTile(
                      icon: Icons.star_rounded,
                      iconColor: CityFixColors.warning,
                      value: '$points',
                      label: 'Points',
                    ),
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  Expanded(
                    child: _ProfileStatTile(
                      icon: CityFixIcons.issues,
                      iconColor: CityFixColors.secondaryAccent,
                      value: '${myIssues.length}',
                      label: 'Reports',
                    ),
                  ),
                  const SizedBox(width: CityFixSpacing.xs),
                  Expanded(
                    child: _ProfileStatTile(
                      icon: CityFixIcons.check,
                      iconColor: CityFixColors.success,
                      value: '$responsePercent%',
                      label: 'Resolved',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: CityFixSpacing.lg),

              // Menu List
              CityFixCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: <Widget>[
                    _ProfileMenuItem(
                      icon: CityFixIcons.issues,
                      label: 'My Reports',
                      onTap: () => context.push('/reports'),
                    ),
                    const Divider(height: 1),
                    _ProfileMenuItem(
                      icon: CityFixIcons.profile,
                      label: 'Edit Profile',
                      onTap: () => context.push('/profile/edit'),
                    ),
                    const Divider(height: 1),
                    _ProfileMenuItem(
                      icon: CityFixIcons.pinCode,
                      label: 'Update Indian PIN Code',
                      onTap: () => context.push('/setup/pincode'),
                    ),
                    const Divider(height: 1),
                    _ProfileMenuItem(
                      icon: CityFixIcons.alerts,
                      label: 'Notifications',
                      badgeCount: unreadCount,
                      onTap: () => context.go('/notifications'),
                    ),
                    const Divider(height: 1),
                    _ProfileMenuItem(
                      icon: CityFixIcons.settings,
                      label: 'Settings',
                      onTap: () => context.push('/settings'),
                    ),
                    const Divider(height: 1),
                    _ProfileMenuItem(
                      icon: Icons.help_outline_rounded,
                      label: 'Help & Support',
                      onTap: () => context.push('/settings/help'),
                    ),
                    const Divider(height: 1),
                    _ProfileMenuItem(
                      icon: Icons.info_outline_rounded,
                      label: 'About CityFix',
                      onTap: () => context.push('/settings/about'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: CityFixSpacing.lg),
              if (auth.isAuthenticated || hasProfile)
                CityFixButton(
                  label: 'Log Out',
                  variant: CityFixButtonVariant.critical,
                  icon: CityFixIcons.logout,
                  isExpanded: true,
                  onPressed: () => _confirmSignOut(context, ref),
                )
              else
                CityFixButton(
                  label: 'Sign In',
                  variant: CityFixButtonVariant.primary,
                  isExpanded: true,
                  onPressed: () => context.go('/auth/sign-in'),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileStatTile extends StatelessWidget {
  const _ProfileStatTile({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return CityFixCard(
      padding: const EdgeInsets.symmetric(
        horizontal: CityFixSpacing.xs,
        vertical: CityFixSpacing.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CityFixTypography.kpiValueCompact,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CityFixTypography.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  const _ProfileMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CityFixSpacing.md,
          vertical: CityFixSpacing.sm + 2,
        ),
        child: Row(
          children: <Widget>[
            Icon(icon, size: 20, color: CityFixColors.textSecondary),
            const SizedBox(width: CityFixSpacing.sm),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: CityFixTypography.bodyLarge,
              ),
            ),
            if (badgeCount > 0) ...<Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: CityFixColors.critical,
                  borderRadius: BorderRadius.circular(CityFixRadii.pill),
                ),
                child: Text(
                  '$badgeCount',
                  style: CityFixTypography.numericLabel.copyWith(fontSize: 11),
                ),
              ),
              const SizedBox(width: CityFixSpacing.xs),
            ],
            const Icon(
              CityFixIcons.chevronRight,
              size: 18,
              color: CityFixColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
