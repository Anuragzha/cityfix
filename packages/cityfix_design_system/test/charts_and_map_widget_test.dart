import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

void main() {
  group('Charts empty and populated rendering', () {
    testWidgets(
      'donut, bar, and trend charts render cleanly at 0 and non-zero',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CityFixTheme.darkTheme,
            home: const Scaffold(
              body: SingleChildScrollView(
                child: SizedBox(
                  width: 320,
                  child: Column(
                    children: <Widget>[
                      // Empty / zero states
                      CityFixDonutChart(segments: <ChartSegment>[]),
                      SizedBox(height: CityFixSpacing.sm),
                      CityFixDonutChart(
                        segments: <ChartSegment>[
                          ChartSegment(
                            label: 'Roads',
                            value: 0,
                            color: CityFixColors.secondaryAccent,
                          ),
                        ],
                      ),
                      SizedBox(height: CityFixSpacing.sm),
                      CityFixBarChart(entries: <BarChartEntry>[]),
                      SizedBox(height: CityFixSpacing.sm),
                      CityFixTrendChart(points: <TrendChartPoint>[]),
                      SizedBox(height: CityFixSpacing.md),
                      // Populated states
                      CityFixDonutChart(
                        segments: <ChartSegment>[
                          ChartSegment(
                            label: 'Roads',
                            value: 28,
                            color: CityFixColors.secondaryAccent,
                          ),
                          ChartSegment(
                            label: 'Sanitation',
                            value: 24,
                            color: CityFixColors.success,
                          ),
                        ],
                      ),
                      SizedBox(height: CityFixSpacing.sm),
                      CityFixBarChart(
                        entries: <BarChartEntry>[
                          BarChartEntry(label: 'Mon', value: 12),
                          BarChartEntry(label: 'Tue', value: 19),
                        ],
                      ),
                      SizedBox(height: CityFixSpacing.sm),
                      CityFixTrendChart(
                        points: <TrendChartPoint>[
                          TrendChartPoint(label: 'W1', value: 5),
                          TrendChartPoint(label: 'W2', value: 14),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('0'), findsNWidgets(2));
        expect(find.text('No activity recorded yet'), findsOneWidget);
        expect(find.text('No trend data yet'), findsOneWidget);
        expect(find.text('52'), findsOneWidget);
      },
    );
  });

  group('India map controller and CityFixMapView', () {
    test('CityFixMapController clamps coordinates and zoom inside India', () {
      final controller = CityFixMapController(
        initialCenter: const LatLng(0, 0),
        initialZoom: 99,
      );

      expect(
        const OfflineIndiaPinLookupService().isWithinIndia(controller.center),
        isTrue,
      );
      expect(controller.zoom, CityFixMapController.maxZoom);

      controller.zoomOut(20);
      expect(controller.zoom, CityFixMapController.minZoom);

      controller.setUserLocation(const LatLng(30.9578, 76.7914));
      controller.recenter();
      expect(controller.center.latitude, closeTo(30.9578, 0.001));
      expect(controller.zoom, greaterThanOrEqualTo(6.0));
      controller.dispose();
    });

    test(
      'IndiaMapProjection latLngToScreen and screenToLatLng roundtrip cleanly',
      () {
        const target = LatLng(28.6139, 77.2090);
        const viewport = Size(800, 500);
        final screen = IndiaMapProjection.latLngToScreen(
          target,
          center: IndiaBounds.defaultCenter,
          zoom: 4.0,
          viewport: viewport,
        );
        final roundTrip = IndiaMapProjection.screenToLatLng(
          screen,
          center: IndiaBounds.defaultCenter,
          zoom: 4.0,
          viewport: viewport,
        );

        expect(roundTrip.latitude, closeTo(target.latitude, 0.01));
        expect(roundTrip.longitude, closeTo(target.longitude, 0.01));
      },
    );

    test(
      'CityFixMapLabelLayout avoids overlapping city labels and prioritizes major hubs',
      () {
        TestWidgetsFlutterBinding.ensureInitialized();

        // Mumbai/Gujarat region at zoom 4.5 (mobile map viewport)
        final labels = CityFixMapLabelLayout.computeVisibleLabels(
          center: const LatLng(19.0760, 72.8777),
          zoom: 4.5,
          viewport: const Size(360, 560),
        );

        final names = labels.map((l) => l.city.name).toSet();
        expect(names.contains('Mumbai'), isTrue);
        expect(names.contains('Ahmedabad'), isTrue);
        expect(names.contains('Gandhinagar'), isFalse);
        expect(names.contains('Daman'), isTrue);
        expect(names.contains('Silvassa'), isFalse);

        // Verify zero screen-space bounding-box overlaps among placed labels
        for (var i = 0; i < labels.length; i++) {
          for (var j = i + 1; j < labels.length; j++) {
            expect(
              labels[i].bounds.overlaps(labels[j].bounds),
              isFalse,
              reason: '${labels[i].city.name} overlaps ${labels[j].city.name}',
            );
          }
        }
      },
    );

    testWidgets(
      'CityFixMapView renders Mumbai region at zoom 4.5 without errors',
      (tester) async {
        final controller = CityFixMapController(
          initialCenter: const LatLng(19.0760, 72.8777),
          initialZoom: 4.5,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: CityFixTheme.darkTheme,
            home: Scaffold(
              body: Center(
                child: SizedBox(
                  width: 360,
                  height: 560,
                  child: CityFixMapView(
                    issues: const <CivicIssue>[],
                    controller: controller,
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        controller.dispose();
      },
    );

    testWidgets(
      'CityFixMapView renders empty state without fake pins at 320px',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: CityFixTheme.darkTheme,
            home: const Scaffold(
              body: Center(
                child: SizedBox(
                  width: 320,
                  child: CityFixMapView(
                    issues: <CivicIssue>[],
                    compactPreview: true,
                    height: 190,
                  ),
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Live Map'), findsOneWidget);
        expect(
          find.text('No civic issues reported in this view'),
          findsOneWidget,
        );
      },
    );

    testWidgets('CityFixMapView switches Map/Satellite and handles zoom HUD', (
      tester,
    ) async {
      final now = DateTime(2026, 11, 25);
      final controller = CityFixMapController();
      final issues = <CivicIssue>[
        CivicIssue(
          id: 'i1',
          title: 'Delhi road repair',
          description: 'Surface damage',
          category: IssueCategory.roads,
          status: IssueStatus.submitted,
          severity: IssueSeverity.high,
          location: const IssueLocation(
            coordinates: LatLng(28.6139, 77.2090),
            city: 'New Delhi',
          ),
          reporterId: 'r1',
          createdAt: now,
          updatedAt: now,
        ),
        CivicIssue(
          id: 'i2',
          title: 'Bengaluru drainage',
          description: 'Blocked drain',
          category: IssueCategory.drainage,
          status: IssueStatus.resolved,
          severity: IssueSeverity.medium,
          location: const IssueLocation(
            coordinates: LatLng(12.9716, 77.5946),
            city: 'Bengaluru',
          ),
          reporterId: 'r2',
          createdAt: now,
          updatedAt: now,
        ),
      ];

      await tester.pumpWidget(
        MaterialApp(
          theme: CityFixTheme.darkTheme,
          home: Scaffold(
            body: SizedBox(
              width: 720,
              height: 420,
              child: CityFixMapView(issues: issues, controller: controller),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(controller.surfaceStyle, MapSurfaceStyle.darkVector);

      await tester.tap(find.text('Satellite'));
      await tester.pump();
      expect(controller.surfaceStyle, MapSurfaceStyle.satelliteTerrain);

      await tester.tap(find.byTooltip('Zoom in'));
      await tester.pump();
      expect(controller.zoom, greaterThan(1.0));

      await tester.tap(find.byTooltip('Zoom out'));
      await tester.pump();
      expect(controller.zoom, 1.0);

      controller.dispose();
    });
  });
}
