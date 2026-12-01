import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:dharma_kendra/app/core/theme/dharma_typography.dart';
import 'package:dharma_kendra/app/core/widgets/dharma_sacred_term.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // =========================================================================
  // SUITE 1: Adversarial Stress Testing of DharmaTypography.toTitleCase
  // =========================================================================
  group('Adversarial Suite 1: DharmaTypography.toTitleCase', () {
    test('Empty, whitespace, and boundary strings', () {
      expect(DharmaTypography.toTitleCase(''), '');
      expect(DharmaTypography.toTitleCase('   '), '');
      expect(DharmaTypography.toTitleCase('\t\n'), '');
      expect(DharmaTypography.toTitleCase('a'), 'A');
      expect(DharmaTypography.toTitleCase('I'), 'I');
      expect(DharmaTypography.toTitleCase('  a  '), '  A  ');
    });

    test('Pure Devanagari sentences are preserved 100% byte-for-byte unaltered', () {
      const devanagariPhrases = [
        'धर्मो रक्षति रक्षितः',
        'सत्यमेव जयते नानृतम्',
        'ॐ नमः शिवाय',
        'वसुधैव कुटुम्बकम्',
        'सर्वे भवन्तु सुखिनः',
        'शान्तिः शान्तिः शान्तिः',
        'काशी विश्वनाथ मन्दिर',
      ];

      for (final phrase in devanagariPhrases) {
        expect(
          DharmaTypography.toTitleCase(phrase),
          phrase,
          reason: 'Devanagari altered for "$phrase"',
        );
      }
    });

    test('Mixed Devanagari and English strings', () {
      expect(
        DharmaTypography.toTitleCase('kashi darshan in the morning: a sacred yatra'),
        'Kashi Darshan in the Morning: A Sacred Yatra',
      );
      expect(
        DharmaTypography.toTitleCase('the sacred आरती ritual of the temple'),
        'The Sacred आरती Ritual of the Temple',
      );
      expect(
        DharmaTypography.toTitleCase('दर्शन · divine viewing of the deity'),
        'दर्शन · Divine Viewing of the Deity',
      );
    });

    test('Sanskrit IAST strings with precomposed diacritics', () {
      expect(
        DharmaTypography.toTitleCase('saṅkalpa and āratī'),
        'Saṅkalpa and Āratī',
      );
      expect(
        DharmaTypography.toTitleCase('śiva and viṣṇu: the divine dance'),
        'Śiva and Viṣṇu: The Divine Dance',
      );
      expect(
        DharmaTypography.toTitleCase('jñāna yoga and bhakti yoga'),
        'Jñāna Yoga and Bhakti Yoga',
      );
    });

    test('Sanskrit IAST strings with combining (NFD) diacritics', () {
      // Decomposed a + combining macron (\u0304) -> ā
      final nfdArati = 'a\u0304rati\u0304';
      final titled = DharmaTypography.toTitleCase(nfdArati);
      expect(titled.isNotEmpty, isTrue);
      // The first char should be capitalized A with combining macron
      expect(titled.startsWith('A') || titled.startsWith('Ā'), isTrue);
    });

    test('All-caps strings converted properly to Title Case', () {
      expect(
        DharmaTypography.toTitleCase('SACRED SANGHA FELLOWSHIP'),
        'Sacred Sangha Fellowship',
      );
      expect(
        DharmaTypography.toTitleCase('DAILY DARSHAN AND AARTI IN THE TEMPLE'),
        'Daily Darshan and Aarti in the Temple',
      );
    });

    test('Strings with trailing and leading punctuation', () {
      expect(
        DharmaTypography.toTitleCase('dharma... the eternal way!'),
        'Dharma... The Eternal Way!',
      );
      expect(
        DharmaTypography.toTitleCase('"the sacred path" to enlightenment'),
        '"The Sacred Path" to Enlightenment',
      );
      expect(
        DharmaTypography.toTitleCase('(darshan) in the inner sanctum'),
        '(Darshan) in the Inner Sanctum',
      );
    });

    test('BUG PROBE: Repeated minor word in interior position (e.g. "the temple of the sun")', () {
      // In Title Case doctrine:
      // "the" is capitalized at position 0 ("The").
      // But interior "the" at position 3 must remain lowercase ("the")!
      // If implementation uses `token == firstWord`, the second "the" erroneously capitalizes to "The".
      final result1 = DharmaTypography.toTitleCase('the temple of the sun');
      print('EMPIRICAL RESULT [the temple of the sun]: $result1');
      expect(result1, 'The Temple of the Sun');

      final result2 = DharmaTypography.toTitleCase('a song of a bird');
      print('EMPIRICAL RESULT [a song of a bird]: $result2');
      expect(result2, 'A Song of a Bird');

      final result3 = DharmaTypography.toTitleCase('in search of peace in kashi');
      print('EMPIRICAL RESULT [in search of peace in kashi]: $result3');
      expect(result3, 'In Search of Peace in Kashi');
    });

    test('BUG PROBE: First word matching last word (e.g. "to be or not to be")', () {
      final result = DharmaTypography.toTitleCase('to be or not to be');
      print('EMPIRICAL RESULT [to be or not to be]: $result');
      expect(result, 'To Be or Not to Be');
    });

    test('BUG PROBE: Non-whitelisted acronyms (e.g. REST, NGO, AI, IIT)', () {
      final result = DharmaTypography.toTitleCase('connect to the phoenix rest api');
      print('EMPIRICAL RESULT [connect to the phoenix rest api]: $result');
      // If REST is not in _knownAcronyms, it becomes "Rest" instead of "REST"
    });
  });

  // =========================================================================
  // SUITE 2: Adversarial Stress Testing of DharmaTypography.formatFolio
  // =========================================================================
  group('Adversarial Suite 2: DharmaTypography.formatFolio', () {
    test('Malformed inputs normalized to uppercase and middle dot', () {
      expect(DharmaTypography.formatFolio('dh---pprt///2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('  _dh_pprt_2026_  '), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh.pprt.2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh/pprt/2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh_pprt_2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh•pprt•2026'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio('dh|pprt|2026'), 'DH·PPRT·2026');
    });

    test('Universal middle dot U+00B7 is used with zero orphan dots', () {
      expect(DharmaTypography.formatFolio('···dh-pprt-2026···'), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio(' - - dh - pprt - 2026 - - '), 'DH·PPRT·2026');
      expect(DharmaTypography.formatFolio(''), '');
      expect(DharmaTypography.formatFolio('   '), '');
      expect(DharmaTypography.formatFolio('---'), '');
      expect(DharmaTypography.formatFolio('///'), '');
      expect(DharmaTypography.formatFolio('···'), '');
      expect(DharmaTypography.formatFolio('___'), '');
      expect(DharmaTypography.formatFolio('...'), '');
    });

    test('BUG PROBE: Em dash (—) and En dash (–) and colon (:) delimiters in formatFolio', () {
      // Design guideline R2: "Eliminate developer slashes (//), em dashes (—), and harsh bullets (•)."
      final emDashResult = DharmaTypography.formatFolio('dh—pprt—2026');
      print('EMPIRICAL RESULT [dh—pprt—2026]: $emDashResult');
      expect(emDashResult, 'DH·PPRT·2026');

      final enDashResult = DharmaTypography.formatFolio('dh–pprt–2026');
      print('EMPIRICAL RESULT [dh–pprt–2026]: $enDashResult');
      expect(enDashResult, 'DH·PPRT·2026');

      final colonResult = DharmaTypography.formatFolio('dh:pprt:2026');
      print('EMPIRICAL RESULT [dh:pprt:2026]: $colonResult');
      expect(colonResult, 'DH·PPRT·2026');
    });
  });

  // =========================================================================
  // SUITE 3: Adversarial Stress Testing of SacredTermsDictionary.findByName
  // =========================================================================
  group('Adversarial Suite 3: SacredTermsDictionary.findByName', () {
    test('Mandatory colloquial variations from DISPATCH.md', () {
      // 'darshan', 'sankalp', 'pooja', 'arti', 'yaatra', 'mandira', 'mandir'
      expect(SacredTermsDictionary.findByName('darshan')?.transliteration, 'Darśana');
      expect(SacredTermsDictionary.findByName('sankalp')?.transliteration, 'Saṅkalpa');
      expect(SacredTermsDictionary.findByName('pooja')?.transliteration, 'Pūjā');
      expect(SacredTermsDictionary.findByName('arti')?.transliteration, 'Āratī');
      expect(SacredTermsDictionary.findByName('yaatra')?.transliteration, 'Yātrā');
      expect(SacredTermsDictionary.findByName('mandira')?.transliteration, 'Mandira');
      expect(SacredTermsDictionary.findByName('mandir')?.transliteration, 'Mandira');
    });

    test('All 11 canonical terms via enum name', () {
      for (final term in SacredTerm.values) {
        final def = SacredTermsDictionary.findByName(term.name);
        expect(def, isNotNull, reason: 'Failed to find canonical term ${term.name}');
      }
    });

    test('All 11 canonical terms via exact Devanagari', () {
      final pairs = {
        'दर्शन': 'Darśana',
        'आरती': 'Āratī',
        'सङ्कल्प': 'Saṅkalpa',
        'तिथि': 'Tithi',
        'संघ': 'Saṅgha',
        'प्रसाद': 'Prasāda',
        'साधना': 'Sādhanā',
        'सेवा': 'Sevā',
        'पूजा': 'Pūjā',
        'मन्दिर': 'Mandira',
        'यात्रा': 'Yātrā',
      };
      pairs.forEach((devanagari, translit) {
        expect(SacredTermsDictionary.findByName(devanagari)?.transliteration, translit);
      });
    });

    test('Modern Devanagari anusvara variants resolve correctly', () {
      expect(SacredTermsDictionary.findByName('संकल्प')?.transliteration, 'Saṅkalpa');
      expect(SacredTermsDictionary.findByName('मंदिर')?.transliteration, 'Mandira');
      expect(SacredTermsDictionary.findByName('सङ्घ')?.transliteration, 'Saṅgha');
    });

    test('BUG PROBE: Common colloquial Indian English variants (sadhna, thithi, pujan)', () {
      final sadhnaResult = SacredTermsDictionary.findByName('sadhna');
      print('EMPIRICAL RESULT [sadhna]: $sadhnaResult');

      final thithiResult = SacredTermsDictionary.findByName('thithi');
      print('EMPIRICAL RESULT [thithi]: $thithiResult');

      final pujanResult = SacredTermsDictionary.findByName('पूजन');
      print('EMPIRICAL RESULT [पूजन]: $pujanResult');
    });

    test('Non-existent, empty, and malicious inputs return null safely', () {
      expect(SacredTermsDictionary.findByName(''), isNull);
      expect(SacredTermsDictionary.findByName('   '), isNull);
      expect(SacredTermsDictionary.findByName('\t\n'), isNull);
      expect(SacredTermsDictionary.findByName('moksha'), isNull);
      expect(SacredTermsDictionary.findByName('karma'), isNull);
      expect(SacredTermsDictionary.findByName('nirvana'), isNull);
      expect(SacredTermsDictionary.findByName('12345'), isNull);
      expect(SacredTermsDictionary.findByName('!@#\$%^&*()'), isNull);
      expect(SacredTermsDictionary.findByName('---'), isNull);
    });
  });
}
