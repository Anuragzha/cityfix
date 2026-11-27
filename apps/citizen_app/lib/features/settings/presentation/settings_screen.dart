import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../config/app_config.dart';
import '../../../core/providers/app_providers.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 35: `/settings` — Citizen preferences & Firebase environment status.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _clearSessionData(BuildContext context, WidgetRef ref) async {
    final confirmed = await CityFixConfirmDialog.show(
      context,
      title: 'Clear Session Data',
      message:
          'Remove locally submitted issues, notifications, and comments from this session?',
      confirmLabel: 'Clear Data',
      isDestructive: true,
      icon: CityFixIcons.warning,
    );
    if (!confirmed) return;

    await ref.read(issuesProvider.notifier).clearAll();
    ref.read(issueCommentsProvider.notifier).clearAll();
    await ref.read(notificationsProvider.notifier).clearAll();
    ref.read(reportDraftProvider.notifier).reset();
    ref.read(mediaStoreProvider.notifier).clear();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Local session data cleared.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);

    return CitizenPageScaffold(
      title: 'Settings',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Preferences', style: CityFixTypography.titleSmall),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixCard(
              padding: EdgeInsets.zero,
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: <Widget>[
                    SwitchListTile(
                      title: const Text(
                        'Location Services',
                        style: CityFixTypography.titleSmall,
                      ),
                      subtitle: const Text(
                        'Center maps and rank nearby civic issues',
                        style: CityFixTypography.bodySmall,
                      ),
                      value: settings.locationServicesEnabled,
                      onChanged: (val) =>
                          notifier.setLocationServicesEnabled(enabled: val),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text(
                        'Status Notifications',
                        style: CityFixTypography.titleSmall,
                      ),
                      subtitle: const Text(
                        'Receive alerts when your reports progress',
                        style: CityFixTypography.bodySmall,
                      ),
                      value: settings.notificationsEnabled,
                      onChanged: (val) async {
                        final granted = await notifier.setNotificationsEnabled(
                          enabled: val,
                        );
                        if (val && !granted && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Enable browser/device notification permission to receive push alerts.',
                              ),
                            ),
                          );
                        }
                      },
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.all(CityFixSpacing.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Text(
                            'Default Map Surface',
                            style: CityFixTypography.titleSmall,
                          ),
                          const SizedBox(height: CityFixSpacing.xs),
                          Wrap(
                            spacing: CityFixSpacing.xs,
                            children: MapSurfaceStyle.values.map((style) {
                              return CityFixFilterChip(
                                label: style.label,
                                isSelected: settings.preferredMapStyle == style,
                                onTap: () =>
                                    notifier.setPreferredMapStyle(style),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text(
              'Backend Connectivity',
              style: CityFixTypography.titleSmall,
            ),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixCard(
              variant: CityFixCardVariant.subtle,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    AppConfig.isFirebaseRuntimeConnected
                        ? CityFixIcons.check
                        : Icons.cloud_off_rounded,
                    color: AppConfig.isFirebaseRuntimeConnected
                        ? CityFixColors.success
                        : CityFixColors.warning,
                    size: 20,
                  ),
                  const SizedBox(width: CityFixSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          AppConfig.isFirebaseRuntimeConnected
                              ? 'Firebase Connected'
                              : 'Local Session Mode (Firebase Not Configured)',
                          style: CityFixTypography.titleSmall,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          AppConfig.isFirebaseRuntimeConnected
                              ? 'Environment: ${AppConfig.current.environment.name}'
                              : 'Running cleanly without backend credentials. Repository interfaces are ready for Firebase Auth, Firestore, and Storage.',
                          style: CityFixTypography.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const Text('Support & Info', style: CityFixTypography.titleSmall),
            const SizedBox(height: CityFixSpacing.xs),
            CityFixCard(
              padding: EdgeInsets.zero,
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(
                        Icons.help_outline_rounded,
                        color: CityFixColors.textSecondary,
                      ),
                      title: const Text(
                        'Help & Support',
                        style: CityFixTypography.bodyLarge,
                      ),
                      trailing: const Icon(
                        CityFixIcons.chevronRight,
                        color: CityFixColors.textMuted,
                      ),
                      onTap: () => context.push('/settings/help'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(
                        Icons.info_outline_rounded,
                        color: CityFixColors.textSecondary,
                      ),
                      title: const Text(
                        'About CityFix',
                        style: CityFixTypography.bodyLarge,
                      ),
                      trailing: const Icon(
                        CityFixIcons.chevronRight,
                        color: CityFixColors.textMuted,
                      ),
                      onTap: () => context.push('/settings/about'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            CityFixButton(
              label: 'Clear Session Data',
              variant: CityFixButtonVariant.critical,
              isExpanded: true,
              onPressed: () => _clearSessionData(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
