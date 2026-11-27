import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';

/// Circular initials avatar for registered users or neutral guest icon when unset.
class CitizenAvatar extends StatelessWidget {
  const CitizenAvatar({super.key, this.profile, this.size = 38, this.onTap});

  final CitizenProfile? profile;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasProfile =
        profile != null && profile!.displayName.trim().isNotEmpty;

    final circle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: hasProfile
            ? CityFixColors.tint(CityFixColors.primaryAccent, 0.20)
            : CityFixColors.secondaryBg,
        shape: BoxShape.circle,
        border: Border.all(
          color: hasProfile
              ? CityFixColors.primaryAccent
              : CityFixColors.border,
          width: 1.5,
        ),
      ),
      alignment: Alignment.center,
      child: hasProfile
          ? Text(
              profile!.initials,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: CityFixTypography.labelLarge.copyWith(
                fontSize: size * 0.36,
                color: CityFixColors.primaryAccent,
              ),
            )
          : Icon(
              CityFixIcons.profile,
              size: size * 0.52,
              color: CityFixColors.textSecondary,
            ),
    );

    if (onTap == null) return circle;
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: circle,
    );
  }
}
