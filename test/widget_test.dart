import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quote_app/screens/home_screen.dart';

void main() {
  testWidgets('HomeScreen displays key elements', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));
    expect(find.text('Next Quote'), findsOneWidget);
    expect(find.text('Stay Inspired'), findsOneWidget);
  });
}
