// test/widget_test.dart

// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// ✅ GANTI sesuai nama project kamu di pubspec.yaml (biasanya nama folder utama project).
// Misalnya, jika di pubspec.yaml tertulis "name: ajari_app", maka tulis:
import 'package:ajari_elearning/main.dart'; // ubah "ajari_app" sesuai nama project kamu

void main() {
  testWidgets('App loads without errors', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify that the splash screen is displayed (karena MyApp -> SplashScreen).
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
