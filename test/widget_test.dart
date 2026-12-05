// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jangaboros_apk/widgets/empty_state.dart';
import 'package:jangaboros_apk/widgets/startup_splash.dart';

void main() {
  testWidgets('shows the empty transaction state in Indonesian', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: EmptyState())),
    );
    expect(find.text('Data kosong'), findsOneWidget);
  });

  testWidgets('shows the branded startup splash', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: StartupSplash()));

    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, Colors.white);
    final logo = tester.widget<Image>(find.byType(Image));
    expect(
      (logo.image as AssetImage).assetName,
      'assets/images/janganboros_logo_v6.png',
    );
    expect(find.text('Catat. Kelola. Hemat.'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
