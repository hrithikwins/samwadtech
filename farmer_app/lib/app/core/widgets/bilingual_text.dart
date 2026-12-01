import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../theme/dharma_typography.dart';
export 'dharma_sacred_term.dart';

/// Locale-aware bilingual text component for Dharma Kendra.
///
/// By default, toggles between Hindi and English depending on `Get.locale`.
/// When [coRender] is true, co-renders both scripts and an optional Romanized [transliteration].
class BilingualText extends StatelessWidget {
  final String hindi;
  final String english;
  final String? transliteration;
  final bool coRender;
  final String separator;
  final TextStyle? style;
  final TextStyle? hindiStyle;
  final TextStyle? englishStyle;
  final TextStyle? transliterationStyle;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;

  const BilingualText({
    super.key,
    required this.hindi,
    required this.english,
    this.transliteration,
    this.coRender = false,
    this.separator = ' · ',
    this.style,
    this.hindiStyle,
    this.englishStyle,
    this.transliterationStyle,
    this.textAlign,
    this.maxLines,
    this.overflow,
  });

  /// Co-rendering constructor explicitly showing both Devanagari and English.
  const BilingualText.coRendered({
    super.key,
    required this.hindi,
    required this.english,
    this.transliteration,
    this.separator = ' · ',
    this.style,
    this.hindiStyle,
    this.englishStyle,
    this.transliterationStyle,
    this.textAlign,
    this.maxLines,
    this.overflow,
  }) : coRender = true;

  @override
  Widget build(BuildContext context) {
    final lang = (Get.locale?.languageCode ?? Localizations.maybeLocaleOf(context)?.languageCode ?? '').toLowerCase();
    final isHindi = lang == 'hi' || lang == 'sa';

    if (isHindi) {
      // In Hindi mode, strictly render pure Devanagari script
      final defaultStyle = DharmaTypography.bodyStyle(fontSize: 16, height: 1.35, text: hindi);
      return Text(
        hindi,
        style: defaultStyle.merge(style ?? hindiStyle),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        textHeightBehavior: const TextHeightBehavior(
          applyHeightToFirstAscent: true,
          applyHeightToLastDescent: true,
        ),
      );
    }

    if (coRender) {
      return Text.rich(
        TextSpan(
          style: style,
          children: [
            TextSpan(
              text: hindi,
              style: hindiStyle ??
                  DharmaTypography.heading(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    height: 1.35,
                    text: hindi,
                  ),
            ),
            if (transliteration != null && transliteration!.isNotEmpty) ...[
              TextSpan(text: separator),
              TextSpan(
                text: transliteration!,
                style: transliterationStyle ??
                    DharmaTypography.heading(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      text: transliteration!,
                    ),
              ),
            ],
            TextSpan(text: separator),
            TextSpan(
              text: english,
              style: englishStyle ??
                  DharmaTypography.bodyStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w400,
                    text: english,
                  ),
            ),
          ],
        ),
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        textHeightBehavior: const TextHeightBehavior(
          applyHeightToFirstAscent: true,
          applyHeightToLastDescent: true,
        ),
      );
    }

    final defaultStyle = DharmaTypography.bodyStyle(fontSize: 16, text: english);
    return Text(
      english,
      style: defaultStyle.merge(style ?? englishStyle),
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

/// Compact bilingual label with fallback styling.
class BilingualLabel extends StatelessWidget {
  final String hindi;
  final String english;
  final TextStyle? style;

  const BilingualLabel({
    super.key,
    required this.hindi,
    required this.english,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    final lang = (Get.locale?.languageCode ?? Localizations.maybeLocaleOf(context)?.languageCode ?? '').toLowerCase();
    final isHindi = lang == 'hi' || lang == 'sa';
    final defaultStyle = isHindi
        ? DharmaTypography.bodyStyle(fontSize: 14, height: 1.3, text: hindi)
        : DharmaTypography.bodyStyle(fontSize: 14, text: english);

    return Text(
      isHindi ? hindi : english,
      style: defaultStyle.merge(style),
    );
  }
}

/// Quick inline resolver for bilingual strings based on current locale.
String bilingual(String hindi, String english) {
  final lang = (Get.locale?.languageCode ?? '').toLowerCase();
  final isHindi = lang == 'hi' || lang == 'sa';
  return isHindi ? hindi : english;
}

/// Quick inline resolver returning formatted bilingual string with IAST transliteration.
String bilingualTransliterated({
  required String devanagari,
  required String transliteration,
  required String english,
  String separator = ' · ',
}) {
  final lang = (Get.locale?.languageCode ?? '').toLowerCase();
  final isHindi = lang == 'hi' || lang == 'sa';
  if (isHindi) {
    return devanagari;
  }
  return '$devanagari$separator$transliteration$separator$english';
}
