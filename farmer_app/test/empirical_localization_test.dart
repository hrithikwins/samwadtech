import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:dharma_kendra/app/core/values/translations.dart';
import 'package:dharma_kendra/app/core/widgets/bilingual_text.dart';

Widget createTestApp({required Locale locale, required Widget child}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: const [Locale('hi', 'IN'), Locale('en', 'US')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    Get.clearTranslations();
    Get.addTranslations(AppTranslations().keys);
  });

  group('Hindi Mode - Strict Pure Devanagari Exclusivity', () {
    testWidgets('DharmaSacredTerm renders ONLY Devanagari in Hindi mode (chip layout)', (tester) async {
      Get.updateLocale(const Locale('hi', 'IN'));

      await tester.pumpWidget(
        createTestApp(
          locale: const Locale('hi', 'IN'),
          child: DharmaSacredTerm.darshana(
            layout: DharmaSacredTermLayout.chip,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final textWidgets = tester.widgetList<Text>(find.byType(Text));
      expect(textWidgets.isNotEmpty, isTrue);

      final latinPattern = RegExp(r'[A-Za-z]');
      for (final tw in textWidgets) {
        final text = tw.data ?? tw.textSpan?.toPlainText() ?? '';
        expect(latinPattern.hasMatch(text), isFalse,
            reason: 'Found Latin characters in Hindi mode: "$text"');
      }
    });

    testWidgets('DharmaSacredTerm renders ONLY Devanagari across all layouts in Hindi mode', (tester) async {
      Get.updateLocale(const Locale('hi', 'IN'));

      await tester.pumpWidget(
        createTestApp(
          locale: const Locale('hi', 'IN'),
          child: Column(
            children: [
              DharmaSacredTerm.aarti(layout: DharmaSacredTermLayout.stacked),
              DharmaSacredTerm.sadhana(layout: DharmaSacredTermLayout.inline),
              DharmaSacredTerm.sankalpa(layout: DharmaSacredTermLayout.row),
              DharmaSacredTerm.tithi(layout: DharmaSacredTermLayout.chip),
              DharmaSacredTerm.prasad(layout: DharmaSacredTermLayout.inline),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final textWidgets = tester.widgetList<Text>(find.byType(Text));
      final latinPattern = RegExp(r'[A-Za-z]');
      for (final tw in textWidgets) {
        final text = tw.data ?? tw.textSpan?.toPlainText() ?? '';
        expect(latinPattern.hasMatch(text), isFalse,
            reason: 'Found Latin characters in Hindi mode: "$text"');
      }
    });

    testWidgets('BilingualText renders strictly Devanagari even when coRender is true in Hindi', (tester) async {
      Get.updateLocale(const Locale('hi', 'IN'));

      await tester.pumpWidget(
        createTestApp(
          locale: const Locale('hi', 'IN'),
          child: const Column(
            children: [
              BilingualText(
                hindi: 'दर्शन',
                english: 'Sacred Sight',
                transliteration: 'Darśana',
                coRender: true,
              ),
              BilingualLabel(
                hindi: 'आरती',
                english: 'Aarti',
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      final textWidgets = tester.widgetList<Text>(find.byType(Text));
      final latinPattern = RegExp(r'[A-Za-z]');
      for (final tw in textWidgets) {
        final text = tw.data ?? tw.textSpan?.toPlainText() ?? '';
        expect(latinPattern.hasMatch(text), isFalse,
            reason: 'Found Latin characters in Hindi mode: "$text"');
      }

      // Check inline helpers
      expect(bilingual('पावन', 'Sacred'), 'पावन');
      expect(bilingualTransliterated(
        devanagari: 'सङ्कल्प',
        transliteration: 'Saṅkalpa',
        english: 'Sacred Resolve',
      ), 'सङ्कल्प');
    });
  });

  group('English Mode - Canonical Co-rendering & Visible English Meaning', () {
    testWidgets('DharmaSacredTerm co-renders Devanagari, transliteration and English meaning', (tester) async {
      Get.updateLocale(const Locale('en', 'US'));

      await tester.pumpWidget(
        createTestApp(
          locale: const Locale('en', 'US'),
          child: DharmaSacredTerm.darshana(
            layout: DharmaSacredTermLayout.stacked,
          ),
        ),
      );
      await tester.pumpAndSettle();

      final textFinder = find.byType(Text);
      expect(textFinder, findsWidgets);

      final allText = tester.widgetList<Text>(textFinder)
          .map((tw) => tw.data ?? tw.textSpan?.toPlainText() ?? '')
          .join(' ');

      expect(allText.contains('दर्शन'), isTrue);
      expect(allText.contains('Darśana'), isTrue);
      expect(allText.contains('Divine Viewing'), isTrue);
    });

    testWidgets('BilingualText co-renders Devanagari, transliteration and English in English mode', (tester) async {
      Get.updateLocale(const Locale('en', 'US'));

      await tester.pumpWidget(
        createTestApp(
          locale: const Locale('en', 'US'),
          child: const BilingualText(
            hindi: 'सङ्कल्प',
            english: 'Sacred Resolve',
            transliteration: 'Saṅkalpa',
            coRender: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Text), findsOneWidget);
      final textWidget = tester.widget<Text>(find.byType(Text));
      final richText = textWidget.textSpan?.toPlainText() ?? textWidget.data ?? '';

      expect(richText.contains('सङ्कल्प'), isTrue);
      expect(richText.contains('Saṅkalpa'), isTrue);
      expect(richText.contains('Sacred Resolve'), isTrue);

      // Check inline helpers
      expect(bilingual('पावन', 'Sacred'), 'Sacred');
      final transliterated = bilingualTransliterated(
        devanagari: 'सङ्कल्प',
        transliteration: 'Saṅkalpa',
        english: 'Sacred Resolve',
      );
      expect(transliterated.contains('Sacred Resolve'), isTrue);
    });
  });

  group('Localization Dictionary Completeness (Discover, Sangha, Passport)', () {
    final targetKeys = [
      'aarti_schedule',
      'sacred_offerings_seva',
      'archana_abhishek',
      'annadanam_seva',
      'pilgrimage_sacred_yatra',
      'sacred_pilgrimage_circuit',
      'connected_char_dham',
      'search_hint_multilingual',
      'search_placeholder_desc',
      'experience',
      'sacred_consecrations',
      'of',
      'ar_guide_walk_hint',
      'added_to_cart',
      'added_to_basket_msg',
      'order_history',
      'order',
      'placed_on',
      'tracking_id',
      'search_conversations_hint',
      'inbox',
      'organisations',
      'consult',
      'pinned',
      'locked_chats',
      'chats',
      'archived',
      'devotee',
      'scholar',
      'priest',
      'artist',
      'musician',
      'recording_locked',
      'recording_voice_note',
      'type_a_message',
      'spiritual_passport',
      'stamp_history',
      'connections',
      'streak',
      'days',
      'calls',
      'messages',
      'xp',
      'institutions',
      'profile_complete_title',
      'profile_complete_desc',
      'complete_your_profile',
      'missing_fields_desc',
      'founding_badges_stamps',
      'badges',
      'no_stamps_yet',
      'to_unlock_marks',
    ];

    test('All target keys exist in en_US and hi_IN', () {
      final appTranslations = AppTranslations().keys;
      final en = appTranslations['en_US']!;
      final hi = appTranslations['hi_IN']!;

      for (final key in targetKeys) {
        expect(en.containsKey(key), isTrue, reason: 'en_US missing key: $key');
        expect(hi.containsKey(key), isTrue, reason: 'hi_IN missing key: $key');
        expect(en[key], isNotEmpty, reason: 'en_US empty value for key: $key');
        expect(hi[key], isNotEmpty, reason: 'hi_IN empty value for key: $key');
      }
    });

    test('In hi_IN, target keys contain Devanagari and no Latin letters', () {
      final appTranslations = AppTranslations().keys;
      final hi = appTranslations['hi_IN']!;
      final latinPattern = RegExp(r'[A-Za-z]');

      for (final key in targetKeys) {
        final val = hi[key]!;
        // Exclude placeholder parameters like @name
        final cleanedVal = val.replaceAll('@name', '');
        expect(latinPattern.hasMatch(cleanedVal), isFalse,
            reason: 'hi_IN value for key "$key" contains Latin characters: "$val"');
      }
    });
  });
}
