import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_tokens.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_button.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_icon_button.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';

void main() {
  group('Milestone 1 Tokens Verification', () {
    test('AppTokens card padding is standardized to 20px', () {
      expect(AppSpacing.paddingCard, equals(20.0));
      expect(AppSpacing.lg, equals(20.0));
    });

    test('AppElevation card and button default to 0 elevation (no shadows)', () {
      expect(AppElevation.card, isEmpty);
      expect(AppElevation.cardHover, isEmpty);
      expect(AppElevation.button, isEmpty);
      expect(AppElevation.level0, isEmpty);
    });

    test('AppRadius has button 18px and card 24px', () {
      expect(AppRadius.button, equals(18.0));
      expect(AppRadius.card, equals(24.0));
      expect(AppRadius.xxl, equals(24.0));
    });
  });

  group('DharmaCard Verification', () {
    testWidgets('DharmaCard enforces 24px radius, 20px padding, 1dp subtle border, 0 elevation, and white bg', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: DharmaCard(
              child: Text('Card Content'),
            ),
          ),
        ),
      );

      final containerFinder = find.ancestor(
        of: find.text('Card Content'),
        matching: find.byType(Container),
      ).first;

      final container = tester.widget<Container>(containerFinder);
      final decoration = container.decoration as BoxDecoration;

      // Pure white canvas #FFFFFF
      expect(decoration.color, equals(AppColors.white));
      expect(decoration.color, equals(const Color(0xFFFFFFFF)));

      // Corner radius 24px
      expect(decoration.borderRadius, equals(BorderRadius.circular(24.0)));

      // 1dp subtle border
      expect(decoration.border, isNotNull);
      final border = decoration.border as Border;
      expect(border.top.width, equals(1.0));

      // 0 elevation (no shadows)
      expect(decoration.boxShadow, isNull);

      // 20px padding
      expect(container.padding, equals(const EdgeInsets.all(20.0)));
    });
  });

  group('DharmaButton Verification', () {
    testWidgets('DharmaButton enforces 56dp height, full width, 18px radius, and 0 elevation', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'Submit Action',
              onPressed: () {},
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(ElevatedButton);
      expect(buttonFinder, findsOneWidget);

      final button = tester.widget<ElevatedButton>(buttonFinder);
      final style = button.style!;

      // 0 elevation
      expect(style.elevation?.resolve({}), equals(0.0));

      // Full width and 56dp height
      final minSize = style.minimumSize?.resolve({});
      expect(minSize?.height, equals(56.0));
      expect(minSize?.width, equals(double.infinity));

      // 18px corner radius
      final shape = style.shape?.resolve({}) as RoundedRectangleBorder;
      expect(shape.borderRadius, equals(BorderRadius.circular(18.0)));
    });

    testWidgets('DharmaButton animates tactile scale down to 0.96 on pointer down and back on release', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 250,
                height: 56,
                child: DharmaButton(
                  label: 'Interactive Button',
                  onPressed: () {},
                ),
              ),
            ),
          ),
        ),
      );

      final scaleFinder = find.descendant(
        of: find.byType(DharmaButton),
        matching: find.byType(ScaleTransition),
      ).first;

      var scaleWidget = tester.widget<ScaleTransition>(scaleFinder);
      expect(scaleWidget.scale.value, equals(1.0));

      // Press down
      final gesture = await tester.startGesture(tester.getCenter(find.byType(DharmaButton)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      scaleWidget = tester.widget<ScaleTransition>(scaleFinder);
      expect(scaleWidget.scale.value, closeTo(0.96, 0.001));

      // Release
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      scaleWidget = tester.widget<ScaleTransition>(scaleFinder);
      expect(scaleWidget.scale.value, equals(1.0));
    });
  });

  group('DharmaIconButton Verification', () {
    testWidgets('DharmaIconButton enforces min 48dp / preferred 56dp bounding box', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: DharmaIconButton(
                icon: Icons.search,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final iconBtnFinder = find.byType(IconButton);
      expect(iconBtnFinder, findsOneWidget);

      final size = tester.getSize(iconBtnFinder);
      expect(size.width, greaterThanOrEqualTo(48.0));
      expect(size.height, greaterThanOrEqualTo(48.0));
      // Preferred 56dp
      expect(size.width, equals(56.0));
      expect(size.height, equals(56.0));
    });

    testWidgets('DharmaIconButton animates tactile scale down to 0.96 on pointer down', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: DharmaIconButton(
                icon: Icons.search,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final scaleFinder = find.descendant(
        of: find.byType(DharmaIconButton),
        matching: find.byType(ScaleTransition),
      ).first;

      var scaleWidget = tester.widget<ScaleTransition>(scaleFinder);
      expect(scaleWidget.scale.value, equals(1.0));

      final gesture = await tester.startGesture(tester.getCenter(scaleFinder));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      scaleWidget = tester.widget<ScaleTransition>(scaleFinder);
      expect(scaleWidget.scale.value, closeTo(0.96, 0.001));

      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      scaleWidget = tester.widget<ScaleTransition>(scaleFinder);
      expect(scaleWidget.scale.value, equals(1.0));
    });
  });
}
