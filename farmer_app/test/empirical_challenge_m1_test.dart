import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_button.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_sacred_term.dart';

/// Custom HttpOverrides that unconditionally fails on any network client creation,
/// guaranteeing that offline execution is 100% airtight and zero network requests leak.
class ZeroNetworkHttpOverrides extends HttpOverrides {
  int networkAttempts = 0;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    networkAttempts++;
    throw StateError('OFFLINE VIOLATION: Network call attempted in test environment!');
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ZeroNetworkHttpOverrides networkGuard;

  setUp(() {
    networkGuard = ZeroNetworkHttpOverrides();
    HttpOverrides.global = networkGuard;
    DharmaTypography.isTestMode = null; // Ensure clean default
    Get.locale = const Locale('en', 'US');
  });

  tearDown(() {
    HttpOverrides.global = null;
    DharmaTypography.isTestMode = null;
  });

  // =========================================================================
  // CHALLENGE 1: Offline Test Protection & Zero Network Leakage
  // =========================================================================
  group('Empirical Challenge 1: Offline Test Protection & AppTheme Delegation', () {
    test('Constructing AppTheme.light and AppTheme.cupertino triggers zero network downloads', () {
      expect(networkGuard.networkAttempts, 0);

      // Access AppTheme.light
      final lightTheme = AppTheme.light;
      expect(lightTheme, isNotNull);
      expect(lightTheme.scaffoldBackgroundColor, AppColors.cream);
      expect(lightTheme.colorScheme.primary, AppColors.governmentBlue);

      // Access AppTheme.cupertino
      final cupertinoTheme = AppTheme.cupertino;
      expect(cupertinoTheme, isNotNull);
      expect(cupertinoTheme.primaryColor, AppColors.governmentBlue);

      // Verify zero network calls were attempted
      expect(networkGuard.networkAttempts, 0);
    });

    test('Accessing all AppTypography getters triggers zero network calls and returns offline font families', () {
      final typographyStyles = <String, TextStyle>{
        'hero': AppTypography.hero,
        'h1': AppTypography.h1,
        'h2': AppTypography.h2,
        'h3': AppTypography.h3,
        'title': AppTypography.title,
        'body': AppTypography.body,
        'small': AppTypography.small,
        'bodySmall': AppTypography.bodySmall,
        'caption': AppTypography.caption,
        'overline': AppTypography.overline,
        'data': AppTypography.data,
      };

      expect(networkGuard.networkAttempts, 0);

      // Verify Almendra font on headings
      expect(typographyStyles['hero']!.fontFamily, 'Almendra');
      expect(typographyStyles['h1']!.fontFamily, 'Almendra');
      expect(typographyStyles['h2']!.fontFamily, 'Almendra');
      expect(typographyStyles['h3']!.fontFamily, 'Almendra');
      expect(typographyStyles['title']!.fontFamily, 'Almendra');

      // Verify Inter font on body & small & caption
      expect(typographyStyles['body']!.fontFamily, 'Inter');
      expect(typographyStyles['small']!.fontFamily, 'Inter');
      expect(typographyStyles['bodySmall']!.fontFamily, 'Inter');
      expect(typographyStyles['caption']!.fontFamily, 'Inter');
      expect(typographyStyles['overline']!.fontFamily, 'Inter');

      // Verify CourierPrime on data
      expect(typographyStyles['data']!.fontFamily, 'CourierPrime');

      // Zero network leakage
      expect(networkGuard.networkAttempts, 0);
    });

    test('AppTheme static convenience styles delegate properly to DharmaTypography', () {
      expect(AppTheme.headlineStyle.fontFamily, 'Almendra');
      expect(AppTheme.subheadingStyle.fontFamily, 'Almendra');
      expect(AppTheme.bodyStyle.fontFamily, 'Inter');
      expect(AppTheme.captionStyle.fontFamily, 'Inter');
      expect(AppTheme.labelStyle.fontFamily, 'Inter');
      expect(AppTheme.dataStyle.fontFamily, 'CourierPrime');
      expect(AppTheme.goldLabelStyle.fontFamily, 'Inter');
      expect(AppTheme.goldLabelStyle.color, AppColors.templeGold);
      expect(networkGuard.networkAttempts, 0);
    });

    test('Manual DharmaTypography.isTestMode toggling behavior', () {
      // 1. Initial state under test binding must be true
      expect(DharmaTypography.isTestMode, isTrue);

      // 2. Set explicitly to false
      DharmaTypography.isTestMode = false;
      expect(DharmaTypography.isTestMode, isFalse);

      // 3. Set explicitly to true
      DharmaTypography.isTestMode = true;
      expect(DharmaTypography.isTestMode, isTrue);

      // 4. Reset to null restores automatic detection (true in flutter test)
      DharmaTypography.isTestMode = null;
      expect(DharmaTypography.isTestMode, isTrue);
    });

    test('DharmaTypography builder methods adapt font family based on Indic text and locale', () {
      // Latin heading
      final latinHeading = DharmaTypography.heading(fontSize: 24, text: 'Darshana');
      expect(latinHeading.fontFamily, 'Almendra');

      // Indic heading by text
      final indicHeading = DharmaTypography.heading(fontSize: 24, text: 'दर्शन');
      expect(indicHeading.fontFamily, 'TiroDevanagariHindi');

      // Indic heading by locale
      Get.locale = const Locale('hi', 'IN');
      final hindiLocaleHeading = DharmaTypography.heading(fontSize: 24);
      expect(hindiLocaleHeading.fontFamily, 'TiroDevanagariHindi');

      // Indic body by locale
      final hindiLocaleBody = DharmaTypography.bodyStyle(fontSize: 16);
      expect(hindiLocaleBody.fontFamily, 'Kalam');

      // Indic mono by locale
      final hindiLocaleMono = DharmaTypography.mono(fontSize: 12);
      expect(hindiLocaleMono.fontFamily, 'Baloo2');

      // Indic script by locale
      final hindiLocaleScript = DharmaTypography.script(fontSize: 16);
      expect(hindiLocaleScript.fontFamily, 'Kalam');

      // Reset locale
      Get.locale = const Locale('en', 'US');
      expect(DharmaTypography.heading(fontSize: 24).fontFamily, 'Almendra');
      expect(DharmaTypography.bodyStyle(fontSize: 16).fontFamily, 'Inter');
      expect(DharmaTypography.mono(fontSize: 12).fontFamily, 'CourierPrime');
      expect(DharmaTypography.script(fontSize: 16).fontFamily, 'PetitFormalScript');
    });

    testWidgets('AppTheme.light and AppTheme.cupertino pump cleanly in widget tree', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            appBar: AppBar(title: const Text('Sanctuary App Bar')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ElevatedButton(onPressed: () {}, child: const Text('Primary Action')),
                  OutlinedButton(onPressed: () {}, child: const Text('Secondary Action')),
                  TextButton(onPressed: () {}, child: const Text('Text Action')),
                  const Chip(label: Text('Sacred Tag')),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Sanctuary App Bar'), findsOneWidget);
      expect(find.text('Primary Action'), findsOneWidget);
      expect(find.text('Secondary Action'), findsOneWidget);
      expect(find.text('Text Action'), findsOneWidget);
      expect(find.text('Sacred Tag'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(networkGuard.networkAttempts, 0);

      // Now pump CupertinoApp
      await tester.pumpWidget(
        CupertinoApp(
          theme: AppTheme.cupertino,
          home: CupertinoPageScaffold(
            navigationBar: const CupertinoNavigationBar(
              middle: Text('Cupertino Sanctuary'),
            ),
            child: Center(
              child: CupertinoButton(
                onPressed: () {},
                child: const Text('Cupertino Action'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Cupertino Sanctuary'), findsOneWidget);
      expect(find.text('Cupertino Action'), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(networkGuard.networkAttempts, 0);
    });
  });

  // =========================================================================
  // CHALLENGE 2: All 11 DharmaSacredTerm Across All 4 Layouts (44-Cell Matrix)
  // =========================================================================
  group('Empirical Challenge 2: DharmaSacredTerm 44-Cell Layout Matrix & Chip Middle Dot', () {
    const canonicalExpected = {
      SacredTerm.darshana: ('दर्शन', 'Darśana', 'Divine Viewing'),
      SacredTerm.aarti: ('आरती', 'Āratī', 'Light Ceremony'),
      SacredTerm.sankalpa: ('सङ्कल्प', 'Saṅkalpa', 'Sacred Resolve'),
      SacredTerm.tithi: ('तिथि', 'Tithi', 'Lunar Day'),
      SacredTerm.sangha: ('संघ', 'Saṅgha', 'Spiritual Community'),
      SacredTerm.prasad: ('प्रसाद', 'Prasāda', 'Blessed Offering'),
      SacredTerm.sadhana: ('साधना', 'Sādhanā', 'Spiritual Discipline'),
      SacredTerm.seva: ('सेवा', 'Sevā', 'Selfless Service'),
      SacredTerm.puja: ('पूजा', 'Pūjā', 'Sacred Worship'),
      SacredTerm.mandir: ('मन्दिर', 'Mandira', 'Temple Sanctuary'),
      SacredTerm.yatra: ('यात्रा', 'Yātrā', 'Holy Pilgrimage'),
    };

    test('All 11 SacredTerm enum entries exist and have complete definitions', () {
      expect(SacredTerm.values.length, 11);
      for (final term in SacredTerm.values) {
        final def = SacredTermsDictionary.lookup(term);
        expect(def, isNotNull, reason: 'Missing definition for $term');
        expect(def!.devanagari.isNotEmpty, isTrue);
        expect(def.transliteration.isNotEmpty, isTrue);
        expect(def.english.isNotEmpty, isTrue);
      }
    });

    // Stress test: Pump every combination of (11 terms) x (4 layouts) = 44 combinations
    for (final term in SacredTerm.values) {
      final expected = canonicalExpected[term]!;

      group('SacredTerm.${term.name} [${expected.$1} · ${expected.$2}]', () {
        testWidgets('Stacked Layout renders Devanagari, middle dot, transliteration, English', (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: DharmaSacredTerm.canonical(
                  term,
                  layout: DharmaSacredTermLayout.stacked,
                ),
              ),
            ),
          );

          expect(find.text(expected.$1), findsOneWidget);
          expect(find.text(expected.$2), findsOneWidget);
          expect(find.text(expected.$3), findsOneWidget);
          expect(find.text(DharmaTypography.middleDot), findsOneWidget);
          expect(tester.takeException(), isNull);
        });

        testWidgets('Chip Layout renders Devanagari, middle dot U+00B7, transliteration, and tooltip', (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: DharmaSacredTerm.canonical(
                  term,
                  layout: DharmaSacredTermLayout.chip,
                ),
              ),
            ),
          );

          expect(find.text(expected.$1), findsOneWidget);
          expect(find.text(DharmaTypography.middleDot), findsOneWidget);
          expect(find.text(expected.$2), findsOneWidget);

          // Verify Tooltip wrapping
          final tooltipFinder = find.byType(Tooltip);
          expect(tooltipFinder, findsOneWidget);
          final tooltip = tester.widget<Tooltip>(tooltipFinder);
          expect(tooltip.message, contains(expected.$3));
          expect(tester.takeException(), isNull);
        });

        testWidgets('Inline Layout renders RichText containing Devanagari, middle dot, transliteration, English', (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: DharmaSacredTerm.canonical(
                  term,
                  layout: DharmaSacredTermLayout.inline,
                ),
              ),
            ),
          );

          final richTextFinder = find.byType(RichText);
          expect(richTextFinder, findsOneWidget);
          final RichText richText = tester.widget(richTextFinder);
          final fullText = (richText.text as TextSpan).toPlainText();

          expect(fullText, contains(expected.$1));
          expect(fullText, contains(DharmaTypography.middleDot));
          expect(fullText, contains(expected.$2));
          expect(fullText, contains('(${expected.$3})'));
          expect(tester.takeException(), isNull);
        });

        testWidgets('Row Layout renders Devanagari on left, transliteration and English in right column', (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: DharmaSacredTerm.canonical(
                  term,
                  layout: DharmaSacredTermLayout.row,
                ),
              ),
            ),
          );

          expect(find.text(expected.$1), findsOneWidget);
          expect(find.text(expected.$2), findsOneWidget);
          expect(find.text(expected.$3), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      });
    }

    testWidgets('Convenience factory constructors invoke corresponding canonical terms properly', (tester) async {
      final convenienceFactories = <DharmaSacredTerm>[
        DharmaSacredTerm.darshana(layout: DharmaSacredTermLayout.chip),
        DharmaSacredTerm.aarti(layout: DharmaSacredTermLayout.chip),
        DharmaSacredTerm.sankalpa(layout: DharmaSacredTermLayout.chip),
        DharmaSacredTerm.tithi(layout: DharmaSacredTermLayout.chip),
        DharmaSacredTerm.sangha(layout: DharmaSacredTermLayout.chip),
        DharmaSacredTerm.prasad(layout: DharmaSacredTermLayout.chip),
        DharmaSacredTerm.sadhana(layout: DharmaSacredTermLayout.chip),
        DharmaSacredTerm.seva(layout: DharmaSacredTermLayout.chip),
        DharmaSacredTerm.puja(layout: DharmaSacredTermLayout.chip),
        DharmaSacredTerm.mandir(layout: DharmaSacredTermLayout.chip),
        DharmaSacredTerm.yatra(layout: DharmaSacredTermLayout.chip),
      ];

      for (var i = 0; i < convenienceFactories.length; i++) {
        final widget = convenienceFactories[i];
        final term = SacredTerm.values[i];
        final expected = canonicalExpected[term]!;

        expect(widget.devanagari, expected.$1);
        expect(widget.transliteration, expected.$2);
        expect(widget.english, expected.$3);
      }
    });

    testWidgets('DharmaSacredTerm with onTap callback wraps in InkWell and triggers on tap', (tester) async {
      int tapCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaSacredTerm.darshana(
              layout: DharmaSacredTermLayout.chip,
              onTap: () {
                tapCount++;
              },
            ),
          ),
        ),
      );

      expect(find.byType(InkWell), findsOneWidget);
      await tester.tap(find.byType(InkWell));
      await tester.pumpAndSettle();

      expect(tapCount, 1);
    });

    testWidgets('DharmaSacredTerm custom fontSize and colors propagate to children', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaSacredTerm.mandir(
              layout: DharmaSacredTermLayout.stacked,
              fontSize: 26.0,
              primaryColor: AppColors.templeGold,
              secondaryColor: AppColors.heritageBrown,
            ),
          ),
        ),
      );

      final devanagariText = tester.widget<Text>(find.text('मन्दिर'));
      expect(devanagariText.style?.fontSize, 26.0);
      expect(devanagariText.style?.color, AppColors.templeGold);

      final englishText = tester.widget<Text>(find.text('Temple Sanctuary'));
      expect(englishText.style?.color, AppColors.heritageBrown);
    });
  });

  // =========================================================================
  // CHALLENGE 3: DharmaButton AutoTitleCase & State Stress Tests
  // =========================================================================
  group('Empirical Challenge 3: DharmaButton AutoTitleCase & States', () {
    testWidgets('DharmaButton converts all-caps English string to Title Case by default', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'EXPLORE SACRED SANCTUARY',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('Explore Sacred Sanctuary'), findsOneWidget);
      expect(find.text('EXPLORE SACRED SANCTUARY'), findsNothing);
    });

    testWidgets('DharmaButton converts all-lowercase English string to Title Case by default', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'enter the sacred temple',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('Enter the Sacred Temple'), findsOneWidget);
    });

    testWidgets('DharmaButton respects autoTitleCase: false and preserves exact case', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'EXACT UPPERCASE PRESERVED',
              autoTitleCase: false,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('EXACT UPPERCASE PRESERVED'), findsOneWidget);
    });

    testWidgets('DharmaButton preserves Devanagari labels verbatim regardless of autoTitleCase', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'दर्शन करें',
              autoTitleCase: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('दर्शन करें'), findsOneWidget);
    });

    testWidgets('DharmaButton handles mixed Devanagari and English labels with proper casing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'book daily आरती ceremony',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('Book Daily आरती Ceremony'), findsOneWidget);
    });

    testWidgets('DharmaButton renders CircularProgressIndicator in loading state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'CONFIRM PILGRIMAGE',
              isLoading: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Confirm Pilgrimage'), findsOneWidget);
    });

    testWidgets('DharmaButton renders check icon in success state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'SANKALPA RECORDED',
              isSuccess: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.check_circle_outline), findsOneWidget);
      expect(find.text('Sankalpa Recorded'), findsOneWidget);
    });

    testWidgets('DharmaButton renders error icon in error state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'TRANSACTION FAILED',
              isError: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(find.text('Transaction Failed'), findsOneWidget);
    });

    testWidgets('DharmaButton showProgressBelow renders LinearProgressIndicator in loading state', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'SUBMITTING REQUEST',
              isLoading: true,
              showProgressBelow: true,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('Submitting Request'), findsOneWidget);
    });

    testWidgets('DharmaButton scale transition triggers on pointer down and reverses on pointer up', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: DharmaButton(
                label: 'TAP ME',
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final scaleTransitions = tester.widgetList<ScaleTransition>(find.byType(ScaleTransition)).toList();
      expect(scaleTransitions.isNotEmpty, isTrue);

      // The DharmaButton's ScaleTransition uses the 1.0 -> 0.96 scale tween
      final buttonScaleWidget = scaleTransitions.first;
      expect(buttonScaleWidget.scale.value, 1.0);

      // Touch down
      final gesture = await tester.startGesture(tester.getCenter(find.byType(ElevatedButton)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      final activeScaleWidget = tester.widgetList<ScaleTransition>(find.byType(ScaleTransition)).first;
      expect(activeScaleWidget.scale.value, closeTo(0.96, 0.01));

      // Touch up
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 120));

      final restoredScaleWidget = tester.widgetList<ScaleTransition>(find.byType(ScaleTransition)).first;
      expect(restoredScaleWidget.scale.value, closeTo(1.0, 0.01));
    });

    testWidgets('DharmaButton handles empty and whitespace labels without crashing', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: '   ',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });

  // =========================================================================
  // CHALLENGE 4: Title Case Doctrine & Monospace Folio Adversarial Fuzzing
  // =========================================================================
  group('Empirical Challenge 4: Title Case Doctrine & Monospace Folio Formatting', () {
    test('Title Case handles major title delimiters (: · - — / |)', () {
      expect(
        DharmaTypography.toTitleCase('dharma kendra: the gateway to divine connection'),
        'Dharma Kendra: The Gateway to Divine Connection',
      );
      expect(
        DharmaTypography.toTitleCase('darshana · an auspicious view'),
        'Darshana · An Auspicious View',
      );
      expect(
        DharmaTypography.toTitleCase('sangha — the spiritual collective'),
        'Sangha — The Spiritual Collective',
      );
      expect(
        DharmaTypography.toTitleCase('kashi / the eternal sacred city'),
        'Kashi / The Eternal Sacred City',
      );
      expect(
        DharmaTypography.toTitleCase('mandir | sanctuary of peace'),
        'Mandir | Sanctuary of Peace',
      );
    });

    test('Title Case capitalizes words in quotation marks and keeps interior minor words lowercase', () {
      expect(
        DharmaTypography.toTitleCase('"the sacred path" to illumination'),
        '"The Sacred Path" to Illumination',
      );
      expect(
        DharmaTypography.toTitleCase('a journey into (the inner light)'),
        'A Journey into (the Inner Light)',
      );
    });

    test('Title Case handles Sanskrit IAST diacritics accurately', () {
      expect(
        DharmaTypography.toTitleCase('śiva and viṣṇu: the divine dance'),
        'Śiva and Viṣṇu: The Divine Dance',
      );
      expect(
        DharmaTypography.toTitleCase('saṃskṛtam in modern life'),
        'Saṃskṛtam in Modern Life',
      );
      expect(
        DharmaTypography.toTitleCase('jñāna yoga: the path of knowledge'),
        'Jñāna Yoga: The Path of Knowledge',
      );
      expect(
        DharmaTypography.toTitleCase('mīmāṃsā philosophy of dharma'),
        'Mīmāṃsā Philosophy of Dharma',
      );
    });

    test('Title Case preserves uppercase acronyms (KYC, GPS, OTP, API, etc.)', () {
      expect(
        DharmaTypography.toTitleCase('verify your kyc with otp'),
        'Verify Your KYC with OTP',
      );
      expect(
        DharmaTypography.toTitleCase('use gps for temple navigation'),
        'Use GPS for Temple Navigation',
      );
      expect(
        DharmaTypography.toTitleCase('connect to the app api'),
        'Connect to the App API',
      );
      expect(
        DharmaTypography.toTitleCase('faq and user id lookup'),
        'FAQ and User ID Lookup',
      );
      expect(
        DharmaTypography.toTitleCase('intuitive ui and ux design'),
        'Intuitive UI and UX Design',
      );
    });

    test('formatFolio standardizes arbitrary strings into uppercase middle dot format', () {
      expect(DharmaTypography.formatFolio('dh-pprt-2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh/pprt/2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh_pprt_2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh.pprt.2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh|pprt|2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh•pprt•2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('  dh   pprt   2026  '), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('---dh///pprt___2026---'), 'DH·PPRT·2026');
    });

    test('formatFolio handles edge cases: empty strings, pure delimiters', () {
      expect(DharmaTypography.formatFolio(''), '');
      expect(DharmaTypography.formatFolio('   '), '');
      expect(DharmaTypography.formatFolio('---'), '');
      expect(DharmaTypography.formatFolio('///'), '');
      expect(DharmaTypography.formatFolio('...'), '');
    });
  });

  // =========================================================================
  // CHALLENGE 5: SacredTermsDictionary Resilient Phonetic & Diacritic Queries
  // =========================================================================
  group('Empirical Challenge 5: SacredTermsDictionary Resilient Queries', () {
    test('All 11 terms found by exact enum name, transliteration, and Devanagari', () {
      for (final term in SacredTerm.values) {
        final def = SacredTermsDictionary.lookup(term)!;

        // 1. Enum name
        expect(SacredTermsDictionary.findByName(term.name)?.transliteration, def.transliteration);

        // 2. Transliteration (exact)
        expect(SacredTermsDictionary.findByName(def.transliteration)?.devanagari, def.devanagari);

        // 3. Devanagari (exact)
        expect(SacredTermsDictionary.findByName(def.devanagari)?.transliteration, def.transliteration);
      }
    });

    test('All 11 terms found without IAST diacritics', () {
      const asciiMap = {
        'darshana': 'दर्शन',
        'darsana': 'दर्शन',
        'arati': 'आरती',
        'aarti': 'आरती',
        'sankalpa': 'सङ्कल्प',
        'tithi': 'तिथि',
        'sangha': 'संघ',
        'prasada': 'प्रसाद',
        'prasad': 'प्रसाद',
        'sadhana': 'साधना',
        'seva': 'सेवा',
        'puja': 'पूजा',
        'mandira': 'मन्दिर',
        'mandir': 'मन्दिर',
        'yatra': 'यात्रा',
      };

      asciiMap.forEach((query, expectedDevanagari) {
        final result = SacredTermsDictionary.findByName(query);
        expect(result, isNotNull, reason: 'Failed for query "$query"');
        expect(result!.devanagari, expectedDevanagari);
      });
    });

    test('Popular conversational variants and phonetic misspellings resolve correctly', () {
      final variants = {
        'darshan': 'Darśana',
        'arti': 'Āratī',
        'aarathi': 'Āratī',
        'arathi': 'Āratī',
        'sankalp': 'Saṅkalpa',
        'samkalpa': 'Saṅkalpa',
        'pooja': 'Pūjā',
        'pujan': 'Pūjā',
        'sewa': 'Sevā',
        'sangh': 'Saṅgha',
        'sadhan': 'Sādhanā',
        'yaatra': 'Yātrā',
        'jatra': 'Yātrā',
        'prasadam': 'Prasāda',
      };

      variants.forEach((query, expectedTranslit) {
        final result = SacredTermsDictionary.findByName(query);
        expect(result, isNotNull, reason: 'Failed for colloquial variant "$query"');
        expect(result!.transliteration, expectedTranslit);
      });
    });

    test('Modern Devanagari anusvara spellings resolve correctly', () {
      expect(SacredTermsDictionary.findByName('संकल्प')?.transliteration, 'Saṅkalpa');
      expect(SacredTermsDictionary.findByName('मंदिर')?.transliteration, 'Mandira');
      expect(SacredTermsDictionary.findByName('सङ्घ')?.transliteration, 'Saṅgha');
    });

    test('Returns null gracefully for non-existent or invalid queries', () {
      expect(SacredTermsDictionary.findByName(''), isNull);
      expect(SacredTermsDictionary.findByName('   '), isNull);
      expect(SacredTermsDictionary.findByName('invalid_query_123'), isNull);
      expect(SacredTermsDictionary.findByName('!@#\$%^&*()'), isNull);
    });
  });

  // =========================================================================
  // CHALLENGE 6: DharmaText Component Scale & Indic Detection
  // =========================================================================
  group('Empirical Challenge 6: DharmaText Component Scale & Typography', () {
    testWidgets('DharmaText constructors pump cleanly with expected sizes and fonts', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Column(
                children: [
                  DharmaText.hero('Hero Display Text'),
                  DharmaText.h1('H1 Page Header'),
                  DharmaText.h2('H2 Section Header'),
                  DharmaText.h3('H3 Card Header'),
                  DharmaText.title('Title Text'),
                  DharmaText.subtitle('Subtitle Text'),
                  DharmaText.body('Body Regular Text'),
                  DharmaText.bodyMedium('Body Medium Text'),
                  DharmaText.small('Small Text'),
                  DharmaText.bodySmall('Body Small Text'),
                  DharmaText.caption('Caption Text'),
                  DharmaText.mono('DH·PPRT·2026'),
                  DharmaText.script('Sacred Reflection'),
                ],
              ),
            ),
          ),
        ),
      );

      expect(find.text('Hero Display Text'), findsOneWidget);
      expect(find.text('H1 Page Header'), findsOneWidget);
      expect(find.text('H2 Section Header'), findsOneWidget);
      expect(find.text('H3 Card Header'), findsOneWidget);
      expect(find.text('Title Text'), findsOneWidget);
      expect(find.text('Subtitle Text'), findsOneWidget);
      expect(find.text('Body Regular Text'), findsOneWidget);
      expect(find.text('Body Medium Text'), findsOneWidget);
      expect(find.text('Small Text'), findsOneWidget);
      expect(find.text('Body Small Text'), findsOneWidget);
      expect(find.text('Caption Text'), findsOneWidget);
      expect(find.text('DH·PPRT·2026'), findsOneWidget);
      expect(find.text('Sacred Reflection'), findsOneWidget);

      expect(tester.takeException(), isNull);
      expect(networkGuard.networkAttempts, 0);
    });

    testWidgets('DharmaText auto-detects Devanagari runes and applies TiroDevanagariHindi font', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                DharmaText.h1('काशी विश्वनाथ'),
                DharmaText.body('हर हर महादेव'),
              ],
            ),
          ),
        ),
      );

      final h1Widget = tester.widget<Text>(find.text('काशी विश्वनाथ'));
      expect(h1Widget.style?.fontFamily, 'TiroDevanagariHindi');

      final bodyWidget = tester.widget<Text>(find.text('हर हर महादेव'));
      expect(bodyWidget.style?.fontFamily, 'Kalam');

      expect(tester.takeException(), isNull);
      expect(networkGuard.networkAttempts, 0);
    });
  });
}
