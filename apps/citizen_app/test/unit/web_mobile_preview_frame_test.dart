import 'package:citizen_app/app.dart';
import 'package:citizen_app/routing/app_router.dart';
import 'package:citizen_app/shared/widgets/web_mobile_preview_frame.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Web mode wraps CitizenApp in iPhone frame on desktop screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = createCitizenRouter(initialLocation: AppRoutes.welcome);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: CitizenApp(router: router, forceWebDeviceFrame: true),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WebMobilePreviewFrame), findsOneWidget);
    expect(find.text('9:41'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Native mobile mode omits WebMobilePreviewFrame', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = createCitizenRouter(initialLocation: AppRoutes.welcome);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        child: CitizenApp(router: router, forceWebDeviceFrame: false),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WebMobilePreviewFrame), findsNothing);
    expect(find.text('9:41'), findsNothing);
    expect(find.text('Get Started'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
