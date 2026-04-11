// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:tunisian_coastline_monitor/main.dart';

void main() {
  testWidgets('App loads home screen', (WidgetTester tester) async {
    // Build the app and trigger a frame.
    await tester.pumpWidget(const CoastlineMonitorApp());

    // Smoke test: verify the initial screen content is present.
    expect(find.text('Coastal Map'), findsOneWidget);
  });
}
