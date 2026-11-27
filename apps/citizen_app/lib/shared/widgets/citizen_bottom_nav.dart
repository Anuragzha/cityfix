import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Navigation tabs represented in the persistent 5-slot Citizen bottom bar.
enum CitizenNavTab { home, map, alerts, profile }

/// Persistent 5-slot bottom navigation bar matching the approved CityFix layout:
/// `Home`, `Map`, centered prominent `+ Report` CTA, `Alerts`, and `Profile`.
class CityFixBottomNavBar extends StatelessWidget {
  const CityFixBottomNavBar({
    required this.activeTab,
    this.unreadAlertsCount = 0,
    super.key,
  });

  final CitizenNavTab? activeTab;
  final int unreadAlertsCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: CityFixColors.sidebarBg,
        border: Border(top: BorderSide(color: CityFixColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 68),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: CityFixSpacing.xxs,
              vertical: CityFixSpacing.xs - 2,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                Expanded(
                  child: _NavTabItem(
                    icon: CityFixIcons.home,
                    label: 'Home',
                    isActive: activeTab == CitizenNavTab.home,
                    onTap: () => context.go('/home'),
                  ),
                ),
                Expanded(
                  child: _NavTabItem(
                    icon: CityFixIcons.map,
                    label: 'Map',
                    isActive: activeTab == CitizenNavTab.map,
                    onTap: () => context.go('/map'),
                  ),
                ),
                Expanded(
                  child: _CenterReportButton(
                    onTap: () => context.push('/report'),
                  ),
                ),
                Expanded(
                  child: _NavTabItem(
                    icon: CityFixIcons.alerts,
                    label: 'Alerts',
                    isActive: activeTab == CitizenNavTab.alerts,
                    badgeCount: unreadAlertsCount,
                    onTap: () => context.go('/notifications'),
                  ),
                ),
                Expanded(
                  child: _NavTabItem(
                    icon: CityFixIcons.profile,
                    label: 'Profile',
                    isActive: activeTab == CitizenNavTab.profile,
                    onTap: () => context.go('/profile'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabItem extends StatelessWidget {
  const _NavTabItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final color = isActive
        ? CityFixColors.primaryAccent
        : CityFixColors.textSecondary;

    return InkWell(
      onTap: onTap,
      borderRadius: CityFixRadii.cardRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: CityFixSpacing.xxs,
          vertical: CityFixSpacing.xxs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Stack(
              clipBehavior: Clip.none,
              children: <Widget>[
                Icon(icon, size: 22, color: color),
                if (badgeCount > 0)
                  Positioned(
                    right: -7,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 1,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      decoration: BoxDecoration(
                        color: CityFixColors.critical,
                        borderRadius: BorderRadius.circular(CityFixRadii.pill),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        badgeCount > 99 ? '99+' : '$badgeCount',
                        style: CityFixTypography.labelSmall.copyWith(
                          color: CityFixColors.textPrimary,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 3),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                maxLines: 1,
                style: CityFixTypography.labelSmall.copyWith(
                  color: color,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: CityFixDurations.fast,
              width: isActive ? 18 : 0,
              height: 2.5,
              decoration: BoxDecoration(
                color: CityFixColors.primaryAccent,
                borderRadius: BorderRadius.circular(CityFixRadii.pill),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CenterReportButton extends StatelessWidget {
  const _CenterReportButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Report Issue',
      child: InkWell(
        onTap: onTap,
        borderRadius: CityFixRadii.cardRadius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: CityFixSpacing.xxs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: CityFixColors.primaryAccent,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: CityFixColors.primaryAccentHover,
                    width: 1.5,
                  ),
                ),
                child: const Icon(
                  CityFixIcons.add,
                  size: 24,
                  color: CityFixColors.textOnAccent,
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Report',
                  maxLines: 1,
                  style: CityFixTypography.labelSmall.copyWith(
                    color: CityFixColors.primaryAccent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
