// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kids_chores/app.dart';

void main() {
  testWidgets('App builds correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const KidsChoresApp());

    // Verify the app builds correctly.
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}