import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_colors.dart';
import '../theme/dharma_typography.dart';

/// Lightweight, high-performance Markdown text renderer for Dharma Kendra messages.
///
/// Supports WhatsApp-style and standard formatting:
/// - `*bold*` or `**bold**`
/// - `_italic_`
/// - `~strikethrough~`
/// - `` `code` ``
/// - ```` ```code block``` ````
/// - `> blockquote`
/// - `[title](url)` and autolinked `https://...`
class DharmaMarkdown extends StatelessWidget {
  final String text;
  final TextStyle? baseStyle;
  final Color? linkColor;
  final Color? codeBackgroundColor;
  final bool selectable;

  const DharmaMarkdown({
    super.key,
    required this.text,
    this.baseStyle,
    this.linkColor,
    this.codeBackgroundColor,
    this.selectable = false,
  });

  @override
  Widget build(BuildContext context) {
    if (text.isEmpty) return const SizedBox.shrink();

    // Check if the entire text is a multi-line code block
    final codeBlockMatch = RegExp(r'^```(?:\w+)?\n([\s\S]*?)\n?```$', multiLine: true).firstMatch(text.trim());
    if (codeBlockMatch != null) {
      final codeContent = codeBlockMatch.group(1) ?? '';
      return _buildCodeBlockContainer(context, codeContent);
    }

    // Check if message starts with blockquote
    if (text.trim().startsWith('>')) {
      return _buildBlockquote(context, text.trim());
    }

    final effectiveBase = baseStyle ?? DharmaTypography.bodyStyle(
      fontSize: 15,
      height: 1.35,
      color: AppColors.textPrimary,
      text: text,
    );

    final spans = _parseMarkdownToSpans(text, effectiveBase);

    if (selectable) {
      return SelectableText.rich(
        TextSpan(children: spans),
        style: effectiveBase,
      );
    }

    return Text.rich(
      TextSpan(children: spans),
      style: effectiveBase,
      textHeightBehavior: const TextHeightBehavior(
        applyHeightToFirstAscent: true,
        applyHeightToLastDescent: true,
      ),
    );
  }

  Widget _buildCodeBlockContainer(BuildContext context, String code) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: codeBackgroundColor ?? AppColors.surfaceLight,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      child: SelectableText(
        code,
        style: DharmaTypography.mono(
          fontSize: 13,
          color: AppColors.governmentBlue,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildBlockquote(BuildContext context, String quoteText) {
    // Strip leading '>' characters from each line
    final lines = quoteText.split('\n');
    final cleaned = lines.map((l) {
      final trimmed = l.trimLeft();
      return trimmed.startsWith('>') ? trimmed.substring(1).trimLeft() : l;
    }).join('\n');

    final effectiveBase = baseStyle ?? DharmaTypography.bodyStyle(
      fontSize: 14,
      height: 1.35,
      color: AppColors.textSecondary,
      text: cleaned,
    );

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.only(left: 10, top: 4, bottom: 4),
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: AppColors.templeGold, width: 3),
        ),
      ),
      child: Text.rich(
        TextSpan(children: _parseMarkdownToSpans(cleaned, effectiveBase)),
        style: effectiveBase,
      ),
    );
  }

  List<InlineSpan> _parseMarkdownToSpans(String rawText, TextStyle base) {
    final List<InlineSpan> spans = [];

    // Unified Token Regex:
    // 1: Bold `*bold*` or `**bold**`
    // 2: Italic `_italic_`
    // 3: Strikethrough `~strike~` or `~~strike~~`
    // 4: Inline code `` `code` ``
    // 5: Link `[label](url)`
    // 6: Bare URL `https?://[^\s]+`
    final tokenRegex = RegExp(
      r'(\*\*(.+?)\*\*|\*(.+?)\*)|'          // Group 1: bold (group 2 or 3)
      r'(_([^_]+?)_)|'                       // Group 4: italic (group 5)
      r'(~~(.+?)~~|~([^~]+?)~)|'             // Group 6: strikethrough (group 7 or 8)
      r'(`([^`]+?)`)|'                       // Group 9: inline code (group 10)
      r'(\[([^\]]+)\]\((https?://[^\s\)]+)\))|' // Group 11: link (12=label, 13=url)
      r'(https?://[^\s<>]+)',                // Group 14: bare url
      multiLine: true,
    );

    int lastIndex = 0;
    for (final match in tokenRegex.allMatches(rawText)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(
          text: rawText.substring(lastIndex, match.start),
          style: base,
        ));
      }

      if (match.group(1) != null) {
        // Bold
        final content = match.group(2) ?? match.group(3) ?? '';
        spans.add(TextSpan(
          text: content,
          style: base.copyWith(fontWeight: FontWeight.bold),
        ));
      } else if (match.group(4) != null) {
        // Italic
        final content = match.group(5) ?? '';
        spans.add(TextSpan(
          text: content,
          style: base.copyWith(fontStyle: FontStyle.italic),
        ));
      } else if (match.group(6) != null) {
        // Strikethrough
        final content = match.group(7) ?? match.group(8) ?? '';
        spans.add(TextSpan(
          text: content,
          style: base.copyWith(decoration: TextDecoration.lineThrough),
        ));
      } else if (match.group(9) != null) {
        // Inline Code
        final content = match.group(10) ?? '';
        spans.add(WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: codeBackgroundColor ?? (base.color == Colors.white ? Colors.white24 : AppColors.surfaceLight),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              content,
              style: DharmaTypography.mono(
                fontSize: (base.fontSize ?? 14) * 0.9,
                color: base.color == Colors.white ? Colors.white : AppColors.governmentBlue,
              ),
            ),
          ),
        ));
      } else if (match.group(11) != null) {
        // [label](url)
        final label = match.group(12) ?? '';
        final url = match.group(13) ?? '';
        final effLinkColor = linkColor ?? (base.color == Colors.white ? AppColors.templeGold : AppColors.governmentBlue);
        spans.add(TextSpan(
          text: label,
          style: base.copyWith(
            color: effLinkColor,
            decoration: TextDecoration.underline,
            decorationColor: effLinkColor,
          ),
          recognizer: TapGestureRecognizer()..onTap = () => _launch(url),
        ));
      } else if (match.group(14) != null) {
        // Bare URL
        final url = match.group(14) ?? '';
        final effLinkColor = linkColor ?? (base.color == Colors.white ? AppColors.templeGold : AppColors.governmentBlue);
        spans.add(TextSpan(
          text: url,
          style: base.copyWith(
            color: effLinkColor,
            decoration: TextDecoration.underline,
            decorationColor: effLinkColor,
          ),
          recognizer: TapGestureRecognizer()..onTap = () => _launch(url),
        ));
      }

      lastIndex = match.end;
    }

    if (lastIndex < rawText.length) {
      spans.add(TextSpan(
        text: rawText.substring(lastIndex),
        style: base,
      ));
    }

    return spans;
  }

  void _launch(String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null) {
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {}
    }
  }
}
