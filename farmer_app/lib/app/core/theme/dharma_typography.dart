import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Centralized Locale-Aware Typography Engine for Dharma Kendra.
///
/// Strictly conforms to `docs/08-ui-system/design-guidelines.md`:
/// - Headings: `GoogleFonts.almendra` (English) / `GoogleFonts.tiroDevanagariHindi` (Indic/Hindi/Sanskrit)
/// - UI & Body: `GoogleFonts.inter` / system-ui (English) / `GoogleFonts.kalam` (Indic)
/// - Technical / Mono: `GoogleFonts.courierPrime` (English) / `GoogleFonts.baloo2` (Indic)
/// - Reflections / Sacred Script: `GoogleFonts.petitFormalScript` (English) / `GoogleFonts.kalam` (Indic)
///
/// Critical Rules:
/// - Title Case for headings & display fonts (Never uppercase Almendra or Tiro Devanagari Hindi)
/// - uppercase strictly reserved for Courier Prime monospace micro-tags/folios
/// - Universal separator: Typographical middle dot '·' (middle dot)
///
/// 8-Tier Balanced Scale:
/// 1. Hero: 34pt
/// 2. H1: 28pt
/// 3. H2: 24pt
/// 4. H3: 20pt
/// 5. Title: 18pt
/// 6. Body: 16pt
/// 7. Small: 14pt
/// 8. Caption: 12pt
class DharmaTypography {
  DharmaTypography._();

  /// Universal typographical middle dot separator.
  static const String middleDot = '·';

  static TextStyle _safeFont(
    TextStyle Function() builder, {
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
    TextDecoration? decoration,
    List<Shadow>? shadows,
  }) {
    try {
      return builder();
    } catch (_) {
      return TextStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        fontStyle: fontStyle,
        decoration: decoration,
        shadows: shadows,
      );
    }
  }

  static bool? _manualTestMode;

  /// Returns true if running in unit tests or if test mode is explicitly activated.
  static bool get isTestMode {
    if (_manualTestMode != null) return _manualTestMode!;
    try {
      return (Get.testMode == true) ||
          (WidgetsBinding.instance.runtimeType.toString().contains('Test'));
    } catch (_) {
      return false;
    }
  }

  /// Explicitly override test mode (pass null to restore automatic detection).
  static set isTestMode(bool? value) {
    _manualTestMode = value;
  }

  /// Checks if current locale or content is Devanagari / Indic.
  static bool isIndic({String? text}) {
    if (text != null && text.isNotEmpty) {
      // Devanagari Unicode block: U+0900 to U+097F
      for (final rune in text.runes) {
        if (rune >= 0x0900 && rune <= 0x097F) return true;
      }
    }
    final lang = Get.locale?.languageCode.toLowerCase();
    return lang == 'hi' || lang == 'sa';
  }

  // ─────────────────────────────────────────────────────────────
  //  HEADING BUILDER (Almendra / Tiro Devanagari Hindi)
  // ─────────────────────────────────────────────────────────────
  static TextStyle heading({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.governmentBlue,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) {
    final indic = isIndic(text: text);
    if (isTestMode) {
      return TextStyle(
        fontFamily: indic ? 'TiroDevanagariHindi' : 'Almendra',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (indic ? 1.35 : 1.25),
        letterSpacing: letterSpacing,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );
    }
    if (indic) {
      return _safeFont(
        () => GoogleFonts.tiroDevanagariHindi(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height ?? 1.35, // Safeguard against top/bottom matra clipping
          letterSpacing: letterSpacing,
          shadows: shadows,
          fontStyle: fontStyle,
          decoration: decoration,
        ),
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? 1.35,
        letterSpacing: letterSpacing,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );
    }
    return _safeFont(
      () => GoogleFonts.almendra(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? 1.25,
        letterSpacing: letterSpacing,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      ),
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height ?? 1.25,
      letterSpacing: letterSpacing,
      shadows: shadows,
      fontStyle: fontStyle,
      decoration: decoration,
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  BODY & UI BUILDER (Inter / Kalam)
  // ─────────────────────────────────────────────────────────────
  static TextStyle bodyStyle({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textSecondary,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) {
    final indic = isIndic(text: text);
    if (isTestMode) {
      return TextStyle(
        fontFamily: indic ? 'Kalam' : 'Inter',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (indic ? 1.5 : null),
        letterSpacing: letterSpacing,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );
    }
    if (indic) {
      return _safeFont(
        () => GoogleFonts.kalam(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height ?? 1.5,
          letterSpacing: letterSpacing,
          shadows: shadows,
          fontStyle: fontStyle,
          decoration: decoration,
        ),
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? 1.5,
        letterSpacing: letterSpacing,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );
    }
    return _safeFont(
      () => GoogleFonts.inter(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      ),
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      shadows: shadows,
      fontStyle: fontStyle,
      decoration: decoration,
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  MONOSPACE / TECHNICAL BUILDER (Courier Prime / Baloo 2)
  // ─────────────────────────────────────────────────────────────
  static TextStyle mono({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.textTertiary,
    double? height,
    double? letterSpacing = 1.0,
    String? text,
  }) {
    final indic = isIndic(text: text);
    if (isTestMode) {
      return TextStyle(
        fontFamily: indic ? 'Baloo2' : 'CourierPrime',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing ?? 1.0,
      );
    }
    if (indic) {
      return _safeFont(
        () => GoogleFonts.baloo2(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
        ),
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
    }
    return _safeFont(
      () => GoogleFonts.courierPrime(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      ),
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  REFLECTIVE SCRIPT BUILDER (Petit Formal Script / Kalam)
  // ─────────────────────────────────────────────────────────────
  static TextStyle script({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.heritageBrown,
    double? height,
    double? letterSpacing,
    String? text,
  }) {
    final indic = isIndic(text: text);
    if (isTestMode) {
      return TextStyle(
        fontFamily: indic ? 'Kalam' : 'PetitFormalScript',
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? 1.4,
        letterSpacing: letterSpacing,
      );
    }
    if (indic) {
      return _safeFont(
        () => GoogleFonts.kalam(
          fontSize: fontSize,
          fontWeight: fontWeight,
          color: color,
          height: height ?? 1.4,
          letterSpacing: letterSpacing,
        ),
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? 1.4,
        letterSpacing: letterSpacing,
      );
    }
    return _safeFont(
      () => GoogleFonts.petitFormalScript(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      ),
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  // ─────────────────────────────────────────────────────────────
  //  8-TIER STANDARD TOKEN HIERARCHY
  // ─────────────────────────────────────────────────────────────
  /// Tier 1 - Hero Display: 34pt Almendra / Tiro Devanagari Hindi
  static TextStyle hero({
    double fontSize = 34,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.governmentBlue,
    double? height,
    double letterSpacing = -0.5,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      heading(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (isIndic(text: text) ? 1.35 : (42 / 34)),
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Tier 2 - H1 Page Title: 28pt Almendra / Tiro Devanagari Hindi
  static TextStyle h1({
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.governmentBlue,
    double? height,
    double letterSpacing = -0.5,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      heading(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (isIndic(text: text) ? 1.35 : (36 / 28)),
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Tier 3 - H2 Section Title: 24pt Almendra / Tiro Devanagari Hindi
  static TextStyle h2({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.governmentBlue,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      heading(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (32 / 24),
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Tier 4 - H3 Card Header: 20pt Almendra / Tiro Devanagari Hindi
  static TextStyle h3({
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.governmentBlue,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      heading(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (28 / 20),
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Tier 5 - Title: 18pt Almendra / Tiro Devanagari Hindi
  static TextStyle title({
    double fontSize = 18,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.governmentBlue,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      heading(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (26 / 18),
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Tier 6 - Body: 16pt Inter Regular
  static TextStyle body({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textSecondary,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      bodyStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (24 / 16),
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Subtitle: 16pt Inter Medium/SemiBold
  static TextStyle subtitle({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.textSecondary,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      bodyStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (24 / 16),
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Backwards-compatible alias for standard body (16pt Inter)
  static TextStyle bodyMedium({
    double fontSize = 16,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textSecondary,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      body(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Tier 7 - Small Body: 14pt Inter Regular
  static TextStyle small({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textSecondary,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      bodyStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (20 / 14),
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Backwards-compatible alias for bodySmall (14pt Inter)
  static TextStyle bodySmall({
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textSecondary,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      small(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Tier 8 - Caption: 12pt Inter Regular
  static TextStyle caption({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w400,
    Color color = AppColors.textTertiary,
    double? height,
    double? letterSpacing,
    String? text,
    List<Shadow>? shadows,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) =>
      bodyStyle(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height ?? (18 / 12),
        letterSpacing: letterSpacing,
        text: text,
        shadows: shadows,
        fontStyle: fontStyle,
        decoration: decoration,
      );

  /// Technical / Monospace micro-tag: 12pt Courier Prime / Baloo 2
  static TextStyle micro({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w600,
    Color color = AppColors.textTertiary,
    double letterSpacing = 1.0,
    String? text,
  }) =>
      mono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
        text: text,
      );

  // ─────────────────────────────────────────────────────────────
  //  TITLE CASE DOCTRINE & FOLIO HELPERS
  // ─────────────────────────────────────────────────────────────
  static const Set<String> _minorWords = {
    'a', 'an', 'the',
    'and', 'but', 'for', 'nor', 'or', 'so', 'yet',
    'as', 'at', 'by', 'in', 'of', 'on', 'per', 'to', 'via', 'with', 'from', 'into', 'up',
  };

  static const Set<String> _knownAcronyms = {
    'XP', 'KYC', 'GPS', 'AR', 'VR', 'OTP', 'PIN', 'SMS', 'FAQ', 'URL', 'API', 'ID', 'UI', 'UX', 'REST', 'NGO'
  };

  /// Checks whether a word contains Devanagari script characters.
  static bool _containsDevanagari(String word) {
    for (final rune in word.runes) {
      if ((rune >= 0x0900 && rune <= 0x097F) || (rune >= 0xA8E0 && rune <= 0xA8FF)) {
        return true;
      }
    }
    return false;
  }

  /// Capitalizes a single Latin or IAST token while preserving diacritics.
  static String _capitalizeToken(String token) {
    if (token.isEmpty) return token;
    final upper = token.toUpperCase();
    if (_knownAcronyms.contains(upper)) {
      return upper;
    }
    final firstChar = String.fromCharCode(token.runes.first);
    final rest = String.fromCharCodes(token.runes.skip(1));
    return '${firstChar.toUpperCase()}${rest.toLowerCase()}';
  }

  /// Converts [text] to Title Case strictly adhering to the Title Case Doctrine:
  /// - Enforces Title Case across headings, card titles, and buttons.
  /// - Capitalizes the first and last words unconditionally.
  /// - Capitalizes major words (nouns, verbs, adjectives, words >= 4 letters not in minor set).
  /// - Preserves lowercase for minor articles, conjunctions, and prepositions in interior positions.
  /// - Capitalizes minor words if they immediately follow a major title delimiter (':', '·', '-', '—', '/').
  /// - Leaves Devanagari / Indic Unicode text completely unaltered.
  /// - Fully respects IAST transliteration diacritics (e.g., 'āratī' -> 'Āratī').
  static String toTitleCase(String text) {
    if (text.isEmpty) return text;
    if (text.trim().isEmpty) return '';

    final tokens = text.split(' ');
    final nonSpaceTokens = tokens.where((t) => t.isNotEmpty).toList();
    if (nonSpaceTokens.isEmpty) return '';

    int wordIndex = 0;
    final totalWords = nonSpaceTokens.length;

    bool previousEndedWithDelimiter = false;
    final resultTokens = <String>[];

    for (int i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      if (token.isEmpty) {
        resultTokens.add('');
        continue;
      }

      final isFirst = (wordIndex == 0);
      final isLast = (wordIndex == totalWords - 1);
      wordIndex++;

      // Standalone delimiter like '·', '—', ':', '-', '/', '|'
      if (RegExp(r'^[:·—\-\/|]+$').hasMatch(token)) {
        previousEndedWithDelimiter = true;
        resultTokens.add(token);
        continue;
      }

      // If token contains Devanagari characters, leave completely unaltered
      if (_containsDevanagari(token)) {
        previousEndedWithDelimiter = token.endsWith(':') ||
            token.endsWith('·') ||
            token.endsWith('-') ||
            token.endsWith('—') ||
            token.endsWith('–') ||
            token.endsWith('.') ||
            token.endsWith('!') ||
            token.endsWith('?');
        resultTokens.add(token);
        continue;
      }

      // Handle hyphenated compound words (e.g. 'self-realization' -> 'Self-Realization')
      if (token.contains('-')) {
        final subParts = token.split('-').map((part) {
          if (part.isEmpty) return part;
          if (_containsDevanagari(part)) return part;
          return _capitalizeToken(part);
        }).join('-');
        resultTokens.add(subParts);
        previousEndedWithDelimiter = token.endsWith(':') ||
            token.endsWith('·') ||
            token.endsWith('-') ||
            token.endsWith('—') ||
            token.endsWith('–') ||
            token.endsWith('.') ||
            token.endsWith('!') ||
            token.endsWith('?');
        continue;
      }

      // Separate core word from leading/trailing punctuation
      final match = RegExp(
        r'^([^a-zA-Z0-9\u00C0-\u024F\u1E00-\u1EFF]*)(.*?)([^a-zA-Z0-9\u00C0-\u024F\u1E00-\u1EFF]*)$',
        unicode: true,
      ).firstMatch(token);

      final leadingPunct = match?.group(1) ?? '';
      final coreWord = match?.group(2) ?? token;
      final trailingPunct = match?.group(3) ?? '';

      if (coreWord.isEmpty) {
        resultTokens.add(token);
        previousEndedWithDelimiter = token.endsWith(':') ||
            token.endsWith('·') ||
            token.endsWith('-') ||
            token.endsWith('—') ||
            token.endsWith('–') ||
            token.endsWith('.') ||
            token.endsWith('!') ||
            token.endsWith('?');
        continue;
      }

      final lower = coreWord.toLowerCase();
      final isMinor = _minorWords.contains(lower);

      String transformedCore;
      if (isFirst || isLast || previousEndedWithDelimiter || !isMinor) {
        transformedCore = _capitalizeToken(coreWord);
      } else {
        transformedCore = lower;
      }

      resultTokens.add('$leadingPunct$transformedCore$trailingPunct');
      previousEndedWithDelimiter = trailingPunct.contains(':') ||
          trailingPunct.contains('·') ||
          trailingPunct.contains('-') ||
          trailingPunct.contains('—') ||
          trailingPunct.contains('–') ||
          trailingPunct.contains('.') ||
          trailingPunct.contains('!') ||
          trailingPunct.contains('?');
    }

    return resultTokens.join(' ');
  }

  /// Formats monospace folios and technical tags into standardized uppercase
  /// format delimited exclusively by universal typographical middle dots (e.g. 'DH·PPRT·2026').
  ///
  /// Replaces slashes, hyphens, underscores, dots, pipes, bullets, and spaces
  /// with '·' (U+00B7), collapses consecutive delimiters, and transforms Latin text to uppercase.
  static String formatFolio(String folio) {
    final trimmed = folio.trim();
    if (trimmed.isEmpty) return '';

    return trimmed
        .toUpperCase()
        .replaceAll(RegExp(r'[\s\-_\/\\\.\•\|·—–:]+'), middleDot)
        .replaceAll(RegExp(r'^·+|·+$'), '');
  }
}

/// A comprehensive, locale-aware typography widget for Dharma Kendra.
///
/// Automatically switches between Almendra / Tiro Devanagari Hindi / Inter / Courier Prime / Baloo 2
/// based on active locale, text content, and role.
class DharmaText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final double? fontSize;
  final FontWeight? fontWeight;
  final Color? color;
  final double? height;
  final double? letterSpacing;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool isHeading;
  final bool isMono;
  final bool isScript;

  const DharmaText(
    this.text, {
    super.key,
    this.style,
    this.fontSize,
    this.fontWeight,
    this.color,
    this.height,
    this.letterSpacing,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.isHeading = false,
    this.isMono = false,
    this.isScript = false,
  });

  /// Hero Display (34pt)
  const DharmaText.hero(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 34,
        fontWeight = FontWeight.w700,
        height = 42 / 34,
        letterSpacing = -0.5,
        isHeading = true,
        isMono = false,
        isScript = false;

  /// H1 Page Header (28pt)
  const DharmaText.h1(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 28,
        fontWeight = FontWeight.w700,
        height = 36 / 28,
        letterSpacing = -0.5,
        isHeading = true,
        isMono = false,
        isScript = false;

  /// H2 Section Header (24pt)
  const DharmaText.h2(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 24,
        fontWeight = FontWeight.w700,
        height = 32 / 24,
        letterSpacing = null,
        isHeading = true,
        isMono = false,
        isScript = false;

  /// H3 Card Header (20pt)
  const DharmaText.h3(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 20,
        fontWeight = FontWeight.w700,
        height = 28 / 20,
        letterSpacing = null,
        isHeading = true,
        isMono = false,
        isScript = false;

  /// Title (18pt)
  const DharmaText.title(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.fontWeight = FontWeight.w700,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 18,
        height = 26 / 18,
        letterSpacing = null,
        isHeading = true,
        isMono = false,
        isScript = false;

  /// Subtitle (16pt Inter SemiBold)
  const DharmaText.subtitle(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.fontWeight = FontWeight.w600,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 16,
        height = 24 / 16,
        letterSpacing = null,
        isHeading = false,
        isMono = false,
        isScript = false;

  /// Body (16pt Inter Regular - standard 8-tier scale)
  const DharmaText.body(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.fontWeight = FontWeight.w400,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 16,
        height = 24 / 16,
        letterSpacing = null,
        isHeading = false,
        isMono = false,
        isScript = false;

  /// Body Medium alias (16pt Inter Regular)
  const DharmaText.bodyMedium(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.fontWeight = FontWeight.w400,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 16,
        height = 24 / 16,
        letterSpacing = null,
        isHeading = false,
        isMono = false,
        isScript = false;

  /// Small (14pt Inter Regular - standard 8-tier scale)
  const DharmaText.small(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.fontWeight = FontWeight.w400,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 14,
        height = 20 / 14,
        letterSpacing = null,
        isHeading = false,
        isMono = false,
        isScript = false;

  /// Body Small alias (14pt Inter Regular)
  const DharmaText.bodySmall(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.fontWeight = FontWeight.w400,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 14,
        height = 20 / 14,
        letterSpacing = null,
        isHeading = false,
        isMono = false,
        isScript = false;

  /// Caption (12pt Inter Regular)
  const DharmaText.caption(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.fontWeight = FontWeight.w400,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : fontSize = 12,
        height = 18 / 12,
        letterSpacing = null,
        isHeading = false,
        isMono = false,
        isScript = false;

  /// Mono / Micro Tag (12pt Courier Prime / Baloo 2)
  const DharmaText.mono(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.fontWeight = FontWeight.w600,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.letterSpacing = 1.0,
  })  : fontSize = 12,
        height = 16 / 12,
        isHeading = false,
        isMono = true,
        isScript = false;

  /// Reflective Script (Petit Formal Script / Kalam)
  const DharmaText.script(
    this.text, {
    super.key,
    this.style,
    this.color,
    this.fontSize = 16,
    this.fontWeight = FontWeight.w500,
    this.textAlign,
    this.maxLines,
    this.overflow,
  })  : height = 24 / 16,
        letterSpacing = null,
        isHeading = false,
        isMono = false,
        isScript = true;

  @override
  Widget build(BuildContext context) {
    TextStyle computedStyle;
    final targetSize = fontSize ?? 16;
    final targetWeight = fontWeight ?? FontWeight.w400;
    final targetColor = color ?? (isHeading ? AppColors.governmentBlue : AppColors.textSecondary);

    if (isHeading) {
      computedStyle = DharmaTypography.heading(
        fontSize: targetSize,
        fontWeight: targetWeight,
        color: targetColor,
        height: height,
        letterSpacing: letterSpacing,
        text: text,
      );
    } else if (isMono) {
      computedStyle = DharmaTypography.mono(
        fontSize: targetSize,
        fontWeight: targetWeight,
        color: targetColor,
        height: height,
        letterSpacing: letterSpacing ?? 1.0,
        text: text,
      );
    } else if (isScript) {
      computedStyle = DharmaTypography.script(
        fontSize: targetSize,
        fontWeight: targetWeight,
        color: targetColor,
        height: height,
        letterSpacing: letterSpacing,
        text: text,
      );
    } else {
      computedStyle = DharmaTypography.bodyStyle(
        fontSize: targetSize,
        fontWeight: targetWeight,
        color: targetColor,
        height: height,
        letterSpacing: letterSpacing,
        text: text,
      );
    }

    if (style != null) {
      computedStyle = computedStyle.merge(style);
    }

    return Text(
      text,
      style: computedStyle,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: true,
        applyHeightToLastDescent: true,
      ),
    );
  }
}

/// String extension providing Title Case Doctrine and Folio formatting convenience methods.
extension DharmaStringTypographyExtension on String {
  /// Converts string to Title Case following Dharma Kendra Title Case Doctrine.
  String toTitleCase() => DharmaTypography.toTitleCase(this);

  /// Formats string as a monospace folio delimited with middle dots.
  String toFolio() => DharmaTypography.formatFolio(this);
}

