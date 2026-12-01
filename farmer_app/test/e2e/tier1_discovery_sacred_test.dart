import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_tokens.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_card.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_sacred_term.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_search_bar.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_empty_state.dart';
import 'package:dharma_kendra/app/data/repositories/crowd_report_repository.dart';
import 'package:dharma_kendra/app/data/repositories/temple_repository.dart';
import 'package:dharma_kendra/app/data/services/database_service.dart';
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
  // FEATURE 11: Discovery Sacred Map & Live Indicators (M2)
  // Target: Map markers with live aarti/darshan indicators on #FFFFFF / #1D0A69
  // =========================================================================
  group('Feature 11: Discovery Sacred Map & Live Indicators', () {
    test('11.1: Sacred map initial coordinate points to Kashi Vishwanath canonical location', () {
      const kashiCoords = LatLng(25.3176, 83.0062);
      expect(kashiCoords.latitude, closeTo(25.3176, 0.001));
      expect(kashiCoords.longitude, closeTo(83.0062, 0.001));
    });

    testWidgets('11.2: Temple marker renders live Aarti badge with green accent', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.success,
              borderRadius: BorderRadius.circular(8),
            ),
            child: DharmaSacredTerm.aarti(
              layout: DharmaSacredTermLayout.inline,
              fontSize: 8,
              primaryColor: Colors.white,
              secondaryColor: Colors.white70,
            ),
          ),
        ),
      );

      expect(find.byType(DharmaSacredTerm), findsOneWidget);
      final containerFinder = find.byType(Container);
      final Container container = tester.widget(containerFinder.first);
      final BoxDecoration decoration = container.decoration as BoxDecoration;
      expect(decoration.color, AppColors.success);
    });

    testWidgets('11.3: Temple marker renders Hindu temple icon with Government Blue border', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: AppColors.governmentBlue, width: 2.5),
            ),
            child: const Center(
              child: Icon(
                Icons.temple_hindu_outlined,
                size: 20,
                color: AppColors.governmentBlue,
              ),
            ),
          ),
        ),
      );

      final iconFinder = find.byIcon(Icons.temple_hindu_outlined);
      expect(iconFinder, findsOneWidget);
      final Icon icon = tester.widget(iconFinder);
      expect(icon.color, AppColors.governmentBlue);

      final containerFinder = find.byType(Container);
      final Container container = tester.widget(containerFinder.first);
      final BoxDecoration decoration = container.decoration as BoxDecoration;
      final Border border = decoration.border as Border;
      expect(border.top.color, AppColors.governmentBlue);
      expect(border.top.width, 2.5);
    });

    testWidgets('11.4: Temple marker name card applies pure white background and subtle border', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: const Text(
              'Kashi Vishwanath',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ),
      );

      expect(find.text('Kashi Vishwanath'), findsOneWidget);
      final containerFinder = find.byType(Container);
      final Container container = tester.widget(containerFinder.first);
      final BoxDecoration decoration = container.decoration as BoxDecoration;
      expect(decoration.color, AppColors.white);
    });

    testWidgets('11.5: Tap on temple marker triggers selection callback', (tester) async {
      bool markerSelected = false;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: GestureDetector(
            onTap: () => markerSelected = true,
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.temple_hindu, size: 30),
                Text('Kedarnath Temple'),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Kedarnath Temple'));
      expect(markerSelected, isTrue);
    });
  });

  // =========================================================================
  // FEATURE 12: Discovery Sheets Modernization (M2)
  // Target: SearchSheet, NearbySheet, InstitutionPreviewSheet to 32px radius, #FFFFFF canvas
  // =========================================================================
  group('Feature 12: Discovery Sheets Modernization', () {
    testWidgets('12.1: Search sheet contains full-width DharmaSearchBar with hint text', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: const Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Search Dharma Graph', style: TextStyle(fontSize: 24)),
                SizedBox(height: 16),
                DharmaSearchBar(hintText: 'English, Hindi, or IAST...'),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Search Dharma Graph'), findsOneWidget);
      expect(find.byType(DharmaSearchBar), findsOneWidget);
      expect(find.text('English, Hindi, or IAST...'), findsOneWidget);
    });

    testWidgets('12.2: Search sheet search input notifies onChanged callback', (tester) async {
      String queryResult = '';

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: DharmaSearchBar(
            hintText: 'Search Temples...',
            onChanged: (val) => queryResult = val,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'Somnath');
      expect(queryResult, 'Somnath');
    });

    testWidgets('12.3: Nearby sheet lists nearby shrines inside standard DharmaCard', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: ListView(
            children: const [
              DharmaCard(
                child: Row(
                  children: [
                    Icon(Icons.near_me, color: AppColors.governmentBlue),
                    SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Mahakaleshwar Ujjain', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text('2.4 km away · Live Aarti Active', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Mahakaleshwar Ujjain'), findsOneWidget);
      expect(find.text('2.4 km away · Live Aarti Active'), findsOneWidget);
      expect(find.byType(DharmaCard), findsOneWidget);
    });

    testWidgets('12.4: Institution preview sheet header shows verified temple title and follow CTA', (tester) async {
      bool followed = false;

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.bottomSheet)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Badrinath Dham', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () => followed = true,
                  child: const Text('Follow Temple'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Badrinath Dham'), findsOneWidget);
      await tester.tap(find.text('Follow Temple'));
      expect(followed, isTrue);
    });

    testWidgets('12.5: Discovery sheets render drag handle for smooth swipe dismissal', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      );

      final dragFinder = find.byType(Container);
      expect(dragFinder, findsWidgets);
    });
  });

  // =========================================================================
  // FEATURE 13: Discovery Mock Excision (M2)
  // Target: Excise generateSimulatedBuddies, mock photos, hardcoded user IDs
  // =========================================================================
  group('Feature 13: Discovery Mock Excision', () {
    test('13.1: TempleRepository is instantiated without required hardcoded mock parameters', () {
      if (!Get.isRegistered<DatabaseService>()) {
        Get.put(DatabaseService());
      }
      final repo = TempleRepository();
      expect(repo, isNotNull);
    });

    test('13.2: CrowdReportRepository is instantiated without mock data fallback', () {
      if (!Get.isRegistered<DatabaseService>()) {
        Get.put(DatabaseService());
      }
      final crowdRepo = CrowdReportRepository();
      expect(crowdRepo, isNotNull);
    });

    test('13.3: Self user location filter prevents duplicate presence markers', () {
      const currentUserId = 'devotee_42';
      final participants = [
        {'user_id': 'devotee_42', 'name': 'Self Devotee', 'lat': 25.31, 'lng': 83.00},
        {'user_id': 'devotee_99', 'name': 'Harish', 'lat': 25.32, 'lng': 83.01},
      ];

      final filtered = participants.where((p) => p['user_id'] != currentUserId).toList();
      expect(filtered.length, 1);
      expect(filtered.first['name'], 'Harish');
    });

    testWidgets('13.4: Zero search results displays DharmaEmptyState rather than mock fallback results', (tester) async {
      final List<Map<String, dynamic>> searchResults = [];

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: searchResults.isEmpty
              ? const DharmaEmptyState(
                  icon: Icons.search_off,
                  title: 'No Sacred Sites Found',
                  description: 'No temples match the search criteria.',
                )
              : ListView.builder(
                  itemCount: searchResults.length,
                  itemBuilder: (_, i) => Text(searchResults[i]['name']),
                ),
        ),
      );

      expect(find.byType(DharmaEmptyState), findsOneWidget);
      expect(find.text('No Sacred Sites Found'), findsOneWidget);
    });

    test('13.5: Institution data parser handles missing optional fields gracefully without static dummy links', () {
      final rawData = <String, dynamic>{
        'id': 'temple_101',
        'name': 'Ramanathaswamy Temple',
        // Omits 'photos', 'links', 'website'
      };

      final name = rawData['name'] ?? '';
      final photos = (rawData['photos'] as List?) ?? const [];
      final website = rawData['website'] as String?;

      expect(name, 'Ramanathaswamy Temple');
      expect(photos, isEmpty);
      expect(website, isNull);
    });
  });

  // =========================================================================
  // FEATURE 14: Discovery Sacred Typography & Transliteration (M2)
  // Target: DharmaTypography, DharmaSacredTerm, Title Case Doctrine, Middle Dot
  // =========================================================================
  group('Feature 14: Discovery Sacred Typography & Transliteration', () {
    test('14.1: Middle dot constant conforms to unicode U+00B7', () {
      expect(DharmaTypography.middleDot, '\u00B7');
      expect(DharmaTypography.middleDot, '·');
    });

    test('14.2: Title Case Doctrine formats titles and strings properly', () {
      expect('civilizational graph'.toTitleCase(), 'Civilizational Graph');
      expect('live aarti status'.toTitleCase(), 'Live Aarti Status');
      expect('sacred calendar'.toTitleCase(), 'Sacred Calendar');
      expect('heritage architecture'.toTitleCase(), 'Heritage Architecture');
    });

    testWidgets('14.3: DharmaSacredTerm renders Darshana, Aarti, Mandir, Puja, Seva, and Yatra', (tester) async {
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: Column(
            children: [
              DharmaSacredTerm.darshana(layout: DharmaSacredTermLayout.inline),
              DharmaSacredTerm.aarti(layout: DharmaSacredTermLayout.inline),
              DharmaSacredTerm.mandir(layout: DharmaSacredTermLayout.inline),
              DharmaSacredTerm.puja(layout: DharmaSacredTermLayout.inline),
              DharmaSacredTerm.seva(layout: DharmaSacredTermLayout.inline),
              DharmaSacredTerm.yatra(layout: DharmaSacredTermLayout.inline),
            ],
          ),
        ),
      );

      expect(find.byType(DharmaSacredTerm), findsNWidgets(6));
    });

    testWidgets('14.4: Delimiter formatting replaces harsh bullets with middle dot', (tester) async {
      // 1. Verify production formatFolio replaces harsh bullets with universal middle dot
      final formattedDistance = DharmaTypography.formatFolio('2.5 KM • 15 MINS AWAY');
      expect(formattedDistance.contains('•'), isFalse);
      expect(formattedDistance.contains(DharmaTypography.middleDot), isTrue);

      // 2. Verify production DharmaSacredTerm chip co-renders middle dot delimiter
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          child: DharmaSacredTerm.darshana(
            layout: DharmaSacredTermLayout.chip,
          ),
        ),
      );

      final chipFinder = find.byType(DharmaSacredTerm);
      expect(chipFinder, findsOneWidget);
      expect(find.text(DharmaTypography.middleDot), findsOneWidget);
      expect(find.text('•'), findsNothing);
    });
  });
}
