import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../config/app_config.dart';
import '../../core/models/admin_settings_state.dart';
import '../../core/providers/admin_providers.dart';
import '../../shared/widgets/admin_page_header.dart';

/// Screen 19: Settings (`/settings`) — command preferences, default map scope/
/// style, heatmap defaults, SLA defaults, and Firebase Environment Status.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  static const String firebaseNotConnectedLabel =
      'Not Connected — UI Phase / Ready for Firebase Configuration';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(adminSettingsProvider);
    final notifier = ref.read(adminSettingsProvider.notifier);
    const states = OfflineIndiaPinLookupService.allStates;
    final firebaseConnected = AppConfig.isFirebaseRuntimeConnected;

    return SingleChildScrollView(
      padding: CityFixSpacing.pagePaddingDesktop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const AdminPageHeader(
            title: 'Settings',
            subtitle:
                'Command center preferences, map & heatmap defaults, SLA rules, and Firebase readiness',
          ),
          const SizedBox(height: CityFixSpacing.lg),

          // Firebase Environment Status Banner
          CityFixCard(
            padding: const EdgeInsets.all(CityFixSpacing.lg),
            borderColor: firebaseConnected
                ? CityFixColors.borderTint(CityFixColors.success, 0.5)
                : CityFixColors.borderTint(CityFixColors.warning, 0.45),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: CityFixColors.tint(
                          firebaseConnected
                              ? CityFixColors.success
                              : CityFixColors.warning,
                          0.16,
                        ),
                        borderRadius: CityFixRadii.badgeRadius,
                      ),
                      child: Icon(
                        firebaseConnected
                            ? Icons.cloud_done_rounded
                            : Icons.cloud_off_rounded,
                        color: firebaseConnected
                            ? CityFixColors.success
                            : CityFixColors.warning,
                      ),
                    ),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Firebase Environment Status',
                            style: CityFixTypography.titleMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            firebaseConnected
                                ? 'Connected (${AppConfig.current.environment.name})'
                                : firebaseNotConnectedLabel,
                            style: CityFixTypography.bodyMedium.copyWith(
                              color: firebaseConnected
                                  ? CityFixColors.success
                                  : CityFixColors.warning,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: CityFixSpacing.md),
                Wrap(
                  spacing: CityFixSpacing.md,
                  runSpacing: CityFixSpacing.xs,
                  children: <Widget>[
                    _EnvStatusPill(
                      label: 'Build Environment',
                      value: AppConfig.current.environment.name.toUpperCase(),
                    ),
                    _EnvStatusPill(
                      label: 'Web API Key',
                      value: AppConfig.current.firebase.apiKey.isEmpty
                          ? (firebaseConnected
                                ? 'Configured (FlutterFire)'
                                : 'Unset (--dart-define)')
                          : 'Configured',
                    ),
                    _EnvStatusPill(
                      label: 'Project ID',
                      value: AppConfig.current.firebase.projectId.isEmpty
                          ? (firebaseConnected
                                ? 'Configured (FlutterFire)'
                                : 'Unset (--dart-define)')
                          : AppConfig.current.firebase.projectId,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: CityFixSpacing.lg),

          LayoutBuilder(
            builder: (context, constraints) {
              final isSplit = constraints.maxWidth >= 960;

              final mapPrefsCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CityFixSectionHeader(
                      title: 'Command & Map Preferences',
                      subtitle: 'Workspace layout and India map defaults',
                    ),
                    const SizedBox(height: CityFixSpacing.sm),
                    _SettingsSwitchRow(
                      label: 'Collapse sidebar by default',
                      value: settings.collapseSidebarByDefault,
                      onChanged: notifier.setCollapseSidebarByDefault,
                    ),
                    _SettingsSwitchRow(
                      label: 'Auto-focus map on region filter',
                      value: settings.autoFocusMapOnFilter,
                      onChanged: notifier.setAutoFocusMapOnFilter,
                    ),
                    _SettingsSwitchRow(
                      label: 'Show Indian city labels',
                      value: settings.showCityLabels,
                      onChanged: notifier.setShowCityLabels,
                    ),
                    _SettingsSwitchRow(
                      label: 'Show state boundary lines',
                      value: settings.showStateBoundaries,
                      onChanged: notifier.setShowStateBoundaries,
                    ),
                    const SizedBox(height: CityFixSpacing.sm),
                    const Text(
                      'Default Map Surface Style',
                      style: CityFixTypography.labelMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    Wrap(
                      spacing: CityFixSpacing.xs,
                      children: MapSurfaceStyle.values.map((style) {
                        return CityFixFilterChip(
                          label: style.label,
                          isSelected: settings.defaultMapStyle == style,
                          onTap: () => notifier.setDefaultMapStyle(style),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    const Text(
                      'Default Map Jurisdiction Scope',
                      style: CityFixTypography.labelMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    DropdownButtonFormField<String?>(
                      key: ValueKey<String?>(settings.defaultStateCode),
                      initialValue: settings.defaultStateCode,
                      isExpanded: true,
                      dropdownColor: CityFixColors.cardBg,
                      items: <DropdownMenuItem<String?>>[
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All India'),
                        ),
                        ...states.map(
                          (st) => DropdownMenuItem<String?>(
                            value: st.code,
                            child: Text('${st.name} (${st.code})'),
                          ),
                        ),
                      ],
                      onChanged: notifier.setDefaultStateCode,
                    ),
                  ],
                ),
              );

              final heatmapAndSlaCard = CityFixCard(
                padding: const EdgeInsets.all(CityFixSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const CityFixSectionHeader(
                      title: 'Heatmap & SLA Defaults',
                      subtitle:
                          'Default Heatmap Studio kernel and municipal SLA guardrails',
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Default Heatmap Radius',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CityFixTypography.labelMedium,
                          ),
                        ),
                        const SizedBox(width: CityFixSpacing.xs),
                        Text(
                          '${settings.defaultHeatmapRadius.round()} px',
                          style: CityFixTypography.numericLabel,
                        ),
                      ],
                    ),
                    Slider(
                      value: settings.defaultHeatmapRadius,
                      min: 24,
                      max: 96,
                      divisions: 12,
                      activeColor: CityFixColors.primaryAccent,
                      onChanged: (v) => notifier.setHeatmapDefaults(radius: v),
                    ),
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Default Heat Intensity',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CityFixTypography.labelMedium,
                          ),
                        ),
                        const SizedBox(width: CityFixSpacing.xs),
                        Text(
                          '${(settings.defaultHeatmapIntensity * 100).round()}%',
                          style: CityFixTypography.numericLabel,
                        ),
                      ],
                    ),
                    Slider(
                      value: settings.defaultHeatmapIntensity,
                      min: 0.3,
                      max: 1.5,
                      divisions: 12,
                      activeColor: CityFixColors.primaryAccent,
                      onChanged: (v) =>
                          notifier.setHeatmapDefaults(intensity: v),
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    const Text(
                      'Default Weighting Mode',
                      style: CityFixTypography.labelMedium,
                    ),
                    const SizedBox(height: CityFixSpacing.xs),
                    Wrap(
                      spacing: CityFixSpacing.xs,
                      runSpacing: CityFixSpacing.xs,
                      children: HeatmapWeightMode.values.map((mode) {
                        return CityFixFilterChip(
                          label: mode.label,
                          isSelected: settings.defaultHeatmapWeightMode == mode,
                          onTap: () =>
                              notifier.setHeatmapDefaults(weightMode: mode),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: CityFixSpacing.md),
                    const Divider(height: 1),
                    const SizedBox(height: CityFixSpacing.md),
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Default Triage SLA Target',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CityFixTypography.labelMedium,
                          ),
                        ),
                        const SizedBox(width: CityFixSpacing.xs),
                        Text(
                          '${settings.defaultTriageSlaHours} hours',
                          style: CityFixTypography.numericLabel,
                        ),
                      ],
                    ),
                    Slider(
                      value: settings.defaultTriageSlaHours.toDouble(),
                      min: 6,
                      max: 72,
                      divisions: 11,
                      activeColor: CityFixColors.secondaryAccent,
                      onChanged: (v) =>
                          notifier.setSlaDefaults(triageHours: v.round()),
                    ),
                    Row(
                      children: <Widget>[
                        const Expanded(
                          child: Text(
                            'Escalation Warning Threshold',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: CityFixTypography.labelMedium,
                          ),
                        ),
                        const SizedBox(width: CityFixSpacing.xs),
                        Text(
                          '${settings.escalationThresholdHours} hours',
                          style: CityFixTypography.numericLabel,
                        ),
                      ],
                    ),
                    Slider(
                      value: settings.escalationThresholdHours.toDouble(),
                      min: 12,
                      max: 120,
                      divisions: 9,
                      activeColor: CityFixColors.warning,
                      onChanged: (v) =>
                          notifier.setSlaDefaults(escalationHours: v.round()),
                    ),
                  ],
                ),
              );

              if (isSplit) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: mapPrefsCard),
                    const SizedBox(width: CityFixSpacing.md),
                    Expanded(child: heatmapAndSlaCard),
                  ],
                );
              }

              return Column(
                children: <Widget>[
                  mapPrefsCard,
                  const SizedBox(height: CityFixSpacing.md),
                  heatmapAndSlaCard,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _EnvStatusPill extends StatelessWidget {
  const _EnvStatusPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: CityFixSpacing.sm,
        vertical: CityFixSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: CityFixColors.secondaryBg,
        borderRadius: CityFixRadii.badgeRadius,
        border: Border.all(color: CityFixColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: CityFixTypography.labelSmall),
          Text(value, style: CityFixTypography.labelMedium),
        ],
      ),
    );
  }
}

class _SettingsSwitchRow extends StatelessWidget {
  const _SettingsSwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: CityFixTypography.bodyLarge)),
          Switch(
            value: value,
            activeThumbColor: CityFixColors.primaryAccent,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
