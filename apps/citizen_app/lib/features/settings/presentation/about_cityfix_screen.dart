import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';

import '../../../config/app_config.dart';
import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 37: `/settings/about` — Application metadata, India scope, and configuration status.
class AboutCityFixScreen extends StatelessWidget {
  const AboutCityFixScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return CitizenPageScaffold(
      title: 'About CityFix',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(CityFixSpacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Center(
              child: CityFixBrandHeader(direction: Axis.vertical, logoSize: 56),
            ),
            const SizedBox(height: CityFixSpacing.lg),
            const CityFixCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Platform Overview',
                    style: CityFixTypography.titleMedium,
                  ),
                  SizedBox(height: CityFixSpacing.xs),
                  Text(
                    'CityFix connects residents across India with local civic infrastructure workflows, supporting offline Indian PIN resolution, transparent resolution timelines, and real-time issue mapping.',
                    style: CityFixTypography.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: CityFixSpacing.md),
            CityFixCard(
              variant: CityFixCardVariant.subtle,
              child: Column(
                children: <Widget>[
                  const _InfoRow(
                    label: 'Application',
                    value: 'CityFix Citizen',
                  ),
                  const Divider(height: CityFixSpacing.md),
                  const _InfoRow(label: 'Version', value: '1.0.0+1'),
                  const Divider(height: CityFixSpacing.md),
                  _InfoRow(
                    label: 'Environment',
                    value: AppConfig.current.environment.name,
                  ),
                  const Divider(height: CityFixSpacing.md),
                  const _InfoRow(
                    label: 'Firebase Backend',
                    value: AppConfig.isFirebaseConfigured
                        ? 'Configured'
                        : 'Not Connected',
                  ),
                  const Divider(height: CityFixSpacing.md),
                  const _InfoRow(
                    label: 'Geographic Scope',
                    value: 'India (28 States & 8 UTs)',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(child: Text(label, style: CityFixTypography.bodySmall)),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: CityFixTypography.labelMedium,
          ),
        ),
      ],
    );
  }
}
