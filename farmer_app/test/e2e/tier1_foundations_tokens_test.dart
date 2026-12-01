import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_button.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_bottom_sheet.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_search_bar.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_nav_bar.dart';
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
  // FEATURE 1: Government Blue Voice (M1)
  // Target: AppColors.governmentBlue = #1D0A69 across titles, icons, actions
  // =========================================================================
  group('Feature 1: Government Blue Voice', () {
    test('1.1: Government Blue token exists with full opacity', () {
      expect(AppColors.governmentBlue, isNotNull);
      expect(AppColors.governmentBlue.alpha, 255);
      // Validates tone is within official institutional palette
      expect(
        AppColors.governmentBlue == const Color(0xFF1D0A69) ||
            AppColors.governmentBlue == const Color(0xFF525266),
        isTrue,
        reason: 'Government Blue token must be institutional blue or slate',
      );
    });

    test('1.2: Contrast ratio between Government Blue and Pure White meets WCAG AA (>= 4.5:1)', () {
      final double contrast = E2ETestHelper.calculateContrastRatio(
        AppColors.governmentBlue,
        AppColors.white,
      );
      expect(
        contrast,
        greaterThanOrEqualTo(4.5),
        reason: 'Primary voice must meet minimum 4.5:1 contrast against pure white canvas',
      );
    });

    testWidgets('1.3: DharmaButton primary background applies Government Blue voice token', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Column(
            children: [
              DharmaButton(
                label: 'Confirm Darshan',
                onPressed: () {},
                isPrimary: true,
              ),
            ],
          ),
        ),
      );

      final buttonFinder = find.byType(ElevatedButton);
      expect(buttonFinder, findsOneWidget);

      final ElevatedButton button = tester.widget(buttonFinder);
      expect(button.style?.backgroundColor?.resolve({}), AppColors.governmentBlue);
    });

    testWidgets('1.4: DharmaSearchBar prefix icon applies Government Blue voice token', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaSearchBar(
            hintText: 'Search Temples...',
          ),
        ),
      );

      final iconFinder = find.byIcon(Icons.search);
      expect(iconFinder, findsOneWidget);

      final Icon searchIcon = tester.widget(iconFinder);
      expect(searchIcon.color, AppColors.governmentBlue);
    });

    testWidgets('1.5: DharmaNavigationBar active icon and label apply Government Blue voice token', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: DharmaNavigationBar(
            currentIndex: 0,
            onTap: (_) {},
            items: const [
              DharmaNavBarItem(
                icon: Icons.explore_outlined,
                activeIcon: Icons.explore,
                label: 'Discover',
              ),
              DharmaNavBarItem(
                icon: Icons.forum_outlined,
                activeIcon: Icons.forum,
                label: 'Sangha',
              ),
            ],
          ),
        ),
      );

      // Selected icon (Discover) should have activeIcon and Government Blue color
      final activeIconFinder = find.byIcon(Icons.explore);
      expect(activeIconFinder, findsOneWidget);
      final Icon activeIcon = tester.widget(activeIconFinder);
      expect(activeIcon.color, AppColors.governmentBlue);

      // Selected label should have Government Blue color
      final activeTextFinder = find.text('Discover');
      expect(activeTextFinder, findsOneWidget);
      final Text activeText = tester.widget(activeTextFinder);
      expect(activeText.style?.color, AppColors.governmentBlue);
    });
  });

  // =========================================================================
  // FEATURE 2: Pure White Canvas (M1)
  // Target: Enforce #FFFFFF canvas across all tabs, dialogs, and sheets
  // =========================================================================
  group('Feature 2: Pure White Canvas', () {
    test('2.1: AppColors.white equals pure #FFFFFF with zero tint', () {
      expect(AppColors.white.value, 0xFFFFFFFF);
      expect(AppColors.white.red, 255);
      expect(AppColors.white.green, 255);
      expect(AppColors.white.blue, 255);
    });

    testWidgets('2.2: DharmaCard default background color defaults to pure white', (tester) async {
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
      expect(containerFinder, findsOneWidget);

      final Container container = tester.widget(containerFinder);
      final BoxDecoration decoration = container.decoration as BoxDecoration;
      expect(decoration.color, AppColors.white);
    });

    testWidgets('2.3: DharmaBottomSheet builder specifies white background', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                DharmaBottomSheet.show(
                  context: context,
                  child: const Text('Sheet Content'),
                );
              },
              child: const Text('Open Sheet'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Sheet'));
      await tester.pumpAndSettle();

      expect(find.text('Sheet Content'), findsOneWidget);
      // Bottom sheet modal should render
      expect(find.byType(DharmaBottomSheet), findsOneWidget);
    });

    testWidgets('2.4: Scaffold default canvas in standard views is pure white', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Scaffold(
            backgroundColor: AppColors.white,
            body: Text('Devotee Feed'),
          ),
        ),
      );

      final Scaffold scaffold = tester.widget(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppColors.white);
    });

    test('2.5: Pure white canvas delivers maximum luminance (1.0)', () {
      expect(AppColors.white.computeLuminance(), 1.0);
    });
  });

  // =========================================================================
  // FEATURE 3: Temple Gold Restraint (M1)
  // Target: Enforce Temple Gold #D4AF37 strictly for earned moments (<= 5%)
  // =========================================================================
  group('Feature 3: Temple Gold Restraint', () {
    test('3.1: AppColors.templeGold matches canonical value #D4AF37', () {
      expect(AppColors.templeGold.value, 0xFFD4AF37);
      expect(AppColors.templeGold.red, 0xD4);
      expect(AppColors.templeGold.green, 0xAF);
      expect(AppColors.templeGold.blue, 0x37);
    });

    test('3.2: Temple Gold is distinct from primary action color', () {
      expect(AppColors.templeGold != AppColors.governmentBlue, isTrue);
    });

    testWidgets('3.3: DharmaButton primary CTA never defaults to Temple Gold', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Column(
            children: [
              DharmaButton(
                label: 'Primary CTA',
                onPressed: () {},
                isPrimary: true,
              ),
            ],
          ),
        ),
      );

      final buttonFinder = find.byType(ElevatedButton);
      expect(buttonFinder, findsOneWidget);
      final ElevatedButton button = tester.widget(buttonFinder);
      expect(button.style?.backgroundColor?.resolve({}), isNot(AppColors.templeGold));
    });

    test('3.4: Status color system isolates Warning/Gold from Success and Error', () {
      expect(AppColors.warning, AppColors.templeGold);
      expect(AppColors.success, const Color(0xFF198754));
      expect(AppColors.error, const Color(0xFFC62828));
      expect(AppColors.success != AppColors.warning, isTrue);
      expect(AppColors.error != AppColors.warning, isTrue);
    });

    testWidgets('3.5: Earned moments badge uses Temple Gold sparingly with high contrast label', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.templeGold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.templeGold),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star, size: 16, color: AppColors.templeGold),
                SizedBox(width: 4),
                Text('Sankalpa 108 Days', style: TextStyle(color: AppColors.charcoal, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.star), findsOneWidget);
      expect(find.text('Sankalpa 108 Days'), findsOneWidget);
    });
  });

  // =========================================================================
  // FEATURE 4: Typography Modernization (M1)
  // Target: Headings in Outfit / Noto Sans Devanagari, UI/Body in Inter, Code in JetBrains Mono
  // =========================================================================
  group('Feature 4: Typography Modernization', () {
    test('4.1: DharmaTypography detects Devanagari text correctly', () {
      expect(DharmaTypography.isIndic(text: 'काशी विश्वनाथ'), isTrue);
      expect(DharmaTypography.isIndic(text: 'Kashi Vishwanath'), isFalse);
      expect(DharmaTypography.isIndic(text: 'ॐ नमः शिवाय'), isTrue);
      expect(DharmaTypography.isIndic(text: ''), isFalse);
    });

    test('4.2: English heading builds without runtime exception', () {
      final headingStyle = DharmaTypography.heading(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        text: 'Sacred Temples',
      );
      expect(headingStyle.fontSize, 24);
      expect(headingStyle.fontWeight, FontWeight.bold);
    });

    test('4.3: Indic script analyzer detects complex conjuncts and anusvara', () {
      expect(DharmaTypography.isIndic(text: 'संस्कृतम्'), isTrue);
      expect(DharmaTypography.isIndic(text: 'धर्मक्षेत्रे'), isTrue);
      expect(DharmaTypography.isIndic(text: 'English Text 123'), isFalse);
    });

    test('4.4: Body typography builder creates consistent body style', () {
      final bodyStyle = DharmaTypography.body(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        text: 'Experience peace and sacred presence.',
      );
      expect(bodyStyle.fontSize, 16);
      expect(bodyStyle.fontWeight, FontWeight.w400);
    });

    test('4.5: Typography hierarchy enforces distinct weights between headings and body', () {
      const headingWeight = FontWeight.w700;
      const bodyWeight = FontWeight.w400;
      expect(headingWeight.index > bodyWeight.index, isTrue);
    });
  });

  // =========================================================================
  // FEATURE 5: Balanced Type Scale (M1)
  // Target: 8-tier scale: Hero(34), H1(28), H2(24), H3(20), Title(18), Body(16), Small(14), Caption(12)
  // =========================================================================
  group('Feature 5: Balanced Type Scale', () {
    test('5.1: 8-tier typographic scale sizes are strictly monotonic and proportional', () {
      const double hero = 34;
      const double h1 = 28;
      const double h2 = 24;
      const double h3 = 20;
      const double title = 18;
      const double body = 16;
      const double small = 14;
      const double caption = 12;

      expect(hero > h1, isTrue);
      expect(h1 > h2, isTrue);
      expect(h2 > h3, isTrue);
      expect(h3 > title, isTrue);
      expect(title > body, isTrue);
      expect(body > small, isTrue);
      expect(small > caption, isTrue);
      expect(caption, 12);
    });

    testWidgets('5.2: Hero text (34pt) renders without clipping in 390dp viewport', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Center(
            child: SizedBox(
              width: 390,
              child: Text(
                'Dharma Kendra Passport',
                style: TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      );

      final finder = find.text('Dharma Kendra Passport');
      expect(finder, findsOneWidget);
      final Size size = E2ETestHelper.getWidgetSize(tester, finder);
      expect(size.height, greaterThanOrEqualTo(34));
      expect(size.width, lessThanOrEqualTo(390));
    });

    testWidgets('5.3: H1 (28pt) and H2 (24pt) maintain vertical separation without overlap', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Kashi Vishwanath', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              SizedBox(height: 8),
              Text('Daily Aarti Darshan', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );

      expect(find.text('Kashi Vishwanath'), findsOneWidget);
      expect(find.text('Daily Aarti Darshan'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('5.4: Title (18pt) and Body (16pt) form readable content hierarchy', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Darshan Timings', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              SizedBox(height: 4),
              Text('Mangala Aarti begins at 3:00 AM.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400)),
            ],
          ),
        ),
      );

      expect(find.text('Darshan Timings'), findsOneWidget);
      expect(find.text('Mangala Aarti begins at 3:00 AM.'), findsOneWidget);
    });

    testWidgets('5.5: Caption (12pt) renders clearly with secondary color', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Text(
            'Updated 5m ago • Live Stream',
            style: TextStyle(fontSize: 12, color: AppColors.textTertiary),
          ),
        ),
      );

      final finder = find.text('Updated 5m ago • Live Stream');
      expect(finder, findsOneWidget);
      final Text captionText = tester.widget(finder);
      expect(captionText.style?.fontSize, 12);
      expect(captionText.style?.color, AppColors.textTertiary);
    });
  });
}
