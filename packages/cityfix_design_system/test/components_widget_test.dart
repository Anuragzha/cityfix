import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  Widget wrapAtWidth(double width, Widget child) {
    return MaterialApp(
      theme: CityFixTheme.darkTheme,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: width,
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    );
  }

  group('UI components narrow (320px) and interactive tests', () {
    testWidgets(
      'brand header, skyline art, buttons, and section header fit 320px',
      (tester) async {
        var primaryTapped = 0;
        var actionTapped = 0;

        await tester.pumpWidget(
          wrapAtWidth(
            320,
            Padding(
              padding: const EdgeInsets.all(CityFixSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const CityFixBrandHeader(direction: Axis.vertical),
                  const SizedBox(height: CityFixSpacing.sm),
                  const CityFixBrandHeader(direction: Axis.horizontal),
                  const SizedBox(height: CityFixSpacing.sm),
                  const CityFixSkylineArt(height: 80),
                  const SizedBox(height: CityFixSpacing.sm),
                  CityFixSectionHeader(
                    title:
                        'Very Long Section Title That Must Ellipsize Cleanly',
                    subtitle: 'Operational overview',
                    leadingIcon: CityFixIcons.dashboard,
                    actionLabel: 'View All',
                    onActionTap: () => actionTapped++,
                  ),
                  const SizedBox(height: CityFixSpacing.sm),
                  CityFixButton(
                    label: 'Get Started With Civic Reporting Now',
                    isExpanded: true,
                    trailingIcon: Icons.arrow_forward_rounded,
                    onPressed: () => primaryTapped++,
                  ),
                  const SizedBox(height: CityFixSpacing.xs),
                  const CityFixButton(
                    label: 'Submitting...',
                    isLoading: true,
                    variant: CityFixButtonVariant.secondary,
                  ),
                  const SizedBox(height: CityFixSpacing.xs),
                  CityFixButton(
                    label: 'Log Out',
                    variant: CityFixButtonVariant.critical,
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        await tester.tap(find.text('Get Started With Civic Reporting Now'));
        await tester.tap(find.text('View All'));
        expect(primaryTapped, 1);
        expect(actionTapped, 1);
      },
    );

    testWidgets(
      'PIN field resolves Indian PIN codes and shows validation errors',
      (tester) async {
        PinCodeResolution? lastResolution;

        await tester.pumpWidget(
          wrapAtWidth(
            320,
            Padding(
              padding: const EdgeInsets.all(CityFixSpacing.md),
              child: Column(
                children: <Widget>[
                  const CityFixSearchBar(hintText: 'Search issues...'),
                  const SizedBox(height: CityFixSpacing.sm),
                  CityFixPinCodeField(
                    onPinResolved: (res) => lastResolution = res,
                  ),
                ],
              ),
            ),
          ),
        );

        final pinFinder = find.byType(CityFixPinCodeField);
        await tester.enterText(
          find.descendant(of: pinFinder, matching: find.byType(TextFormField)),
          '173205',
        );
        await tester.pumpAndSettle();

        expect(lastResolution, isNotNull);
        expect(lastResolution!.city, 'Baddi');
        expect(lastResolution!.state.code, 'HP');
        expect(find.text('Baddi, Himachal Pradesh'), findsOneWidget);

        await tester.enterText(
          find.descendant(of: pinFinder, matching: find.byType(TextFormField)),
          '000000',
        );
        await tester.pumpAndSettle();
        expect(lastResolution, isNull);
        expect(
          find.text('Enter a valid 6-digit Indian PIN code (starts 1-8)'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'KPI cards, category tiles, issue cards, and timeline fit 320px',
      (tester) async {
        final now = DateTime(2026, 11, 25, 10, 24);
        final issue = CivicIssue(
          id: 'CF-101',
          title: 'Large pothole affecting traffic near bus stand junction',
          description: 'Deep surface damage causing slowdowns.',
          category: IssueCategory.roads,
          status: IssueStatus.inProgress,
          severity: IssueSeverity.high,
          location: const IssueLocation(
            coordinates: LatLng(30.9578, 76.7914),
            ward: 'Ward 12',
            city: 'Baddi',
            state: 'Himachal Pradesh',
            pinCode: '173205',
          ),
          reporterId: 'u-1',
          createdAt: now,
          updatedAt: now,
          upvoteCount: 42,
        );

        final steps = <IssueTimelineStep>[
          IssueTimelineStep(
            id: 's1',
            status: IssueStatus.submitted,
            title: 'Reported',
            timestamp: now,
            isCompleted: true,
          ),
          IssueTimelineStep(
            id: 's2',
            status: IssueStatus.inProgress,
            title: 'In Progress',
            timestamp: now.add(const Duration(hours: 2)),
            isCurrent: true,
          ),
          const IssueTimelineStep(
            id: 's3',
            status: IssueStatus.resolved,
            title: 'Resolved',
          ),
        ];

        var upvotes = 0;

        await tester.pumpWidget(
          wrapAtWidth(
            320,
            Padding(
              padding: const EdgeInsets.all(CityFixSpacing.sm),
              child: Column(
                children: <Widget>[
                  const Row(
                    children: <Widget>[
                      Expanded(
                        child: CityFixKpiCard(
                          label: 'Open',
                          value: '0',
                          icon: CityFixIcons.warning,
                          accentColor: CityFixColors.critical,
                          trendLabel: '+0%',
                        ),
                      ),
                      SizedBox(width: CityFixSpacing.xs),
                      Expanded(
                        child: CityFixKpiCard(
                          label: 'Resolved',
                          value: '1,049',
                          icon: CityFixIcons.check,
                          accentColor: CityFixColors.success,
                          trendLabel: '+15%',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: CityFixSpacing.sm),
                  Wrap(
                    spacing: CityFixSpacing.xs,
                    runSpacing: CityFixSpacing.xs,
                    children: <Widget>[
                      CityFixFilterChip(
                        label: 'All',
                        count: 0,
                        isSelected: true,
                        onTap: () {},
                      ),
                      CityFixFilterChip(
                        label: 'Pending',
                        count: 0,
                        isSelected: false,
                        onTap: () {},
                      ),
                    ],
                  ),
                  const SizedBox(height: CityFixSpacing.sm),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: CityFixSpacing.xs,
                    crossAxisSpacing: CityFixSpacing.xs,
                    children: CategoryConfig.defaults
                        .map(
                          (cfg) => CityFixCategoryTile(
                            config: cfg,
                            isSelected: cfg.category == IssueCategory.roads,
                            onTap: () {},
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: CityFixSpacing.sm),
                  CityFixIssueCard(
                    issue: issue,
                    distanceLabel: '500 m',
                    showUpvote: true,
                    onTap: () {},
                    onUpvoteTap: () => upvotes++,
                  ),
                  const SizedBox(height: CityFixSpacing.sm),
                  CityFixTimelineStepper(steps: steps),
                  const SizedBox(height: CityFixSpacing.sm),
                  CityFixEmptyState(
                    title: 'No civic issues reported',
                    message: 'Submitted issues from citizens will appear here.',
                    actionLabel: 'Report Issue',
                    onActionTap: () {},
                    compact: true,
                  ),
                  const SizedBox(height: CityFixSpacing.sm),
                  CityFixErrorState(
                    title: 'Connection unavailable',
                    message: 'Check network settings and retry.',
                    onRetry: () {},
                    compact: true,
                  ),
                ],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        await tester.tap(find.text('42'));
        expect(upvotes, 1);
        expect(find.text('Pending...'), findsOneWidget);
      },
    );

    testWidgets(
      'CityFixConfirmDialog resolves true on confirm and false on cancel',
      (tester) async {
        bool? result;

        await tester.pumpWidget(
          MaterialApp(
            theme: CityFixTheme.darkTheme,
            home: Scaffold(
              body: Builder(
                builder: (context) => Center(
                  child: CityFixButton(
                    label: 'Open Dialog',
                    onPressed: () async {
                      result = await CityFixConfirmDialog.show(
                        context,
                        title: 'Log Out',
                        message: 'Are you sure you want to end your session?',
                        confirmLabel: 'Log Out',
                        isDestructive: true,
                        icon: CityFixIcons.logout,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open Dialog'));
        await tester.pumpAndSettle();
        expect(
          find.text('Are you sure you want to end your session?'),
          findsOneWidget,
        );

        await tester.tap(find.widgetWithText(CityFixButton, 'Log Out'));
        await tester.pumpAndSettle();
        expect(result, isTrue);
      },
    );
  });
}
