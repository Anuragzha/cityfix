import 'package:citizen_app/app.dart';
import 'package:citizen_app/config/app_config.dart';
import 'package:citizen_app/core/providers/app_providers.dart';
import 'package:citizen_app/features/onboarding/presentation/splash_screen.dart';
import 'package:citizen_app/features/onboarding/presentation/welcome_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppConfig defaults to unconfigured Firebase', () {
    expect(AppConfig.isFirebaseConfigured, isFalse);
    expect(AppConfig.current.appName, 'CityFix');
    expect(AppConfig.current.environment, CityFixEnvironment.development);
    expect(AppConfig.current.firebase.isConfigured, isFalse);
  });

  testWidgets('CitizenApp launches on SplashScreen and advances to Welcome', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          splashAutoAdvanceDelayProvider.overrideWithValue(
            const Duration(milliseconds: 50),
          ),
        ],
        child: const CitizenApp(),
      ),
    );

    expect(find.byType(SplashScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpAndSettle();

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
