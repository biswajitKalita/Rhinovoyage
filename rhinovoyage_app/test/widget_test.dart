import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rhinovoyage_app/main.dart';
import 'package:rhinovoyage_app/screens/main_navigation.dart';

void main() {
  testWidgets('RhinoVoyage app launches with Splash screen CTA', (WidgetTester tester) async {
    await tester.pumpWidget(const RhinoVoyageApp());
    expect(find.text('Explore RhinoVoyage'), findsOneWidget);
  });

  testWidgets('MainNavigation renders 5 Figma bottom tabs', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MainNavigation()));
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Fleet'), findsOneWidget);
    expect(find.text('Packages'), findsOneWidget);
    expect(find.text('Custom'), findsOneWidget);
    expect(find.text('My Trips'), findsOneWidget);
  });
}
