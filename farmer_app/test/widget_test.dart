import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';

void main() {
  testWidgets('App initialization test', (WidgetTester tester) async {
    // Basic test
    await tester.pumpWidget(
      GetMaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(body: Text('Dharma Kendra')),
      ),
    );

    expect(find.text('Dharma Kendra'), findsOneWidget);
  });
}
