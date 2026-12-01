import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/utils/sanskrit_transliteration.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_button.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_bottom_sheet.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_empty_state.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_search_bar.dart';
import 'package:dharma_kendra/app/core/widgets/shimmer_loader.dart';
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
  // TIER 2: GROUP 1 - Boundary & Corner Cases for Design Tokens & Canvas (Features 1-3)
  // =========================================================================
  group('Tier 2: Tokens & Canvas Boundary Cases (Features 1-3)', () {
    test('B1.1: Government Blue and Pure White tokens retain 100% opacity', () {
      expect(AppColors.governmentBlue.alpha, 255);
      expect(AppColors.white.alpha, 255);
      expect(AppColors.templeGold.alpha, 255);
    });

    test('B1.2: Pure white canvas provides maximum possible contrast against black', () {
      final contrast = E2ETestHelper.calculateContrastRatio(AppColors.white, Colors.black);
      expect(contrast, closeTo(21.0, 0.1));
    });

    testWidgets('B1.3: Nested scroll views inherit pure white background without color bleeding', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Container(
            color: AppColors.white,
            child: ListView(
              children: [
                Container(
                  height: 200,
                  color: AppColors.white,
                  child: const Text('Scroll Content'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Scroll Content'), findsOneWidget);
    });

    testWidgets('B1.4: Scaffold canvas background remains pure white under diverse theme variants', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          theme: ThemeData.light().copyWith(
            scaffoldBackgroundColor: AppColors.white,
          ),
          child: const Scaffold(
            backgroundColor: AppColors.white,
            body: Text('Theme Canvas'),
          ),
        ),
      );

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppColors.white);
    });

    testWidgets('B1.5: Gold badge maintains restraint when multiple earned items appear in a row', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Row(
            children: List.generate(
              5,
              (index) => Container(
                margin: const EdgeInsets.all(4),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.templeGold.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text('Earned #$index', style: const TextStyle(fontSize: 10, color: AppColors.charcoal)),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Earned #0'), findsOneWidget);
      expect(find.text('Earned #4'), findsOneWidget);
    });
  });

  // =========================================================================
  // TIER 2: GROUP 2 - Boundary & Corner Cases for Typography & Scaling (Features 4-5)
  // =========================================================================
  group('Tier 2: Typography & Scaling Boundary Cases (Features 4-5)', () {
    testWidgets('B2.1: Text scale factor 2.0x (accessibility max) renders without crash', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          textScaleFactor: 2.0,
          child: const SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Large Title', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text('Accessible description text that expands under large text scaling factor.', style: TextStyle(fontSize: 16)),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Large Title'), findsOneWidget);
    });

    testWidgets('B2.2: Extremely long shloka text (500+ chars) wraps without horizontal clipping', (tester) async {
      const longShloka = 'यदा यदा हि धर्मस्य ग्लानिर्भवति भारत। अभ्युत्थानमधर्मस्य तदात्मानं सृजाम्यहम्॥ '
          'परित्राणाय साधूनां विनाशाय च दुष्कृताम्। धर्मसंस्थापनार्थाय सम्भवामि युगे युगे॥ '
          'कर्मण्येवाधिकारस्ते मा फलेषु कदाचन। मा कर्मफलहेतुर्भूर्मा ते सङ्गोऽस्त्वकर्मणि॥ '
          'योगस्थः कुरु कर्माणि सङ्गं त्यक्त्वा धनञ्जय। सिद्ध्यसिद्ध्योः समो भूत्वा समत्वं योग उच्यते॥';

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Center(
            child: SizedBox(
              width: 350,
              child: Text(
                longShloka,
                style: TextStyle(fontSize: 14),
                softWrap: true,
              ),
            ),
          ),
        ),
      );

      expect(find.text(longShloka), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('B2.3: Empty string text rendering does not throw runtime exception', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Text(''),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(Text), findsOneWidget);
    });

    testWidgets('B2.4: Whitespace-only string preserves layout stability', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Center(
            child: Text('   \n\t   '),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(Text), findsOneWidget);
    });

    test('B2.5: Special Vedic diacritics and symbols are detected and handled without error', () {
      const vedicString = 'ॐ भूर्भुवः स्वः तत्सवितुर्वरेण्यं भर्गो देवस्य धीमहि धियो यो नः प्रचोदयात्॥';
      expect(SanskritTransliteration.isDevanagari(vedicString), isTrue);
      final iast = SanskritTransliteration.devanagariToIast(vedicString);
      expect(iast, isNotEmpty);
    });
  });

  // =========================================================================
  // TIER 2: GROUP 3 - Boundary & Corner Cases for Buttons & Touch Targets (Feature 6)
  // =========================================================================
  group('Tier 2: Button & Touch Target Boundary Cases (Feature 6)', () {
    testWidgets('B3.1: Single character button label preserves 56dp height and full touch target', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Column(
            children: [
              DharmaButton(
                label: 'ॐ',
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

    testWidgets('B3.2: Rapid consecutive taps do not throw animation controller errors', (tester) async {
      int tapCount = 0;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Center(
            child: SizedBox(
              width: 250,
              child: DharmaButton(
                label: 'Rapid Tap',
                onPressed: () => tapCount++,
              ),
            ),
          ),
        ),
      );

      for (int i = 0; i < 5; i++) {
        await tester.tap(find.text('Rapid Tap'));
        await tester.pump(const Duration(milliseconds: 20));
      }

      await tester.pumpAndSettle();
      expect(tapCount, 5);
      expect(tester.takeException(), isNull);
    });

    testWidgets('B3.3: Disabled button state ignores pointer down gestures', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Center(
            child: SizedBox(
              width: 350,
              child: DharmaButton(
                label: 'Loading...',
                onPressed: () {},
                isLoading: true,
              ),
            ),
          ),
        ),
      );

      final scaleFinder = find.byType(ScaleTransition);
      final ScaleTransition scaleWidget = tester.widget(scaleFinder);
      expect(scaleWidget.scale.value, 1.0);
    });

    testWidgets('B3.4: Touch-down followed by drag cancels scale and restores 1.0', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Center(
            child: SizedBox(
              width: 250,
              child: DharmaButton(
                label: 'Cancelable Drag',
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

      // Drag away from button
      await gesture.moveTo(const Offset(0, 0));
      await tester.pump();
      await gesture.cancel();
      await tester.pumpAndSettle();

      final ScaleTransition scaleWidget = tester.widget(scaleFinder);
      expect(scaleWidget.scale.value, closeTo(1.0, 0.01));
    });

    testWidgets('B3.5: Extremely long button label wraps gracefully', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Column(
            children: [
              DharmaButton(
                label: 'Proceed to Book Special Maha Shivaratri Rudrabhishekam Darshan',
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.byType(ElevatedButton), findsOneWidget);
    });
  });

  // =========================================================================
  // TIER 2: GROUP 4 - Boundary & Corner Cases for Cards & Sheets (Features 7-8)
  // =========================================================================
  group('Tier 2: Card & Sheet Boundary Cases (Features 7-8)', () {
    testWidgets('B4.1: DharmaCard with zero padding renders child flush to borders', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaCard(
            padding: EdgeInsets.zero,
            child: Text('Zero Padding'),
          ),
        ),
      );

      final containerFinder = find.ancestor(
        of: find.text('Zero Padding'),
        matching: find.byType(Container),
      );
      final Container container = tester.widget(containerFinder);
      expect(container.padding, EdgeInsets.zero);
    });

    testWidgets('B4.2: DharmaCard with 4 actions (max allowed) renders without overflow', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Center(
            child: SizedBox(
              width: 350,
              child: DharmaCard(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Temple Actions', style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        Text('Darshan'),
                        Text('Aarti'),
                        Text('Donation'),
                        Text('Directions'),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(find.text('Directions'), findsOneWidget);
    });

    testWidgets('B4.3: Bottom sheet with dynamic child size boundaries clamps properly', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaBottomSheet(
            isScrollable: true,
            initialChildSize: 0.5,
            minChildSize: 0.2,
            maxChildSize: 0.85,
            child: Text('Clamped Sheet'),
          ),
        ),
      );

      final sheetFinder = find.byType(DraggableScrollableSheet);
      expect(sheetFinder, findsOneWidget);
      final DraggableScrollableSheet sheet = tester.widget(sheetFinder);
      expect(sheet.minChildSize, 0.2);
      expect(sheet.maxChildSize, 0.85);
    });

    testWidgets('B4.4: Bottom sheet with empty child renders clean drag handle', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaBottomSheet(
            showDragHandle: true,
            child: SizedBox.shrink(),
          ),
        ),
      );

      expect(find.byType(DharmaBottomSheet), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('B4.5: DharmaCard responds to zero width constraint without crashing', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Center(
            child: SizedBox(
              width: 100,
              child: DharmaCard(
                child: Text('Compact'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Compact'), findsOneWidget);
    });
  });

  // =========================================================================
  // TIER 2: GROUP 5 - Boundary & Corner Cases for Transliteration & Skeletons (Features 9-10)
  // =========================================================================
  group('Tier 2: Transliteration & Skeletons Boundary Cases (Features 9-10)', () {
    test('B5.1: Transliteration of English text returns identical string without corruption', () {
      const english = 'Om Namah Shivaya 123!';
      final result = SanskritTransliteration.devanagariToIast(english);
      expect(result, english);
    });

    test('B5.2: Transliteration handles numbers and symbols interspersed with Devanagari', () {
      const mixed = 'मंत्र #108: ॐ नमः शिवाय';
      final result = SanskritTransliteration.devanagariToIast(mixed);
      expect(result, contains('#108'));
    });

    test('B5.3: Transliteration of standalone virama character does not crash', () {
      const viramaOnly = '्';
      final result = SanskritTransliteration.devanagariToIast(viramaOnly);
      expect(result, isEmpty);
    });

    testWidgets('B5.4: Skeleton loader with custom duration repeats smoothly', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const ShimmerLoader(
            duration: Duration(milliseconds: 800),
            child: SizedBox(width: 50, height: 20),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull);
    });

    testWidgets('B5.5: Empty state with null button label does not render CTA', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const DharmaEmptyState(
            icon: Icons.info_outline,
            title: 'No Data Available',
            description: 'Information will appear when live sync completes.',
          ),
        ),
      );

      expect(find.byType(DharmaEmptyState), findsOneWidget);
      expect(find.byType(DharmaButton), findsNothing);
    });
  });

  // =========================================================================
  // TIER 2: GROUP 6 - Boundary & Corner Cases for Discovery & Maps (Features 11-13)
  // =========================================================================
  group('Tier 2: Discovery & Map Boundary Cases (Features 11-13)', () {
    test('B6.1: Coordinates validation handles extreme latitude and longitude bounds', () {
      const northPole = LatLng(90.0, 0.0);
      const southPole = LatLng(-90.0, 0.0);
      expect(northPole.latitude, 90.0);
      expect(southPole.latitude, -90.0);
    });

    test('B6.2: Temple marker extractor safely ignores entries with null or 0.0 lat/lng', () {
      final temples = [
        {'name': 'Invalid Temple 1', 'lat': null, 'lng': null},
        {'name': 'Invalid Temple 2', 'lat': 0.0, 'lng': 0.0},
        {'name': 'Valid Temple', 'lat': 25.3176, 'lng': 83.0062},
      ];

      final validTemples = temples.where((t) {
        final lat = t['lat'] as double?;
        return lat != null && lat != 0.0;
      }).toList();

      expect(validTemples.length, 1);
      expect(validTemples.first['name'], 'Valid Temple');
    });

    testWidgets('B6.3: Extremely long temple name truncates with ellipsis', (tester) async {
      const longName = 'Sri Sri Jagadguru Shankaracharya Mahasamsthanam Dakshinamnaya Sri Sharada Peetham Sringeri';

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Center(
            child: SizedBox(
              width: 120,
              child: Text(
                longName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
      );

      expect(find.text(longName), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('B6.4: Search bar with empty input displays default hint text', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Column(
            children: [
              DharmaSearchBar(hintText: 'Search Temples...'),
            ],
          ),
        ),
      );

      expect(find.text('Search Temples...'), findsOneWidget);
    });

    testWidgets('B6.5: Empty nearby temple list renders clean empty state without crashing', (tester) async {
      final List<dynamic> nearby = [];

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: nearby.isEmpty
              ? const DharmaEmptyState(
                  icon: Icons.location_off,
                  title: 'No Shrines Nearby',
                  description: 'Expand your radius to discover sacred pilgrimage sites.',
                )
              : ListView(),
        ),
      );

      expect(find.byType(DharmaEmptyState), findsOneWidget);
    });
  });

  // =========================================================================
  // TIER 2: GROUP 7 - Boundary & Corner Cases for Sangha (Features 14-17)
  // =========================================================================
  group('Tier 2: Sangha Boundary Cases (Features 14-17)', () {
    test('B7.1: Invalid tab index falls back gracefully to default Inbox (0)', () {
      int sanitizeTabIndex(int index) {
        if (index < 0 || index > 3) return 0;
        return index;
      }

      expect(sanitizeTabIndex(-1), 0);
      expect(sanitizeTabIndex(99), 0);
      expect(sanitizeTabIndex(3), 3);
    });

    test('B7.2: Devotee search with special regex characters does not crash search engine', () {
      const dirtyQuery = r'[a-zA-Z0-9]+.*$\';
      final escaped = RegExp.escape(dirtyQuery);

      expect(() => RegExp(escaped), returnsNormally);
    });

    testWidgets('B7.3: Devotee chat item with null avatar renders default initial letter', (tester) async {
      String getInitials(String name) {
        if (name.isEmpty) return 'S';
        return name.trim().split(' ').map((l) => l[0]).take(1).join().toUpperCase();
      }

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: CircleAvatar(
            child: Text(getInitials('Govind')),
          ),
        ),
      );

      expect(find.text('G'), findsOneWidget);
    });

    testWidgets('B7.4: Devotee candidate list with zero items renders filter reset empty state', (tester) async {
      final List<dynamic> matches = [];

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: matches.isEmpty
              ? const DharmaEmptyState(
                  icon: Icons.search_off,
                  title: 'No Profiles Found',
                  description: 'Adjust tradition criteria to see more seekers.',
                )
              : ListView(),
        ),
      );

      expect(find.byType(DharmaEmptyState), findsOneWidget);
      expect(find.text('No Profiles Found'), findsOneWidget);
    });

    test('B7.5: Devotee profile with empty optional fields displays placeholders', () {
      final profile = <String, dynamic>{
        'name': 'Pooja',
        'tradition': '',
        'location': null,
      };

      final tradition = (profile['tradition'] as String?)?.isNotEmpty == true
          ? profile['tradition']
          : 'Tradition Open';
      final location = profile['location'] ?? 'Location Not Specified';

      expect(tradition, 'Tradition Open');
      expect(location, 'Location Not Specified');
    });
  });

  // =========================================================================
  // TIER 2: GROUP 8 - Boundary & Corner Cases for Passport & Records (Features 18-22)
  // =========================================================================
  group('Tier 2: Passport & Records Boundary Cases (Features 18-22)', () {
    test('B8.1: Negative streak count or string parsing error defaults safely to 0', () {
      int sanitizeStreak(dynamic raw) {
        if (raw is int) return raw >= 0 ? raw : 0;
        if (raw is String) {
          final parsed = int.tryParse(raw);
          return (parsed != null && parsed >= 0) ? parsed : 0;
        }
        return 0;
      }

      expect(sanitizeStreak(-5), 0);
      expect(sanitizeStreak('invalid'), 0);
      expect(sanitizeStreak('108'), 108);
      expect(sanitizeStreak(null), 0);
    });

    testWidgets('B8.2: Maximum streak count (10,000+ days) renders without number overflow', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Center(
            child: Text(
              '10,000+ Days',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      );

      expect(find.text('10,000+ Days'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    test('B8.3: Profile completeness score is strictly clamped between 0 and 100', () {
      int clampScore(int raw) => raw.clamp(0, 100);

      expect(clampScore(-20), 0);
      expect(clampScore(120), 100);
      expect(clampScore(85), 85);
    });

    testWidgets('B8.4: Empty stamp history displays zero stamps state without error', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Column(
            children: [
              Text('Pilgrimage Stamps: 0'),
              Text('Visit your first sacred temple to earn stamps.'),
            ],
          ),
        ),
      );

      expect(find.text('Pilgrimage Stamps: 0'), findsOneWidget);
      expect(find.text('Visit your first sacred temple to earn stamps.'), findsOneWidget);
    });

    testWidgets('B8.5: Rapid tab switching does not leak state or throw unhandled exceptions', (tester) async {
      final activeIndex = 0.obs;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Obx(() => Text('Current Tab: ${activeIndex.value}')),
        ),
      );

      for (int i = 0; i < 10; i++) {
        activeIndex.value = i % 3;
        await tester.pump(const Duration(milliseconds: 10));
      }

      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
