import 'package:admin_dashboard/app.dart';
import 'package:admin_dashboard/config/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AppConfig defaults to unconfigured Firebase', () {
    expect(AppConfig.isFirebaseConfigured, isFalse);
    expect(AppConfig.current.appName, 'CityFix Admin');
    expect(AppConfig.current.environment, CityFixEnvironment.development);
    expect(AppConfig.current.firebase.isConfigured, isFalse);
  });

  testWidgets('CityFixAdminApp boots on Admin Login with empty credentials', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1440, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const ProviderScope(child: CityFixAdminApp()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Administrator Sign In'), findsOneWidget);
    expect(find.text('Sign In to Command Center'), findsOneWidget);

    final emailField = tester.widget<TextFormField>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('admin_login_email')),
        matching: find.byType(TextFormField),
      ),
    );
    final passwordField = tester.widget<TextFormField>(
      find.descendant(
        of: find.byKey(const ValueKey<String>('admin_login_password')),
        matching: find.byType(TextFormField),
      ),
    );
    expect(emailField.controller?.text, isEmpty);
    expect(passwordField.controller?.text, isEmpty);
  });
}
