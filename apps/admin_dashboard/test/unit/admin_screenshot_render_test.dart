import 'dart:io';
import 'dart:ui' as ui;

import 'package:admin_dashboard/app.dart';
import 'package:admin_dashboard/core/providers/admin_providers.dart';
import 'package:admin_dashboard/core/repositories/in_memory_admin_repositories.dart';
import 'package:admin_dashboard/routing/admin_router.dart';
import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

const bool _renderScreenshots = bool.fromEnvironment('RENDER_SCREENSHOTS');
const String _screenshotDir =
    'C:/Users/acer/.gemini/antigravity/brain/52f9b8e9-0b6e-4fa1-89b5-b217217967fb/screenshots';

Future<void> _loadBundledInterFonts() async {
  final interLoader = FontLoader('packages/cityfix_design_system/Inter');
  const interAssets = <String>[
    'packages/cityfix_design_system/assets/fonts/Inter-Regular.ttf',
    'packages/cityfix_design_system/assets/fonts/Inter-Medium.ttf',
    'packages/cityfix_design_system/assets/fonts/Inter-SemiBold.ttf',
    'packages/cityfix_design_system/assets/fonts/Inter-Bold.ttf',
  ];
  for (final asset in interAssets) {
    interLoader.addFont(rootBundle.load(asset));
  }
  await interLoader.load();

  final iconLoader = FontLoader('MaterialIcons');
  iconLoader.addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await iconLoader.load();
}

Future<void> _captureBoundary(
  WidgetTester tester,
  GlobalKey boundaryKey,
  String filename,
) async {
  if (!_renderScreenshots) return;
  await tester.runAsync(() async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 1.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData == null) return;
    final dir = Directory(_screenshotDir);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(byteData.buffer.asUint8List());
  });
}

void main() {
  testWidgets('Render key admin dashboard screens without exceptions', (
    WidgetTester tester,
  ) async {
    if (_renderScreenshots) {
      await tester.runAsync(_loadBundledInterFonts);
    }
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final boundaryKey = GlobalKey();

    // 1. Capture Admin Login (unauthenticated, empty form)
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: ProviderScope(
          key: const ValueKey<String>('shot_login_scope'),
          overrides: [adminInitialRouteProvider.overrideWithValue('/login')],
          child: const CityFixAdminApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _captureBoundary(tester, boundaryKey, '01_admin_login.png');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    // 2. Capture Empty Dashboard + Populated Priority Intelligence & Heatmap
    final authRepo = InMemoryAdminAuthRepository(
      initialAdmin: const AdminProfile(
        uid: 'ops_1',
        displayName: 'Command Admin',
        role: 'Admin',
        email: 'command@cityfix.example',
        municipalityName: 'All India Command',
      ),
    );
    final emptyIssuesRepo = InMemoryAdminIssueRepository();
    addTearDown(() {
      authRepo.dispose();
      emptyIssuesRepo.dispose();
    });

    late WidgetRef emptyRef;
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: ProviderScope(
          key: const ValueKey<String>('shot_empty_scope'),
          overrides: [
            adminAuthRepoProvider.overrideWithValue(authRepo),
            adminIssueRepoProvider.overrideWithValue(emptyIssuesRepo),
            adminInitialRouteProvider.overrideWithValue('/dashboard'),
          ],
          child: Consumer(
            builder: (context, ref, child) {
              emptyRef = ref;
              return const CityFixAdminApp();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _captureBoundary(tester, boundaryKey, '02_dashboard_empty.png');

    final emptyRouter = emptyRef.read(adminRouterProvider);
    emptyRouter.go('/intelligence');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _captureBoundary(tester, boundaryKey, '03_intelligence_empty.png');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    // 3. Populated test-only fixtures for visual inspection of map/heatmap/charts
    final now = DateTime(2026, 11, 25, 11, 0);
    final populatedRepo = InMemoryAdminIssueRepository(
      initialIssues: <CivicIssue>[
        CivicIssue(
          id: 'VIS-1',
          title: 'Major arterial cave-in on Ring Road',
          description: 'Traffic barrier placed around pothole hazard.',
          category: IssueCategory.roads,
          status: IssueStatus.submitted,
          severity: IssueSeverity.critical,
          location: const IssueLocation(
            coordinates: LatLng(28.6139, 77.2090),
            city: 'New Delhi',
            state: 'Delhi',
            pinCode: '110001',
          ),
          reporterId: 'u_1',
          createdAt: now.subtract(const Duration(hours: 5)),
          updatedAt: now.subtract(const Duration(hours: 5)),
        ),
        CivicIssue(
          id: 'VIS-2',
          title: 'Blocked storm drain at Koramangala',
          description: 'Water accumulation at 80 Feet junction.',
          category: IssueCategory.drainage,
          status: IssueStatus.inProgress,
          severity: IssueSeverity.high,
          location: const IssueLocation(
            coordinates: LatLng(12.9352, 77.6245),
            city: 'Bengaluru',
            state: 'Karnataka',
            pinCode: '560034',
          ),
          reporterId: 'u_2',
          assignedDepartmentId: 'Stormwater & Sewerage',
          createdAt: now.subtract(const Duration(days: 1)),
          updatedAt: now.subtract(const Duration(hours: 2)),
        ),
        CivicIssue(
          id: 'VIS-3',
          title: 'LED streetlight cluster repaired at Marine Drive',
          description: 'Restored coastal promenade lighting.',
          category: IssueCategory.electricity,
          status: IssueStatus.resolved,
          severity: IssueSeverity.medium,
          location: const IssueLocation(
            coordinates: LatLng(18.9432, 72.8235),
            city: 'Mumbai',
            state: 'Maharashtra',
            pinCode: '400020',
          ),
          reporterId: 'u_3',
          assignedDepartmentId: 'Municipal Lighting & Power',
          createdAt: now.subtract(const Duration(days: 2)),
          updatedAt: now.subtract(const Duration(days: 1)),
          resolvedAt: now.subtract(const Duration(days: 1)),
        ),
      ],
    );
    addTearDown(populatedRepo.dispose);

    late WidgetRef popRef;
    await tester.pumpWidget(
      RepaintBoundary(
        key: boundaryKey,
        child: ProviderScope(
          key: const ValueKey<String>('shot_populated_scope'),
          overrides: [
            adminAuthRepoProvider.overrideWithValue(authRepo),
            adminIssueRepoProvider.overrideWithValue(populatedRepo),
            adminInitialRouteProvider.overrideWithValue('/dashboard'),
          ],
          child: Consumer(
            builder: (context, ref, child) {
              popRef = ref;
              return const CityFixAdminApp();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _captureBoundary(tester, boundaryKey, '04_dashboard_populated.png');

    final popRouter = popRef.read(adminRouterProvider);
    popRouter.go('/intelligence');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _captureBoundary(
      tester,
      boundaryKey,
      '05_intelligence_populated.png',
    );

    popRouter.go('/heatmap');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _captureBoundary(tester, boundaryKey, '06_heatmap_studio.png');

    // Verify compact 1280x720 viewport screenshot
    await tester.binding.setSurfaceSize(const Size(1280, 720));
    popRouter.go('/dashboard');
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await _captureBoundary(tester, boundaryKey, '07_dashboard_1280x720.png');
  });
}
