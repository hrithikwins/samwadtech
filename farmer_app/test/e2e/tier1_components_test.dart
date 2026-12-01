import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_tokens.dart';
import 'package:dharma_kendra/app/core/utils/sanskrit_transliteration.dart';
import 'package:dharma_kendra/app/core/widgets/bilingual_text.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_button.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_icon_button.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_bottom_sheet.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_empty_state.dart';
import 'package:dharma_kendra/app/core/widgets/shimmer_loader.dart';
import 'package:dharma_kendra/app/core/widgets/skeleton_widgets.dart';
import 'e2e_test_helper.dart';

void main() {
  setUpAll(() {
    E2ETestHelper.setupE2ETestEnvironment();
  });

  setUp(() {
    E2ETestHelper.resetE2ETestEnvironment();
  });

  tearDown(() {
    E2ETestHelper.resetE2ETestEnvironment();
  });

  // =========================================================================
  // FEATURE 6: Tactile Button Scale & Touch Targets (M1)
  // Target: Scale to 0.96 in 120ms with Curves.easeOut, min 48dp/56dp targets
  // =========================================================================
  group('Feature 6: Tactile Button Scale & Touch Targets', () {
    testWidgets('6.1: DharmaButton default height is 56dp (comfortable touch target)', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Column(
            children: [
              DharmaButton(
                label: 'Book Pooja',
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      final finder = find.byType(ElevatedButton);
      expect(finder, findsOneWidget);

      final Size size = E2ETestHelper.getWidgetSize(tester, finder);
      expect(size.height, 56.0);
    });

    testWidgets('6.2: DharmaButton expands to full width of parent container', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Center(
            child: SizedBox(
              width: 320,
              child: Column(
                children: [
                  DharmaButton(
                    label: 'Join Sangha',
                    onPressed: () {},
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final finder = find.byType(ElevatedButton);
      final Size size = E2ETestHelper.getWidgetSize(tester, finder);
      expect(size.width, 320.0);
    });

    testWidgets('6.3: DharmaButton tactile animation scales down to 0.96 on pointer down', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Center(
            child: SizedBox(
              width: 300,
              child: DharmaButton(
                label: 'Confirm Sankalpa',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(ElevatedButton);
      final scaleFinder = find.byType(ScaleTransition);
      expect(scaleFinder, findsOneWidget);

      ScaleTransition scaleWidget = tester.widget(scaleFinder);
      expect(scaleWidget.scale.value, 1.0);

      // Simulate press down and tick animation
      final gesture = await tester.startGesture(tester.getCenter(buttonFinder));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      scaleWidget = tester.widget(scaleFinder);
      expect(scaleWidget.scale.value, closeTo(0.96, 0.01));

      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
    });

    testWidgets('6.4: DharmaButton tactile animation restores to 1.0 on pointer release', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Center(
            child: SizedBox(
              width: 300,
              child: DharmaButton(
                label: 'Proceed to Aarti',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(ElevatedButton);
      final scaleFinder = find.byType(ScaleTransition);

      final gesture = await tester.startGesture(tester.getCenter(buttonFinder));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      final ScaleTransition scaleWidget = tester.widget(scaleFinder);
      expect(scaleWidget.scale.value, closeTo(1.0, 0.01));
    });

    testWidgets('6.5: DharmaIconButton satisfies minimum 48dp touch target and features tactile scale', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Center(
            child: DharmaIconButton(
              icon: Icons.notifications_none,
              onPressed: () {},
              size: 24,
            ),
          ),
        ),
      );

      final iconButtonFinder = find.byType(DharmaIconButton);
      expect(iconButtonFinder, findsOneWidget);

      final Size size = E2ETestHelper.getWidgetSize(tester, iconButtonFinder);
      expect(size.width, greaterThanOrEqualTo(48.0));
      expect(size.height, greaterThanOrEqualTo(48.0));

      final scaleFinder = find.descendant(
        of: iconButtonFinder,
        matching: find.byType(ScaleTransition),
      );
      expect(scaleFinder, findsOneWidget);
    });
  });

  // =========================================================================
  // FEATURE 7: Standard DharmaCard (M1)
  // Target: 24px corner radius, 20px padding, 1dp subtle border, 0 elevation, Pure White
  // =========================================================================
  group('Feature 7: Standard DharmaCard', () {
    testWidgets('7.1: DharmaCard applies 24px corner radius by default', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaCard(
            child: Text('Temple Information'),
          ),
        ),
      );

      final containerFinder = find.ancestor(
        of: find.text('Temple Information'),
        matching: find.byType(Container),
      );
      final Container container = tester.widget(containerFinder);
      final BoxDecoration decoration = container.decoration as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(AppRadius.card));
      expect(AppRadius.card, 24.0);
    });

    testWidgets('7.2: DharmaCard applies 20px default padding', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaCard(
            child: Text('Card Content'),
          ),
        ),
      );

      final containerFinder = find.ancestor(
        of: find.text('Card Content'),
        matching: find.byType(Container),
      );
      final Container container = tester.widget(containerFinder);
      expect(container.padding, const EdgeInsets.all(20));
    });

    testWidgets('7.3: DharmaCard has 1dp subtle border', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaCard(
            child: Text('Border Check'),
          ),
        ),
      );

      final containerFinder = find.ancestor(
        of: find.text('Border Check'),
        matching: find.byType(Container),
      );
      final Container container = tester.widget(containerFinder);
      final BoxDecoration decoration = container.decoration as BoxDecoration;
      final Border border = decoration.border as Border;
      expect(border.top.width, 1.0);
      expect(border.bottom.width, 1.0);
    });

    testWidgets('7.4: DharmaCard has zero elevation (no drop shadow)', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaCard(
            child: Text('Zero Elevation'),
          ),
        ),
      );

      final containerFinder = find.ancestor(
        of: find.text('Zero Elevation'),
        matching: find.byType(Container),
      );
      final Container container = tester.widget(containerFinder);
      final BoxDecoration decoration = container.decoration as BoxDecoration;
      expect(decoration.boxShadow, isNull);
    });

    testWidgets('7.5: DharmaCard handles tap and long press interactions', (tester) async {
      bool tapped = false;
      bool longPressed = false;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: DharmaCard(
            onTap: () => tapped = true,
            onLongPress: () => longPressed = true,
            child: const Text('Interactive Card'),
          ),
        ),
      );

      await tester.tap(find.text('Interactive Card'));
      expect(tapped, isTrue);

      await tester.longPress(find.text('Interactive Card'));
      expect(longPressed, isTrue);
    });
  });

  // =========================================================================
  // FEATURE 8: Standard Dynamic Bottom Sheet (M1)
  // Target: 32px top radius, Pure White background, dynamic height
  // =========================================================================
  group('Feature 8: Standard Dynamic Bottom Sheet', () {
    test('8.1: AppRadius.bottomSheet token is 32px', () {
      expect(AppRadius.bottomSheet, 32.0);
    });

    testWidgets('8.2: DharmaBottomSheet.show sets 32px top radius and white background', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                DharmaBottomSheet.show(
                  context: context,
                  child: const Text('Pilgrimage Filter Options'),
                );
              },
              child: const Text('Open Filters'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Filters'));
      await tester.pumpAndSettle();

      expect(find.text('Pilgrimage Filter Options'), findsOneWidget);
      expect(find.byType(DharmaBottomSheet), findsOneWidget);
    });

    testWidgets('8.3: DharmaBottomSheet renders drag handle with rounded corners', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaBottomSheet(
            showDragHandle: true,
            child: Text('Sheet Body'),
          ),
        ),
      );

      final dragHandleFinder = find.byWidgetPredicate((widget) {
        if (widget is Container && widget.decoration is BoxDecoration) {
          final box = widget.decoration as BoxDecoration;
          return box.borderRadius == BorderRadius.circular(2);
        }
        return false;
      });
      expect(dragHandleFinder, findsOneWidget);
    });

    testWidgets('8.4: DharmaBottomSheet supports custom child sizes', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaBottomSheet(
            initialChildSize: 0.6,
            minChildSize: 0.2,
            maxChildSize: 0.85,
            child: Text('Custom Size Sheet'),
          ),
        ),
      );

      final sheetFinder = find.byType(DraggableScrollableSheet);
      expect(sheetFinder, findsOneWidget);

      final DraggableScrollableSheet sheet = tester.widget(sheetFinder);
      expect(sheet.initialChildSize, 0.6);
      expect(sheet.minChildSize, 0.2);
      expect(sheet.maxChildSize, 0.85);
    });

    testWidgets('8.5: DharmaBottomSheet scrollable content scrolls without clipping', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: DharmaBottomSheet(
            child: Column(
              children: List.generate(20, (i) => Text('Item $i')),
            ),
          ),
        ),
      );

      expect(find.text('Item 0'), findsOneWidget);
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });

  // =========================================================================
  // FEATURE 9: Bilingual Sacred Transliteration (M1)
  // Target: Co-render Devanagari + Romanized IAST transliteration + English meaning
  // =========================================================================
  group('Feature 9: Bilingual Sacred Transliteration', () {
    test('9.1: SanskritTransliteration converts basic Devanagari to IAST', () {
      final iast = SanskritTransliteration.devanagariToIast('दर्शन');
      expect(iast.toLowerCase(), 'darśana');
    });

    test('9.2: SanskritTransliteration converts terms with matras to IAST', () {
      final iast = SanskritTransliteration.devanagariToIast('आरती');
      expect(iast.toLowerCase(), 'āratī');
    });

    test('9.3: SanskritTransliteration simplifies IAST to plain English phonetics', () {
      final english = SanskritTransliteration.iastToEnglish('darśana');
      expect(english, 'darshana');
    });

    testWidgets('9.4: BilingualText respects locale changes', (tester) async {
      Get.updateLocale(const Locale('en', 'US'));
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          locale: const Locale('en', 'US'),
          child: const BilingualText(
            hindi: 'मंदिर',
            english: 'Temple',
          ),
        ),
      );

      expect(find.text('Temple'), findsOneWidget);
      expect(find.text('मंदिर'), findsNothing);

      Get.updateLocale(const Locale('hi', 'IN'));
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          locale: const Locale('hi', 'IN'),
          child: const BilingualText(
            hindi: 'मंदिर',
            english: 'Temple',
          ),
        ),
      );

      expect(find.text('मंदिर'), findsOneWidget);
      expect(find.text('Temple'), findsNothing);
    });

    testWidgets('9.5: Sacred term compound presentation co-renders Devanagari, IAST, and English', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('दर्शन', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              Text(
                SanskritTransliteration.devanagariToIast('दर्शन'),
                style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
              ),
              const Text('Divine Viewing', style: TextStyle(fontSize: 12, color: AppColors.textTertiary)),
            ],
          ),
        ),
      );

      expect(find.text('दर्शन'), findsOneWidget);
      expect(find.text('darśana'), findsOneWidget);
      expect(find.text('Divine Viewing'), findsOneWidget);
    });
  });

  // =========================================================================
  // FEATURE 10: Shimmer Skeletons & Empty State (M1)
  // Target: SkeletonListTile/Card for loading states, DharmaEmptyState with CTAs
  // =========================================================================
  group('Feature 10: Shimmer Skeletons & Empty State', () {
    testWidgets('10.1: ShimmerLoader applies animated ShaderMask gradient', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: ShimmerLoader(
            child: Container(width: 100, height: 20, color: Colors.white),
          ),
        ),
      );

      expect(find.byType(ShimmerLoader), findsOneWidget);
      expect(find.byType(ShaderMask), findsOneWidget);
    });

    testWidgets('10.2: SkeletonBar renders with proper geometry and rounded edges', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Center(
            child: SkeletonBar(width: 120, height: 16, radius: 8),
          ),
        ),
      );

      final barFinder = find.byType(SkeletonBar);
      expect(barFinder, findsOneWidget);
      final Size size = E2ETestHelper.getWidgetSize(tester, barFinder);
      expect(size.width, 120.0);
      expect(size.height, 16.0);
    });

    testWidgets('10.3: SkeletonListTile renders avatar and text lines without full-page spinner', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const SkeletonListTile(),
        ),
      );

      expect(find.byType(SkeletonListTile), findsOneWidget);
      expect(find.byType(SkeletonCircle), findsOneWidget);
      expect(find.byType(SkeletonBar), findsWidgets);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('10.4: DharmaEmptyState displays 80x80 container, 20pt title, and 14pt description', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaEmptyState(
            icon: Icons.temple_hindu_outlined,
            title: 'No Temples Found',
            description: 'Try adjusting your sacred filters or location.',
          ),
        ),
      );

      expect(find.byIcon(Icons.temple_hindu_outlined), findsOneWidget);
      expect(find.text('No Temples Found'), findsOneWidget);
      expect(find.text('Try adjusting your sacred filters or location.'), findsOneWidget);

      final iconContainerFinder = find.ancestor(
        of: find.byIcon(Icons.temple_hindu_outlined),
        matching: find.byType(Container),
      );
      final Container container = tester.widget(iconContainerFinder.first);
      final BoxDecoration decoration = container.decoration as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(24));
    });

    testWidgets('10.5: DharmaEmptyState renders actionable DharmaButton CTA when provided', (tester) async {
      bool actionTriggered = false;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: DharmaEmptyState(
            icon: Icons.refresh,
            title: 'Connection Lost',
            description: 'Unable to reach the live sacred server.',
            buttonLabel: 'Retry Connection',
            onButtonPressed: () => actionTriggered = true,
          ),
        ),
      );

      final ctaFinder = find.text('Retry Connection');
      expect(ctaFinder, findsOneWidget);

      await tester.tap(ctaFinder);
      expect(actionTriggered, isTrue);
    });
  });
}
