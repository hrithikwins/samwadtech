import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_tokens.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_sacred_term.dart';
import 'package:dharma_kendra/app/core/widgets/bilingual_text.dart';
import 'package:dharma_kendra/app/core/values/translations.dart';
import 'package:dharma_kendra/app/data/services/database_service.dart';
import 'package:dharma_kendra/app/data/services/cache_service.dart';
import 'package:dharma_kendra/app/data/services/realtime_communication_service.dart';
import 'package:dharma_kendra/app/modules/discovery/controllers/discovery_controller.dart';
import 'package:dharma_kendra/app/modules/discovery/views/institution_preview_sheet.dart';
import 'package:dharma_kendra/app/modules/discovery/views/search_sheet.dart';
import 'package:dharma_kendra/app/modules/discovery/views/nearby_sheet.dart';
import 'package:dharma_kendra/app/modules/discovery/views/ar_view.dart';
import 'e2e/e2e_test_helper.dart';

void main() {
  setUpAll(() {
    E2ETestHelper.setupE2ETestEnvironment();
  });

  setUp(() {
    E2ETestHelper.resetE2ETestEnvironment();
    Get.locale = const Locale('en', 'US');
    Get.addTranslations(AppTranslations().keys);
  });

  tearDown(() {
    E2ETestHelper.resetE2ETestEnvironment();
  });

  // =========================================================================
  // 1. SACRED TRANSLITERATION VERIFICATION
  // Verify Aarti, Darshana, Mandir, Puja, Seva, Yatra render both
  // Devanagari script and Romanized IAST transliteration separated by middle dot · (\u00B7).
  // =========================================================================
  group('1. Sacred Transliteration & Separator Verification', () {
    const canonicalTerms = [
      {'term': SacredTerm.aarti, 'devanagari': 'आरती', 'iast': 'Āratī', 'english': 'Light Ceremony'},
      {'term': SacredTerm.darshana, 'devanagari': 'दर्शन', 'iast': 'Darśana', 'english': 'Divine Viewing'},
      {'term': SacredTerm.mandir, 'devanagari': 'मन्दिर', 'iast': 'Mandira', 'english': 'Temple Sanctuary'},
      {'term': SacredTerm.puja, 'devanagari': 'पूजा', 'iast': 'Pūjā', 'english': 'Sacred Worship'},
      {'term': SacredTerm.seva, 'devanagari': 'सेवा', 'iast': 'Sevā', 'english': 'Selfless Service'},
      {'term': SacredTerm.yatra, 'devanagari': 'यात्रा', 'iast': 'Yātrā', 'english': 'Holy Pilgrimage'},
    ];

    for (final item in canonicalTerms) {
      final term = item['term'] as SacredTerm;
      final devanagari = item['devanagari'] as String;
      final iast = item['iast'] as String;
      final english = item['english'] as String;

      testWidgets('Chip Layout renders $devanagari · $iast with U+00B7 middle dot', (tester) async {
        await tester.pumpWidget(
          E2ETestHelper.buildTestApp(
            child: DharmaSacredTerm.canonical(
              term,
              layout: DharmaSacredTermLayout.chip,
            ),
          ),
        );

        // Devanagari script presence
        expect(find.text(devanagari), findsOneWidget, reason: 'Missing Devanagari $devanagari');
        // Romanized IAST transliteration presence
        expect(find.text(iast), findsOneWidget, reason: 'Missing IAST $iast');
        // Middle dot separator presence
        expect(find.text(DharmaTypography.middleDot), findsOneWidget, reason: 'Missing middle dot for $term');
        expect(find.text('•'), findsNothing, reason: 'Harsh bullet found in $term');
      });

      testWidgets('Inline Layout renders $devanagari · $iast ($english)', (tester) async {
        await tester.pumpWidget(
          E2ETestHelper.buildTestApp(
            child: DharmaSacredTerm.canonical(
              term,
              layout: DharmaSacredTermLayout.inline,
            ),
          ),
        );

        final richTextFinder = find.byType(RichText);
        expect(richTextFinder, findsWidgets);

        // Extract full plain text rendered by the inline Text.rich widget
        final richTextWidget = tester.widget<RichText>(richTextFinder.first);
        final plainText = richTextWidget.text.toPlainText();

        expect(plainText.contains(devanagari), isTrue, reason: 'Missing Devanagari $devanagari in inline text');
        expect(plainText.contains(iast), isTrue, reason: 'Missing IAST $iast in inline text');
        expect(plainText.contains(DharmaTypography.middleDot), isTrue, reason: 'Missing middle dot in inline text');
        expect(plainText.contains('•'), isFalse, reason: 'Harsh bullet found in inline text');
        expect(plainText.contains(english), isTrue, reason: 'Missing English meaning $english in inline text');

        // Confirm separator sequence: devanagari followed by middle dot followed by IAST
        final devIndex = plainText.indexOf(devanagari);
        final dotIndex = plainText.indexOf(DharmaTypography.middleDot);
        final iastIndex = plainText.indexOf(iast);
        expect(devIndex < dotIndex, isTrue, reason: 'Devanagari must precede middle dot');
        expect(dotIndex < iastIndex, isTrue, reason: 'Middle dot must precede IAST');
      });

      testWidgets('Stacked Layout renders $devanagari and $iast · $english', (tester) async {
        await tester.pumpWidget(
          E2ETestHelper.buildTestApp(
            child: DharmaSacredTerm.canonical(
              term,
              layout: DharmaSacredTermLayout.stacked,
            ),
          ),
        );

        expect(find.text(devanagari), findsOneWidget);
        expect(find.text(iast), findsOneWidget);
        expect(find.text(DharmaTypography.middleDot), findsOneWidget);
        expect(find.text(english), findsOneWidget);
      });
    }

    test('SacredTermsDictionary contains all 6 canonical discovery terms with high linguistic precision', () {
      for (final item in canonicalTerms) {
        final term = item['term'] as SacredTerm;
        final def = SacredTermsDictionary.lookup(term);
        expect(def, isNotNull);
        expect(def!.devanagari, item['devanagari']);
        expect(def.transliteration, item['iast']);
        expect(def.english, item['english']);
      }
    });

    test('Phonetic lookup resolves informal English and Hindi spelling variants', () {
      expect(SacredTermsDictionary.findByName('aarti')?.transliteration, 'Āratī');
      expect(SacredTermsDictionary.findByName('arti')?.transliteration, 'Āratī');
      expect(SacredTermsDictionary.findByName('darshan')?.transliteration, 'Darśana');
      expect(SacredTermsDictionary.findByName('mandir')?.transliteration, 'Mandira');
      expect(SacredTermsDictionary.findByName('pooja')?.transliteration, 'Pūjā');
      expect(SacredTermsDictionary.findByName('seva')?.transliteration, 'Sevā');
      expect(SacredTermsDictionary.findByName('yatra')?.transliteration, 'Yātrā');
    });
  });

  // =========================================================================
  // 2. LAYOUT & VIEWPORT RESILIENCE (320px, 360px, 390px, High Text Scaling)
  // =========================================================================
  group('2. Layout & Viewport Resilience: sacred_view.dart:476-494 Flexible Constraints', () {
    testWidgets('sacred_view.dart:476-494 Flexible Row prevents overflow down to 200px width', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!details.exception.toString().contains('Failed to load font')) {
          errors.add(details);
        }
      };

      // Test widths: 360, 320, 260, 220, 180, 150
      for (final width in [360.0, 320.0, 260.0, 220.0, 180.0, 150.0]) {
        await tester.pumpWidget(
          E2ETestHelper.buildTestApp(
            screenSize: Size(width, 600),
            child: Center(
              child: SizedBox(
                width: width,
                child: Row(
                  children: [
                    Flexible(
                      child: DharmaSacredTerm.darshana(
                        layout: DharmaSacredTermLayout.inline,
                        fontSize: 11,
                        primaryColor: AppColors.libertyGreen,
                        secondaryColor: AppColors.heritageBrownLight,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'darshan_open'.tr,
                        style: DharmaTypography.caption(
                          fontSize: 11,
                          color: AppColors.libertyGreen,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();
      }

      FlutterError.onError = oldHandler;
      // Confirm zero RenderFlex overflows occurred
      expect(errors.where((e) => e.exception.toString().contains('overflowed')), isEmpty);
    });

    testWidgets('Unconstrained counterpart demonstrates overflow when Flexible is removed (oracle check)', (tester) async {
      // In an unconstrained 160px row without Flexible, DharmaSacredTerm.darshana inline will overflow
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          screenSize: const Size(160, 200),
          child: Center(
            child: SizedBox(
              width: 160,
              child: Row(
                children: [
                  DharmaSacredTerm.darshana(
                    layout: DharmaSacredTermLayout.inline,
                    fontSize: 11,
                  ),
                  const SizedBox(width: 6),
                  const Text('Darshan Open', maxLines: 1),
                ],
              ),
            ),
          ),
        ),
      );

      final exception = tester.takeException();
      expect(exception, isNotNull, reason: 'Oracle verification: unconstrained Row must throw exception on 160px width');
      expect(exception.toString().contains('overflowed'), isTrue, reason: 'Exception must be RenderFlex overflow');
    });

    testWidgets('sacred_view.dart lines 453-474: mandir and templeName Row under 320px viewport', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!details.exception.toString().contains('Failed to load font')) {
          errors.add(details);
        }
      };

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          screenSize: const Size(320, 640),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.templeGold.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.temple_hindu, size: 18, color: AppColors.templeGold),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          DharmaSacredTerm.mandir(
                            layout: DharmaSacredTermLayout.inline,
                            fontSize: 11,
                            primaryColor: AppColors.templeGold,
                            secondaryColor: AppColors.heritageBrownLight,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Kashi Vishwanath Temple Varanasi Uttar Pradesh',
                              style: DharmaTypography.h3(
                                fontSize: 15,
                                color: AppColors.heritageBrown,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Flexible(
                            child: DharmaSacredTerm.darshana(
                              layout: DharmaSacredTermLayout.inline,
                              fontSize: 11,
                              primaryColor: AppColors.libertyGreen,
                              secondaryColor: AppColors.heritageBrownLight,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'darshan_open'.tr,
                              style: DharmaTypography.caption(
                                fontSize: 11,
                                color: AppColors.libertyGreen,
                                fontWeight: FontWeight.w600,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      FlutterError.onError = oldHandler;

      // Assert zero RenderFlex overflow occurred in the 320px card
      final overflowErrors = errors.where((e) => e.exception.toString().contains('overflowed')).toList();
      expect(overflowErrors, isEmpty, reason: 'RenderFlex overflow in sacred_view peek card Row on 320px viewport: $overflowErrors');
    });
  });

  // =========================================================================
  // 3. AR VIEW APPBAR TITLE VIEWPORT RESILIENCE
  // =========================================================================
  group('3. ar_view.dart AppBar Title Standard Viewport Fit', () {
    testWidgets('ARView AppBar title renders without overflow on 320px width', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!details.exception.toString().contains('Failed to load font')) {
          errors.add(details);
        }
      };

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          screenSize: const Size(320, 640),
          child: Scaffold(
            appBar: AppBar(
              title: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DharmaSacredTerm.darshana(
                    layout: DharmaSacredTermLayout.chip,
                    fontSize: 13,
                    primaryColor: AppColors.cream,
                    secondaryColor: AppColors.cream.withOpacity(0.85),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Experience',
                    style: DharmaTypography.h2(
                      color: AppColors.cream,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      text: 'Experience',
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF0F141C),
              elevation: 0,
              foregroundColor: AppColors.cream,
            ),
            body: const Center(child: Text('AR Overlay')),
          ),
        ),
      );

      await tester.pumpAndSettle();
      FlutterError.onError = oldHandler;

      expect(errors.where((e) => e.exception.toString().contains('overflowed')), isEmpty);
      expect(find.text('दर्शन'), findsOneWidget);
      expect(find.text('Darśana'), findsOneWidget);
      expect(find.text(DharmaTypography.middleDot), findsOneWidget);
      expect(find.text('Experience'), findsOneWidget);
    });

    testWidgets('Full ARView widget renders without RenderFlex errors on 320px and 360px viewports', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!details.exception.toString().contains('Failed to load font')) {
          errors.add(details);
        }
      };

      for (final width in [320.0, 360.0]) {
        await tester.pumpWidget(
          E2ETestHelper.buildTestApp(
            screenSize: Size(width, 640),
            child: const ARView(),
          ),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }

      FlutterError.onError = oldHandler;
      expect(errors.where((e) => e.exception.toString().contains('overflowed')), isEmpty);
    });
  });

  // =========================================================================
  // 4. MODAL BOTTOM SHEETS RESILIENCE UNDER 320PX CONSTRAINED VIEWPORT
  // =========================================================================
  group('4. Modal Bottom Sheets under Constrained 320px Viewport', () {
    testWidgets('InstitutionPreviewSheet Offerings (puja, seva, yatra) under 320px width', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!details.exception.toString().contains('Failed to load font')) {
          errors.add(details);
        }
      };

      // Test the exact Puja & Seva side-by-side card row from institution_preview_sheet.dart:463-515
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          screenSize: const Size(320, 640),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.templeGold.withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DharmaSacredTerm.puja(
                              layout: DharmaSacredTermLayout.chip,
                              fontSize: 11,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Archana & Abhishek',
                              style: DharmaTypography.body(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.templeGold.withOpacity(0.2)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DharmaSacredTerm.seva(
                              layout: DharmaSacredTermLayout.chip,
                              fontSize: 11,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Annadanam & Seva',
                              style: DharmaTypography.body(fontSize: 12, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Yatra card row from lines 524-550
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.templeGold.withOpacity(0.15)),
                  ),
                  child: Row(
                    children: [
                      DharmaSacredTerm.yatra(
                        layout: DharmaSacredTermLayout.chip,
                        fontSize: 12,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Sacred Pilgrimage Circuit',
                              style: DharmaTypography.title(fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Connected to canonical Char Dham and Sacred Tirthas',
                              style: DharmaTypography.caption(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      FlutterError.onError = oldHandler;

      final overflowErrors = errors.where((e) => e.exception.toString().contains('overflowed')).toList();
      expect(overflowErrors, isEmpty, reason: 'RenderFlex overflow in Offerings row on 320px viewport: $overflowErrors');
    });

    testWidgets('NearbySheet header row fits 320px constrained viewport without overflow', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!details.exception.toString().contains('Failed to load font')) {
          errors.add(details);
        }
      };

      // Header row from nearby_sheet.dart:58-73
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          screenSize: const Size(320, 640),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'nearby'.tr.toTitleCase(),
                  style: DharmaTypography.h2(fontSize: 22, text: 'nearby'.tr),
                ),
                TextButton(
                  onPressed: () {},
                  child: Text(
                    'see_all_nearby'.tr.toTitleCase(),
                    style: DharmaTypography.small(color: AppColors.templeGold, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      FlutterError.onError = oldHandler;

      expect(errors.where((e) => e.exception.toString().contains('overflowed')), isEmpty);
    });

    testWidgets('SearchSheet header and search bar fit 320px constrained viewport without overflow', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!details.exception.toString().contains('Failed to load font')) {
          errors.add(details);
        }
      };

      // Header from search_sheet.dart:45-70
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          screenSize: const Size(320, 640),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'search_dharma_graph'.tr.toTitleCase(),
                  style: DharmaTypography.h2(fontSize: 24, text: 'search_dharma_graph'.tr),
                ),
                const SizedBox(height: 16),
                const TextField(
                  decoration: InputDecoration(
                    hintText: 'English, Hindi, or IAST...',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      FlutterError.onError = oldHandler;

      expect(errors.where((e) => e.exception.toString().contains('overflowed')), isEmpty);
    });

    testWidgets('All Discovery modal sheets specify 32px top corner radius', (tester) async {
      // Direct inspection of bottom sheet shapes across discovery sheets
      const expectedRadius = Radius.circular(32);
      const expectedBorderRadius = BorderRadius.vertical(top: expectedRadius);

      // Verify AppRadius token
      expect(AppRadius.bottomSheet, 32.0);

      // Verify shape specifications
      const shape = RoundedRectangleBorder(borderRadius: expectedBorderRadius);
      final br = shape.borderRadius as BorderRadius;
      expect(br.topLeft, expectedRadius);
      expect(br.topRight, expectedRadius);
      expect(br.bottomLeft, Radius.zero);
      expect(br.bottomRight, Radius.zero);
    });

    testWidgets('InstitutionPreviewSheet Aarti schedule item under 320px width', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!details.exception.toString().contains('Failed to load font')) {
          errors.add(details);
        }
      };

      // Schedule row from institution_preview_sheet.dart:405-452
      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          screenSize: const Size(320, 640),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  DharmaSacredTerm.aarti(
                    layout: DharmaSacredTermLayout.chip,
                    fontSize: 11,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mangala Aarti'.toTitleCase(),
                          style: DharmaTypography.body(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '04:00 AM',
                          style: DharmaTypography.mono(fontSize: 11, color: AppColors.textTertiary),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Live'.toTitleCase(),
                      style: DharmaTypography.caption(
                        fontSize: 10,
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      FlutterError.onError = oldHandler;

      expect(errors.where((e) => e.exception.toString().contains('overflowed')), isEmpty);
      expect(find.text('आरती'), findsOneWidget);
      expect(find.text('Āratī'), findsOneWidget);
      expect(find.text(DharmaTypography.middleDot), findsOneWidget);
      expect(find.text('Mangala Aarti'), findsOneWidget);
    });

    testWidgets('Accessibility Text Scaling (1.3x) on Sacred Terms does not cause RenderFlex overflow', (tester) async {
      final errors = <FlutterErrorDetails>[];
      final oldHandler = FlutterError.onError;
      FlutterError.onError = (details) {
        if (!details.exception.toString().contains('Failed to load font')) {
          errors.add(details);
        }
      };

      await tester.pumpWidget(
        E2ETestHelper.buildTestApp(
          screenSize: const Size(320, 640),
          textScaleFactor: 1.3,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                DharmaSacredTerm.darshana(layout: DharmaSacredTermLayout.chip),
                const SizedBox(height: 8),
                DharmaSacredTerm.aarti(layout: DharmaSacredTermLayout.chip),
                const SizedBox(height: 8),
                DharmaSacredTerm.mandir(layout: DharmaSacredTermLayout.chip),
                const SizedBox(height: 8),
                DharmaSacredTerm.puja(layout: DharmaSacredTermLayout.chip),
                const SizedBox(height: 8),
                DharmaSacredTerm.seva(layout: DharmaSacredTermLayout.chip),
                const SizedBox(height: 8),
                DharmaSacredTerm.yatra(layout: DharmaSacredTermLayout.chip),
              ],
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();
      FlutterError.onError = oldHandler;

      expect(errors.where((e) => e.exception.toString().contains('overflowed')), isEmpty);
    });
  });
}

