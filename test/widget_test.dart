import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fcc_revtrack/main.dart';
import 'package:fcc_revtrack/services/revenue_service.dart';

void main() {
  testWidgets('FCC RevTrack splash, demo login, and navigation flow',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues({});
    await RevenueService.instance.initialize(forceDemo: true);

    await tester.pumpWidget(const RevTrackApp());
    expect(find.text('FCC RevTrack'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Quick Staff Demo Accounts'), findsOneWidget);

    // Fill demo manager account and sign in
    final managerTile = find.text('Revenue Manager');
    await tester.ensureVisible(managerTile);
    await tester.tap(managerTile);
    await tester.pumpAndSettle();

    final signInBtn = find.widgetWithIcon(FilledButton, Icons.login_rounded);
    await tester.ensureVisible(signInBtn);
    await tester.tap(signInBtn);
    await tester.pumpAndSettle();

    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Registered payers'), findsOneWidget);

    // Switch to Payers tab
    await tester.tap(find.text('Payers'));
    await tester.pumpAndSettle();
    expect(find.text('Kem Conteh'), findsOneWidget);

    // Switch to Bills tab
    await tester.tap(find.text('Bills'));
    await tester.pumpAndSettle();
    expect(find.textContaining('All ('), findsOneWidget);

    // Switch to Payments tab
    await tester.tap(find.text('Payments'));
    await tester.pumpAndSettle();
    expect(find.textContaining('official receipt'), findsOneWidget);
  });
}
