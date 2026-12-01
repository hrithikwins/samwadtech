import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';
import '../theme/app_tokens.dart';
import '../theme/dharma_typography.dart';
import '../utils/sanskrit_transliteration.dart';

/// Supported canonical sacred terms in the Dharma Kendra ecosystem.
enum SacredTerm {
  darshana,
  aarti,
  sankalpa,
  tithi,
  sangha,
  prasad,
  sadhana,
  seva,
  puja,
  mandir,
  yatra,
}

/// Linguistic definition for a sacred Indic concept.
class SacredTermDefinition {
  /// Original Sanskrit/Hindi word in Devanagari script.
  final String devanagari;

  /// Romanized International Alphabet of Sanskrit Transliteration (IAST).
  final String transliteration;

  /// Concise English translation / meaning.
  final String english;

  /// Extended spiritual / cultural context.
  final String? context;

  /// Pure Devanagari Hindi contextual meaning.
  final String? hindiMeaning;

  /// Pure Devanagari Hindi spiritual context.
  final String? hindiContext;

  const SacredTermDefinition({
    required this.devanagari,
    required this.transliteration,
    required this.english,
    this.context,
    this.hindiMeaning,
    this.hindiContext,
  });
}

/// Canonical dictionary of sacred terminology with cultural precision.
class SacredTermsDictionary {
  SacredTermsDictionary._();

  static const Map<SacredTerm, SacredTermDefinition> terms = {
    SacredTerm.darshana: SacredTermDefinition(
      devanagari: 'दर्शन',
      transliteration: 'Darśana',
      english: 'Divine Viewing',
      context: 'Auspicious beholding of the deity or sacred presence with reverence.',
      hindiMeaning: 'दिव्य दर्शन',
      hindiContext: 'देवता या पावन स्वरूप का श्रद्धापूर्वक दर्शन।',
    ),
    SacredTerm.aarti: SacredTermDefinition(
      devanagari: 'आरती',
      transliteration: 'Āratī',
      english: 'Light Ceremony',
      context: 'Worship ritual offering lighted camphor or ghee wicks before the divine.',
      hindiMeaning: 'दीप आराधना',
      hindiContext: 'प्रभु के समक्ष दीपों से की जाने वाली पवित्र उपासना।',
    ),
    SacredTerm.sankalpa: SacredTermDefinition(
      devanagari: 'सङ्कल्प',
      transliteration: 'Saṅkalpa',
      english: 'Sacred Resolve',
      context: 'Solemn spiritual vow or focused intention formulated in devotion.',
      hindiMeaning: 'पवित्र संकल्प',
      hindiContext: 'भक्ति भाव से लिया गया आध्यात्मिक व्रत या दृढ़ निश्चय।',
    ),
    SacredTerm.tithi: SacredTermDefinition(
      devanagari: 'तिथि',
      transliteration: 'Tithi',
      english: 'Lunar Day',
      context: 'Vedic Panchang lunar calendar day marking sacred rhythms and festivals.',
      hindiMeaning: 'पंचांग तिथि',
      hindiContext: 'वैदिक पंचांग के अनुसार पवित्र पर्वों का चंद्र दिवस।',
    ),
    SacredTerm.sangha: SacredTermDefinition(
      devanagari: 'संघ',
      transliteration: 'Saṅgha',
      english: 'Spiritual Community',
      context: 'Fellowship and assembly of seekers dedicated to living Dharma.',
      hindiMeaning: 'आध्यात्मिक समुदाय',
      hindiContext: 'धर्म के मार्ग पर अग्रसर साधकों का पावन समूह।',
    ),
    SacredTerm.prasad: SacredTermDefinition(
      devanagari: 'प्रसाद',
      transliteration: 'Prasāda',
      english: 'Blessed Offering',
      context: 'Sanctified food or token offered to the deity and distributed as divine grace.',
      hindiMeaning: 'पवित्र प्रसाद',
      hindiContext: 'देवता को अर्पित नैवेद्य जो दिव्य कृपा स्वरूप प्राप्त होता है।',
    ),
    SacredTerm.sadhana: SacredTermDefinition(
      devanagari: 'साधना',
      transliteration: 'Sādhanā',
      english: 'Spiritual Discipline',
      context: 'Daily focused practice leading towards inner realization.',
      hindiMeaning: 'आध्यात्मिक साधना',
      hindiContext: 'आत्म-साक्षात्कार और चित्त शुद्धि के लिए दैनिक नियमित अभ्यास।',
    ),
    SacredTerm.seva: SacredTermDefinition(
      devanagari: 'सेवा',
      transliteration: 'Sevā',
      english: 'Selfless Service',
      context: 'Action performed without ego for the welfare of all beings.',
      hindiMeaning: 'निःस्वार्थ सेवा',
      hindiContext: 'समस्त प्राणियों के कल्याण हेतु निस्वार्थ भाव से किया गया कर्म।',
    ),
    SacredTerm.puja: SacredTermDefinition(
      devanagari: 'पूजा',
      transliteration: 'Pūjā',
      english: 'Sacred Worship',
      context: 'Ritual expression of reverence and devotion to sacred forms.',
      hindiMeaning: 'पवित्र पूजन',
      hindiContext: 'ईश्वर के प्रति श्रद्धा, भक्ति एवं समर्पण व्यक्त करने का अनुष्ठान।',
    ),
    SacredTerm.mandir: SacredTermDefinition(
      devanagari: 'मन्दिर',
      transliteration: 'Mandira',
      english: 'Temple Sanctuary',
      context: 'Sacred abode connecting humanity with divine consciousness.',
      hindiMeaning: 'देवालय',
      hindiContext: 'परम चेतना से जोड़ने वाला पावन धाम।',
    ),
    SacredTerm.yatra: SacredTermDefinition(
      devanagari: 'यात्रा',
      transliteration: 'Yātrā',
      english: 'Holy Pilgrimage',
      context: 'Transformational physical and spiritual journey to tirthas.',
      hindiMeaning: 'तीर्थ यात्रा',
      hindiContext: 'पुण्य तीर्थों की अंतर्मन को रूपांतरित करने वाली आध्यात्मिक यात्रा।',
    ),
  };

  /// Canonical aliases and common spelling variants for instant O(1) resolution.
  static const Map<String, SacredTerm> _aliases = {
    // Darshana
    'darshan': SacredTerm.darshana,
    'darshana': SacredTerm.darshana,
    'darśan': SacredTerm.darshana,
    'darśana': SacredTerm.darshana,
    'darsan': SacredTerm.darshana,
    'darsana': SacredTerm.darshana,
    'दर्शन': SacredTerm.darshana,

    // Aarti
    'aarti': SacredTerm.aarti,
    'arti': SacredTerm.aarti,
    'arati': SacredTerm.aarti,
    'āratī': SacredTerm.aarti,
    'arathi': SacredTerm.aarti,
    'aarathi': SacredTerm.aarti,
    'आरती': SacredTerm.aarti,

    // Sankalpa
    'sankalp': SacredTerm.sankalpa,
    'sankalpa': SacredTerm.sankalpa,
    'sankalpam': SacredTerm.sankalpa,
    'saṅkalpa': SacredTerm.sankalpa,
    'saṅkalp': SacredTerm.sankalpa,
    'samkalp': SacredTerm.sankalpa,
    'samkalpa': SacredTerm.sankalpa,
    'सङ्कल्प': SacredTerm.sankalpa,
    'संकल्प': SacredTerm.sankalpa,

    // Tithi
    'tithi': SacredTerm.tithi,
    'thithi': SacredTerm.tithi,
    'तिथि': SacredTerm.tithi,

    // Sangha
    'sangha': SacredTerm.sangha,
    'sangh': SacredTerm.sangha,
    'saṅgha': SacredTerm.sangha,
    'saṅgh': SacredTerm.sangha,
    'samgha': SacredTerm.sangha,
    'संघ': SacredTerm.sangha,
    'सङ्घ': SacredTerm.sangha,

    // Prasad
    'prasad': SacredTerm.prasad,
    'prasada': SacredTerm.prasad,
    'prasāda': SacredTerm.prasad,
    'prasadam': SacredTerm.prasad,
    'प्रसाद': SacredTerm.prasad,

    // Sadhana
    'sadhana': SacredTerm.sadhana,
    'sadhna': SacredTerm.sadhana,
    'sādhanā': SacredTerm.sadhana,
    'sadhan': SacredTerm.sadhana,
    'साधना': SacredTerm.sadhana,

    // Seva
    'seva': SacredTerm.seva,
    'sevā': SacredTerm.seva,
    'sewa': SacredTerm.seva,
    'सेवा': SacredTerm.seva,

    // Puja
    'puja': SacredTerm.puja,
    'pooja': SacredTerm.puja,
    'pūjā': SacredTerm.puja,
    'pujan': SacredTerm.puja,
    'पूजन': SacredTerm.puja,
    'पूजा': SacredTerm.puja,

    // Mandir
    'mandir': SacredTerm.mandir,
    'mandira': SacredTerm.mandir,
    'मन्दिर': SacredTerm.mandir,
    'मंदिर': SacredTerm.mandir,

    // Yatra
    'yatra': SacredTerm.yatra,
    'yātrā': SacredTerm.yatra,
    'yaatra': SacredTerm.yatra,
    'jatra': SacredTerm.yatra,
    'यात्रा': SacredTerm.yatra,
  };

  /// Precomputed phonetic keys for canonical terms to guarantee resilient fuzzy matching.
  static final Map<SacredTerm, String> _termPhoneticKeys = {
    for (final entry in terms.entries)
      entry.key: _phoneticKey(entry.value.transliteration),
  };

  /// Normalizes English / IAST text into an invariant phonetic key.
  static String _phoneticKey(String text) {
    if (text.isEmpty) return '';
    String s = text.trim().toLowerCase();

    // 1. Normalize diacritics
    const diacritics = {
      'ā': 'a', 'ī': 'i', 'ū': 'u', 'ṛ': 'ri', 'ṝ': 'ri',
      'ḷ': 'l', 'ḹ': 'l', 'ṅ': 'n', 'ñ': 'n', 'ṭ': 't',
      'ṭh': 'th', 'ḍ': 'd', 'ḍh': 'dh', 'ṇ': 'n', 'ś': 's',
      'ṣ': 's', 'ṃ': 'n', 'ḥ': 'h',
    };
    diacritics.forEach((k, v) {
      s = s.replaceAll(k, v);
    });

    // 2. Phonetic simplifications
    s = s.replaceAll('sh', 's');
    s = s.replaceAll('ee', 'i');
    s = s.replaceAll('oo', 'u');
    s = s.replaceAll('aa', 'a');
    s = s.replaceAll('w', 'v');
    s = s.replaceAll('m', 'n'); // Anusvara phonetic equivalence (samkalpa -> sankalpa)
    s = s.replaceAll('arat', 'art'); // Mid-word syncope (aarti vs arati)

    // 3. Drop trailing Sanskrit grammatical suffixes / schwa
    if (s.endsWith('am')) {
      s = s.substring(0, s.length - 2);
    } else if (s.endsWith('a') && s.length > 3) {
      s = s.substring(0, s.length - 1);
    }

    // 4. Deduplicate adjacent identical characters
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i == 0 || s[i] != s[i - 1]) {
        buf.write(s[i]);
      }
    }
    return buf.toString();
  }

  /// Lookup a canonical term or null if not found.
  static SacredTermDefinition? lookup(SacredTerm term) => terms[term];

  /// Find term by string key (e.g. 'darshana', 'darshan', 'दर्शन', 'sankalp', 'pooja', 'arti').
  ///
  /// Resilient against case, diacritics, schwa deletion, and phonetic spelling differences.
  static SacredTermDefinition? findByName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return null;

    final clean = trimmed.toLowerCase();

    // 1. Direct match on enum name or transliteration or exact devanagari
    for (final entry in terms.entries) {
      if (entry.key.name == clean ||
          entry.value.transliteration.toLowerCase() == clean ||
          entry.value.devanagari == trimmed) {
        return entry.value;
      }
    }

    // 2. Alias table lookup (O(1) fast-path for common English and Hindi spellings)
    if (_aliases.containsKey(clean)) {
      return terms[_aliases[clean]!];
    }
    if (_aliases.containsKey(trimmed)) {
      return terms[_aliases[trimmed]!];
    }

    // 3. If input is Devanagari, convert to IAST first
    String phoneticTarget = clean;
    if (SanskritTransliteration.isDevanagari(trimmed)) {
      phoneticTarget = SanskritTransliteration.devanagariToIast(trimmed);
    }

    // 4. Algorithmic phonetic comparison
    final queryKey = _phoneticKey(phoneticTarget);
    if (queryKey.isNotEmpty) {
      for (final entry in _termPhoneticKeys.entries) {
        if (entry.value == queryKey) {
          return terms[entry.key];
        }
      }
    }

    return null;
  }
}

/// Rendering presentation layout for `DharmaSacredTerm`.
enum DharmaSacredTermLayout {
  /// Stacked layout: Devanagari on top, IAST and English subtitle below.
  stacked,

  /// Inline text run: Devanagari • IAST (English) in flow.
  inline,

  /// Compact chip/badge: Rounded pill with Devanagari + transliteration.
  chip,

  /// Side-by-side row: Devanagari on left, IAST + English column on right.
  row,
}

/// Unified Bilingual Sacred Transliteration Component for Dharma Kendra.
///
/// Strictly satisfies Milestone 1 requirement:
/// Co-renders Devanagari text + Romanized IAST transliteration + English meaning
/// so both Hindi and English-speaking devotees have an intuitive, culturally authentic experience.
class DharmaSacredTerm extends StatelessWidget {
  final String devanagari;
  final String transliteration;
  final String english;
  final String? contextText;
  final String? hindiMeaning;
  final String? hindiContextText;
  final DharmaSacredTermLayout layout;
  final double? fontSize;
  final Color? primaryColor;
  final Color? secondaryColor;
  final VoidCallback? onTap;

  const DharmaSacredTerm({
    super.key,
    required this.devanagari,
    required this.transliteration,
    required this.english,
    this.contextText,
    this.hindiMeaning,
    this.hindiContextText,
    this.layout = DharmaSacredTermLayout.stacked,
    this.fontSize,
    this.primaryColor,
    this.secondaryColor,
    this.onTap,
  });

  /// Factory constructor resolving from the canonical dictionary.
  factory DharmaSacredTerm.canonical(
    SacredTerm term, {
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) {
    final def = SacredTermsDictionary.terms[term]!;
    return DharmaSacredTerm(
      key: key,
      devanagari: def.devanagari,
      transliteration: def.transliteration,
      english: def.english,
      contextText: def.context,
      hindiMeaning: def.hindiMeaning,
      hindiContextText: def.hindiContext,
      layout: layout,
      fontSize: fontSize,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
      onTap: onTap,
    );
  }

  /// Convenience constructor for Darshana / दर्शन.
  factory DharmaSacredTerm.darshana({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.darshana,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  /// Convenience constructor for Aarti / आरती.
  factory DharmaSacredTerm.aarti({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.aarti,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  /// Convenience constructor for Sankalpa / सङ्कल्प.
  factory DharmaSacredTerm.sankalpa({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.sankalpa,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  /// Convenience constructor for Tithi / तिथि.
  factory DharmaSacredTerm.tithi({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.tithi,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  /// Convenience constructor for Sangha / संघ.
  factory DharmaSacredTerm.sangha({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.sangha,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  /// Convenience constructor for Prasad / प्रसाद.
  factory DharmaSacredTerm.prasad({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.prasad,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  /// Convenience constructor for Sadhana / साधना.
  factory DharmaSacredTerm.sadhana({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.sadhana,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  /// Convenience constructor for Seva / सेवा.
  factory DharmaSacredTerm.seva({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.seva,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  /// Convenience constructor for Puja / पूजा.
  factory DharmaSacredTerm.puja({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.puja,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  /// Convenience constructor for Mandir / मन्दिर.
  factory DharmaSacredTerm.mandir({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.mandir,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  /// Convenience constructor for Yatra / यात्रा.
  factory DharmaSacredTerm.yatra({
    Key? key,
    DharmaSacredTermLayout layout = DharmaSacredTermLayout.stacked,
    double? fontSize,
    Color? primaryColor,
    Color? secondaryColor,
    VoidCallback? onTap,
  }) =>
      DharmaSacredTerm.canonical(
        SacredTerm.yatra,
        key: key,
        layout: layout,
        fontSize: fontSize,
        primaryColor: primaryColor,
        secondaryColor: secondaryColor,
        onTap: onTap,
      );

  @override
  Widget build(BuildContext context) {
    final pColor = primaryColor ?? AppColors.governmentBlue;
    final sColor = secondaryColor ?? AppColors.textSecondary;
    final baseSize = fontSize ?? 18.0;

    final lang = (Get.locale?.languageCode ?? Localizations.maybeLocaleOf(context)?.languageCode ?? '').toLowerCase();
    final isHindi = lang == 'hi' || lang == 'sa';

    Widget content;
    switch (layout) {
      case DharmaSacredTermLayout.inline:
        content = _buildInline(pColor, sColor, baseSize, isHindi);
        break;
      case DharmaSacredTermLayout.chip:
        content = _buildChip(context, pColor, sColor, baseSize, isHindi);
        break;
      case DharmaSacredTermLayout.row:
        content = _buildRow(pColor, sColor, baseSize, isHindi);
        break;
      case DharmaSacredTermLayout.stacked:
        content = _buildStacked(pColor, sColor, baseSize, isHindi);
        break;
    }

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: content,
      );
    }
    return content;
  }

  Widget _buildStacked(Color pColor, Color sColor, double baseSize, bool isHindi) {
    if (isHindi) {
      final subText = (hindiMeaning != null && hindiMeaning != devanagari)
          ? hindiMeaning!
          : (hindiContextText ?? devanagari);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            devanagari,
            style: DharmaTypography.isTestMode
                ? TextStyle(
                    fontFamily: 'TiroDevanagariHindi',
                    fontSize: baseSize,
                    fontWeight: FontWeight.w700,
                    color: pColor,
                    height: 1.35,
                  )
                : GoogleFonts.tiroDevanagariHindi(
                    fontSize: baseSize,
                    fontWeight: FontWeight.w700,
                    color: pColor,
                    height: 1.35,
                  ),
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: true,
              applyHeightToLastDescent: true,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subText,
            style: DharmaTypography.isTestMode
                ? TextStyle(
                    fontFamily: 'TiroDevanagariHindi',
                    fontSize: (baseSize * 0.72).clamp(11.0, 14.0),
                    fontWeight: FontWeight.w500,
                    color: sColor,
                    height: 1.3,
                  )
                : GoogleFonts.tiroDevanagariHindi(
                    fontSize: (baseSize * 0.72).clamp(11.0, 14.0),
                    fontWeight: FontWeight.w500,
                    color: sColor,
                    height: 1.3,
                  ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Devanagari script (Tiro Devanagari Hindi)
        Text(
          devanagari,
          style: DharmaTypography.isTestMode
              ? TextStyle(
                  fontFamily: 'TiroDevanagariHindi',
                  fontSize: baseSize,
                  fontWeight: FontWeight.w700,
                  color: pColor,
                  height: 1.35,
                )
              : GoogleFonts.tiroDevanagariHindi(
                  fontSize: baseSize,
                  fontWeight: FontWeight.w700,
                  color: pColor,
                  height: 1.35, // Guard against matra clipping
                ),
          textHeightBehavior: const TextHeightBehavior(
            applyHeightToFirstAscent: true,
            applyHeightToLastDescent: true,
          ),
        ),
        const SizedBox(height: 2),
        // Romanized IAST transliteration + English meaning
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              transliteration,
              style: DharmaTypography.isTestMode
                  ? TextStyle(
                      fontFamily: 'Almendra',
                      fontSize: (baseSize * 0.78).clamp(12.0, 16.0),
                      fontWeight: FontWeight.w600,
                      color: pColor.withValues(alpha: 0.85),
                      letterSpacing: 0.2,
                    )
                  : GoogleFonts.almendra(
                      fontSize: (baseSize * 0.78).clamp(12.0, 16.0),
                      fontWeight: FontWeight.w600,
                      color: pColor.withValues(alpha: 0.85),
                      letterSpacing: 0.2,
                    ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                DharmaTypography.middleDot,
                style: TextStyle(
                  fontSize: (baseSize * 0.65).clamp(10.0, 14.0),
                  color: AppColors.textTertiary,
                ),
              ),
            ),
            Flexible(
              child: Text(
                english,
                style: DharmaTypography.isTestMode
                    ? TextStyle(
                        fontFamily: 'Inter',
                        fontSize: (baseSize * 0.72).clamp(11.0, 14.0),
                        fontWeight: FontWeight.w400,
                        color: sColor,
                      )
                    : GoogleFonts.inter(
                        fontSize: (baseSize * 0.72).clamp(11.0, 14.0),
                        fontWeight: FontWeight.w400,
                        color: sColor,
                      ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInline(Color pColor, Color sColor, double baseSize, bool isHindi) {
    final devanagariStyle = DharmaTypography.isTestMode
        ? TextStyle(
            fontFamily: 'TiroDevanagariHindi',
            fontSize: baseSize,
            fontWeight: FontWeight.w700,
            color: pColor,
            height: 1.3,
          )
        : GoogleFonts.tiroDevanagariHindi(
            fontSize: baseSize,
            fontWeight: FontWeight.w700,
            color: pColor,
            height: 1.3,
          );

    if (isHindi) {
      final hasSub = hindiMeaning != null && hindiMeaning != devanagari;
      return Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: devanagari,
              style: devanagariStyle,
            ),
            if (hasSub) ...[
              TextSpan(
                text: ' ${DharmaTypography.middleDot} ',
                style: TextStyle(
                  fontSize: (baseSize * 0.75).clamp(11.0, 14.0),
                  color: AppColors.textTertiary,
                ),
              ),
              TextSpan(
                text: hindiMeaning!,
                style: devanagariStyle.copyWith(
                  fontSize: (baseSize * 0.85).clamp(12.0, 16.0),
                  fontWeight: FontWeight.w500,
                  color: sColor,
                ),
              ),
            ],
          ],
        ),
        textHeightBehavior: const TextHeightBehavior(
          applyHeightToFirstAscent: true,
          applyHeightToLastDescent: true,
        ),
      );
    }

    final transliterationStyle = DharmaTypography.isTestMode
        ? TextStyle(
            fontFamily: 'Almendra',
            fontSize: (baseSize * 0.85).clamp(12.0, 16.0),
            fontWeight: FontWeight.w600,
            color: pColor,
          )
        : GoogleFonts.almendra(
            fontSize: (baseSize * 0.85).clamp(12.0, 16.0),
            fontWeight: FontWeight.w600,
            color: pColor,
          );

    final englishStyle = DharmaTypography.isTestMode
        ? TextStyle(
            fontFamily: 'Inter',
            fontSize: (baseSize * 0.75).clamp(11.0, 14.0),
            fontWeight: FontWeight.w400,
            color: sColor,
          )
        : GoogleFonts.inter(
            fontSize: (baseSize * 0.75).clamp(11.0, 14.0),
            fontWeight: FontWeight.w400,
            color: sColor,
          );

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: devanagari,
            style: devanagariStyle,
          ),
          TextSpan(
            text: ' ${DharmaTypography.middleDot} $transliteration ',
            style: transliterationStyle,
          ),
          TextSpan(
            text: '($english)',
            style: englishStyle,
          ),
        ],
      ),
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: true,
        applyHeightToLastDescent: true,
      ),
    );
  }

  Widget _buildChip(BuildContext context, Color pColor, Color sColor, double baseSize, bool isHindi) {
    if (isHindi) {
      final chipContent = Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(AppRadius.chip),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.8),
            width: 1.0,
          ),
        ),
        child: Text(
          devanagari,
          style: DharmaTypography.isTestMode
              ? TextStyle(
                  fontFamily: 'TiroDevanagariHindi',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: pColor,
                  height: 1.25,
                )
              : GoogleFonts.tiroDevanagariHindi(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: pColor,
                  height: 1.25,
                ),
        ),
      );

      final tooltipMsg = hindiContextText ?? hindiMeaning ?? devanagari;
      return Tooltip(
        message: tooltipMsg,
        preferBelow: false,
        child: chipContent,
      );
    }

    final chipContent = Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.pureWhite,
        borderRadius: BorderRadius.circular(AppRadius.chip),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.8),
          width: 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            devanagari,
            style: DharmaTypography.isTestMode
                ? TextStyle(
                    fontFamily: 'TiroDevanagariHindi',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: pColor,
                    height: 1.25,
                  )
                : GoogleFonts.tiroDevanagariHindi(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: pColor,
                    height: 1.25,
                  ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              DharmaTypography.middleDot,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textTertiary,
              ),
            ),
          ),
          Text(
            transliteration,
            style: DharmaTypography.isTestMode
                ? TextStyle(
                    fontFamily: 'Almendra',
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: sColor,
                  )
                : GoogleFonts.almendra(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: sColor,
                  ),
          ),
        ],
      ),
    );

    // Provide helpful tooltip with English translation and context
    return Tooltip(
      message: contextText != null ? '$english: $contextText' : english,
      preferBelow: false,
      child: chipContent,
    );
  }

  Widget _buildRow(Color pColor, Color sColor, double baseSize, bool isHindi) {
    final devanagariStyle = DharmaTypography.isTestMode
        ? TextStyle(
            fontFamily: 'TiroDevanagariHindi',
            fontSize: baseSize,
            fontWeight: FontWeight.w700,
            color: pColor,
            height: 1.3,
          )
        : GoogleFonts.tiroDevanagariHindi(
            fontSize: baseSize,
            fontWeight: FontWeight.w700,
            color: pColor,
            height: 1.3,
          );

    if (isHindi) {
      final subText = (hindiMeaning != null && hindiMeaning != devanagari)
          ? hindiMeaning!
          : (hindiContextText ?? devanagari);
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            devanagari,
            style: devanagariStyle,
            textHeightBehavior: const TextHeightBehavior(
              applyHeightToFirstAscent: true,
              applyHeightToLastDescent: true,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              subText,
              style: devanagariStyle.copyWith(
                fontSize: (baseSize * 0.75).clamp(11.0, 14.0),
                fontWeight: FontWeight.w500,
                color: sColor,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          devanagari,
          style: devanagariStyle,
          textHeightBehavior: const TextHeightBehavior(
            applyHeightToFirstAscent: true,
            applyHeightToLastDescent: true,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                transliteration,
                style: DharmaTypography.isTestMode
                    ? TextStyle(
                        fontFamily: 'Almendra',
                        fontSize: (baseSize * 0.8).clamp(12.0, 16.0),
                        fontWeight: FontWeight.w600,
                        color: pColor,
                      )
                    : GoogleFonts.almendra(
                        fontSize: (baseSize * 0.8).clamp(12.0, 16.0),
                        fontWeight: FontWeight.w600,
                        color: pColor,
                      ),
              ),
              Text(
                english,
                style: DharmaTypography.isTestMode
                    ? TextStyle(
                        fontFamily: 'Inter',
                        fontSize: (baseSize * 0.7).clamp(11.0, 14.0),
                        fontWeight: FontWeight.w400,
                        color: sColor,
                      )
                    : GoogleFonts.inter(
                        fontSize: (baseSize * 0.7).clamp(11.0, 14.0),
                        fontWeight: FontWeight.w400,
                        color: sColor,
                      ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
