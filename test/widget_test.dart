import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:rhythm_sheet/features/auth/screens/auth_screen.dart';
import 'package:rhythm_sheet/features/landing/screens/landing_screen.dart';
import 'package:rhythm_sheet/main.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Landing page opens first and navigates to Register and Login', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: RhythmSheetApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LandingScreen), findsOneWidget);
    expect(find.text('Login'), findsWidgets);
    expect(find.text('Register'), findsOneWidget);

    // Clicking Register opens AuthScreen in Sign Up mode
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('CREATE ACCOUNT'), findsOneWidget);

    // Clicking Back to Home returns to LandingScreen
    await tester.tap(find.text('Back to Home'));
    await tester.pumpAndSettle();

    expect(find.byType(LandingScreen), findsOneWidget);

    // Clicking Login opens AuthScreen in Sign In mode
    await tester.tap(find.text('Login').first);
    await tester.pumpAndSettle();

    expect(find.byType(AuthScreen), findsOneWidget);
    expect(find.text('SIGN IN'), findsOneWidget);
  });
}
