// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:scan_app/main.dart';

void main() {
  testWidgets('Scan App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const ScanApp());

    // Verify that our app title is displayed.
    expect(find.text('Scan App'), findsOneWidget);
    
    // Verify that the main sections are present.
    expect(find.text('Image Picker Demo'), findsOneWidget);
    expect(find.text('Shared Preferences Demo'), findsOneWidget);
    expect(find.text('Firebase Status'), findsOneWidget);
  });
}
