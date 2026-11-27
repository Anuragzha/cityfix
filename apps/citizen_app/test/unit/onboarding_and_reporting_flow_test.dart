import 'dart:typed_data';

import 'package:citizen_app/app.dart';
import 'package:citizen_app/core/models/citizen_models.dart';
import 'package:citizen_app/core/providers/app_providers.dart';
import 'package:citizen_app/core/services/image_picker_service.dart';
import 'package:citizen_app/routing/app_router.dart';
import 'package:cityfix_design_system/cityfix_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

class _FakeImagePickerService implements ImagePickerService {
  _FakeImagePickerService();

  bool shouldThrow = false;

  // Minimal valid 1x1 transparent PNG bytes.
  static final Uint8List _samplePng = Uint8List.fromList(<int>[
    0x89,
    0x50,
    0x4E,
    0x47,
    0x0D,
    0x0A,
    0x1A,
    0x0A,
    0x00,
    0x00,
    0x00,
    0x0D,
    0x49,
    0x48,
    0x44,
    0x52,
    0x00,
    0x00,
    0x00,
    0x01,
    0x00,
    0x00,
    0x00,
    0x01,
    0x08,
    0x06,
    0x00,
    0x00,
    0x00,
    0x1F,
    0x15,
    0xC4,
    0x89,
    0x00,
    0x00,
    0x00,
    0x0A,
    0x49,
    0x44,
    0x41,
    0x54,
    0x78,
    0x9C,
    0x63,
    0x00,
    0x01,
    0x00,
    0x00,
    0x05,
    0x00,
    0x01,
    0x0D,
    0x0A,
    0x2D,
    0xB4,
    0x00,
    0x00,
    0x00,
    0x00,
    0x49,
    0x45,
    0x4E,
    0x44,
    0xAE,
    0x42,
    0x60,
    0x82,
  ]);

  @override
  Future<PickedIssueMedia?> pickImage({required ImageSource source}) async {
    if (shouldThrow) {
      throw const ImageSelectionException(
        'Camera permission denied in test mode.',
      );
    }
    return PickedIssueMedia(
      id: 'media_test_1',
      name: 'road_evidence.png',
      path: '/tmp/road_evidence.png',
      sourceLabel: source == ImageSource.camera ? 'Camera' : 'Gallery',
      bytes: _samplePng,
      sizeBytes: _samplePng.length,
    );
  }
}

void main() {
  testWidgets(
    'App starts completely empty with zero fabricated profiles or issues',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final container = ProviderContainer(
        overrides: [splashAutoAdvanceDelayProvider.overrideWithValue(null)],
      );
      addTearDown(container.dispose);

      expect(container.read(userProfileProvider), isNull);
      expect(container.read(issuesProvider), isEmpty);
      expect(container.read(notificationsProvider), isEmpty);
      expect(container.read(unreadNotificationsCountProvider), 0);
      expect(container.read(dashboardStatsProvider).totalCount, 0);

      final router = createCitizenRouter(initialLocation: AppRoutes.home);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: CitizenApp(router: router),
        ),
      );
      await tester.pumpAndSettle();

      // Zero fabricated names or cities appear anywhere.
      expect(find.textContaining('Anurag'), findsNothing);
      expect(find.textContaining('Baddi'), findsNothing);
      expect(find.textContaining('1,250'), findsNothing);
      expect(find.text('Welcome to CityFix'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('No nearby issues reported yet'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('No nearby issues reported yet'), findsOneWidget);

      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();
      expect(find.text('Unregistered Citizen'), findsOneWidget);
      expect(find.text('0%'), findsOneWidget);
    },
  );

  testWidgets(
    'Full onboarding -> Indian PIN lookup -> report submission -> upvote & notifications flow',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final fakePicker = _FakeImagePickerService();
      final router = createCitizenRouter(initialLocation: AppRoutes.welcome);
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            splashAutoAdvanceDelayProvider.overrideWithValue(null),
            imagePickerServiceProvider.overrideWithValue(fakePicker),
          ],
          child: CitizenApp(router: router),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Welcome -> Onboarding -> Sign Up
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // 2. Sign Up form
      final signUpFields = find.byType(TextFormField);
      await tester.enterText(signUpFields.at(0), 'Priya Sharma');
      await tester.enterText(signUpFields.at(1), 'priya@example.in');
      await tester.enterText(signUpFields.at(3), 'secret123');
      await tester.enterText(signUpFields.at(4), 'secret123');
      final createAccountBtn = find.widgetWithText(
        CityFixButton,
        'Create Account',
      );
      await tester.ensureVisible(createAccountBtn);
      await tester.tap(createAccountBtn);
      await tester.pumpAndSettle();

      // 3. OTP Verification
      await tester.enterText(find.byType(TextFormField).first, '123456');
      await tester.tap(find.text('Verify & Continue'));
      await tester.pumpAndSettle();

      // 4. Profile Setup -> PIN Entry
      await tester.tap(find.text('Continue to PIN Code'));
      await tester.pumpAndSettle();

      // 5. Indian PIN Lookup (560001 -> Bengaluru, Karnataka)
      final pinField = find.descendant(
        of: find.byType(CityFixPinCodeField),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(pinField, '560001');
      await tester.pumpAndSettle();
      expect(find.text('Bengaluru, Karnataka'), findsOneWidget);

      await tester.ensureVisible(find.text('Preview on Map'));
      await tester.tap(find.text('Preview on Map'));
      await tester.pumpAndSettle();

      // 6. Location Confirm -> Location Permission -> Home
      expect(find.textContaining('Bengaluru, Karnataka'), findsWidgets);
      await tester.ensureVisible(find.text('Confirm Location'));
      await tester.tap(find.text('Confirm Location'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Allow Location Access'));
      await tester.pumpAndSettle();

      // Verify Home Greeting with preserved waving emoji and confirmed Indian city.
      expect(find.text('Hello, Priya Sharma 👋'), findsOneWidget);
      expect(find.text('Bengaluru, KA'), findsOneWidget);

      // 7. Navigate to Report Issue via centered + Report button
      await tester.tap(find.text('Report'));
      await tester.pumpAndSettle();

      // 8. Test image picker error state & recovery
      await tester.tap(find.text('Tap to upload photo'));
      await tester.pumpAndSettle();

      fakePicker.shouldThrow = true;
      await tester.tap(find.text('Take Photo'));
      await tester.pumpAndSettle();
      expect(find.text('Unable to Select Photo'), findsOneWidget);

      fakePicker.shouldThrow = false;
      await tester.tap(find.text('Gallery'));
      await tester.pumpAndSettle();
      expect(find.text('road_evidence.png'), findsOneWidget);

      await tester.tap(find.text('Use Selected Photos'));
      await tester.pumpAndSettle();

      // 9. Fill report fields & submit
      await tester.enterText(
        find.byType(TextFormField).at(0),
        'Broken streetlight near Indiranagar Metro',
      );
      await tester.ensureVisible(find.text('Electricity'));
      await tester.tap(find.text('Electricity'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byType(TextFormField).at(1));
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'Streetlights along 100 Feet Road have been out for two nights.',
      );
      await tester.tap(find.text('Submit Report'));
      await tester.pumpAndSettle();

      // 10. Confirmation -> Track Issue Details -> Upvote
      expect(find.text('Civic Report Logged'), findsOneWidget);
      await tester.ensureVisible(find.text('Track Issue Status'));
      await tester.tap(find.text('Track Issue Status'));
      await tester.pumpAndSettle();

      expect(
        find.text('Broken streetlight near Indiranagar Metro'),
        findsOneWidget,
      );
      await tester.tap(find.text('Upvote (0)'));
      await tester.pumpAndSettle();
      expect(find.text('Upvote (1)'), findsOneWidget);

      // 11. Verify Community Details & Comment
      await tester.tap(find.text('Community'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byType(TextFormField).first);
      await tester.enterText(
        find.byType(TextFormField).first,
        'Confirmed outage near Pillar 42.',
      );
      await tester.tap(find.text('Post'));
      await tester.pumpAndSettle();
      expect(find.text('Confirmed outage near Pillar 42.'), findsOneWidget);

      // 12. Verify Notifications & Profile reflect real submission state
      router.go(AppRoutes.notifications);
      await tester.pumpAndSettle();
      expect(find.textContaining('Report Submitted'), findsOneWidget);

      router.go(AppRoutes.profile);
      await tester.pumpAndSettle();
      expect(find.text('Priya Sharma'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
      expect(find.text('1'), findsAtLeastNWidgets(1));
      expect(tester.takeException(), isNull);
    },
  );
}
