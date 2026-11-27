import 'dart:io';
import 'dart:ui' as ui;

import 'package:citizen_app/app.dart';
import 'package:citizen_app/core/models/citizen_models.dart';
import 'package:citizen_app/core/providers/app_providers.dart';
import 'package:citizen_app/routing/app_router.dart';
import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';

const String _brainConversationDir =
    'C:/Users/acer/.gemini/antigravity/brain/a5ade942-f541-476a-a396-50bb1953ca7b';

Future<void> _loadInterFonts() async {
  final loader = FontLoader('packages/cityfix_design_system/Inter');
  var loadedAny = false;
  for (final asset in const <String>[
    'packages/cityfix_design_system/assets/fonts/Inter-Regular.ttf',
    'packages/cityfix_design_system/assets/fonts/Inter-Medium.ttf',
    'packages/cityfix_design_system/assets/fonts/Inter-SemiBold.ttf',
    'packages/cityfix_design_system/assets/fonts/Inter-Bold.ttf',
  ]) {
    try {
      final data = await rootBundle.load(asset);
      loader.addFont(Future<ByteData>.value(data));
      loadedAny = true;
    } catch (_) {
      // Fallback safely if asset path differs in isolated runners.
    }
  }
  if (loadedAny) {
    await loader.load();
  }

  try {
    final iconsData = await rootBundle.load('fonts/MaterialIcons-Regular.otf');
    final iconsLoader = FontLoader('MaterialIcons')
      ..addFont(Future<ByteData>.value(iconsData));
    await iconsLoader.load();
  } catch (_) {
    // Fallback safely if icon font path differs.
  }

  try {
    final emojiFile = File('C:/Windows/Fonts/seguiemj.ttf');
    if (emojiFile.existsSync()) {
      final bytes = await emojiFile.readAsBytes();
      final emojiLoader = FontLoader('Segoe UI Emoji')
        ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
      await emojiLoader.load();
    }
  } catch (_) {
    // Fallback safely if Windows emoji font is unavailable.
  }
}

Future<void> _captureScreenshot(
  WidgetTester tester,
  GlobalKey boundaryKey,
  Directory outputDir,
  String fileName,
) async {
  await tester.runAsync(() async {
    final boundary =
        boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: 2.0);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (byteData != null) {
      final file = File('${outputDir.path}/$fileName');
      await file.writeAsBytes(byteData.buffer.asUint8List());
    }
  });
}

void main() {
  testWidgets('Render PNG screenshots of key Citizen App screens', (
    tester,
  ) async {
    await tester.runAsync(_loadInterFonts);

    final brainDir = Directory(_brainConversationDir);
    final outputDir = brainDir.existsSync()
        ? Directory('${brainDir.path}/screenshots')
        : Directory('${Directory.systemTemp.path}/cityfix_citizen_screenshots');
    outputDir.createSync(recursive: true);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final boundaryKey = GlobalKey();
    final container = ProviderContainer(
      overrides: [splashAutoAdvanceDelayProvider.overrideWithValue(null)],
    );
    addTearDown(container.dispose);

    final router = createCitizenRouter(initialLocation: AppRoutes.welcome);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
          key: boundaryKey,
          child: CitizenApp(router: router),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Welcome
    await _captureScreenshot(tester, boundaryKey, outputDir, '01_welcome.png');

    // 2. Sign In
    router.go(AppRoutes.signIn);
    await tester.pumpAndSettle();
    await _captureScreenshot(tester, boundaryKey, outputDir, '02_sign_in.png');

    // 3. PIN Code Setup
    router.go(AppRoutes.setupPincode);
    await tester.pumpAndSettle();
    final pinField = find.descendant(
      of: find.byType(CityFixPinCodeField),
      matching: find.byType(TextFormField),
    );
    await tester.enterText(pinField, '400001');
    await tester.pumpAndSettle();
    await _captureScreenshot(
      tester,
      boundaryKey,
      outputDir,
      '03_pincode_setup.png',
    );

    // 4. Home Dashboard (empty honest state after profile + PIN verification)
    await container
        .read(userProfileProvider.notifier)
        .saveProfile(
          CitizenProfile(
            uid: 'citizen-preview',
            displayName: 'Aarav',
            city: 'Mumbai',
            state: 'Maharashtra',
            pinCode: '400001',
            createdAt: DateTime(2026, 11, 25),
          ),
        );
    container
        .read(userLocationCoordinatesProvider.notifier)
        .setCoordinates(const LatLng(19.0760, 72.8777));

    router.go(AppRoutes.home);
    await tester.pumpAndSettle();
    await _captureScreenshot(
      tester,
      boundaryKey,
      outputDir,
      '04_home_dashboard.png',
    );

    // Submit one session issue to verify populated Map & Issue Details layouts cleanly.
    final created = await container
        .read(issuesProvider.notifier)
        .submitReportFromDraft(
          const ReportDraft(
            title: 'Damaged footpath near Churchgate station',
            description:
                'Uneven paving slabs near east exit creating pedestrian hazard.',
            category: IssueCategory.roads,
            severity: IssueSeverity.high,
            location: IssueLocation(
              coordinates: LatLng(19.0760, 72.8777),
              ward: 'Ward A',
              city: 'Mumbai',
              state: 'Maharashtra',
              pinCode: '400001',
            ),
          ),
        );

    // 5. City Map
    router.go(AppRoutes.map);
    await tester.pumpAndSettle();
    await _captureScreenshot(tester, boundaryKey, outputDir, '05_city_map.png');

    // 6. Report Issue
    router.go(AppRoutes.report);
    await tester.pumpAndSettle();
    await _captureScreenshot(
      tester,
      boundaryKey,
      outputDir,
      '06_report_issue.png',
    );

    // 7. Issue Details
    router.go('/issues/${created.id}');
    await tester.pumpAndSettle();
    await _captureScreenshot(
      tester,
      boundaryKey,
      outputDir,
      '07_issue_details.png',
    );

    // 8. Profile
    router.go(AppRoutes.profile);
    await tester.pumpAndSettle();
    await _captureScreenshot(tester, boundaryKey, outputDir, '08_profile.png');

    expect(
      File('${outputDir.path}/04_home_dashboard.png').existsSync(),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });
}
