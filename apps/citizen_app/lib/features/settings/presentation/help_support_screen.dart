import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';

import '../../../shared/widgets/citizen_page_scaffold.dart';

/// Route 36: `/settings/help` — Citizen FAQ and reporting guidance.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  static const List<_FaqItem> _faqs = <_FaqItem>[
    _FaqItem(
      question: 'How do I report a civic infrastructure issue?',
      answer:
          'Tap the centered + Report button in the bottom bar, optionally attach a photo, select a civic category and severity, confirm the Indian location on the map, and submit.',
    ),
    _FaqItem(
      question: 'Why does CityFix ask for a 6-digit Indian PIN code?',
      answer:
          'CityFix resolves Indian PIN codes offline across all 28 States and 8 Union Territories so your Home map, nearby distance calculations, and department routing target the correct municipality.',
    ),
    _FaqItem(
      question: 'How do community upvotes affect issue priority?',
      answer:
          'Upvotes indicate how many residents are impacted by a local issue, helping municipal staff prioritize field inspections and resource allocation.',
    ),
    _FaqItem(
      question: 'What happens if camera or gallery access is unavailable?',
      answer:
          'You can still submit a complete civic report using category, description, and verified map coordinates without attaching a photo.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return CitizenPageScaffold(
      title: 'Help & Support',
      body: ListView(
        padding: const EdgeInsets.all(CityFixSpacing.md),
        children: <Widget>[
          const Text('Citizen Guide', style: CityFixTypography.headlineSmall),
          const SizedBox(height: CityFixSpacing.xs),
          const Text(
            'Answers to common questions about reporting and tracking civic issues across India.',
            style: CityFixTypography.bodyMedium,
          ),
          const SizedBox(height: CityFixSpacing.md),
          ..._faqs.map((faq) {
            return Padding(
              padding: const EdgeInsets.only(bottom: CityFixSpacing.sm),
              child: CityFixCard(
                padding: EdgeInsets.zero,
                child: Material(
                  type: MaterialType.transparency,
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: CityFixSpacing.md,
                      vertical: CityFixSpacing.xxs,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      CityFixSpacing.md,
                      0,
                      CityFixSpacing.md,
                      CityFixSpacing.md,
                    ),
                    title: Text(
                      faq.question,
                      style: CityFixTypography.titleSmall,
                    ),
                    iconColor: CityFixColors.primaryAccent,
                    collapsedIconColor: CityFixColors.textSecondary,
                    children: <Widget>[
                      Text(
                        faq.answer,
                        style: CityFixTypography.bodySmall.copyWith(
                          color: CityFixColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _FaqItem {
  const _FaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
}
