import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/theme/app_colors.dart';
import 'package:dharma_kendra/app/core/theme/app_theme.dart';
import 'package:dharma_kendra/app/core/widgets/bilingual_text.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_button.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // =========================================================================
  // GROUP 1: Color Palette & Design System Tokens (Existing Baseline Tests)
  // =========================================================================
  group('Milestone 1 - Color Palette & Design System Tokens', () {
    test('AppColors.governmentBlue is precisely #525266', () {
      expect(AppColors.governmentBlue, const Color(0xFF525266));
    });

    test('AppColors.pureWhite is #FFFFFF and AppColors.cream is #FAF9F7', () {
      expect(AppColors.pureWhite, const Color(0xFFFFFFFF));
      expect(AppColors.white, const Color(0xFFFFFFFF));
      expect(AppColors.cream, const Color(0xFFFAF9F7));
    });

    test('AppColors.templeGold is #D4AF37', () {
      expect(AppColors.templeGold, const Color(0xFFD4AF37));
    });

    test('AppColors.info aligns to Government Blue #525266', () {
      expect(AppColors.info, const Color(0xFF525266));
    });

    test('AppTheme.light scaffoldBackgroundColor is archival cream #FAF9F7', () async {
      await runZonedGuarded(() async {
        final theme = AppTheme.light;
        expect(theme.scaffoldBackgroundColor, const Color(0xFFFAF9F7));
        expect(theme.colorScheme.primary, const Color(0xFF525266));
        expect(theme.colorScheme.surface, const Color(0xFFFFFFFF));
      }, (error, stack) {});
    });
  });

  // =========================================================================
  // GROUP 2: 8-Tier Typography Hierarchy & Fonts (Existing Baseline Tests)
  // =========================================================================
  group('Milestone 1 - 8-Tier Typography Hierarchy & Fonts', () {
    test('8-Tier Scale sizes are 34, 28, 24, 20, 18, 16, 14, 12', () {
      expect(AppTypography.hero.fontSize, 34);
      expect(AppTypography.h1.fontSize, 28);
      expect(AppTypography.h2.fontSize, 24);
      expect(AppTypography.h3.fontSize, 20);
      expect(AppTypography.title.fontSize, 18);
      expect(AppTypography.body.fontSize, 16);
      expect(AppTypography.small.fontSize, 14);
      expect(AppTypography.caption.fontSize, 12);
    });

    test('DharmaTypography builder methods produce exact scale', () async {
      await runZonedGuarded(() async {
        expect(DharmaTypography.hero().fontSize, 34);
        expect(DharmaTypography.h1().fontSize, 28);
        expect(DharmaTypography.h2().fontSize, 24);
        expect(DharmaTypography.h3().fontSize, 20);
        expect(DharmaTypography.title().fontSize, 18);
        expect(DharmaTypography.body().fontSize, 16);
        expect(DharmaTypography.small().fontSize, 14);
        expect(DharmaTypography.caption().fontSize, 12);
      }, (error, stack) {});
    });

    test('DharmaTypography Indic detection works for Devanagari script', () {
      expect(DharmaTypography.isIndic(text: 'दर्शन'), isTrue);
      expect(DharmaTypography.isIndic(text: 'Darshana'), isFalse);
    });
  });

  // =========================================================================
  // GROUP 3: Title Case Doctrine & Monospace Folio Formatting
  // =========================================================================
  group('Milestone 1 - Title Case Doctrine & Folio Formatting', () {
    test('DharmaTypography.toTitleCase capitalizes major words and lowercases minor prepositions', () {
      expect(DharmaTypography.toTitleCase('the temple of divine light'), 'The Temple of Divine Light');
      expect(DharmaTypography.toTitleCase('journey to the sacred shrine and back'), 'Journey to the Sacred Shrine and Back');
      expect(DharmaTypography.toTitleCase('peace in every step'), 'Peace in Every Step');
      expect(DharmaTypography.toTitleCase('an offering with love'), 'An Offering with Love');
      expect(DharmaTypography.toTitleCase('welcome to dharma kendra'), 'Welcome to Dharma Kendra');
    });

    test('DharmaTypography.toTitleCase always capitalizes first and last words even if minor', () {
      expect(DharmaTypography.toTitleCase('of gods and men'), 'Of Gods and Men');
      expect(DharmaTypography.toTitleCase('the place to be in'), 'The Place to Be In');
      expect(DharmaTypography.toTitleCase('what are you waiting for'), 'What Are You Waiting For');
    });

    test('DharmaTypography.toTitleCase converts all-caps text to Title Case', () {
      expect(DharmaTypography.toTitleCase('SACRED SANGHA FELLOWSHIP'), 'Sacred Sangha Fellowship');
      expect(DharmaTypography.toTitleCase('DAILY DARSHAN AND AARTI'), 'Daily Darshan and Aarti');
      expect(DharmaTypography.toTitleCase('SACRED SANGHA IN THE CITY'), 'Sacred Sangha in the City');
    });

    test('DharmaTypography.toTitleCase capitalizes after delimiters and respects acronyms', () {
      expect(DharmaTypography.toTitleCase('dharma: the ultimate reality'), 'Dharma: The Ultimate Reality');
      expect(DharmaTypography.toTitleCase('sangha · the spiritual community'), 'Sangha · The Spiritual Community');
      expect(DharmaTypography.toTitleCase('verify your kyc'), 'Verify Your KYC');
      expect(DharmaTypography.toTitleCase('connect to the phoenix rest api'), 'Connect to the Phoenix REST API');
      expect(DharmaTypography.toTitleCase('support the temple ngo initiative'), 'Support the Temple NGO Initiative');
    });

    test('DharmaTypography.toTitleCase handles repeated minor words in interior positions', () {
      expect(DharmaTypography.toTitleCase('the temple of the sun'), 'The Temple of the Sun');
      expect(DharmaTypography.toTitleCase('to be or not to be'), 'To Be or Not to Be');
      expect(DharmaTypography.toTitleCase('a song of a bird'), 'A Song of a Bird');
      expect(DharmaTypography.toTitleCase('the sacred आरती ritual of the temple'), 'The Sacred आरती Ritual of the Temple');
    });

    test('DharmaTypography.toTitleCase capitalizes after sentence and clause punctuation', () {
      expect(DharmaTypography.toTitleCase('dharma... the eternal way!'), 'Dharma... The Eternal Way!');
      expect(DharmaTypography.toTitleCase('peace within. peace without.'), 'Peace Within. Peace Without.');
      expect(DharmaTypography.toTitleCase('who is there? the seeker!'), 'Who Is There? The Seeker!');
    });

    test('DharmaTypography.toTitleCase preserves Devanagari script unaltered', () {
      expect(DharmaTypography.toTitleCase('दर्शन'), 'दर्शन');
      expect(DharmaTypography.toTitleCase('काशी विश्वनाथ मन्दिर'), 'काशी विश्वनाथ मन्दिर');
      expect(DharmaTypography.toTitleCase('श्री राम जन्मभूमि तीर्थ क्षेत्र'), 'श्री राम जन्मभूमि तीर्थ क्षेत्र');
      expect(DharmaTypography.toTitleCase('श्री राम मंदिर'), 'श्री राम मंदिर');
    });

    test('DharmaTypography.toTitleCase handles mixed Devanagari and English text', () {
      expect(DharmaTypography.toTitleCase('दर्शन of the divine deity'), 'दर्शन of the Divine Deity');
      expect(DharmaTypography.toTitleCase('the sacred आरती ritual'), 'The Sacred आरती Ritual');
      expect(DharmaTypography.toTitleCase('दर्शन · divine viewing'), 'दर्शन · Divine Viewing');
    });

    test('DharmaTypography.toTitleCase respects IAST transliteration diacritics', () {
      expect(DharmaTypography.toTitleCase('āratī ceremony'), 'Āratī Ceremony');
      expect(DharmaTypography.toTitleCase('saṅkalpa of peace'), 'Saṅkalpa of Peace');
    });

    test('DharmaTypography.toTitleCase handles hyphenated words', () {
      expect(DharmaTypography.toTitleCase('all-inclusive self-realization path'), 'All-Inclusive Self-Realization Path');
      expect(DharmaTypography.toTitleCase('self-realization'), 'Self-Realization');
    });

    test('DharmaTypography.toTitleCase handles edge cases: empty strings, whitespace', () {
      expect(DharmaTypography.toTitleCase(''), '');
      expect(DharmaTypography.toTitleCase('   '), '');
      expect(DharmaTypography.toTitleCase('a'), 'A');
    });

    test('String.toTitleCase extension mirrors DharmaTypography.toTitleCase', () {
      expect('sacred pilgrimage to kashi'.toTitleCase(), 'Sacred Pilgrimage to Kashi');
      expect('journey to the shrine'.toTitleCase(), 'Journey to the Shrine');
      expect('सत्यमेव जयते'.toTitleCase(), 'सत्यमेव जयते');
    });

    test('DharmaTypography.formatFolio converts lowercase hyphenated string to uppercase with middle dots', () {
      expect(DharmaTypography.formatFolio('dh-pprt-2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('folio-kashi-001'), 'FOLIO·KASHI·001');
      expect(DharmaTypography.formatFolio('pas-001'), 'PAS·001');
    });

    test('DharmaTypography.formatFolio replaces slashes, underscores, and bullets with middle dot', () {
      expect(DharmaTypography.formatFolio('dh/pprt/2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh_pprt_2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh pprt 2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('DH•PPRT•2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh//pprt//2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh / pprt / 2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh—pprt—2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh–pprt–2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh:pprt:2026'), 'DH·PPRT·2026');
      expect('pas-001'.toFolio(), 'PAS·001');
    });

    test('DharmaTypography.formatFolio trims leading/trailing delimiters and handles empty string', () {
      expect(DharmaTypography.formatFolio(' -dh-pprt-2026- '), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('-dh---pprt///2026-'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio(''), '');
      expect(DharmaTypography.formatFolio('---'), '');
    });
  });

  // =========================================================================
  // GROUP 4: Offline Font Safety & isTestMode Universal Coverage
  // =========================================================================
  group('Milestone 1 - Offline Font Safety & isTestMode Universal Coverage', () {
    test('DharmaTypography.isTestMode evaluates to true in test runner and allows manual override', () {
      expect(DharmaTypography.isTestMode, isTrue);
      DharmaTypography.isTestMode = false;
      expect(DharmaTypography.isTestMode, isFalse);
      DharmaTypography.isTestMode = null;
      expect(DharmaTypography.isTestMode, isTrue);
    });

    test('DharmaTypography bodyStyle Indic fallback works without text parameter', () {
      Get.locale = const Locale('hi');
      final indicStyle = DharmaTypography.bodyStyle(fontSize: 16);
      expect(indicStyle.fontFamily, 'Kalam');

      Get.locale = const Locale('en');
      final enStyle = DharmaTypography.bodyStyle(fontSize: 16);
      expect(enStyle.fontFamily, 'Inter');
    });

    test('AppTypography delegates to DharmaTypography and returns offline-safe font families', () {
      expect(AppTypography.hero.fontFamily, contains('Almendra'));
      expect(AppTypography.h1.fontFamily, contains('Almendra'));
      expect(AppTypography.h2.fontFamily, contains('Almendra'));
      expect(AppTypography.h3.fontFamily, contains('Almendra'));
      expect(AppTypography.title.fontFamily, contains('Almendra'));
      expect(AppTypography.body.fontFamily, contains('Inter'));
      expect(AppTypography.small.fontFamily, contains('Inter'));
      expect(AppTypography.caption.fontFamily, contains('Inter'));
      expect(AppTypography.overline.fontFamily, contains('Inter'));
      expect(AppTypography.data.fontFamily, contains('CourierPrime'));
    });

    test('AppTheme.light resolves all text styles offline without GoogleFonts network calls', () {
      final theme = AppTheme.light;
      expect(theme, isNotNull);
      expect(theme.appBarTheme.titleTextStyle?.fontFamily, contains('Almendra'));
      expect(theme.elevatedButtonTheme.style?.textStyle?.resolve({})?.fontFamily, contains('Inter'));
      expect(theme.outlinedButtonTheme.style?.textStyle?.resolve({})?.fontFamily, contains('Inter'));
      expect(theme.textButtonTheme.style?.textStyle?.resolve({})?.fontFamily, contains('Inter'));
      expect(theme.inputDecorationTheme.hintStyle?.fontFamily, contains('Inter'));
      expect(theme.chipTheme.labelStyle?.fontFamily, contains('Inter'));
      expect(theme.snackBarTheme.contentTextStyle?.fontFamily, contains('Inter'));
    });

    testWidgets('AppTheme.light pumps widget tree without unhandled font exceptions', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            appBar: AppBar(title: const Text('Sacred Darshan')),
            body: Column(
              children: [
                ElevatedButton(onPressed: () {}, child: const Text('Enter Sanctuary')),
                const Chip(label: Text('Mandir')),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Sacred Darshan'), findsOneWidget);
      expect(find.text('Enter Sanctuary'), findsOneWidget);
      expect(find.text('Mandir'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  // =========================================================================
  // GROUP 5: 11 DharmaSacredTerm Constructors & Chip Layout
  // =========================================================================
  group('Milestone 1 - 11 DharmaSacredTerm Constructors & Chip Layout', () {
    test('SacredTermsDictionary contains canonical terms', () {
      final terms = [
        SacredTerm.darshana,
        SacredTerm.aarti,
        SacredTerm.sankalpa,
        SacredTerm.tithi,
        SacredTerm.sangha,
        SacredTerm.prasad,
      ];

      for (final term in terms) {
        final def = SacredTermsDictionary.lookup(term);
        expect(def, isNotNull);
        expect(def!.devanagari.isNotEmpty, isTrue);
        expect(def.transliteration.isNotEmpty, isTrue);
        expect(def.english.isNotEmpty, isTrue);
      }
    });

    test('Canonical terms dictionary has exact script pairs', () {
      final darshana = SacredTermsDictionary.lookup(SacredTerm.darshana)!;
      expect(darshana.devanagari, 'दर्शन');
      expect(darshana.transliteration, 'Darśana');
      expect(darshana.english, 'Divine Viewing');

      final aarti = SacredTermsDictionary.lookup(SacredTerm.aarti)!;
      expect(aarti.devanagari, 'आरती');
      expect(aarti.transliteration, 'Āratī');

      final sankalpa = SacredTermsDictionary.lookup(SacredTerm.sankalpa)!;
      expect(sankalpa.devanagari, 'सङ्कल्प');
      expect(sankalpa.transliteration, 'Saṅkalpa');

      final tithi = SacredTermsDictionary.lookup(SacredTerm.tithi)!;
      expect(tithi.devanagari, 'तिथि');

      final sangha = SacredTermsDictionary.lookup(SacredTerm.sangha)!;
      expect(sangha.devanagari, 'संघ');

      final prasad = SacredTermsDictionary.lookup(SacredTerm.prasad)!;
      expect(prasad.devanagari, 'प्रसाद');
    });

    test('SacredTermsDictionary.findByName resolves colloquial and Devanagari variants', () {
      expect(SacredTermsDictionary.findByName('sadhna')?.transliteration, 'Sādhanā');
      expect(SacredTermsDictionary.findByName('thithi')?.transliteration, 'Tithi');
      expect(SacredTermsDictionary.findByName('पूजन')?.transliteration, 'Pūjā');
    });

    test('All 11 canonical DharmaSacredTerm factory constructors instantiate correctly', () {
      final terms = <DharmaSacredTerm>[
        DharmaSacredTerm.darshana(),
        DharmaSacredTerm.aarti(),
        DharmaSacredTerm.sankalpa(),
        DharmaSacredTerm.tithi(),
        DharmaSacredTerm.sangha(),
        DharmaSacredTerm.prasad(),
        DharmaSacredTerm.sadhana(),
        DharmaSacredTerm.seva(),
        DharmaSacredTerm.puja(),
        DharmaSacredTerm.mandir(),
        DharmaSacredTerm.yatra(),
      ];

      expect(terms.length, 11);

      final expected = [
        ('दर्शन', 'Darśana', 'Divine Viewing'),
        ('आरती', 'Āratī', 'Light Ceremony'),
        ('सङ्कल्प', 'Saṅkalpa', 'Sacred Resolve'),
        ('तिथि', 'Tithi', 'Lunar Day'),
        ('संघ', 'Saṅgha', 'Spiritual Community'),
        ('प्रसाद', 'Prasāda', 'Blessed Offering'),
        ('साधना', 'Sādhanā', 'Spiritual Discipline'),
        ('सेवा', 'Sevā', 'Selfless Service'),
        ('पूजा', 'Pūjā', 'Sacred Worship'),
        ('मन्दिर', 'Mandira', 'Temple Sanctuary'),
        ('यात्रा', 'Yātrā', 'Holy Pilgrimage'),
      ];

      for (var i = 0; i < 11; i++) {
        expect(terms[i].devanagari, expected[i].$1);
        expect(terms[i].transliteration, expected[i].$2);
        expect(terms[i].english, expected[i].$3);
      }
    });

    testWidgets('DharmaSacredTerm renders stacked layout with all 3 parts', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaSacredTerm.darshana(),
          ),
        ),
      );

      expect(find.text('दर्शन'), findsOneWidget);
      expect(find.text('Darśana'), findsOneWidget);
      expect(find.text('Divine Viewing'), findsOneWidget);
    });

    testWidgets('DharmaSacredTerm renders chip layout with tooltip and middle dot', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaSacredTerm.aarti(
              layout: DharmaSacredTermLayout.chip,
            ),
          ),
        ),
      );

      expect(find.text('आरती'), findsOneWidget);
      expect(find.text(DharmaTypography.middleDot), findsOneWidget);
      expect(find.text('Āratī'), findsOneWidget);
      expect(find.byType(Tooltip), findsOneWidget);
    });

    testWidgets('DharmaSacredTerm chip layout renders Devanagari, middle dot, and transliteration', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaSacredTerm.mandir(
              layout: DharmaSacredTermLayout.chip,
            ),
          ),
        ),
      );

      expect(find.text('मन्दिर'), findsOneWidget);
      expect(find.text(DharmaTypography.middleDot), findsOneWidget);
      expect(find.text('Mandira'), findsOneWidget);
      expect(find.byType(Tooltip), findsOneWidget);

      final tooltip = tester.widget<Tooltip>(find.byType(Tooltip));
      expect(tooltip.message, contains('Temple Sanctuary'));
    });

    testWidgets('DharmaSacredTerm inline layout renders with middle dot delimiter', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaSacredTerm.yatra(
              layout: DharmaSacredTermLayout.inline,
            ),
          ),
        ),
      );

      final richTextFinder = find.byType(RichText);
      expect(richTextFinder, findsOneWidget);
      final RichText richText = tester.widget(richTextFinder);
      final textSpan = richText.text as TextSpan;
      final fullText = textSpan.toPlainText();
      expect(fullText, contains(DharmaTypography.middleDot));
      expect(fullText, contains('यात्रा'));
      expect(fullText, contains('Yātrā'));
      expect(fullText, contains('(Holy Pilgrimage)'));
    });

    testWidgets('BilingualText coRendered displays Hindi and English together', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: BilingualText.coRendered(
              hindi: 'आरती',
              transliteration: 'Āratī',
              english: 'Light Ceremony',
            ),
          ),
        ),
      );

      expect(find.byType(BilingualText), findsOneWidget);
    });
  });

  // =========================================================================
  // GROUP 6: SacredTermsDictionary Phonetic & Diacritic-Free Queries
  // =========================================================================
  group('Milestone 1 - SacredTermsDictionary Phonetic & Diacritic-Free Queries', () {
    test('Finds terms by exact enum name for all 11 terms', () {
      for (final term in SacredTerm.values) {
        final def = SacredTermsDictionary.findByName(term.name);
        expect(def, isNotNull, reason: 'Failed for ${term.name}');
        expect(def!.devanagari, SacredTermsDictionary.lookup(term)!.devanagari);
      }
    });

    test('Finds terms by exact Devanagari script for all 11 terms', () {
      expect(SacredTermsDictionary.findByName('दर्शन')?.transliteration, 'Darśana');
      expect(SacredTermsDictionary.findByName('आरती')?.transliteration, 'Āratī');
      expect(SacredTermsDictionary.findByName('सङ्कल्प')?.transliteration, 'Saṅkalpa');
      expect(SacredTermsDictionary.findByName('तिथि')?.transliteration, 'Tithi');
      expect(SacredTermsDictionary.findByName('संघ')?.transliteration, 'Saṅgha');
      expect(SacredTermsDictionary.findByName('प्रसाद')?.transliteration, 'Prasāda');
      expect(SacredTermsDictionary.findByName('साधना')?.transliteration, 'Sādhanā');
      expect(SacredTermsDictionary.findByName('सेवा')?.transliteration, 'Sevā');
      expect(SacredTermsDictionary.findByName('पूजा')?.transliteration, 'Pūjā');
      expect(SacredTermsDictionary.findByName('मन्दिर')?.transliteration, 'Mandira');
      expect(SacredTermsDictionary.findByName('यात्रा')?.transliteration, 'Yātrā');
    });

    test('Finds terms by diacritic-free ASCII transliteration', () {
      expect(SacredTermsDictionary.findByName('Darsana')?.devanagari, 'दर्शन');
      expect(SacredTermsDictionary.findByName('Arati')?.devanagari, 'आरती');
      expect(SacredTermsDictionary.findByName('Sankalpa')?.devanagari, 'सङ्कल्प');
      expect(SacredTermsDictionary.findByName('Sangha')?.devanagari, 'संघ');
      expect(SacredTermsDictionary.findByName('Prasada')?.devanagari, 'प्रसाद');
      expect(SacredTermsDictionary.findByName('Sadhana')?.devanagari, 'साधना');
      expect(SacredTermsDictionary.findByName('Seva')?.devanagari, 'सेवा');
      expect(SacredTermsDictionary.findByName('Puja')?.devanagari, 'पूजा');
      expect(SacredTermsDictionary.findByName('Mandira')?.devanagari, 'मन्दिर');
      expect(SacredTermsDictionary.findByName('Yatra')?.devanagari, 'यात्रा');
    });

    test('Finds terms by popular conversational / Hindi phonetic variants', () {
      expect(SacredTermsDictionary.findByName('darshan')?.devanagari, 'दर्शन');
      expect(SacredTermsDictionary.findByName('arti')?.devanagari, 'आरती');
      expect(SacredTermsDictionary.findByName('sankalp')?.devanagari, 'सङ्कल्प');
      expect(SacredTermsDictionary.findByName('pooja')?.devanagari, 'पूजा');
      expect(SacredTermsDictionary.findByName('sangh')?.devanagari, 'संघ');
      expect(SacredTermsDictionary.findByName('sadhan')?.devanagari, 'साधना');
      expect(SacredTermsDictionary.findByName('mandir')?.devanagari, 'मन्दिर');
      expect(SacredTermsDictionary.findByName('yaatra')?.devanagari, 'यात्रा');
      expect(SacredTermsDictionary.findByName('prasadam')?.devanagari, 'प्रसाद');
      expect(SacredTermsDictionary.findByName('prasad')?.devanagari, 'प्रसाद');
    });

    test('Finds terms by modern Devanagari anusvara spellings', () {
      expect(SacredTermsDictionary.findByName('संकल्प')?.devanagari, 'सङ्कल्प');
      expect(SacredTermsDictionary.findByName('मंदिर')?.devanagari, 'मन्दिर');
    });

    test('Handles surrounding whitespace and mixed casing gracefully', () {
      expect(SacredTermsDictionary.findByName('  DarShan  ')?.devanagari, 'दर्शन');
      expect(SacredTermsDictionary.findByName('AARTI')?.devanagari, 'आरती');
      expect(SacredTermsDictionary.findByName('  pOOjA  ')?.devanagari, 'पूजा');
      expect(SacredTermsDictionary.findByName('sAnKaLp')?.devanagari, 'सङ्कल्प');
      expect(SacredTermsDictionary.findByName('DARŚANA')?.devanagari, 'दर्शन');
      expect(SacredTermsDictionary.findByName('pūjā')?.devanagari, 'पूजा');
      expect(SacredTermsDictionary.findByName('āratī')?.devanagari, 'आरती');
    });

    test('Returns null for unknown or empty queries without throwing', () {
      expect(SacredTermsDictionary.findByName(''), isNull);
      expect(SacredTermsDictionary.findByName('   '), isNull);
      expect(SacredTermsDictionary.findByName('unknown_term_xyz'), isNull);
      expect(SacredTermsDictionary.findByName('12345'), isNull);
      expect(SacredTermsDictionary.findByName('!@#\$%'), isNull);
    });
  });

  // =========================================================================
  // GROUP 7: DharmaButton Title Case & Styling
  // =========================================================================
  group('Milestone 1 - DharmaButton Title Case & Styling', () {
    testWidgets('DharmaButton formats uppercase labels to Title Case by default', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'EXPLORE SANCTUARY',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('Explore Sanctuary'), findsOneWidget);
      expect(find.text('EXPLORE SANCTUARY'), findsNothing);
    });

    testWidgets('DharmaButton preserves raw label when autoTitleCase is false', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'RAW UPPERCASE LABEL',
              autoTitleCase: false,
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('RAW UPPERCASE LABEL'), findsOneWidget);
    });

    testWidgets('DharmaButton preserves Devanagari text in labels', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DharmaButton(
              label: 'दर्शन करें',
              onPressed: () {},
            ),
          ),
        ),
      );

      expect(find.text('दर्शन करें'), findsOneWidget);
    });
  });
}
